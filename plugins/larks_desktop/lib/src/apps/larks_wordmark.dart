import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:larks_flutter_sdk/shell_theme.dart';
import 'package:larks_flutter_sdk/tokens.dart';

const larksWordmarkAsset =
    'packages/larks_flutter_sdk/assets/branding/larks-dark.svg';
const larksWordmarkAspectRatio = 49 / 15;

class LarksWordmark extends StatelessWidget {
  const LarksWordmark({
    required this.semanticsLabel,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    super.key,
  });

  final String semanticsLabel;
  final BoxFit fit;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      larksWordmarkAsset,
      colorMapper: _LarksWordmarkColorMapper(context.shellColors.textPrimary),
      fit: fit,
      alignment: alignment,
      allowDrawingOutsideViewBox: true,
      clipBehavior: Clip.none,
      semanticsLabel: semanticsLabel,
    );
  }
}

@immutable
class _LarksWordmarkColorMapper extends ColorMapper {
  const _LarksWordmarkColorMapper(this.foreground);

  final Color foreground;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) => color == ShellBrandColors.wordmarkAssetForeground ? foreground : color;

  @override
  bool operator ==(Object other) =>
      other is _LarksWordmarkColorMapper && other.foreground == foreground;

  @override
  int get hashCode => foreground.hashCode;
}
