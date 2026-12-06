import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../launcher/launcher_providers.dart';
import '../launcher/runtime_paths.dart';
import '../platform/denial_bridge_provider.dart';

/// Audio source options matching EvolutionX's ScreenRecordingAudioSource
/// dropdown (INTERNAL, MIC, MIC_AND_INTERNAL).
enum ScreenRecordingAudioSource {
  internal('internal'),
  mic('mic'),
  both('both');

  const ScreenRecordingAudioSource(this.cliArg);

  final String cliArg;

  static ScreenRecordingAudioSource fromName(String? value) =>
      ScreenRecordingAudioSource.values.firstWhere(
        (source) => source.cliArg == value,
        orElse: () => ScreenRecordingAudioSource.internal,
      );
}

/// Persisted options for EvolutionX's screen record dialog.
class ScreenRecordingOptions {
  const ScreenRecordingOptions({
    this.audioEnabled = false,
    this.audioSource = ScreenRecordingAudioSource.internal,
    this.lowQuality = false,
    this.skipTimer = false,
  });

  final bool audioEnabled;
  final ScreenRecordingAudioSource audioSource;
  final bool lowQuality;
  final bool skipTimer;

  ScreenRecordingOptions copyWith({
    bool? audioEnabled,
    ScreenRecordingAudioSource? audioSource,
    bool? lowQuality,
    bool? skipTimer,
  }) => ScreenRecordingOptions(
    audioEnabled: audioEnabled ?? this.audioEnabled,
    audioSource: audioSource ?? this.audioSource,
    lowQuality: lowQuality ?? this.lowQuality,
    skipTimer: skipTimer ?? this.skipTimer,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'audioEnabled': audioEnabled,
    'audioSource': audioSource.cliArg,
    'lowQuality': lowQuality,
    'skipTimer': skipTimer,
  };

  factory ScreenRecordingOptions.fromJson(Map<String, Object?> json) =>
      ScreenRecordingOptions(
        audioEnabled: json['audioEnabled'] == true,
        audioSource: ScreenRecordingAudioSource.fromName(
          json['audioSource'] as String?,
        ),
        lowQuality: json['lowQuality'] == true,
        skipTimer: json['skipTimer'] == true,
      );
}

/// Screen recording through the optional `screen-record` program
/// (Phonewave's services/screen/screen-record). Without the program on
/// `PATH` there is nothing to record with and the shade offers no tile.
///
/// The program owns the recording: the shell starts it, and stops it with
/// `screen-record stop`. While it records, `$XDG_RUNTIME_DIR/screen-record`
/// names its process, and the file goes once the video is finished; the state
/// follows that file.
class ScreenRecordingState {
  const ScreenRecordingState({
    this.available = false,
    this.recording = false,
    this.busy = false,
    this.countdownSeconds,
    this.options = const ScreenRecordingOptions(),
  });

  final bool available;
  final bool recording;

  /// Asked to start or stop, and the program has not answered yet.
  final bool busy;

  /// Remaining seconds in the 3-2-1 start countdown, or null when idle.
  final int? countdownSeconds;

  /// Last saved dialog options.
  final ScreenRecordingOptions options;

  bool get countingDown => countdownSeconds != null;
}

final screenRecordingProvider =
    NotifierProvider<ScreenRecordingController, ScreenRecordingState>(
      ScreenRecordingController.new,
    );

class ScreenRecordingController extends Notifier<ScreenRecordingState> {
  /// How long a start or stop may take before the tile stops waiting.
  static const _answer = Duration(seconds: 5);

  String? _program;
  File? _state;
  File? _prefsFile;
  Timer? _waiting;
  Timer? _countdown;

  @override
  ScreenRecordingState build() {
    final paths = ref.watch(runtimePathsProvider);
    final program = _find(paths);
    final runtime = paths.environment['XDG_RUNTIME_DIR'] ?? '';
    _program = program;
    if (program == null || runtime.isEmpty) return const ScreenRecordingState();
    final file = File(p.join(runtime, 'screen-record'));
    _state = file;
    final home = paths.environment['HOME'] ?? '';
    if (home.isNotEmpty) {
      _prefsFile = File(p.join(home, '.config', 'denial', 'screen-record.json'));
    }
    final options = _loadOptions();
    // The program writes the file aside and renames it into place.
    final subscription = Directory(runtime)
        .watch()
        .where(
          (event) =>
              p.basename(event.path) == 'screen-record' ||
              (event is FileSystemMoveEvent &&
                  p.basename(event.destination ?? '') == 'screen-record'),
        )
        .listen((_) => _follow(), onError: (Object _) {});
    ref.onDispose(subscription.cancel);
    ref.onDispose(() => _waiting?.cancel());
    ref.onDispose(() => _countdown?.cancel());
    return ScreenRecordingState(
      available: true,
      recording: _recording(file),
      options: options,
    );
  }

  /// Saves [options] and starts recording (after a 3-second countdown unless
  /// `skipTimer` is set).
  void startWithOptions(ScreenRecordingOptions options) {
    final program = _program;
    if (program == null || state.busy || state.recording) return;
    _saveOptions(options);
    _countdown?.cancel();
    _countdown = null;
    if (options.skipTimer) {
      _launchStart(options);
      return;
    }
    state = ScreenRecordingState(
      available: true,
      recording: false,
      busy: false,
      countdownSeconds: 3,
      options: options,
    );
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!ref.mounted) {
        timer.cancel();
        return;
      }
      final left = (state.countdownSeconds ?? 1) - 1;
      if (left <= 0) {
        timer.cancel();
        _countdown = null;
        _launchStart(options);
      } else {
        state = ScreenRecordingState(
          available: true,
          recording: false,
          busy: false,
          countdownSeconds: left,
          options: options,
        );
      }
    });
  }

  /// Cancels an in-progress start countdown.
  void cancelCountdown() {
    if (_countdown == null && state.countdownSeconds == null) return;
    _countdown?.cancel();
    _countdown = null;
    state = ScreenRecordingState(
      available: true,
      recording: state.recording,
      busy: state.busy,
      countdownSeconds: null,
      options: state.options,
    );
  }

  /// Stops a running recording.
  void stop() {
    final program = _program;
    if (program == null || state.busy) return;
    if (state.countingDown) {
      cancelCountdown();
      return;
    }
    if (!state.recording) return;
    if (!ref.read(denialBridgeProvider).launchApplication([program, 'stop'])) {
      return;
    }
    state = ScreenRecordingState(
      available: true,
      recording: state.recording,
      busy: true,
      options: state.options,
    );
    _waiting?.cancel();
    _waiting = Timer(_answer, _follow);
  }

  /// Starts recording, or stops the recording/countdown running.
  void toggle() {
    if (state.countingDown) {
      cancelCountdown();
      return;
    }
    if (state.recording) {
      stop();
      return;
    }
    startWithOptions(state.options);
  }

  void _launchStart(ScreenRecordingOptions options) {
    final program = _program;
    if (program == null || state.busy) return;
    final args = <String>[
      program,
      'start',
      '--audio',
      options.audioEnabled ? options.audioSource.cliArg : 'none',
      if (options.lowQuality) '--low-quality',
    ];
    if (!ref.read(denialBridgeProvider).launchApplication(args)) {
      state = ScreenRecordingState(
        available: true,
        recording: false,
        busy: false,
        options: options,
      );
      return;
    }
    state = ScreenRecordingState(
      available: true,
      recording: false,
      busy: true,
      options: options,
    );
    _waiting?.cancel();
    _waiting = Timer(_answer, _follow);
  }

  void _follow() {
    final file = _state;
    if (!ref.mounted || file == null) return;
    _waiting?.cancel();
    _waiting = null;
    state = ScreenRecordingState(
      available: true,
      recording: _recording(file),
      countdownSeconds: state.countdownSeconds,
      options: state.options,
    );
  }

  ScreenRecordingOptions _loadOptions() {
    final file = _prefsFile;
    if (file == null) return const ScreenRecordingOptions();
    try {
      if (!file.existsSync()) return const ScreenRecordingOptions();
      final decoded = jsonDecode(file.readAsStringSync());
      if (decoded is Map<String, Object?>) {
        return ScreenRecordingOptions.fromJson(decoded);
      }
    } on Object {
      // Fall back to defaults.
    }
    return const ScreenRecordingOptions();
  }

  void _saveOptions(ScreenRecordingOptions options) {
    final file = _prefsFile;
    if (file == null) return;
    try {
      file.parent.createSync(recursive: true);
      final tmp = File('${file.path}.tmp');
      tmp.writeAsStringSync('${jsonEncode(options.toJson())}\n');
      tmp.renameSync(file.path);
    } on Object {
      // Non-fatal.
    }
  }

  /// Whether the file names a process that still runs: one that crashed
  /// leaves its file behind.
  static bool _recording(File file) {
    try {
      final pid = int.tryParse(file.readAsLinesSync().first);
      return pid != null && Directory('/proc/$pid').existsSync();
    } on Object {
      return false;
    }
  }

  static String? _find(RuntimePaths paths) {
    for (final directory in (paths.environment['PATH'] ?? '').split(':')) {
      if (directory.isEmpty) continue;
      final candidate = p.join(directory, 'screen-record');
      final stat = FileStat.statSync(candidate);
      if (stat.type == FileSystemEntityType.file && stat.mode & 0x49 != 0) {
        return candidate;
      }
    }
    return null;
  }
}
