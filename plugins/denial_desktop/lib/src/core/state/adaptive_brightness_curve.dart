import 'dart:math' as math;

/// Adaptive brightness as the owner's EvolutionX computes it: Android 17's
/// default lux-to-nits curve (config_autoBrightnessLevels and
/// config_autoBrightnessDisplayValuesNits, which neither EvolutionX nor the
/// stock vendor overlays change), through a monotone cubic spline as
/// BrightnessMappingStrategy builds it, then the panel's own nits-to-level
/// map (the vendor's display_id_4630947168392018835.xml), whose level is
/// the backlight's raw value over its maximum, as Denial's.
abstract final class AdaptiveBrightnessCurve {
  static const List<double> _lux = <double>[
    0,
    1,
    3,
    8,
    15,
    30,
    60,
    120,
    240,
    500,
    1000,
    2500,
    6000,
  ];
  static const List<double> _nits = <double>[
    2,
    5,
    10,
    18,
    30,
    50,
    80,
    130,
    200,
    300,
    430,
    600,
    780,
  ];

  /// screenBrightnessMap, interpolation="linear".
  static const List<double> _panelLevel = <double>[
    0.0000,
    0.0196,
    0.0392,
    0.0588,
    0.0784,
    0.098,
    0.1176,
    0.1373,
    0.1569,
    0.1765,
    0.1961,
    0.2157,
    0.2353,
    0.2549,
    0.2745,
    0.2941,
    0.3137,
    0.3333,
    0.3529,
    0.3725,
    0.3922,
    0.4118,
    0.4314,
    0.451,
    0.4706,
    0.4902,
    0.5098,
    0.5294,
    0.549,
    0.5686,
    0.5882,
    0.6078,
    0.6275,
    0.6471,
    0.6667,
    0.6863,
    0.7059,
    0.7255,
    0.7451,
    0.7647,
    0.7843,
    0.8039,
    0.8235,
    0.8431,
    0.8627,
    0.8824,
    0.902,
    0.9216,
    0.9412,
    0.9608,
    0.9804,
    1.0,
  ];
  static const List<double> _panelNits = <double>[
    3.5656,
    4.0839,
    4.9475,
    5.9254,
    7.0171,
    8.503,
    11.6029,
    15.0319,
    18.7615,
    22.9899,
    27.4477,
    33.7276,
    40.1355,
    46.8394,
    55.0091,
    63.032,
    71.626,
    80.9005,
    90.7174,
    101.4439,
    112.7651,
    125.3084,
    138.4505,
    153.3287,
    169.4664,
    185.9423,
    203.0642,
    219.4539,
    236.8212,
    254.955,
    274.7769,
    295.7729,
    316.0061,
    338.7526,
    361.509,
    385.7114,
    410.4631,
    435.5487,
    462.3148,
    489.2858,
    518.7537,
    547.7319,
    577.6963,
    609.674,
    655.3798,
    769.237,
    894.6417,
    1028.4795,
    1165.0377,
    1304.6511,
    1447.4595,
    1599.524,
  ];

  /// highBrightnessMode: levels above the transition point only in
  /// sunlight.
  static const double hbmTransition = 0.8584;
  static const double hbmMinimumLux = 14000;

  /// AOSP BrightnessUtils.java HLG gamma curve constants.
  static const double _hlgR = 0.5;
  static const double _hlgA = 0.17883277;
  static const double _hlgB = 0.28466892;
  static const double _hlgC = 0.55991073;

  /// Converts a 0..1 slider position into a panel backlight level (0..[maxLevel])
  /// using AOSP's perceptual HLG curve over physical luminance (nits), then
  /// mapping nits to the panel's own screenBrightnessMap.
  static double sliderToLevel(
    double slider, {
    double maxLevel = hbmTransition,
  }) {
    final s = slider.clamp(0.0, 1.0);
    final minNits = _panelNits.first;
    final maxNits = _linear(_panelLevel, _panelNits, maxLevel.clamp(0.0, 1.0));
    final ret = s <= _hlgR
        ? (s / _hlgR) * (s / _hlgR) / 12.0
        : (math.exp((s - _hlgC) / _hlgA) + _hlgB) / 12.0;
    final nits = minNits + (maxNits - minNits) * ret.clamp(0.0, 1.0);
    return _linear(_panelNits, _panelLevel, nits).clamp(0.0, maxLevel);
  }

  /// Inverse of [sliderToLevel]: maps a raw panel backlight level into 0..1
  /// slider position for the current [maxLevel].
  static double levelToSlider(
    double level, {
    double maxLevel = hbmTransition,
  }) {
    final minNits = _panelNits.first;
    final maxNits = _linear(_panelLevel, _panelNits, maxLevel.clamp(0.0, 1.0));
    if (maxNits <= minNits) return 0.0;
    final nits = _linear(_panelLevel, _panelNits, level.clamp(0.0, maxLevel));
    final norm = ((nits - minNits) / (maxNits - minNits)).clamp(0.0, 1.0);
    final ret = norm * 12.0;
    final s = ret <= 1.0
        ? math.sqrt(ret) * _hlgR
        : _hlgA * math.log(ret - _hlgB) + _hlgC;
    return s.clamp(0.0, 1.0);
  }

  /// config_autoBrightnessAdjustmentMaxGamma.
  static const double maxGamma = 3;

  static final _Spline _luxToNits = _Spline(_lux, _nits);

  /// The curve's backlight level for [lux], before the user's adjustment
  /// and the sunlight limit.
  static double level(double lux) =>
      _linear(_panelNits, _panelLevel, _luxToNits.at(math.max(0, lux)));

  /// The level to show at [lux] with the user's [adjustment]: above the
  /// high brightness transition only in sunlight.
  static double levelFor(double lux, double adjustment) {
    final level = adjusted(AdaptiveBrightnessCurve.level(lux), adjustment);
    return lux < hbmMinimumLux ? math.min(level, hbmTransition) : level;
  }

  /// [level] with the user's [adjustment] (-1 to 1): Android raises the
  /// curve's normalised brightness to maxGamma^-adjustment.
  static double adjusted(double level, double adjustment) {
    if (adjustment == 0 || level <= 0) return level;
    return math.pow(level, math.pow(maxGamma, -adjustment)).toDouble();
  }

  /// The adjustment that makes the curve give [chosen] where it gave
  /// [level] (BrightnessMappingStrategy.inferAutoBrightnessAdjustment).
  static double adjustmentFor(double level, double chosen) {
    if (level <= 0 || level >= 1 || chosen <= 0 || chosen >= 1) {
      return chosen > level ? 1 : -1;
    }
    final gamma = math.log(chosen) / math.log(level);
    return (-math.log(gamma) / math.log(maxGamma)).clamp(-1.0, 1.0);
  }

  static double _linear(List<double> xs, List<double> ys, double x) {
    if (x <= xs.first) return ys.first;
    if (x >= xs.last) return ys.last;
    var i = 1;
    while (xs[i] < x) {
      i++;
    }
    final t = (x - xs[i - 1]) / (xs[i] - xs[i - 1]);
    return ys[i - 1] + t * (ys[i] - ys[i - 1]);
  }
}

/// android.util.Spline.MonotoneCubicSpline (Fritsch-Carlson).
class _Spline {
  _Spline(this._x, this._y) : _m = _tangents(_x, _y);

  final List<double> _x;
  final List<double> _y;
  final List<double> _m;

  static List<double> _tangents(List<double> x, List<double> y) {
    final n = x.length;
    final d = <double>[
      for (var i = 0; i < n - 1; i++) (y[i + 1] - y[i]) / (x[i + 1] - x[i]),
    ];
    final m = List<double>.filled(n, 0);
    m[0] = d[0];
    for (var i = 1; i < n - 1; i++) {
      m[i] = (d[i - 1] + d[i]) * 0.5;
    }
    m[n - 1] = d[n - 2];
    for (var i = 0; i < n - 1; i++) {
      if (d[i] == 0) {
        m[i] = 0;
        m[i + 1] = 0;
      } else {
        final a = m[i] / d[i];
        final b = m[i + 1] / d[i];
        final h = math.sqrt(a * a + b * b);
        if (h > 3) {
          final t = 3 / h;
          m[i] = t * a * d[i];
          m[i + 1] = t * b * d[i];
        }
      }
    }
    return m;
  }

  double at(double x) {
    final n = _x.length;
    if (x.isNaN) return x;
    if (x <= _x.first) return _y.first;
    if (x >= _x[n - 1]) return _y[n - 1];
    var i = 0;
    while (x >= _x[i + 1]) {
      i++;
      if (x == _x[i]) return _y[i];
    }
    final h = _x[i + 1] - _x[i];
    final t = (x - _x[i]) / h;
    return (_y[i] * (1 + 2 * t) + h * _m[i] * t) * (1 - t) * (1 - t) +
        (_y[i + 1] * (3 - 2 * t) + h * _m[i + 1] * (t - 1)) * t * t;
  }
}
