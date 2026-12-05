import 'dart:math' as math;

import 'package:denial_flutter_sdk/system_services.dart' show Haptic;

/// Android's dynamic haptic scale as a strength this motor makes felt.
/// Android scales primitives perceptually; the stock driver's gain is
/// linear, so the small scales of drag textures (0.02 to 0.35) would vanish.
/// On Android they are strong enough to be heard (owner): they start at
/// 70 % of full gain and grow with the scale.
double hapticFeel(double androidScale) =>
    (0.7 + 1.5 * androidScale).clamp(0.0, 1.0);

/// SliderHapticFeedbackProvider with SliderHapticFeedbackConfig's
/// defaults: while dragging, a drag texture every 1.5 % of progress (and at
/// most every 60 ms, the length of one texture): DRAG_INDICATOR_CONTINUOUS (PRIMITIVE_LOW_TICK at 0.3)
/// on a continuous slider, DRAG_INDICATOR_DISCRETE (PRIMITIVE_TICK at 0.5)
/// on each step of a stepped one, scaled by position and speed; reaching
/// an end plays DRAG_THRESHOLD_INDICATOR_LIMIT (PRIMITIVE_CLICK) scaled by
/// the speed it arrives at.
class SliderHaptics {
  SliderHaptics({this.steps = 0, this.bookends = true});

  /// Steps over the slider's range; 0 for a continuous slider.
  final int steps;

  /// Whether reaching an end vibrates.
  final bool bookends;

  static const double _progressMax = 0.2;
  static const double _velocityBump = 0.15;
  static const double _deltaProgress = 0.015;
  static const int _intervalMs = 60;

  /// maxVelocityToScale (2000 px/s) over a slider about 1000 px long.
  static const double _maxVelocity = 2.0;
  static const double _lowerBookend = 0.05;
  static const double _upperBookend = 1;
  static const double _exponent = 1 / 0.89;

  final Stopwatch _clock = Stopwatch()..start();
  bool _active = false;
  double _last = 0;
  int _lastMs = 0;
  double _velocity = 0;
  double _textureProgress = 0;
  int _textureMs = -_intervalMs;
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
      _atLower = value <= 0;
      _atUpper = value >= 1;
      return;
    }
    final dt = math.max(1, now - _lastMs) / 1000;
    _velocity = _velocity * 0.5 + ((value - _last).abs() / dt) * 0.5;
    _last = value;
    _lastMs = now;

    final lower = value <= 0;
    final upper = value >= 1;
    if (bookends && ((lower && !_atLower) || (upper && !_atUpper))) {
      _atLower = lower;
      _atUpper = upper;
      _textureMs = now;
      _textureProgress = value;
      Haptic.click.play(scale: hapticFeel(_edgeScale()));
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
        comingFromEnd ||
        (now - _textureMs >= _intervalMs &&
            (value - _textureProgress).abs() >= _deltaProgress);
    if (!due || lower || upper) return;
    _textureMs = now;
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
        (_upperBookend - _lowerBookend) * speed * speed + _lowerBookend;
    return math.pow(scale, _exponent).toDouble().clamp(0.0, 1.0);
  }
}
