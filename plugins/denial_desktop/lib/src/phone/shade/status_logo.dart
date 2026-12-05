import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:denial_flutter_sdk/settings.dart';

import '../theme/phone_scheme.dart';
import 'status_logos.dart';

/// EvolutionX's status bar logo (LogoImage): a built-in logo at its own
/// size (16 to 24 dp), centred on the row, 2 dp from the clock side (the
/// left logo before the clock, the right one after the icons), in the
/// icons' colour, the accent (colorAccent) or a custom colour; or the
/// user's picture cut to a 22 dp circle, untinted.
class StatusLogo extends StatelessWidget {
  const StatusLogo({
    super.key,
    required this.settings,
    required this.color,
    required this.dp,
  });

  final ShellStatusBarSettings settings;

  /// The status bar icons' colour.
  final Color color;
  final double dp;

  @override
  Widget build(BuildContext context) {
    final right = settings.logoRight;
    final padding = EdgeInsetsDirectional.only(
      start: right ? 2 * dp : 0,
      end: right ? 0 : 2 * dp,
    );
    var style = settings.logoStyle;
    if (style == ShellStatusBarSettings.logoCustomImage) {
      final path = settings.logoImage;
      if (path.isNotEmpty && File(path).existsSync()) {
        return Padding(
          padding: padding,
          child: Center(
            widthFactor: 1,
            child: ClipOval(
              child: Image.file(
                File(path),
                width: 22 * dp,
                height: 22 * dp,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => SizedBox.square(dimension: 22 * dp),
              ),
            ),
          ),
        );
      }
      // No picture yet: the Android logo.
      style = 1;
    }
    final shape = statusLogoShapes[style.clamp(0, statusLogoShapes.length - 1)];
    final tint = switch (settings.logoColor) {
      1 => () {
        final scheme = phoneSchemeOf(context);
        // ?android:attr/colorAccent: accent1 100 dark, 600 light.
        return scheme.systemAccent(
          1,
          scheme.brightness == Brightness.dark ? 100 : 600,
        );
      }(),
      2 => Color(settings.logoColorCustom),
      _ => color,
    };
    final paths = shape.paths.map((d) => '<path d="$d"/>').join();
    return Padding(
      padding: padding,
      child: Center(
        widthFactor: 1,
        child: SvgPicture.string(
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
          'fill="#ffffff">$paths</svg>',
          width: shape.size * dp,
          height: shape.size * dp,
          colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
        ),
      ),
    );
  }
}
