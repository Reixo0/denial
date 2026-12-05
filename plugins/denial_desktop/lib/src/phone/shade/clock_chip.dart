import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:denial_flutter_sdk/settings.dart';

import '../theme/phone_scheme.dart';

/// EvolutionX's clock background chip (HomeStatusBarViewBinder
/// applyClockChip): the clock view gets a background and 8 dp padding
/// either side, none above and below, in place of its own padding; the view
/// is the status bar icons' 22 sp tall (its minHeight) and centres the
/// time. Styles 1 to 12 are SystemUI's sb_date_bg1-12, 13 the custom
/// gradient (ClockChipGradientDrawable, a pill).
class StatusClockChip extends StatelessWidget {
  const StatusClockChip({
    super.key,
    required this.settings,
    required this.dp,
    required this.child,
  });

  final ShellStatusBarSettings settings;
  final double dp;

  /// The time, in [clockChipTextColor]'s colour (white for the mask).
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final style = settings.clockChip;
    final content = SizedBox(
      height: 22 * dp,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8 * dp),
        child: Center(widthFactor: 1, child: child),
      ),
    );
    if (style == ShellStatusBarSettings.clockChipCustomGradient) {
      final gradient = _ChipGradient(
        Color(settings.clockChipGradientStart),
        Color(settings.clockChipGradientEnd),
        settings.clockChipGradientAngle.toDouble(),
      );
      if (settings.clockChipMaskText) {
        // Clock.setMaskTextMode: the text, drawn white, is taken out of the
        // chip (DST_OUT), so what is behind the status bar shows through.
        return ClipRRect(
          borderRadius: BorderRadius.circular(11 * dp),
          child: ShaderMask(
            blendMode: BlendMode.srcOut,
            shaderCallback: gradient.shader,
            child: content,
          ),
        );
      }
      return CustomPaint(
        painter: _GradientChipPainter(gradient),
        child: content,
      );
    }
    final layers = _layers(context, style);
    if (layers.isEmpty) return content;
    return Stack(
      children: <Widget>[
        for (final layer in layers)
          Positioned.fill(
            child: Padding(
              padding: layer.padding(dp),
              child: DecoratedBox(decoration: layer.decoration(dp)),
            ),
          ),
        content,
      ],
    );
  }

  List<_Layer> _layers(BuildContext context, int style) {
    final scheme = phoneSchemeOf(context);
    final accent1 = scheme.systemAccent(1, 300);
    final accent2 = scheme.systemAccent(2, 300);
    final accent3 = scheme.systemAccent(3, 300);
    // ?android:attr/colorAccent: accent1 100 in the dark theme, 600 in the
    // light one.
    final colorAccent = scheme.systemAccent(
      1,
      scheme.brightness == Brightness.dark ? 100 : 600,
    );
    const blue = Color(0xff33b5e5); // holo_blue_light
    const green = Color(0xff99cc00); // holo_green_light
    const shade = Color(0x40000000);
    const white = Color(0xffffffff); // neumorph_outline_start
    const clear = Color(0x00ffffff); // neumorph_outline_end
    const pill = _Corners.all(28);
    return switch (style) {
      1 => [_Layer(fill: accent1, corners: pill)],
      2 => [_Layer(stroke: (accent1, 1), corners: pill)],
      3 => [_Layer(colors: (accent1, accent3), angle: 90, corners: pill)],
      4 => [
        _Layer(
          colors: (blue, green),
          angle: 0,
          corners: const _Corners.all(16),
        ),
      ],
      5 => [
        _Layer(
          colors: (blue, green),
          angle: 0,
          corners: const _Corners.all(24),
        ),
        _Layer(
          inset: 2,
          colors: (white, clear),
          angle: 270,
          corners: const _Corners.all(22),
        ),
        _Layer(
          inset: 4,
          colors: (white, clear),
          angle: 90,
          corners: const _Corners.all(20),
        ),
      ],
      6 => [
        _Layer(
          colors: (blue, green),
          angle: 270,
          corners: const _Corners.all(24),
        ),
        _Layer(
          inset: 2,
          colors: (blue, green),
          angle: 90,
          corners: const _Corners.all(22),
        ),
      ],
      7 => [
        _Layer(
          colors: (blue, green),
          angle: 0,
          corners: const _Corners.all(24),
        ),
        _Layer(fill: shade, corners: const _Corners.all(24)),
        _Layer(
          inset: 2,
          colors: (blue, green),
          angle: 0,
          corners: const _Corners.all(22),
        ),
      ],
      8 => [_Layer(stroke: (blue, 2), corners: _Corners.leaf)],
      9 => [
        _Layer(fill: colorAccent, corners: pill),
        _Layer(fill: shade, corners: pill),
      ],
      10 => [_Layer(colors: (accent2, accent1), angle: 0, corners: pill)],
      11 => [
        _Layer(colors: (accent2, accent1), angle: 0, corners: _Corners.leaf),
      ],
      12 => [
        _Layer(
          colors: (accent2, accent1),
          angle: 270,
          corners: const _Corners.all(24),
        ),
        _Layer(
          inset: 2,
          bottomInset: 12,
          colors: (accent2, accent1),
          angle: 90,
          corners: const _Corners.all(22),
        ),
      ],
      _ => const [],
    };
  }
}

/// The clock's colour on [ShellStatusBarSettings.clockChip], or null to
/// keep the status bar's icon colour: the outline chips (2 and 8) keep it,
/// the light one (5) takes #1B1B1F, the custom gradient white or black,
/// whichever stands out more from its middle (white under the mask), the
/// rest white.
Color? clockChipTextColor(ShellStatusBarSettings settings) {
  final style = settings.clockChip;
  switch (style) {
    case 0 || 2 || 8:
      return null;
    case 5:
      return const Color(0xff1b1b1f);
    case ShellStatusBarSettings.clockChipCustomGradient:
      if (settings.clockChipMaskText) return const Color(0xffffffff);
      final mid = Color.lerp(
        Color(settings.clockChipGradientStart),
        Color(settings.clockChipGradientEnd),
        0.5,
      )!.withValues(alpha: 1);
      final l = mid.computeLuminance();
      // ColorUtils.calculateContrast against white and against black.
      final white = 1.05 / (l + 0.05);
      final black = (l + 0.05) / 0.05;
      return white >= black ? const Color(0xffffffff) : const Color(0xff000000);
    default:
      return const Color(0xffffffff);
  }
}

/// A shape's corner radii in dp (start, end along the top; then along the
/// bottom), cut down together when they do not fit, as Android does.
class _Corners {
  const _Corners(
    this.topLeft,
    this.topRight,
    this.bottomLeft,
    this.bottomRight,
  );
  const _Corners.all(double r) : this(r, r, r, r);

  /// sb_date_bg8 and 11: 28 dp at the top left and bottom right, 8 dp at
  /// the others.
  static const leaf = _Corners(28, 8, 8, 28);

  final double topLeft;
  final double topRight;
  final double bottomLeft;
  final double bottomRight;

  BorderRadius scaled(double dp) => BorderRadius.only(
    topLeft: Radius.circular(topLeft * dp),
    topRight: Radius.circular(topRight * dp),
    bottomLeft: Radius.circular(bottomLeft * dp),
    bottomRight: Radius.circular(bottomRight * dp),
  );
}

/// One item of a layer-list drawable: a solid, a stroke or a two-colour
/// linear gradient (GradientDrawable's angle: 0 left to right, 90 bottom to
/// top, 270 top to bottom), inset by dp.
class _Layer {
  const _Layer({
    this.inset = 0,
    this.bottomInset,
    this.fill,
    this.stroke,
    this.colors,
    this.angle = 0,
    required this.corners,
  });

  final double inset;
  final double? bottomInset;
  final Color? fill;
  final (Color, double)? stroke;
  final (Color, Color)? colors;
  final int angle;
  final _Corners corners;

  EdgeInsets padding(double dp) => EdgeInsets.fromLTRB(
    inset * dp,
    inset * dp,
    inset * dp,
    (bottomInset ?? inset) * dp,
  );

  BoxDecoration decoration(double dp) {
    final colors = this.colors;
    final stroke = this.stroke;
    final (begin, end) = switch (angle) {
      90 => (Alignment.bottomCenter, Alignment.topCenter),
      180 => (Alignment.centerRight, Alignment.centerLeft),
      270 => (Alignment.topCenter, Alignment.bottomCenter),
      _ => (Alignment.centerLeft, Alignment.centerRight),
    };
    return BoxDecoration(
      color: fill,
      gradient: colors == null
          ? null
          : LinearGradient(
              begin: begin,
              end: end,
              colors: [colors.$1, colors.$2],
            ),
      border: stroke == null
          ? null
          : Border.all(color: stroke.$1, width: stroke.$2 * dp),
      borderRadius: corners.scaled(dp),
    );
  }
}

/// ClockChipGradientDrawable's gradient: through the chip's middle, long
/// enough to reach the chip's edges that way, at [angle] degrees turning
/// clockwise from left to right, as Settings describes it (0° left to
/// right, 90° top to bottom; EvolutionX's own drawable turns the other
/// way, or before its fix started from bottom to top).
class _ChipGradient {
  const _ChipGradient(this.start, this.end, this.angle);

  final Color start;
  final Color end;
  final double angle;

  Shader shader(Rect bounds) {
    final rad = (((angle % 360) + 360) % 360) * math.pi / 180;
    final dx = math.cos(rad);
    final dy = math.sin(rad);
    final half = ((bounds.width * dx).abs() + (bounds.height * dy).abs()) / 2;
    final c = bounds.center;
    return ui.Gradient.linear(
      Offset(c.dx - dx * half, c.dy - dy * half),
      Offset(c.dx + dx * half, c.dy + dy * half),
      [start, end],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _ChipGradient &&
      other.start == start &&
      other.end == end &&
      other.angle == angle;

  @override
  int get hashCode => Object.hash(start, end, angle);
}

class _GradientChipPainter extends CustomPainter {
  const _GradientChipPainter(this.gradient);

  final _ChipGradient gradient;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final radius = Radius.circular(size.shortestSide / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, radius),
      Paint()..shader = gradient.shader(rect),
    );
  }

  @override
  bool shouldRepaint(_GradientChipPainter oldDelegate) =>
      oldDelegate.gradient != gradient;
}
