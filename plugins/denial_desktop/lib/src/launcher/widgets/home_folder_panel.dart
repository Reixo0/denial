import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/applications.dart';
import 'package:denial_flutter_sdk/localization.dart';
import 'package:denial_flutter_sdk/tokens.dart';

import '../home_grid_geometry.dart';
import '../home_interactions.dart';
import '../launcher_profile.dart';
import '../launcher_tones.dart';
import 'home_app_tile.dart';
import 'home_grid_page.dart';
import 'home_item_icon.dart';

/// The open folder: a glass panel that grows out of the folder's icon over
/// the frosted home, with the folder's name above it.
///
/// Its apps launch and lift like home's. An app dragged off the panel
/// closes it and continues onto the grid.
class HomeFolderPanel extends ConsumerStatefulWidget {
  const HomeFolderPanel({super.key});

  @override
  ConsumerState<HomeFolderPanel> createState() => _HomeFolderPanelState();
}

class _HomeFolderPanelState extends ConsumerState<HomeFolderPanel>
    with SingleTickerProviderStateMixin
    implements HomeFolderLayout {
  /// Lawnchair 16's open folder, measured on the emulator (half its px):
  /// a #1D1F28 card with 28 dp corners, three columns of 121 x 138.5 cells
  /// 11.5 in from its sides and 35 down, the name centred in an 82 tall
  /// footer under them; home dimmed beneath. Launcher3 centres it on the
  /// folder icon, kept inside the workspace's page area (Folder
  /// .centerAboutIcon, getFolderBoundingBox).
  static const double _margin = 16;
  static const double _padX = 11.5;
  static const double _padTop = 35;
  static const double _gap = 0;
  static const double _maxTileWidth = 121;
  static const double _tileHeight = 138.5;
  static const double _footer = 82;
  static const double _radius = 41;
  static const Color _scrim = Color(0x73000000);

  /// Launcher3's FolderAnimationManager: 200 ms
  /// (config_materialFolderExpandDuration) on the standard interpolator,
  /// both ways.
  late final _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );
  static const Curve _curve = Cubic(0.2, 0, 0, 1);

  /// The folder name fades in after 32 ms (FOLDER_NAME_ALPHA_DURATION).
  static const double _nameDelay = 32 / 200;

  late HomeFolderController _folders;
  bool _attached = false;
  HomeOpenFolder? _shown;

  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  bool _editing = false;

  // The current layout, in this panel's coordinates.
  Rect _card = Rect.zero;
  int _columns = 3;
  Size _tile = const Size(_maxTileWidth, _tileHeight);

  @override
  void initState() {
    super.initState();
    _open.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && _folders.open.value == null) {
        setState(() => _shown = null);
      }
    });
    _nameFocus.addListener(() {
      if (!_nameFocus.hasFocus) _commitName();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final folders = HomeInteractionScope.of(context).folders;
    if (_attached && identical(folders, _folders)) return;
    if (_attached) _folders.open.removeListener(_openChanged);
    _folders = folders;
    _attached = true;
    _folders.open.addListener(_openChanged);
    _openChanged();
  }

  @override
  void dispose() {
    _folders.open.removeListener(_openChanged);
    if (identical(_folders.layout, this)) _folders.layout = null;
    _open.dispose();
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _openChanged() {
    final open = _folders.open.value;
    if (open != null) {
      _folders.layout = this;
      _editing = false;
      setState(() => _shown = open);
      _open.forward();
    } else if (_shown != null) {
      _commitName();
      if (identical(_folders.layout, this)) _folders.layout = null;
      setState(() => _editing = false);
      _open.reverse();
    }
  }

  ({int index, HomeGridItem folder})? _folderIn(List<HomeGridItem?>? slots) {
    final id = _shown?.id;
    if (id == null || slots == null) return null;
    final index = slots.indexWhere((item) => item?.id == id);
    return index < 0 ? null : (index: index, folder: slots[index]!);
  }

  void _commitName() {
    if (!_editing) return;
    _editing = false;
    final slots = ref.read(homeGridControllerProvider).asData?.value.slots;
    final found = _folderIn(slots);
    final name = _name.text.trim();
    if (found != null && name.isNotEmpty) {
      ref
          .read(homeGridControllerProvider.notifier)
          .renameFolder(found.index, name);
    }
    if (mounted) setState(() {});
  }

  void _startEditing(String name) {
    _name
      ..text = name
      ..selection = TextSelection(baseOffset: 0, extentOffset: name.length);
    setState(() => _editing = true);
    _nameFocus.requestFocus();
  }

  // HomeFolderLayout --------------------------------------------------------

  RenderBox? get _box {
    final box = context.findRenderObject();
    return box is RenderBox && box.hasSize ? box : null;
  }

  Rect _toGlobal(Rect rect) {
    final box = _box;
    return box == null ? rect : rect.shift(box.localToGlobal(Offset.zero));
  }

  Rect _localTile(int position) => Rect.fromLTWH(
    _padX + (position % _columns) * (_tile.width + _gap),
    _padTop + (position ~/ _columns) * (_tile.height + _gap),
    _tile.width,
    _tile.height,
  );

  @override
  Rect get bounds => _toGlobal(_card);

  @override
  int positionAt(Offset global) {
    final box = _box;
    final count =
        _folderIn(ref.read(homeGridControllerProvider).asData?.value.slots)
            ?.folder
            .folderApps
            .length ??
        1;
    final local =
        (box?.globalToLocal(global) ?? global) -
        _card.topLeft -
        const Offset(_padX, _padTop);
    final rows = (count / _columns).ceil();
    final column = ((local.dx + _gap / 2) / (_tile.width + _gap)).floor().clamp(
      0,
      _columns - 1,
    );
    final row = ((local.dy + _gap / 2) / (_tile.height + _gap)).floor().clamp(
      0,
      math.max(0, rows - 1),
    );
    return (row * _columns + column).clamp(0, count - 1).toInt();
  }

  @override
  Rect tileRect(int position) =>
      _toGlobal(_localTile(position).shift(_card.topLeft));

  // Building -----------------------------------------------------------------

  void _layOut(Size size, int count, Rect origin) {
    _columns = 3;
    _tile = const Size(_maxTileWidth, _tileHeight);
    final rows = math.max(1, (count / _columns).ceil());
    final width = _padX * 2 + _columns * _maxTileWidth;
    final height = _padTop + rows * _tileHeight + _footer;
    final metrics = PhoneHomeMetrics(size);
    final bounds = Rect.fromLTRB(
      _margin,
      metrics.workspaceTop,
      size.width - _margin,
      metrics.workspaceBottom - 48.5,
    );
    double fit(double start, double min, double max) =>
        max < min ? (min + max) / 2 : start.clamp(min, max);
    _card = Rect.fromLTWH(
      fit(origin.center.dx - width / 2, bounds.left, bounds.right - width),
      fit(origin.center.dy - height / 2, bounds.top, bounds.bottom - height),
      width,
      height,
    );
  }

  /// The panel [_open] of the way out of the folder's icon, as Launcher3
  /// opens a folder: the card is revealed from the icon's circle to its
  /// rounded rectangle while its colour turns from the circle's to its own;
  /// the apps grow from the previews' size, the four previewed ones from
  /// their places in the icon; the names fade in.
  Widget _opening(
    BuildContext context,
    HomeOpenFolder shown,
    ({int index, HomeGridItem folder}) found,
    String name,
  ) {
    final raw = _open.value;
    final t = _curve.transform(raw);
    final box = _box;
    final circle = box == null
        ? shown.origin
        : shown.origin.shift(-box.localToGlobal(Offset.zero));
    final tones = LauncherTones.of(context);
    final apps = found.folder.folderApps;
    // The contents' scale and where their top left corner (the card's) is:
    // the first preview spot's corner at the start.
    const pad = Offset(_padX, _padTop);
    final startScale =
        circle.width * HomeFolderIcon.miniFraction / HomeTileMetrics.icon;
    final scale = lerpDouble(startScale, 1, t)!;
    final origin = Offset.lerp(
      circle.topLeft - pad * startScale,
      _card.topLeft,
      t,
    )!;
    final reveal = RRect.fromRectAndRadius(
      Rect.lerp(circle, _card, t)!,
      Radius.circular(lerpDouble(circle.shortestSide / 2, _radius, t)!),
    );
    Matrix4 placed(Offset shift) => Matrix4.identity()
      ..translateByDouble(origin.dx + shift.dx, origin.dy + shift.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
    // Where a previewed app's icon starts: its spot in the folder's icon.
    Offset previewShift(int position) {
      if (position >= 4 || t >= 1) return Offset.zero;
      final mini = circle.width * HomeFolderIcon.miniOffset;
      final spot =
          circle.center +
          Offset(position.isEven ? -mini : mini, position < 2 ? -mini : mini);
      final icon = HomeTileMetrics.iconRectIn(_localTile(position)).center;
      final start = circle.topLeft - pad * startScale + icon * startScale;
      return (spot - start) * (1 - t);
    }

    final nameFade = _curve.transform(
      ((raw - _nameDelay) / (1 - _nameDelay)).clamp(0.0, 1.0),
    );
    return Positioned.fill(
      child: ClipRRect(
        clipper: _RevealClipper(reveal),
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            Positioned.fromRect(
              rect: reveal.outerRect,
              child: ClipRRect(
                borderRadius: BorderRadius.all(reveal.tlRadius),
                child: ColoredBox(
                  color: Color.lerp(
                    tones.folderPreview,
                    tones.folderBackground,
                    t,
                  )!,
                ),
              ),
            ),
            Transform(
              transform: placed(Offset.zero),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: _padX,
                    width: _card.width - _padX * 2,
                    top: _card.height - _footer,
                    height: _footer,
                    child: Opacity(
                      opacity: nameFade,
                      child: Center(
                        child: _editing
                            ? _NameField(
                                controller: _name,
                                focusNode: _nameFocus,
                              )
                            : GestureDetector(
                                onTap: () => _startEditing(name),
                                child: Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: _NameField.style.copyWith(
                                    color: LauncherTones.of(context)
                                        .folderTitle,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (var position = 0; position < apps.length; position++)
              Transform(
                transform: placed(previewShift(position)),
                child: HomeLabelFade(
                  opacity: t,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      HomeSlidingTile(
                        key: ValueKey(apps[position].id),
                        rect: _localTile(position),
                        item: apps[position],
                        index: found.index,
                        inFolder: true,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    final slots = ref.watch(
      homeGridControllerProvider.select((value) => value.asData?.value.slots),
    );
    final found = _folderIn(slots);
    if (shown == null || found == null) {
      if (shown != null && _folders.open.value?.id == shown.id) {
        // The folder dissolved under the panel.
        WidgetsBinding.instance.addPostFrameCallback((_) => _folders.close());
      }
      return const SizedBox.shrink();
    }
    final folder = found.folder;
    final apps = folder.folderApps;
    // Closing, the panel lets home take touches at once.
    return IgnorePointer(
      ignoring: _folders.open.value == null,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _layOut(constraints.biggest, apps.length, shown.origin);
          final name = folder.folderName ?? '';
          return Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _folders.close,
                child: FadeTransition(
                  opacity: _open,
                  child: const ColoredBox(color: _scrim),
                ),
              ),
              // A tap between the apps stays on the panel, not the scrim.
              if (_folders.open.value != null)
                Positioned.fromRect(rect: _card, child: const AbsorbPointer()),
              AnimatedBuilder(
                animation: _open,
                builder: (context, _) => _opening(context, shown, found, name),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RevealClipper extends CustomClipper<RRect> {
  const _RevealClipper(this.reveal);

  final RRect reveal;

  @override
  RRect getClip(Size size) => reveal;

  @override
  bool shouldReclip(_RevealClipper oldClipper) => oldClipper.reveal != reveal;
}

class _NameField extends StatelessWidget {
  const _NameField({required this.controller, required this.focusNode});

  final TextEditingController controller;
  final FocusNode focusNode;

  /// Lawnchair's folder name: 16 sp, regular, in [LauncherTones.folderTitle].
  static const TextStyle style = TextStyle(
    fontSize: 23.4,
    height: 1.15,
    letterSpacing: 0,
  );

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        hint: context.l10n.homeFolderRename,
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          textAlign: TextAlign.center,
          maxLength: 40,
          maxLines: 1,
          style: style.copyWith(color: LauncherTones.of(context).folderTitle),
          cursorColor: ShellMediaColors.lightForeground,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration.collapsed(hintText: null)
              .copyWith(counterText: ''),
          onSubmitted: (_) => focusNode.unfocus(),
        ),
      ),
    );
  }
}
