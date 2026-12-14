fn main() {
    // SAFETY: this runs before the event loop, Flutter, EGL or worker threads.
    unsafe { larks_app::prepare_graphics_environment() };
    let result = (|| -> Result<(), Box<dyn std::error::Error>> {
        let Some(config) = larks_app::Config::parse()? else {
            return Ok(());
        };
        if config.check {
            config.check()
        } else {
            larks_app::run(config)
        }
    })();
    if let Err(error) = result {
        eprintln!("larks-app: {error}");
        std::process::exit(1);
    }
}
