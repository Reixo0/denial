import 'package:flutter/widgets.dart';

/// Android's gesture navigation handle on a phone (Launcher3's stashed
/// handle, SystemUI's NavigationHandle): a 108 x 4 dp bar with 2 dp corners
/// whose bottom sits 10 dp above the screen's edge, white at 92 % over dark
/// content and black at 60 % over light content, crossfading in 120 ms
/// (StashedHandleView.COLOR_CHANGE_DURATION). Measured on the Android 17
/// emulator: 316 x 12 px at 2.925 px per dp, 29 px above the edge.
class AndroidHomeHandle extends StatelessWidget {
  const AndroidHomeHandle({
    super.key,
    required this.dp,
    required this.overLight,
  });

  /// Logical pixels per Android dp.
  final double dp;

  /// The content under the handle is light, so the handle is dark.
  final bool overLight;

  static const double widthDp = 108;
  static const double heightDp = 4;
  static const double radiusDp = 2;
  static const double bottomDp = 10;

  /// taskbar_stashed_handle_light_color / _dark_color.
  static const Color lightColor = Color(0xEBFFFFFF);
  static const Color darkColor = Color(0x99000000);
  static const Duration colorChange = Duration(milliseconds: 120);

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
    tween: ColorTween(end: overLight ? darkColor : lightColor),
    duration: colorChange,
    builder: (context, color, _) => SizedBox(
      width: widthDp * dp,
      height: heightDp * dp,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radiusDp * dp),
        ),
      ),
    ),
  );
}
