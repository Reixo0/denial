import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/settings.dart';
import 'package:denial_sdk/denial_sdk.dart' show BatteryStatus;

/// EvolutionX's battery bar (BatteryBarController, BatteryBar): a strip the
/// status bar's width and [ShellStatusBarSettings.batteryBarThickness] dp
/// tall along its top, filled to the battery level; Center mirrored fills
/// out from the middle, Reversed from the end. While charging below 100 %
/// a 4 dp segment runs from the end to the level each second
/// (AccelerateInterpolator).
class StatusBatteryBar extends ConsumerStatefulWidget {
  const StatusBatteryBar({
    super.key,
    required this.battery,
    required this.settings,
    required this.dp,
  });

  final BatteryStatus battery;
  final ShellStatusBarSettings settings;
  final double dp;

  @override
  ConsumerState<StatusBatteryBar> createState() => _StatusBatteryBarState();
}

class _StatusBatteryBarState extends ConsumerState<StatusBatteryBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _charger = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  int get _level => (widget.battery.capacity ?? 50).clamp(0, 100);

  bool get _animating =>
      widget.settings.batteryBarAnimate &&
      widget.battery.charging &&
      _level < 100;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(StatusBatteryBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (_animating && !_charger.isAnimating) {
      _charger.repeat();
    } else if (!_animating && _charger.isAnimating) {
      _charger
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _charger.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    final level = _level;
    final color = batteryBarColor(
      settings,
      level: level,
      charging: widget.battery.charging,
    );
    final gradient =
        settings.batteryBarGradient &&
            !(widget.battery.charging && settings.batteryBarUseChargingColor)
        ? <Color>[
            Color(settings.batteryBarGradientLow),
            Color(settings.batteryBarGradientHigh),
          ]
        : null;
    // EvolutionX paints the segment in the bar's colour and never reads
    // its charging animation colour; here the segment takes that colour,
    // as the row shows it.
    final segment = Color(settings.batteryBarAnimateColor);
    Widget half() => _Bar(
      level: level,
      color: color,
      gradient: gradient,
      segment: segment,
      charger: _animating ? _charger : null,
      segmentWidth: 4 * widget.dp,
    );
    final Widget bar = switch (settings.batteryBarStyle) {
      BatteryBarStyle.regular => half(),
      // The first of two halves turned round, so both grow outwards.
      BatteryBarStyle.centerMirrored => Row(
        children: <Widget>[
          Expanded(child: _Mirrored(child: half())),
          Expanded(child: half()),
        ],
      ),
      BatteryBarStyle.reversed => _Mirrored(child: half()),
    };
    return SizedBox(
      height: settings.batteryBarThickness * widget.dp,
      child: bar,
    );
  }
}

class _Mirrored extends StatelessWidget {
  const _Mirrored({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Transform.flip(flipX: true, child: child);
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.level,
    required this.color,
    required this.gradient,
    required this.segment,
    required this.charger,
    required this.segmentWidth,
  });

  final int level;
  final Color color;
  final List<Color>? gradient;
  final Color segment;
  final Animation<double>? charger;
  final double segmentWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // BatteryBar.setProgress: width / 100 * level, rounded.
        final fill = (width / 100 * level).roundToDouble();
        final colors = gradient;
        final charger = this.charger;
        return ClipRect(
          child: Stack(
            children: <Widget>[
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: fill,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors == null ? color : null,
                    gradient: colors == null
                        ? null
                        : LinearGradient(colors: colors),
                  ),
                ),
              ),
              if (charger != null)
                AnimatedBuilder(
                  animation: charger,
                  builder: (context, child) {
                    final t = charger.value;
                    // TranslateAnimation from the bar's end to the level.
                    final left = width + (fill - width) * (t * t);
                    return Positioned(
                      left: left,
                      top: 0,
                      bottom: 0,
                      width: segmentWidth,
                      child: child!,
                    );
                  },
                  child: ColoredBox(color: segment),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// BatteryBar.setProgress's colour: the charging colour while charging
/// (Custom charging color); else blended in HSV from the low colour at 0 %
/// to the bar colour at 100 % (Blend colors, the hue going the short way
/// up, or down when reversed); else the bar colour above 20 % and the low
/// colour at or under it.
Color batteryBarColor(
  ShellStatusBarSettings settings, {
  required int level,
  required bool charging,
}) {
  if (charging && settings.batteryBarUseChargingColor) {
    return Color(settings.batteryBarChargingColor);
  }
  final full = Color(settings.batteryBarColor);
  final low = Color(settings.batteryBarLowColor);
  if (!settings.batteryBarBlend) return level > 20 ? full : low;
  final f = level / 100;
  final from = HSVColor.fromColor(low);
  final to = HSVColor.fromColor(full);
  var lowHue = from.hue;
  var fullHue = to.hue;
  double hue;
  if (settings.batteryBarBlendReverse) {
    if (lowHue < fullHue) lowHue += 360;
    hue = lowHue - (lowHue - fullHue) * f;
  } else {
    if (lowHue > fullHue) fullHue += 360;
    hue = (fullHue - lowHue) * f + lowHue;
  }
  if (hue > 360) {
    hue -= 360;
  } else if (hue < 0) {
    hue += 360;
  }
  return HSVColor.fromAHSV(
    ((to.alpha - from.alpha) * f + from.alpha).clamp(0.0, 1.0),
    math.min(hue, 360),
    ((to.saturation - from.saturation) * f + from.saturation).clamp(0.0, 1.0),
    ((to.value - from.value) * f + from.value).clamp(0.0, 1.0),
  ).toColor();
}
