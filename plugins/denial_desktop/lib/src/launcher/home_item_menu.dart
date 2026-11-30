import 'package:flutter/material.dart';

import 'package:denial_flutter_sdk/applications.dart';

import 'home_grid_geometry.dart';
import 'home_interactions.dart';
import 'launcher_tones.dart';

/// Where a held icon is.
enum HomeItemPlace { grid, folder, dock, drawer }

/// The icon a long press opened the menu for.
@immutable
class HomeItemMenuRequest {
  const HomeItemMenuRequest({
    required this.item,
    required this.place,
    required this.iconRect,
  });

  final HomeGridItem item;
  final HomeItemPlace place;

  /// The icon, in global coordinates; the menu opens beside it.
  final Rect iconRect;
}

/// One option in the menu a held icon opens.
///
/// To add an option, implement this and list it in [homeItemActions]. The
/// menu shows, in that order, the options that apply to the held icon.
abstract class HomeItemAction {
  const HomeItemAction();

  IconData get icon;
  String label(BuildContext context);

  /// Whether the option makes sense for [request], with home as [grid].
  bool appliesTo(HomeItemMenuRequest request, HomeGridState grid);

  /// The menu has closed when this runs.
  void invoke(HomeItemMenuRequest request, HomeGridHost home);
}

const List<HomeItemAction> homeItemActions = [
  AddToHomeAction(),
  RemoveFromHomeAction(),
  NewWindowAction(),
];

/// Puts an app taken off home back, on the current page or the first free
/// cell after it.
class AddToHomeAction extends HomeItemAction {
  const AddToHomeAction();

  @override
  IconData get icon => Icons.add_rounded;

  @override
  String label(BuildContext context) => 'Add to home';

  @override
  bool appliesTo(HomeItemMenuRequest request, HomeGridState grid) =>
      request.place == HomeItemPlace.drawer &&
      grid.hidden.contains(request.item.id);

  @override
  void invoke(HomeItemMenuRequest request, HomeGridHost home) {
    final pageSize = home.geometry?.pageSize ?? 0;
    home.gridController.addToHome(
      request.item.id,
      (home.grid?.page ?? 0) * pageSize,
    );
  }
}

/// Takes an app, or a folder with its apps, off home. They stay installed
/// and in the app drawer.
class RemoveFromHomeAction extends HomeItemAction {
  const RemoveFromHomeAction();

  @override
  IconData get icon => Icons.close_rounded;

  @override
  String label(BuildContext context) => 'Remove';

  @override
  bool appliesTo(HomeItemMenuRequest request, HomeGridState grid) {
    final item = request.item;
    if (!(item.isApp || item.isFolder)) return false;
    return request.place != HomeItemPlace.drawer ||
        !grid.hidden.contains(item.id);
  }

  @override
  void invoke(HomeItemMenuRequest request, HomeGridHost home) =>
      home.gridController.removeFromHome(request.item.id);
}

/// Opens another window of an app, even while one is open: through the
/// app's own new-window action when its desktop entry has one, else by
/// starting it again. Android apps do not open a second window yet.
class NewWindowAction extends HomeItemAction {
  const NewWindowAction();

  @override
  IconData get icon => Icons.open_in_new_rounded;

  @override
  String label(BuildContext context) => 'New window';

  @override
  bool appliesTo(HomeItemMenuRequest request, HomeGridState grid) {
    final app = request.item.app;
    return request.item.isApp &&
        app != null &&
        !app.id.startsWith('droidloom-');
  }

  @override
  void invoke(HomeItemMenuRequest request, HomeGridHost home) =>
      home.launchNewWindow(request.item, request.iconRect);
}

/// The menu itself: the options that apply, beside the held icon.
class HomeItemMenu extends StatelessWidget {
  const HomeItemMenu({
    super.key,
    required this.anchor,
    required this.actions,
    required this.onSelected,
    required this.menuKey,
  });

  /// The held icon, in the menu's coordinates.
  final Rect anchor;
  final List<HomeItemAction> actions;
  final ValueChanged<HomeItemAction> onSelected;

  /// Marks the card, so a touch outside it closes the menu.
  final GlobalKey menuKey;

  /// Launcher3's popup at 1.4625 logical px per dp (bg_popup_item_width
  /// 216 dp, bg_popup_item_height 52 dp), measured against Lawnchair 16 on
  /// the emulator: its arrow (12 x 10 dp) 26 dp in from the edge nearest the
  /// icon (popup_arrow_horizontal_center_offset), its tip 4.4 dp above the
  /// icon's 65 dp box; below the icon when there is no room above.
  static const double width = 316;
  static const double rowHeight = 76;
  static const double margin = 12;
  static const double _arrowOffset = 38;
  static const double _arrowWidth = 17.5;
  static const double _arrowHeight = 14.6;
  static const double _iconGap = 6.4;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final box = Rect.fromCenter(
          center: anchor.center,
          width: HomeTileMetrics.iconBox,
          height: HomeTileMetrics.iconBox,
        );
        final height = actions.length * rowHeight;
        final aboveBottom = box.top - _iconGap - _arrowHeight;
        final above = aboveBottom - height >= margin;
        final top = above
            ? aboveBottom - height
            : box.bottom + _iconGap + _arrowHeight;
        final leftSide = anchor.center.dx < constraints.maxWidth / 2;
        final left =
            (leftSide
                    ? anchor.center.dx - _arrowOffset
                    : anchor.center.dx + _arrowOffset - width)
                .clamp(margin, constraints.maxWidth - width - margin);
        final arrowX = anchor.center.dx - left - _arrowWidth / 2;
        return Stack(
          children: [
            Positioned(
              left: left,
              top: above ? top : top - _arrowHeight,
              width: width,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.9, end: 1),
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                builder: (context, scale, child) => Transform.scale(
                  scale: scale,
                  alignment: Alignment(
                    (arrowX + _arrowWidth / 2) / width * 2 - 1,
                    above ? 1 : -1,
                  ),
                  child: Opacity(
                    opacity: ((scale - 0.9) * 10).clamp(0.0, 1.0),
                    child: child,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!above) _arrow(context, arrowX, up: true),
                    _MenuCard(
                      key: menuKey,
                      actions: actions,
                      onSelected: onSelected,
                    ),
                    if (above) _arrow(context, arrowX, up: false),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _arrow(BuildContext context, double x, {required bool up}) => Padding(
    padding: EdgeInsets.only(left: x),
    child: CustomPaint(
      size: const Size(_arrowWidth, _arrowHeight),
      painter: _ArrowPainter(
        up: up,
        color: LauncherTones.of(context).popupArrow,
      ),
    ),
  );
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter({required this.up, required this.color});

  final bool up;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = up
        ? (Path()
            ..moveTo(0, size.height)
            ..lineTo(size.width / 2, 0)
            ..lineTo(size.width, size.height))
        : (Path()
            ..moveTo(0, 0)
            ..lineTo(size.width / 2, size.height)
            ..lineTo(size.width, 0));
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) =>
      oldDelegate.up != up || oldDelegate.color != color;
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({super.key, required this.actions, required this.onSelected});

  final List<HomeItemAction> actions;
  final ValueChanged<HomeItemAction> onSelected;

  /// Lawnchair's popup: [LauncherTones.popup] (sampled #2E3038), text and
  /// icons [LauncherTones.popupForeground] (#E3E2E9); corners 21 dp; icon
  /// 20 dp at 16 dp, text 14 sp from 54 dp.
  @override
  Widget build(BuildContext context) {
    final tones = LauncherTones.of(context);
    final foreground = tones.popupForeground;
    return Material(
      color: tones.popup,
      borderRadius: BorderRadius.circular(30.7),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final action in actions)
            InkWell(
              onTap: () => onSelected(action),
              child: SizedBox(
                height: HomeItemMenu.rowHeight,
                child: Row(
                  children: [
                    const SizedBox(width: 23.5),
                    Icon(action.icon, size: 29, color: foreground),
                    const SizedBox(width: 26.5),
                    Expanded(
                      child: Text(
                        action.label(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: foreground, fontSize: 20.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One row of [HomeOptionsMenu].
typedef HomeOption = ({IconData icon, String label, VoidCallback onSelected});

/// Lawnchair's menu for a long press on home's background
/// (OptionsPopupView): its rows as separate cards 2 dp apart, inner corners
/// 4 dp, outer 21 dp, the popup's 216 x 52 dp rows and colours; above the
/// touch, 26 dp to its left, as measured on the emulator.
class HomeOptionsMenu extends StatelessWidget {
  const HomeOptionsMenu({
    super.key,
    required this.at,
    required this.options,
    required this.menuKey,
  });

  final Offset at;
  final List<HomeOption> options;
  final GlobalKey menuKey;

  static const double _gap = 3;
  static const double _above = 51.5;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height =
            options.length * HomeItemMenu.rowHeight +
            (options.length - 1) * _gap;
        final top = (at.dy - _above - height).clamp(
          HomeItemMenu.margin,
          constraints.maxHeight - height - HomeItemMenu.margin,
        );
        final left = (at.dx - HomeItemMenu._arrowOffset).clamp(
          HomeItemMenu.margin,
          constraints.maxWidth - HomeItemMenu.width - HomeItemMenu.margin,
        );
        return Stack(
          children: [
            Positioned(
              left: left,
              top: top,
              width: HomeItemMenu.width,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.9, end: 1),
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                builder: (context, scale, child) => Transform.scale(
                  scale: scale,
                  alignment: Alignment.bottomLeft,
                  child: Opacity(
                    opacity: ((scale - 0.9) * 10).clamp(0.0, 1.0),
                    child: child,
                  ),
                ),
                child: Column(
                  key: menuKey,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var index = 0; index < options.length; index++) ...[
                      if (index > 0) const SizedBox(height: _gap),
                      _OptionCard(
                        option: options[index],
                        first: index == 0,
                        last: index == options.length - 1,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.option,
    required this.first,
    required this.last,
  });

  final HomeOption option;
  final bool first;
  final bool last;

  static const Radius _outer = Radius.circular(30.7);
  static const Radius _inner = Radius.circular(5.85);

  @override
  Widget build(BuildContext context) {
    final tones = LauncherTones.of(context);
    return Material(
      color: tones.popup,
      borderRadius: BorderRadius.vertical(
        top: first ? _outer : _inner,
        bottom: last ? _outer : _inner,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: option.onSelected,
        child: SizedBox(
          height: HomeItemMenu.rowHeight,
          child: Row(
            children: [
              const SizedBox(width: 23.5),
              Icon(option.icon, size: 29, color: tones.popupForeground),
              const SizedBox(width: 26.5),
              Expanded(
                child: Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: tones.popupForeground,
                    fontSize: 23.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
