import 'dart:math' as math;

import 'package:denial_flutter_sdk/system_services.dart' show Haptic;

/// Android's dynamic haptic scale as this phone plays it. Its vibrator
/// has no amplitude control (dumpsys vibrator_manager: capabilities
/// ON_CALLBACK, PERFORM_CALLBACK; no primitives), so Android plays every
/// scaled texture and click at the stock driver's full gain (measured
/// 2026-12-06: gain register 0x80 throughout a slider drag).
double hapticFeel(double androidScale) => 1.0;

/// SliderHapticFeedbackProvider: while dragging, a drag texture every
/// [deltaProgress] of progress (SliderHapticFeedbackConfig's
/// deltaMillisForDragInterval is 0: each new texture replaces the one
/// playing, so a moving finger feels a hum): DRAG_INDICATOR_CONTINUOUS on a
/// continuous slider, DRAG_INDICATOR_DISCRETE on each step of a stepped
/// one; reaching an end plays DRAG_THRESHOLD_INDICATOR_LIMIT, an
/// EFFECT_TICK on this phone (vibrator history at the brightness slider's
/// end).
class SliderHaptics {
  SliderHaptics({
    this.steps = 0,
    this.bookends = true,
    this.deltaProgress = 0.015,
    this.lowerBookend = 0,
    this.upperBookend = 1,
  });

  /// Steps over the slider's range; 0 for a continuous slider.
  final int steps;

  /// Whether reaching an end vibrates.
  final bool bookends;

  /// Progress between two textures (deltaProgressForDragThreshold).
  final double deltaProgress;

  /// Where the ends count as reached (SeekableSliderTrackerConfig's
  /// bookend thresholds).
  final double lowerBookend;
  final double upperBookend;

  static const double _progressMax = 0.2;
  static const double _velocityBump = 0.15;

  /// maxVelocityToScale (2000 px/s) over a slider about 1000 px long.
  static const double _maxVelocity = 2.0;
  static const double _lowerBookendScale = 0.05;
  static const double _upperBookendScale = 1;
  static const double _exponent = 1 / 0.89;

  final Stopwatch _clock = Stopwatch()..start();
  bool _active = false;
  double _last = 0;
  int _lastMs = 0;
  double _velocity = 0;
  double _textureProgress = 0;
  int? _step;
  bool _atLower = false;
  bool _atUpper = false;

  /// The handle at [value] (0 to 1); the first value of a drag only sets
  /// where it starts.
  void update(double value) {
    final now = _clock.elapsedMilliseconds;
    if (!_active) {
      _active = true;
      _last = value;
      _lastMs = now;
      _velocity = 0;
      _textureProgress = value;
      _step = steps > 0 ? (value * steps).round() : null;
      _atLower = value <= lowerBookend;
      _atUpper = value >= upperBookend;
      return;
    }
    final dt = math.max(1, now - _lastMs) / 1000;
    _velocity = _velocity * 0.5 + ((value - _last).abs() / dt) * 0.5;
    _last = value;
    _lastMs = now;

    final lower = value <= lowerBookend;
    final upper = value >= upperBookend;
    if (bookends && ((lower && !_atLower) || (upper && !_atUpper))) {
      _atLower = lower;
      _atUpper = upper;
      _textureProgress = value;
      Haptic.tick.play(scale: hapticFeel(_edgeScale()));
      return;
    }
    final comingFromEnd = (_atLower && !lower) || (_atUpper && !upper);
    _atLower = lower;
    _atUpper = upper;

    if (steps > 0) {
      final step = (value * steps).round();
      if (step == _step) return;
      _step = step;
      if (lower || upper) return;
      Haptic.tick.play(scale: hapticFeel(0.5 * _dragScale(value)));
      return;
    }
    final due =
        comingFromEnd || (value - _textureProgress).abs() >= deltaProgress;
    if (!due || lower || upper) return;
    _textureProgress = value;
    Haptic.dragTexture.play(scale: hapticFeel(0.3 * _dragScale(value)));
  }

  /// The finger left: the next drag starts afresh.
  void end() => _active = false;

  /// scaleOnDragTexture.
  double _dragScale(double progress) {
    final speed = math.min(_velocity / _maxVelocity, 1.0);
    final scale =
        _progressMax * progress * progress + _velocityBump * speed * speed;
    return math.pow(scale, _exponent).toDouble().clamp(0.0, 1.0);
  }

  /// scaleOnEdgeCollision.
  double _edgeScale() {
    final speed = math.min(_velocity / _maxVelocity, 1.0);
    final scale =
        (_upperBookendScale - _lowerBookendScale) * speed * speed +
        _lowerBookendScale;
    return math.pow(scale, _exponent).toDouble().clamp(0.0, 1.0);
  }
}
