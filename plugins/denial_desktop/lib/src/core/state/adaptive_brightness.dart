import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:denial_flutter_sdk/state.dart';
import 'package:denial_flutter_sdk/system_services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'adaptive_brightness_curve.dart';

/// Adaptive brightness (Android's AutomaticBrightnessController with the
/// owner's EvolutionX values): while it is on and the screen is lit, the
/// light sensor sets the backlight through [AdaptiveBrightnessCurve]. The
/// ambient level follows the sensor only past hysteresis (10% up, 20% down,
/// config_ambient{Brightening,Darkening}Thresholds) held for 2 s up and 4 s
/// down (half of config_autoBrightness*LightDebounce, by the owner's choice), averaged over 1 s and 4 s
/// (ambientLightHorizonShort/Long). Moving the slider meanwhile sets the
/// user's adjustment, kept like Android's screen_auto_brightness_adj.
/// Saved in `~/.config/denial/adaptive-brightness.json`.
class AdaptiveBrightnessState {
  const AdaptiveBrightnessState({this.enabled = false, this.available = false});

  final bool enabled;

  /// The phone has a light sensor.
  final bool available;

  @override
  bool operator ==(Object other) =>
      other is AdaptiveBrightnessState &&
      other.enabled == enabled &&
      other.available == available;

  @override
  int get hashCode => Object.hash(enabled, available);
}

final adaptiveBrightnessProvider =
    NotifierProvider<AdaptiveBrightnessController, AdaptiveBrightnessState>(
      AdaptiveBrightnessController.new,
    );

class AdaptiveBrightnessController extends Notifier<AdaptiveBrightnessState> {
  static const Duration _sample = Duration(milliseconds: 250);
  static const Duration _frame = Duration(milliseconds: 33);
  static const int _shortHorizon = 1000;
  static const int _longHorizon = 4000;
  // Half of Android's 4 s and 8 s: the owner found those too slow.
  static const int _brighteningDebounce = 2000;
  static const int _darkeningDebounce = 4000;
  static const double _brightening = 0.10;
  static const double _darkening = 0.20;

  /// Ramp speeds in perceptual (cube-root) units per second.
  static const double _rampUp = 0.80;
  static const double _rampDown = 0.40;

  /// After the screen comes back, deniald restores the backlight first.
  static const Duration _wakeSettle = Duration(milliseconds: 1200);

  double _adjustment = 0;
  bool _screenOn = false;
  bool _sensing = false;
  bool _starting = false;
  bool _dragging = false;

  /// The screen just came on: the first level is set at once, as Android
  /// does on screen on; turning adaptive brightness on ramps instead.
  bool _jump = true;
  double? _latestLux;
  double? _ambient;
  final List<(int, double)> _samples = <(int, double)>[];
  int? _aboveSince;
  int? _belowSince;
  double? _target;
  double? _current;
  Timer? _screenPoll;
  Timer? _sampler;
  Timer? _ramp;
  Timer? _settle;
  File? _dpms;

  AmbientLightService get _sensor => ref.read(ambientLightServiceProvider);

  @override
  AdaptiveBrightnessState build() {
    final saved = _load();
    _adjustment = saved.$2;
    ref.onDispose(() {
      _screenPoll?.cancel();
      _sampler?.cancel();
      _ramp?.cancel();
      _settle?.cancel();
      unawaited(_sensor.stop());
    });
    unawaited(_probe());
    return AdaptiveBrightnessState(enabled: saved.$1);
  }

  Future<void> _probe() async {
    final available = await _sensor.available();
    state = AdaptiveBrightnessState(
      enabled: state.enabled,
      available: available,
    );
    if (!available) return;
    _screenPoll = Timer.periodic(const Duration(seconds: 1), (_) => _poll());
    _poll();
  }

  Future<void> toggle() => setEnabled(!state.enabled);

  Future<void> setEnabled(bool enabled) async {
    if (state.enabled == enabled) return;
    state = AdaptiveBrightnessState(
      enabled: enabled,
      available: state.available,
    );
    _save();
    if (enabled) {
      _ambient = null;
      _jump = false;
      _poll();
    } else {
      await _stopSensing();
    }
  }

  /// The slider is held: the ramp leaves the backlight to it.
  void setDragging(bool dragging) {
    _dragging = dragging;
    if (dragging) _ramp?.cancel();
  }

  /// The user set [level] with the slider: in auto mode it moves the curve
  /// so this light gives that level.
  void userSet(double level) {
    if (!state.enabled) return;
    final ambient = _ambient ?? _latestLux;
    if (ambient == null) return;
    _adjustment = AdaptiveBrightnessCurve.adjustmentFor(
      AdaptiveBrightnessCurve.level(ambient),
      level,
    );
    _current = level;
    _target = level;
    _save();
  }

  void _poll() {
    final on = _readScreenOn();
    if (on != _screenOn) {
      _screenOn = on;
      _settle?.cancel();
      if (on) {
        _settle = Timer(_wakeSettle, () {
          _ambient = null;
          _jump = true;
          _poll();
        });
        return;
      }
      unawaited(_stopSensing());
      return;
    }
    if (_settle?.isActive ?? false) return;
    if (state.enabled && _screenOn && !_sensing) unawaited(_startSensing());
  }

  bool _readScreenOn() {
    final file = _dpms ??= _findPanel();
    if (file == null) return true;
    try {
      return file.readAsStringSync().trim() == 'On';
    } on FileSystemException {
      _dpms = null;
      return true;
    }
  }

  /// The built-in panel's connector (DSI or eDP).
  static File? _findPanel() {
    try {
      for (final entry in Directory('/sys/class/drm').listSync()) {
        final name = entry.path.split('/').last;
        if (!RegExp(r'^card\d+-(DSI|eDP)-\d+$').hasMatch(name)) continue;
        final dpms = File('${entry.path}/dpms');
        if (dpms.existsSync()) return dpms;
      }
    } on FileSystemException {
      return null;
    }
    return null;
  }

  Future<void> _startSensing() async {
    if (_starting) return;
    _starting = true;
    _samples.clear();
    _aboveSince = null;
    _belowSince = null;
    _latestLux = null;
    final started = await _sensor.start((lux) => _latestLux = lux);
    _starting = false;
    if (!started || !state.enabled || !_screenOn) {
      if (started) await _sensor.stop();
      return;
    }
    _sensing = true;
    _sampler?.cancel();
    _sampler = Timer.periodic(_sample, (_) => _onSample());
    _onSample();
  }

  Future<void> _stopSensing() async {
    _sampler?.cancel();
    _sampler = null;
    _ramp?.cancel();
    _ramp = null;
    _sensing = false;
    _samples.clear();
    await _sensor.stop();
  }

  void _onSample() {
    final lux = _latestLux;
    if (lux == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    _samples
      ..add((now, lux))
      ..removeWhere((s) => now - s.$1 > _longHorizon);
    final ambient = _ambient;
    if (ambient == null) {
      // config_autoBrightnessResetAmbientLuxAfterWarmUp: the first reading.
      _setAmbient(lux, instant: _jump);
      _jump = true;
      return;
    }
    final fast = _average(now, _shortHorizon);
    final slow = _average(now, _longHorizon);
    final up = ambient * (1 + _brightening);
    final down = ambient * (1 - _darkening);
    if (lux > up || (ambient == 0 && lux > 0)) {
      _aboveSince ??= now;
    } else {
      _aboveSince = null;
    }
    if (lux < down) {
      _belowSince ??= now;
    } else {
      _belowSince = null;
    }
    final above = _aboveSince;
    final below = _belowSince;
    if (above != null &&
        now - above >= _brighteningDebounce &&
        fast > up &&
        slow > up) {
      _setAmbient(fast);
    } else if (below != null &&
        now - below >= _darkeningDebounce &&
        fast < down &&
        slow < down) {
      _setAmbient(fast);
    }
  }

  double _average(int now, int horizon) {
    var sum = 0.0;
    var count = 0;
    for (final (time, lux) in _samples) {
      if (now - time <= horizon) {
        sum += lux;
        count++;
      }
    }
    return count == 0 ? (_latestLux ?? 0) : sum / count;
  }

  void _setAmbient(double lux, {bool instant = false}) {
    _ambient = lux;
    _aboveSince = null;
    _belowSince = null;
    final level = AdaptiveBrightnessCurve.levelFor(
      lux,
      _adjustment,
    ).clamp(0.01, 1.0);
    _target = level;
    // The slider may have moved it since (in manual mode, or a drag).
    _current = _readLevel() ?? _current ?? level;
    if (!_dragging) _startRamp(instant: instant);
  }

  double? _readLevel() {
    final output = ref.read(displayLayoutProvider)?.mainOutput;
    if (output == null) return null;
    return ref.read(displayBrightnessProvider).levels[output.monitorId];
  }

  void _startRamp({bool instant = false}) {
    _ramp?.cancel();
    if (instant) {
      _apply(_target!, commit: true);
      return;
    }
    var last = DateTime.now();
    _ramp = Timer.periodic(_frame, (timer) {
      final target = _target;
      final current = _current;
      if (target == null || current == null || _dragging) {
        timer.cancel();
        return;
      }
      final now = DateTime.now();
      final seconds = now.difference(last).inMicroseconds / 1e6;
      last = now;
      final from = _cbrt(current);
      final to = _cbrt(target);
      final step = (to > from ? _rampUp : _rampDown) * seconds;
      final next = (to - from).abs() <= step
          ? to
          : from + (to > from ? step : -step);
      final done = next == to;
      _apply(done ? target : next * next * next, commit: done);
      if (done) timer.cancel();
    });
  }

  void _apply(double level, {required bool commit}) {
    _current = level;
    final output = ref.read(displayLayoutProvider)?.mainOutput;
    if (output == null) return;
    final brightness = ref.read(displayBrightnessProvider.notifier);
    if (commit) {
      brightness.commitLevel(output, level);
    } else {
      brightness.setLevel(output, level);
    }
  }

  static double _cbrt(double v) => math.pow(math.max(0.0, v), 1 / 3).toDouble();

  static File? _file() {
    final home = Platform.environment['HOME'];
    return home == null
        ? null
        : File('$home/.config/denial/adaptive-brightness.json');
  }

  static (bool, double) _load() {
    try {
      final data = jsonDecode(_file()!.readAsStringSync());
      if (data is! Map) return (false, 0);
      final enabled = data['enabled'] == true;
      final adjustment = data['adjustment'];
      return (
        enabled,
        adjustment is num ? adjustment.toDouble().clamp(-1.0, 1.0) : 0.0,
      );
    } on Object {
      return (false, 0);
    }
  }

  void _save() {
    final file = _file();
    if (file == null) return;
    try {
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(
        jsonEncode(<String, Object>{
          'enabled': state.enabled,
          'adjustment': _adjustment,
        }),
      );
    } on FileSystemException {
      // Not saved: it holds for this session.
    }
  }
}
