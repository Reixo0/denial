import 'package:flutter/material.dart';

import 'package:denial_flutter_sdk/applications.dart';
import 'package:denial_flutter_sdk/localization.dart';
import 'package:denial_flutter_sdk/tokens.dart';

import '../home_grid_geometry.dart';
import '../launcher_profile.dart';
import 'home_item_icon.dart';
import 'home_notification_dots.dart';

/// An app or folder as home shows it: its icon over its name.
class HomeAppTile extends StatelessWidget {
  const HomeAppTile({
    super.key,
    required this.item,
    this.merging = false,
    this.iconHidden = false,
  });

  final HomeGridItem item;

  /// A dragged app rests on this one: a folder plate grows behind it.
  final bool merging;

  /// A window transition draws the icon in its place; the name stays.
  final bool iconHidden;

  static String nameOf(BuildContext context, HomeGridItem item) =>
      item.folderName ??
      item.localApp?.titleFor(context) ??
      item.app?.name ??
      '';

  /// Launcher3's workspace text shadows (DoubleShadowBubbleTextView: an
  /// ambient #40000000 and a key #89000000 shadow).
  static const List<Shadow> labelShadows = [
    Shadow(color: Color(0x40000000), blurRadius: 4),
    Shadow(color: Color(0x89000000), blurRadius: 1.5, offset: Offset(0, 0.7)),
  ];

  /// Lawnchair's home label: 13 sp (iconTextSize) at 1.4625 logical px per
  /// dp, regular weight, one line.
  static TextStyle get labelStyle => TextStyle(
    color: ShellMediaColors.lightForeground,
    fontSize: 19 * LauncherProfile.current.labelSizeFactor,
    height: 1.06,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    shadows: labelShadows,
  );

  @override
  Widget build(BuildContext context) {
    final name = nameOf(context, item);
    return Semantics(
      button: true,
      label: item.isFolder
          ? context.l10n.homeFolderApps(name, item.folderApps.length)
          : name,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) => Padding(
          padding: EdgeInsets.only(
            top: constraints.hasBoundedHeight
                ? HomeTileMetrics.contentTop(constraints.maxHeight)
                : 0,
          ),
          child: _content(name),
        ),
      ),
    );
  }

  Widget _content(String name) {
    return Column(
      children: [
        SizedBox.square(
          dimension: HomeTileMetrics.iconBox,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (item.isApp) _MergePlate(visible: merging),
              if (!iconHidden)
                SizedBox.square(
                  dimension: HomeTileMetrics.icon,
                  child: AnimatedScale(
                    // A folder about to take an app swells to receive it.
                    scale: merging && item.isFolder ? 1.1 : 1,
                    duration: const Duration(milliseconds: 160),
                    curve: Curves.easeOutCubic,
                    child: HomeItemIcon(item: item),
                  ),
                ),
              if (!iconHidden)
                HomeNotificationDot(item: item, stack: HomeTileMetrics.iconBox),
            ],
          ),
        ),
        SizedBox(height: HomeTileMetrics.labelGap),
        if (LauncherProfile.current.showLabels || item.isFolder)
          Builder(
            builder: (context) {
              final label = Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: labelStyle,
              );
              final fade = HomeLabelFade.of(context);
              return fade >= 1 ? label : Opacity(opacity: fade, child: label);
            },
          ),
      ],
    );
  }
}

/// The folder plate that grows behind an app a dragged app rests on.
class _MergePlate extends StatelessWidget {
  const _MergePlate({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 140),
      child: AnimatedScale(
        scale: visible ? 1 : 0.86,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutBack,
        child: SizedBox.square(
          dimension: HomeTileMetrics.icon * 1.18,
          child: const HomeFolderPlate(),
        ),
      ),
    );
  }
}

/// The opacity of the labels of the tiles under it, as an opening folder
/// fades its apps' names in (BubbleTextView.createTextAlphaAnimator).
class HomeLabelFade extends InheritedWidget {
  const HomeLabelFade({super.key, required this.opacity, required super.child});

  final double opacity;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HomeLabelFade>()?.opacity ?? 1;

  @override
  bool updateShouldNotify(HomeLabelFade oldWidget) =>
      oldWidget.opacity != opacity;
}
