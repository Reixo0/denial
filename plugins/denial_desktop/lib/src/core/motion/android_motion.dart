import 'dart:math' as math;

import 'package:flutter/animation.dart';

/// Android's motion, for the phone and the launcher: the animator duration
/// scale, SystemUI's interpolators and androidx's springs, ported from
/// frameworks/libs/systemui `animationlib` (com.android.app.animation
/// .Interpolators), android.view.animation and androidx.dynamicanimation
/// (SpringForce). Every phone animation takes its curve, duration or spring
/// from here, by Android's name, so the values match the source exactly.

/// The owner's EvolutionX plays every animation in three quarters of the time
/// its code says (Android's animator duration scale): measured on its shade's
/// flings, their spring back and the quick settings' closing.
const double androidAnimatorScale = 0.75;

/// [milliseconds] of Android's code, as the owner's phone plays them.
Duration androidDuration(num milliseconds) => Duration(
  microseconds: (milliseconds * 1000 * androidAnimatorScale).round(),
);

/// android.view.animation.PathInterpolator over a path of cubic segments.
/// Like Android, it flattens the path once into points and answers a
/// progress by finding x and interpolating y linearly between the two
/// points around it.
class AndroidPathCurve extends Curve {
  /// A path from (0, 0) to (1, 1); each segment is the three control points
  /// that follow the previous end point (Path.cubicTo).
  AndroidPathCurve(List<List<Offset>> segments) : _points = _flatten(segments);

  /// A single cubic from (0, 0) to (1, 1), as `new PathInterpolator(x1, y1,
  /// x2, y2)`.
  AndroidPathCurve.cubic(double x1, double y1, double x2, double y2)
    : this([
        [Offset(x1, y1), Offset(x2, y2), const Offset(1, 1)],
      ]);

  final List<Offset> _points;

  /// Path.approximate's precision as PathInterpolator uses it.
  static const double _precision = 0.002;

  static List<Offset> _flatten(List<List<Offset>> segments) {
    final points = <Offset>[Offset.zero];
    var start = Offset.zero;
    for (final segment in segments) {
      assert(segment.length == 3);
      final (b, c, d) = (segment[0], segment[1], segment[2]);
      // Enough steps that no chord is longer than the precision allows.
      final length = (b - start).distance + (c - b).distance + (d - c).distance;
      final steps = math.max(8, (length / _precision).ceil());
      for (var i = 1; i <= steps; i++) {
        final t = i / steps;
        final u = 1 - t;
        points.add(
          start * (u * u * u) +
              b * (3 * u * u * t) +
              c * (3 * u * t * t) +
              d * (t * t * t),
        );
      }
      start = d;
    }
    return points;
  }

  @override
  double transformInternal(double t) {
    // Binary search for the last point whose x is at or before t.
    var low = 0;
    var high = _points.length - 1;
    while (high - low > 1) {
      final mid = (low + high) >> 1;
      if (t < _points[mid].dx) {
        high = mid;
      } else {
        low = mid;
      }
    }
    final a = _points[low];
    final b = _points[high];
    final span = b.dx - a.dx;
    if (span == 0) return a.dy;
    return a.dy + (b.dy - a.dy) * ((t - a.dx) / span);
  }
}

/// android.view.animation.OvershootInterpolator.
class AndroidOvershootCurve extends Curve {
  const AndroidOvershootCurve([this.tension = 2]);

  final double tension;

  @override
  double transformInternal(double t) {
    final s = t - 1;
    return s * s * ((tension + 1) * s + tension) + 1;
  }
}

/// android.view.animation.AccelerateInterpolator.
class AndroidAccelerateCurve extends Curve {
  const AndroidAccelerateCurve([this.factor = 1]);

  final double factor;

  @override
  double transformInternal(double t) =>
      factor == 1 ? t * t : math.pow(t, 2 * factor).toDouble();
}

/// android.view.animation.DecelerateInterpolator.
class AndroidDecelerateCurve extends Curve {
  const AndroidDecelerateCurve([this.factor = 1]);

  final double factor;

  @override
  double transformInternal(double t) => factor == 1
      ? 1 - (1 - t) * (1 - t)
      : 1 - math.pow(1 - t, 2 * factor).toDouble();
}

/// android.view.animation.AccelerateDecelerateInterpolator.
class AndroidAccelerateDecelerateCurve extends Curve {
  const AndroidAccelerateDecelerateCurve();

  @override
  double transformInternal(double t) => math.cos((t + 1) * math.pi) / 2 + 0.5;
}

/// android.view.animation.BounceInterpolator.
class AndroidBounceCurve extends Curve {
  const AndroidBounceCurve();

  static double _bounce(double t) => t * t * 8;

  @override
  double transformInternal(double t) {
    t *= 1.1226;
    if (t < 0.3535) return _bounce(t);
    if (t < 0.7408) return _bounce(t - 0.54719) + 0.7;
    if (t < 0.9644) return _bounce(t - 0.8526) + 0.9;
    return _bounce(t - 1.0435) + 0.95;
  }
}

class _FunctionCurve extends Curve {
  const _FunctionCurve(this._f);

  final double Function(double) _f;

  @override
  double transform(double t) => _f(t);
}

/// com.android.app.animation.Interpolators, by the same names.
abstract final class AndroidInterpolators {
  /// The default emphasized curve (fast_out_extra_slow_in).
  static final Curve emphasized = AndroidPathCurve([
    [Offset(0.05, 0), Offset(0.133333, 0.06), Offset(0.166666, 0.4)],
    [Offset(0.208333, 0.82), Offset(0.25, 1), Offset(1, 1)],
  ]);
  static final Curve emphasizedComplement = AndroidPathCurve([
    [Offset(0.1217, 0.0462), Offset(0.15, 0.4686), Offset(0.1667, 0.66)],
    [Offset(0.1834, 0.8878), Offset(0.1667, 1), Offset(1, 1)],
  ]);
  static final Curve emphasizedAccelerate = AndroidPathCurve.cubic(
    0.3,
    0,
    0.8,
    0.15,
  );
  static final Curve emphasizedDecelerate = AndroidPathCurve.cubic(
    0.05,
    0.7,
    0.1,
    1,
  );
  static final Curve exaggeratedEase = AndroidPathCurve([
    [Offset(0.05, 0), Offset(0.133333, 0.08), Offset(0.166666, 0.4)],
    [Offset(0.225, 0.94), Offset(0.5, 1), Offset(1, 1)],
  ]);

  static const Curve instant = _FunctionCurve(_one);
  static const Curve finalFrame = _FunctionCurve(_finalFrame);
  static double _one(double t) => 1;
  static double _finalFrame(double t) => t < 1 ? 0 : 1;

  static const Curve overshoot0_75 = AndroidOvershootCurve(0.75);
  static const Curve overshoot1_2 = AndroidOvershootCurve(1.2);
  static const Curve overshoot1_7 = AndroidOvershootCurve(1.7);

  static final Curve standard = AndroidPathCurve.cubic(0.2, 0, 0, 1);
  static final Curve standardAccelerate = AndroidPathCurve.cubic(0.3, 0, 1, 1);
  static final Curve standardDecelerate = AndroidPathCurve.cubic(0, 0, 0, 1);

  static final Curve legacy = AndroidPathCurve.cubic(0.4, 0, 0.2, 1);
  static final Curve legacyAccelerate = AndroidPathCurve.cubic(0.4, 0, 1, 1);
  static final Curve legacyDecelerate = AndroidPathCurve.cubic(0, 0, 0.2, 1);
  static const Curve linear = Curves.linear;

  static final Curve fastOutSlowIn = legacy;
  static final Curve fastOutLinearIn = legacyAccelerate;
  static final Curve linearOutSlowIn = legacyDecelerate;

  static final Curve fastOutSlowInReverse = AndroidPathCurve.cubic(
    0.8,
    0,
    0.6,
    1,
  );
  static final Curve slowOutLinearIn = AndroidPathCurve.cubic(0.8, 0, 1, 1);
  static final Curve aggressiveEase = AndroidPathCurve.cubic(0.2, 0, 0, 1);
  static final Curve aggressiveEaseInOut = AndroidPathCurve.cubic(
    0.6,
    0,
    0.4,
    1,
  );
  static final Curve deceleratedEase = AndroidPathCurve.cubic(0, 0, 0.2, 1);
  static final Curve acceleratedEase = AndroidPathCurve.cubic(0.4, 0, 1, 1);
  static final Curve alphaIn = AndroidPathCurve.cubic(0.4, 0, 1, 1);
  static final Curve alphaOut = AndroidPathCurve.cubic(0, 0, 0.8, 1);

  static const Curve accelerate = AndroidAccelerateCurve();
  static const Curve accelerate0_5 = AndroidAccelerateCurve(0.5);
  static const Curve accelerate0_75 = AndroidAccelerateCurve(0.75);
  static const Curve accelerate1_5 = AndroidAccelerateCurve(1.5);
  static const Curve accelerate2 = AndroidAccelerateCurve(2);
  static const Curve accelerateDecelerate = AndroidAccelerateDecelerateCurve();
  static const Curve decelerate = AndroidDecelerateCurve();
  static const Curve decelerate1_5 = AndroidDecelerateCurve(1.5);
  static const Curve decelerate1_7 = AndroidDecelerateCurve(1.7);
  static const Curve decelerate2 = AndroidDecelerateCurve(2);
  static const Curve decelerateQuint = AndroidDecelerateCurve(2.5);
  static const Curve decelerate3 = AndroidDecelerateCurve(3);

  static final Curve custom40_40 = AndroidPathCurve.cubic(0.4, 0, 0.6, 1);
  static final Curve iconOvershot = AndroidPathCurve.cubic(0.4, 0, 0.2, 1.4);
  static final Curve iconOvershotLess = AndroidPathCurve.cubic(
    0.4,
    0,
    0.2,
    1.1,
  );
  static final Curve panelCloseAccelerated = AndroidPathCurve.cubic(
    0.3,
    0,
    0.5,
    1,
  );
  static const Curve bounce = AndroidBounceCurve();
  static final Curve controlState = AndroidPathCurve.cubic(0.4, 0, 0.2, 1);
  static final Curve touchResponse = AndroidPathCurve.cubic(0.3, 0, 0.1, 1);
  static final Curve touchResponseReverse = AndroidPathCurve.cubic(
    0.9,
    0,
    0.7,
    1,
  );
  static final Curve touchResponseAccelDecel = _FunctionCurve(
    (t) => accelerateDecelerate.transform(touchResponse.transform(t)),
  );

  static const double _focalLength = 0.35;
  static double _zoomOut(double t) =>
      (1 - _focalLength / (_focalLength + t)) /
      (1 - _focalLength / (_focalLength + 1));
  static const Curve zoomOut = _FunctionCurve(_zoomOut);
  static final Curve zoomIn = _FunctionCurve(
    (t) => decelerate3.transform(1 - _zoomOut(1 - t)),
  );

  static double _scroll(double t) {
    t -= 1;
    return t * t * t * t * t + 1;
  }

  static double _scrollCubic(double t) {
    t -= 1;
    return t * t * t + 1;
  }

  static const Curve scroll = _FunctionCurve(_scroll);
  static const Curve scrollCubic = _FunctionCurve(_scrollCubic);

  static final Curve backGesture = AndroidPathCurve.cubic(0.1, 0.1, 0, 1);

  /// FAST_FLING_PX_MS: above it, a fling scrolls with [scroll].
  static const double fastFlingPxPerMs = 10;

  static Curve scrollForVelocity(double pxPerMs) =>
      pxPerMs.abs() > fastFlingPxPerMs ? scroll : scrollCubic;

  static Curve overshootForVelocity(double velocity) =>
      AndroidOvershootCurve(math.min(velocity.abs(), 3));

  static double overshootInterpolation(
    double progress, [
    double? overshootAmount,
    double? overshootStart,
  ]) {
    if (overshootAmount == null || overshootStart == null) {
      return math.max(0, 1 - math.exp(-4 * progress));
    }
    assert(overshootAmount != 0 && overshootStart != 0);
    final b =
        math.log((overshootAmount + 1) / overshootAmount) / overshootStart;
    return math.max(0, (1 - math.exp(-b * progress)) * (overshootAmount + 1));
  }

  /// Runs [curve] between [lowerBound] and [upperBound] of the progress:
  /// 0 before, 1 after.
  static Curve clampToProgress(
    Curve curve,
    double lowerBound,
    double upperBound,
  ) {
    assert(upperBound >= lowerBound);
    return _FunctionCurve((t) {
      if (t == lowerBound && t == upperBound) return t == 0 ? 0 : 1;
      if (t < lowerBound) return 0;
      if (t > upperBound) return 1;
      return curve.transform((t - lowerBound) / (upperBound - lowerBound));
    });
  }

  static Curve mapToProgress(
    Curve curve,
    double lowerBound,
    double upperBound,
  ) => _FunctionCurve(
    (t) => lowerBound + curve.transform(t) * (upperBound - lowerBound),
  );

  static Curve reverse(Curve curve) =>
      _FunctionCurve((t) => 1 - curve.transform(1 - t));
}

/// androidx.dynamicanimation SpringForce, as Flutter springs (mass 1).
abstract final class AndroidSprings {
  static const double stiffnessHigh = 10000;
  static const double stiffnessMedium = 1500;
  static const double stiffnessLow = 200;
  static const double stiffnessVeryLow = 50;

  static const double dampingRatioHighBouncy = 0.2;
  static const double dampingRatioMediumBouncy = 0.5;
  static const double dampingRatioLowBouncy = 0.75;
  static const double dampingRatioNoBouncy = 1;

  /// SpringForce's default: medium stiffness, medium bounce.
  static final SpringDescription defaultSpring = spring(
    stiffnessMedium,
    dampingRatioMediumBouncy,
  );

  /// mechanics SpringParameters.Snap: stiffness 100000, no bounce.
  static final SpringDescription snap = spring(100000, 1);

  /// A SpringForce (or mechanics SpringParameters) with this stiffness and
  /// damping ratio. Android's springs take time as it runs, so a spring
  /// meant to finish in the phone's scaled time is stiffened by the animator
  /// scale: [scaled] does that (stiffness / scale^2 keeps the shape).
  static SpringDescription spring(
    double stiffness,
    double dampingRatio, {
    bool scaled = false,
  }) {
    final k = scaled
        ? stiffness / (androidAnimatorScale * androidAnimatorScale)
        : stiffness;
    return SpringDescription(
      mass: 1,
      stiffness: k,
      damping: 2 * dampingRatio * math.sqrt(k),
    );
  }

  /// mechanics `lerp(SpringParameters, SpringParameters, fraction)`:
  /// stiffness geometrically, damping ratio linearly.
  static (double stiffness, double dampingRatio) lerpParameters(
    (double, double) start,
    (double, double) stop,
    double fraction,
  ) {
    final f = fraction.clamp(0.0, 1.0);
    return (
      math.pow(start.$1, 1 - f).toDouble() * math.pow(stop.$1, f).toDouble(),
      start.$2 + (stop.$2 - start.$2) * f,
    );
  }

  /// DynamicAnimation's minimum visible changes: where Android stops a
  /// spring on that property.
  static const double minVisibleChangePixels = 1;
  static const double minVisibleChangeRotationDegrees = 1 / 10;
  static const double minVisibleChangeAlpha = 1 / 256;
  static const double minVisibleChangeScale = 1 / 500;
}
