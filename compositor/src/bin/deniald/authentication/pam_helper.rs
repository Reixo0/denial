//! PAM in a fresh, single-threaded process.
//!
//! pam_unix checks a non-root caller's password by forking the caller and
//! running unix_chkpwd. Forking deniald, which runs many threads, can leave the
//! child deadlocked on a lock another thread held at that moment; the unlock
//! attempt then never finishes and the lock screen shows "Cancelling
//! authentication…" until deniald restarts. `deniald --pam-helper` is exec'd
//! for every PAM transaction, so PAM forks a one-thread process instead, and
//! deniald kills the helper if it stops answering or the user cancels.
//!
//! Wire, both directions over the helper's stdin/stdout:
//! * helper → deniald: `P` style:u8 length:u32le bytes (a PAM message; the
//!   helper then waits for an answer only if the style needs one), or
//!   `R` result:u8 (0 success, 1 failure, 2 cancelled, 3 error; last frame);
//! * deniald → helper: `A` length:u32le bytes (the answer), or `C` (none).

use std::io::{Read, Write};
use std::os::fd::AsRawFd;
use std::process::{Child, ChildStdin, ChildStdout, Command, Stdio};

use super::*;

/// How long PAM may work without a message: the PAM stack's own fail delay is
/// 2 s, so this only ends a helper that is stuck.
const STEP_TIMEOUT: Duration = Duration::from_secs(20);
const MAX_FRAME: usize = 4096;

/// `deniald --pam-helper account|authenticate`: never returns.
pub(crate) fn run(mode: &str) -> ! {
    let code = match PamBackend::load() {
        Err(_) => 3,
        Ok(mut backend) => match mode {
            "account" => {
                if backend.validate_account().is_ok() {
                    0
                } else {
                    1
                }
            }
            "authenticate" => {
                let mut stdin = io::stdin().lock();
                let mut conversation = |style: PromptStyle, message: &str| {
                    let code = match style {
                        PromptStyle::EchoOff | PromptStyle::Pin => 1,
                        PromptStyle::EchoOn => 2,
                        PromptStyle::Info => 3,
                        PromptStyle::Error => 4,
                    };
                    let mut frame = vec![b'P', code];
                    frame.extend_from_slice(&(message.len() as u32).to_le_bytes());
                    frame.extend_from_slice(message.as_bytes());
                    let mut stdout = io::stdout().lock();
                    stdout.write_all(&frame).ok()?;
                    stdout.flush().ok()?;
                    if !style.requires_response() {
                        return Some(SecureString::new(&[]));
                    }
                    let mut kind = [0u8; 1];
                    stdin.read_exact(&mut kind).ok()?;
                    if kind[0] != b'A' {
                        return None;
                    }
                    let mut length = [0u8; 4];
                    stdin.read_exact(&mut length).ok()?;
                    let length = u32::from_le_bytes(length) as usize;
                    if length > MAX_FRAME {
                        return None;
                    }
                    let mut answer = vec![0u8; length];
                    let read = stdin.read_exact(&mut answer);
                    let secret = SecureString::new(&answer);
                    erase_bytes(&mut answer);
                    read.ok().map(|()| secret)
                };
                let cancelled = || false;
                match backend.authenticate(&current_username(), &mut conversation, &cancelled) {
                    BackendResult::Success => 0,
                    BackendResult::Failure => 1,
                    BackendResult::Cancelled => 2,
                    BackendResult::Error => 3,
                }
            }
            _ => 3,
        },
    };
    let mut stdout = io::stdout().lock();
    let _ = stdout.write_all(&[b'R', code]);
    let _ = stdout.flush();
    std::process::exit(0);
}

/// Runs each PAM transaction in `deniald --pam-helper`.
pub(super) struct HelperBackend;

impl HelperBackend {
    /// Fails, as PamBackend::load does, when libpam is missing.
    pub(super) fn load() -> Result<Self, String> {
        PamApi::load().map(|_| Self)
    }
}

enum Frame {
    Prompt(PromptStyle, String),
    Result(u8),
}

enum Ended {
    Cancelled,
    Stuck,
    Closed,
}

struct Helper {
    child: Child,
    stdin: ChildStdin,
    stdout: ChildStdout,
    buffer: Vec<u8>,
}

impl Helper {
    fn spawn(mode: &str) -> Result<Self, String> {
        let mut child = Command::new("/proc/self/exe")
            .arg("--pam-helper")
            .arg(mode)
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::inherit())
            .spawn()
            .map_err(|error| format!("could not start the PAM helper: {error}"))?;
        let (Some(stdin), Some(stdout)) = (child.stdin.take(), child.stdout.take()) else {
            let _ = child.kill();
            let _ = child.wait();
            return Err("PAM helper pipes are missing".into());
        };
        Ok(Self {
            child,
            stdin,
            stdout,
            buffer: Vec::new(),
        })
    }

    fn parse(&mut self) -> Option<Result<Frame, Ended>> {
        let kind = *self.buffer.first()?;
        match kind {
            b'R' => {
                let code = *self.buffer.get(1)?;
                self.buffer.drain(..2);
                Some(Ok(Frame::Result(code)))
            }
            b'P' => {
                if self.buffer.len() < 6 {
                    return None;
                }
                let length = u32::from_le_bytes(self.buffer[2..6].try_into().ok()?) as usize;
                if length > MAX_FRAME {
                    return Some(Err(Ended::Closed));
                }
                if self.buffer.len() < 6 + length {
                    return None;
                }
                let style = match self.buffer[1] {
                    1 => PromptStyle::EchoOff,
                    2 => PromptStyle::EchoOn,
                    3 => PromptStyle::Info,
                    _ => PromptStyle::Error,
                };
                let text = String::from_utf8_lossy(&self.buffer[6..6 + length]).into_owned();
                self.buffer.drain(..6 + length);
                Some(Ok(Frame::Prompt(style, text)))
            }
            _ => Some(Err(Ended::Closed)),
        }
    }

    /// The next frame, polling so a cancel or a stuck helper ends the wait.
    fn next(&mut self, cancelled: &dyn Fn() -> bool) -> Result<Frame, Ended> {
        let deadline = Instant::now() + STEP_TIMEOUT;
        loop {
            if let Some(frame) = self.parse() {
                return frame;
            }
            if cancelled() {
                return Err(Ended::Cancelled);
            }
            if Instant::now() >= deadline {
                return Err(Ended::Stuck);
            }
            let mut poll = libc::pollfd {
                fd: self.stdout.as_raw_fd(),
                events: libc::POLLIN,
                revents: 0,
            };
            // SAFETY: one valid pollfd for the helper's open stdout pipe.
            let ready = unsafe { libc::poll(&mut poll, 1, 200) };
            if ready < 0 {
                if io::Error::last_os_error().kind() == io::ErrorKind::Interrupted {
                    continue;
                }
                return Err(Ended::Closed);
            }
            if ready == 0 {
                continue;
            }
            let mut chunk = [0u8; 1024];
            match self.stdout.read(&mut chunk) {
                Ok(0) | Err(_) => return Err(Ended::Closed),
                Ok(read) => self.buffer.extend_from_slice(&chunk[..read]),
            }
        }
    }

    fn answer(&mut self, answer: Option<SecureString>) -> bool {
        let mut frame = match answer.as_ref() {
            Some(answer) => {
                let bytes = answer.as_bytes();
                let mut frame = Vec::with_capacity(5 + bytes.len());
                frame.push(b'A');
                frame.extend_from_slice(&(bytes.len() as u32).to_le_bytes());
                frame.extend_from_slice(bytes);
                frame
            }
            None => vec![b'C'],
        };
        let written = self
            .stdin
            .write_all(&frame)
            .and_then(|()| self.stdin.flush())
            .is_ok();
        erase_bytes(&mut frame);
        if let Some(mut answer) = answer {
            answer.clear();
        }
        written
    }

    fn finish(mut self) {
        let _ = self.child.kill();
        let _ = self.child.wait();
    }
}

impl AuthenticationBackend for HelperBackend {
    fn available(&self) -> bool {
        true
    }

    fn unavailable_reason(&self) -> String {
        String::new()
    }

    fn validate_account(&self) -> Result<(), String> {
        let mut helper = Helper::spawn("account")?;
        let result = helper.next(&|| false);
        helper.finish();
        match result {
            Ok(Frame::Result(0)) => Ok(()),
            Ok(Frame::Result(code)) => Err(format!("PAM account denied the unlock ({code})")),
            Ok(Frame::Prompt(..)) => Err("PAM account check asked a question".into()),
            Err(Ended::Stuck) => {
                warn!("the PAM account check stopped answering; ended it");
                Err("PAM account check timed out".into())
            }
            Err(_) => Err("PAM account check ended early".into()),
        }
    }

    fn authenticate(
        &mut self,
        _username: &str,
        conversation: &mut dyn FnMut(PromptStyle, &str) -> Option<SecureString>,
        cancelled: &dyn Fn() -> bool,
    ) -> BackendResult {
        let mut helper = match Helper::spawn("authenticate") {
            Ok(helper) => helper,
            Err(error) => {
                warn!(%error, "PAM authentication could not start");
                return BackendResult::Error;
            }
        };
        let result = loop {
            match helper.next(cancelled) {
                Ok(Frame::Result(code)) => {
                    break match code {
                        0 => BackendResult::Success,
                        1 => BackendResult::Failure,
                        2 => BackendResult::Cancelled,
                        _ => BackendResult::Error,
                    };
                }
                Ok(Frame::Prompt(style, text)) => {
                    // The user's time to answer is not PAM's; the prompt has
                    // its own timeout and returns None on cancel.
                    let answer = conversation(style, &text);
                    if !style.requires_response() {
                        continue;
                    }
                    let gave_up = answer.is_none();
                    if !helper.answer(answer) || gave_up {
                        break BackendResult::Cancelled;
                    }
                }
                Err(Ended::Cancelled) => break BackendResult::Cancelled,
                Err(Ended::Stuck) => {
                    warn!("PAM authentication stopped answering; ended it");
                    break BackendResult::Error;
                }
                Err(Ended::Closed) => break BackendResult::Error,
            }
        };
        helper.finish();
        if cancelled() {
            BackendResult::Cancelled
        } else {
            result
        }
    }
}
