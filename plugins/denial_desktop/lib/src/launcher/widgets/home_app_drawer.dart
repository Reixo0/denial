import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/system_services.dart' show Haptic;
import 'package:denial_flutter_sdk/applications.dart';
import 'package:denial_flutter_sdk/effects.dart';

import '../../core/state/reference_shell_metrics.dart';
import '../home_grid_geometry.dart';
import '../../phone/theme/phone_scheme.dart' show phoneSchemeOf;
import '../launcher_tones.dart';
import 'home_app_tile.dart';
import 'home_item_icon.dart';
import 'home_notification_dots.dart';

/// Every installed app, by name, over home: the ones taken off home too.
/// A swipe up on home pulls it up. Pulling down on its search field, or on
/// the list scrolled to its top, brings it down with the finger.
class HomeAppDrawer extends ConsumerStatefulWidget {
  const HomeAppDrawer({
    super.key,
    required this.progress,
    required this.onPull,
    required this.onRelease,
    required this.onLaunch,
    required this.onHold,
  });

  /// 0 put away, 1 open.
  final Animation<double> progress;

  /// The finger pulled it down by this many pixels (up when negative).
  final ValueChanged<double> onPull;

  /// The finger let go at this speed, in pixels a second downwards.
  final ValueChanged<double> onRelease;

  /// An app tapped or held, with its icon in global coordinates.
  final void Function(HomeGridItem app, Rect iconRect) onLaunch;
  final void Function(HomeGridItem app, Rect iconRect, Offset pointer) onHold;

  @override
  ConsumerState<HomeAppDrawer> createState() => _HomeAppDrawerState();
}

class _HomeAppDrawerState extends ConsumerState<HomeAppDrawer> {
  /// Lawnchair's all apps sheet, sampled on the emulator: rgb(36, 41, 54)
  /// ([LauncherTones.drawerSheet]) at 69 % over home, from under the status
  /// bar, with 28 dp corners. Its labels and divider are
  /// [LauncherTones.drawerSecondary].
  static const double _sheetAlpha = 0xb0 / 0xff;
  static const double _corner = 41;

  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _scroll = ScrollController();
  String _query = '';

  /// The finger pulls the drawer instead of scrolling the list.
  bool _pulling = false;
  VelocityTracker? _velocity;

  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      final query = _search.text.trim().toLowerCase();
      if (query != _query) setState(() => _query = query);
    });
    widget.progress.addStatusListener(_progressChanged);
  }

  @override
  void didUpdateWidget(covariant HomeAppDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      oldWidget.progress.removeStatusListener(_progressChanged);
      widget.progress.addStatusListener(_progressChanged);
    }
  }

  @override
  void dispose() {
    widget.progress.removeStatusListener(_progressChanged);
    _search.dispose();
    _searchFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Put away, it opens fresh next time: at the top, without a search.
  void _progressChanged(AnimationStatus status) {
    if (status != AnimationStatus.dismissed) return;
    _searchFocus.unfocus();
    _search.clear();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// Pulled down past the top of the list, the drawer follows the finger
  /// from then on.
  bool _scrolled(ScrollNotification notification) {
    if (notification is OverscrollNotification &&
        notification.overscroll < 0 &&
        notification.dragDetails != null &&
        !_pulling) {
      _pulling = true;
      widget.onPull(-notification.overscroll);
    }
    return false;
  }

  void _pointerDown(PointerDownEvent event) {
    _velocity = VelocityTracker.withKind(event.kind)
      ..addPosition(event.timeStamp, event.position);
  }

  void _pointerMove(PointerMoveEvent event) {
    _velocity?.addPosition(event.timeStamp, event.position);
    if (_pulling) widget.onPull(event.delta.dy);
  }

  void _pointerUp(PointerEvent event) {
    final velocity = _velocity?.getVelocity().pixelsPerSecond.dy ?? 0;
    _velocity = null;
    if (!_pulling) return;
    widget.onRelease(event is PointerCancelEvent ? 0 : velocity);
    // The list settles after this event: it must not fling with the pull.
    scheduleMicrotask(() => _pulling = false);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(
      homeGridControllerProvider.select(
        (value) => value.asData?.value.catalog ?? const <HomeGridItem>[],
      ),
    );
    final named = [
      for (final app in catalog)
        (app: app, name: HomeAppTile.nameOf(context, app)),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final shown = _query.isEmpty
        ? named
        : named.where((entry) => entry.name.toLowerCase().contains(_query));
    final apps = [for (final entry in shown) entry.app];
    // Lawnchair's prediction row: the four apps used last.
    final recents = ref.watch(applicationRecentsProvider);
    final suggested = _query.isNotEmpty
        ? const <HomeGridItem>[]
        : [
            for (final id in recents)
              ?catalog
                  .where(
                    (app) =>
                        app.app != null &&
                        desktopApplicationRecentId(app.app!.id) == id,
                  )
                  .firstOrNull,
          ].take(4).toList(growable: false);
    final statusInset = ReferenceShellMetrics.appStatusInset(
      MediaQuery.sizeOf(context),
    );
    final tones = LauncherTones.of(context);

    return AnimatedBuilder(
      animation: widget.progress,
      builder: (context, child) {
        final progress = widget.progress.value;
        // Put away, it neither paints nor takes touches.
        return Offstage(
          offstage: progress == 0,
          child: IgnorePointer(
            ignoring: progress < 0.5,
            // It rises from the bottom of the screen.
            child: FractionalTranslation(
              translation: Offset(0, 1 - progress),
              // Home blurs behind it, more as it rises, as the shade does.
              child: ShellBackdropBlur(
                edgeless: true,
                separateChild: true,
                strength: progress,
                borderRadius: BorderRadius.zero,
                child: child!,
              ),
            ),
          ),
        );
      },
      child: Padding(
        // Measured in Lawnchair 16 on the emulator (1 emulator px is half a
        // logical px here): the sheet from under the status bar; its handle
        // 32 x 4 dp, 16 dp down; the search pill 52 dp tall, 24.6 dp in from
        // each side, 40 dp down; the list from 50 dp down; four columns of
        // 120 dp rows, 5 logical px in from the sides.
        padding: EdgeInsets.only(top: statusInset),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(_corner),
          ),
          child: ColoredBox(
            color: tones.drawerSheet.withValues(alpha: _sheetAlpha),
            child: Column(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onVerticalDragUpdate: (details) =>
                      widget.onPull(details.primaryDelta ?? 0),
                  onVerticalDragEnd: (details) =>
                      widget.onRelease(details.primaryVelocity ?? 0),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(36, 23.5, 36, 11.5),
                    child: Column(
                      children: [
                        Container(
                          width: 47,
                          height: 6,
                          decoration: BoxDecoration(
                            color: tones.drawerHandle,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(height: 29),
                        _SearchField(controller: _search, focus: _searchFocus),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned.fill(
                        child: Listener(
                          onPointerDown: _pointerDown,
                          onPointerMove: _pointerMove,
                          onPointerUp: _pointerUp,
                          onPointerCancel: _pointerUp,
                          // The thumb follows the list's length as it lays out.
                          child: NotificationListener<ScrollMetricsNotification>(
                            onNotification: (_) {
                              setState(() {});
                              return false;
                            },
                            child: NotificationListener<ScrollNotification>(
                              onNotification: _scrolled,
                              child: CustomScrollView(
                                controller: _scroll,
                                physics: _PullLockPhysics(
                                  locked: () => _pulling,
                                  parent: const AlwaysScrollableScrollPhysics(
                                    parent: ClampingScrollPhysics(),
                                  ),
                                ),
                                slivers: [
                                  if (suggested.isNotEmpty) ...[
                                    SliverPadding(
                                      padding: const EdgeInsets.fromLTRB(
                                        10,
                                        6,
                                        10,
                                        0,
                                      ),
                                      sliver: SliverGrid(
                                        gridDelegate:
                                            const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 4,
                                              mainAxisExtent: 161,
                                            ),
                                        delegate: SliverChildBuilderDelegate(
                                          (context, index) => _DrawerTile(
                                            key: ValueKey(
                                              'suggested ${suggested[index].id}',
                                            ),
                                            app: suggested[index],
                                            iconTop: 16.25,
                                            onLaunch: widget.onLaunch,
                                            onHold: widget.onHold,
                                          ),
                                          childCount: suggested.length,
                                        ),
                                      ),
                                    ),
                                    SliverToBoxAdapter(
                                      child: SizedBox(
                                        height: 63,
                                        child: Center(
                                          child: Text(
                                            'All apps',
                                            style: TextStyle(
                                              color: tones.drawerSecondary,
                                              fontSize: 20.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                  SliverPadding(
                                    padding: const EdgeInsets.fromLTRB(
                                      5,
                                      0,
                                      5,
                                      72,
                                    ),
                                    sliver: SliverGrid(
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 4,
                                            mainAxisExtent: 175.5,
                                          ),
                                      delegate: SliverChildBuilderDelegate(
                                        (context, index) => _DrawerTile(
                                          key: ValueKey(apps[index].id),
                                          app: apps[index],
                                          iconTop: 24.25,
                                          onLaunch: widget.onLaunch,
                                          onHold: widget.onHold,
                                        ),
                                        childCount: apps.length,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Launcher3's RecyclerViewFastScroller: the thumb, and
                      // dragging it scrolls the list with a letter bubble.
                      _FastScroller(
                        controller: _scroll,
                        color: tones.accent,
                        names: [for (final entry in shown) entry.name],
                        headerExtent: suggested.isEmpty
                            ? 0
                            : 6 + (suggested.length / 4).ceil() * 161 + 63,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.focus});

  final TextEditingController controller;
  final FocusNode focus;

  /// Lawnchair's search pill, sampled: [LauncherTones.searchPill]
  /// (#2F3035), its search icon 24 dp, 16 dp in; no hint.
  @override
  Widget build(BuildContext context) {
    final tones = LauncherTones.of(context);
    return SizedBox(
      height: 76,
      child: TextField(
        controller: controller,
        focusNode: focus,
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        style: TextStyle(color: tones.searchText, fontSize: 23.4),
        cursorColor: tones.accent,
        expands: true,
        maxLines: null,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: tones.searchPill,
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 23.5, right: 18),
            child: Icon(
              Icons.search_rounded,
              color: tones.searchIcon,
              size: 35,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minHeight: 76),
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(38),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    super.key,
    required this.app,
    required this.iconTop,
    required this.onLaunch,
    required this.onHold,
  });

  final HomeGridItem app;

  /// From the cell's top to its icon's.
  final double iconTop;
  final void Function(HomeGridItem app, Rect iconRect) onLaunch;
  final void Function(HomeGridItem app, Rect iconRect, Offset pointer) onHold;

  static double get _icon => HomeTileMetrics.icon;

  /// Lawnchair's icon to label in the drawer: 19 logical px.
  static const double _labelGap = 19;

  Rect? _iconRect(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    final tile = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    return Rect.fromLTWH(
      tile.center.dx - _icon / 2,
      tile.top + iconTop,
      _icon,
      _icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: HomeAppTile.nameOf(context, app),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (_iconRect(context) case final rect?) onLaunch(app, rect);
        },
        onLongPressStart: (details) {
          if (_iconRect(context) case final rect?) {
            onHold(app, rect, details.globalPosition);
          }
        },
        child: Column(
          children: [
            SizedBox(height: iconTop),
            SizedBox.square(
              dimension: _icon,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(child: HomeItemIcon(item: app)),
                  ),
                  HomeNotificationDot(item: app, stack: _icon),
                ],
              ),
            ),
            const SizedBox(height: _labelGap),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                HomeAppTile.nameOf(context, app),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: HomeAppTile.labelStyle.copyWith(
                  color: LauncherTones.of(context).drawerSecondary,
                  shadows: const [],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The list holds still while the finger pulls the drawer.
class _PullLockPhysics extends ScrollPhysics {
  const _PullLockPhysics({required this.locked, super.parent});

  final bool Function() locked;

  @override
  _PullLockPhysics applyTo(ScrollPhysics? ancestor) =>
      _PullLockPhysics(locked: locked, parent: buildParent(ancestor));

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) =>
      locked() ? 0 : super.applyPhysicsToUserOffset(position, offset);

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) => locked() ? null : super.createBallisticSimulation(position, velocity);
}

/// Launcher3's fast scroller (RecyclerViewFastScroller, all_apps_fast_scroller
/// layout). The thumb is 7 x 52 dp at the right edge, 8 dp under the list's
/// top at its start. The touch strip is fastscroll_width (58 dp) wide and
/// reaches 24 dp past the thumb (fastscroll_thumb_touch_inset). Dragging it
/// moves the list to the same fraction and shows the first letter of the
/// apps there in a tear-drop bubble (FastScrollThumbDrawable: 62 dp tall,
/// at least 75 dp wide, text 32 dp, 13 dp end padding, 19 dp from the end,
/// in the thumb colour; fades in over 200 ms and out over 150 ms).
class _FastScroller extends StatefulWidget {
  const _FastScroller({
    required this.controller,
    required this.color,
    required this.names,
    required this.headerExtent,
  });

  final ScrollController controller;
  final Color color;
  final List<String> names;

  /// The prediction row and the "All apps" label above the alphabetical
  /// grid, in logical pixels.
  final double headerExtent;

  @override
  State<_FastScroller> createState() => _FastScrollerState();
}

class _FastScrollerState extends State<_FastScroller> {
  /// Logical pixels per dp in the drawer (468 dpi panel).
  static const double _dp = 1.4625;
  static const double _thumbWidth = 10.5;
  static const double _thumbHeight = 76;
  static const double _trackTop = 11.5;
  static const double _trackBottom = 11.5;
  static const double _rowExtent = 175.5;

  /// Where the finger grabbed the thumb, from the thumb's top.
  double? _grab;
  String _letter = '';

  double _travel(double height) =>
      height - _trackTop - _trackBottom - _thumbHeight;

  void _drag(double y, double height) {
    if (!widget.controller.hasClients) return;
    final position = widget.controller.position;
    if (!position.hasContentDimensions || position.maxScrollExtent <= 0) {
      return;
    }
    final travel = _travel(height);
    if (travel <= 0) return;
    final fraction = ((y - _grab! - _trackTop) / travel).clamp(0.0, 1.0);
    final offset = fraction * position.maxScrollExtent;
    widget.controller.jumpTo(offset);
    final names = widget.names;
    var letter = '';
    if (names.isNotEmpty) {
      final row = ((offset - widget.headerExtent) / _rowExtent).floor().clamp(
        0,
        (names.length - 1) ~/ 4,
      );
      final name = names[(row * 4).clamp(0, names.length - 1)];
      letter = name.isEmpty ? '' : name.characters.first.toUpperCase();
    }
    if (letter != _letter) {
      // AllAppsFastScrollHelper: CLOCK_TICK (EFFECT_TEXTURE_TICK) as the
      // section changes under the thumb.
      if (_letter.isNotEmpty && letter.isNotEmpty) Haptic.textureTick.play();
      setState(() => _letter = letter);
    }
  }

  void _end() => setState(() => _grab = null);

  @override
  Widget build(BuildContext context) {
    // textColorPrimaryInverse: dark text on the dark theme's light thumb.
    final inverse = phoneSchemeOf(context).surface;
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) => LayoutBuilder(
        builder: (context, constraints) {
          final position = widget.controller.hasClients
              ? widget.controller.position
              : null;
          if (position == null ||
              !position.hasContentDimensions ||
              position.maxScrollExtent <= 0) {
            return const SizedBox.shrink();
          }
          final height = constraints.maxHeight;
          final fraction = (position.pixels / position.maxScrollExtent).clamp(
            0.0,
            1.0,
          );
          final thumbTop = _trackTop + _travel(height) * fraction;
          const touchInset = 24 * _dp;
          const popupHeight = 62 * _dp;
          return Stack(
            children: [
              Positioned(
                right: 0,
                top: thumbTop,
                width: _thumbWidth,
                height: _thumbHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: widget.color,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(_thumbWidth / 2),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 19 * _dp,
                top: (thumbTop + _thumbWidth / 4 - popupHeight / 2).clamp(
                  0.0,
                  math.max(0.0, height - popupHeight),
                ),
                height: popupHeight,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _grab != null && _letter.isNotEmpty ? 1 : 0,
                    duration: Duration(milliseconds: _grab != null ? 200 : 150),
                    child: CustomPaint(
                      painter: _TearDropPainter(widget.color),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 75 * _dp),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 13 * _dp),
                          child: Center(
                            widthFactor: 1,
                            child: Text(
                              _letter,
                              style: TextStyle(
                                color: inverse,
                                fontSize: 32 * _dp,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: thumbTop - touchInset,
                width: 58 * _dp,
                height: _thumbHeight + 2 * touchInset,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  dragStartBehavior: DragStartBehavior.down,
                  onVerticalDragStart: (details) {
                    _grab = details.localPosition.dy - touchInset;
                    _drag(
                      details.localPosition.dy + thumbTop - touchInset,
                      height,
                    );
                  },
                  onVerticalDragUpdate: (details) {
                    if (_grab == null) return;
                    // Measured against the list, not the moving strip.
                    final box = context.findRenderObject()! as RenderBox;
                    _drag(box.globalToLocal(details.globalPosition).dy, height);
                  },
                  onVerticalDragEnd: (_) => _end(),
                  onVerticalDragCancel: _end,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// FastScrollThumbDrawable: a circle as tall as the bubble with its
/// bottom-right corner at a fifth of the radius, turned 45 degrees so the
/// point faces the thumb.
class _TearDropPainter extends CustomPainter {
  const _TearDropPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height / 2;
    final left = size.width - 2 * r;
    final rect = RRect.fromLTRBAndCorners(
      left,
      0,
      left + 2 * r,
      2 * r,
      topLeft: Radius.circular(r),
      topRight: Radius.circular(r),
      bottomRight: Radius.circular(r / 5),
      bottomLeft: Radius.circular(r),
    );
    canvas
      ..save()
      ..translate(left + r, r)
      ..rotate(-math.pi / 4)
      ..translate(-(left + r), -r)
      ..drawRRect(rect, Paint()..color = color)
      ..restore();
    if (left > 0) {
      canvas.drawRRect(
        RRect.fromLTRBR(0, 0, left + r, 2 * r, Radius.circular(r)),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_TearDropPainter old) => old.color != color;
}
