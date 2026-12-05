import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:denial_flutter_sdk/applications.dart';

import 'launcher_profile.dart';

/// Fixed sizes of an app or folder tile: its icon above its label.
abstract final class HomeTileMetrics {
  /// Lawnchair's 65 dp icon (iconImageSize) times home_icon_size_factor, at
  /// the phone's 1.4625 logical px per dp; its shape fills 0.92 of it
  /// (IconNormalizer.ICON_VISIBLE_AREA_FACTOR), which is what [icon] draws.
  static double get iconBox => 95 * LauncherProfile.current.iconSizeFactor;
  static double get icon => 87.5 * LauncherProfile.current.iconSizeFactor;

  /// Icon to label: 137 px between their centres on the emulator at factor
  /// 1 (Launcher3 scales the drawable padding with the icon).
  static double get labelGap => 11 * LauncherProfile.current.iconSizeFactor;

  /// Width over height of a cell on a phone.
  static const double cellAspectRatio = 0.78;

  /// Corner radius of a folder plate, and of the window that grows from or
  /// shrinks into an icon, relative to the icon's size.
  static const double iconRadiusFraction = 0.24;

  /// One line of label (Launcher3 shows a single line on home), times
  /// home_icon_label_size_factor.
  static double get labelLine => 20 * LauncherProfile.current.labelSizeFactor;

  /// Icon, gap and label: what a tile centres in its cell.
  static double get contentHeight => iconBox + labelGap + labelLine;

  /// How far down its cell a tile's content starts: centred, as Launcher3's
  /// BubbleTextView centres icon and label (cellYPaddingPx).
  static double contentTop(double cellHeight) =>
      math.max(0, (cellHeight - contentHeight) / 2);

  /// Where a tile anchored in [cell] draws its icon.
  static Rect iconRectIn(Rect cell) => Rect.fromCenter(
    center: Offset(
      cell.center.dx,
      cell.top + contentTop(cell.height) + iconBox / 2,
    ),
    width: icon,
    height: icon,
  );
}

/// Where the home grid's cells are for one layout of the pager.
///
/// Every page shares these coordinates: the grid viewport's own, with the
/// current page settled in it.
@immutable
class HomeGridGeometry {
  const HomeGridGeometry({
    required this.columns,
    required this.rows,
    required this.tileSize,
    required this.inset,
    this.orientation = HomeOrientation.portrait,
    this.gap = HomeGridLayout.gridGap,
    this.lawnchair = false,
  });

  /// The grid for a pager of [size]. Wide panels get more columns rather
  /// than larger cells; rows fill the height.
  factory HomeGridGeometry.forViewport(Size size, {required double inset}) {
    final width = size.width - inset * 2;
    final columns = HomeGridLayout.columnsForViewport(width);
    const gap = HomeGridLayout.gridGap;
    final tileWidth = (width - gap * (columns - 1)) / columns;
    // Cell content is fixed-size, so height must not follow width past its
    // cap (phone tiles never reach it and keep the tuned aspect). A short
    // panel shrinks cells until its rows fit, down to the icon and label.
    final fittingHeight =
        (size.height - gap * (HomeGridLayout.minRows - 1)) /
        HomeGridLayout.minRows;
    final tileHeight = math.max(
      HomeGridLayout.minTileHeight,
      math.min(
        math.min(
          tileWidth / HomeTileMetrics.cellAspectRatio,
          HomeGridLayout.maxTileHeight,
        ),
        fittingHeight,
      ),
    );
    return HomeGridGeometry(
      columns: columns,
      rows: HomeGridLayout.rowsForHeight(size.height, tileHeight),
      tileSize: Size(tileWidth, tileHeight),
      inset: inset,
      orientation: size.width > size.height
          ? HomeOrientation.landscape
          : HomeOrientation.portrait,
    );
  }

  /// Lawnchair's grid on an upright phone: [LauncherProfile.columns] by
  /// [LauncherProfile.rows] cells filling the workspace of [metrics] edge to
  /// edge, with no space between them (Launcher3's non-scalable grid).
  factory HomeGridGeometry.phone(PhoneHomeMetrics metrics, double width) {
    final profile = metrics.profile;
    return HomeGridGeometry(
      columns: profile.columns,
      rows: profile.rows,
      tileSize: Size(
        (width - metrics.side * 2) / profile.columns,
        metrics.workspaceHeight / profile.rows,
      ),
      inset: metrics.side,
      gap: 0,
      lawnchair: true,
    );
  }

  final int columns;
  final int rows;
  final Size tileSize;

  /// Horizontal margin between the viewport and the first column.
  final double inset;

  /// Which of its layouts the grid shows.
  final HomeOrientation orientation;
  final double gap;

  /// Lawnchair's upright phone grid ([HomeGridGeometry.phone]): the grid the
  /// saved column and row counts and the clock's full-row span follow.
  final bool lawnchair;

  int get pageSize => columns * rows;
  double get stepX => tileSize.width + gap;
  double get stepY => tileSize.height + gap;
  double get width =>
      inset * 2 + columns * tileSize.width + (columns - 1) * gap;
  double get height => rows * tileSize.height + (rows - 1) * gap;

  /// The bounds of [colSpan] x [rowSpan] cells anchored at [index], on
  /// whichever page holds it.
  Rect rectAt(int index, {int colSpan = 1, int rowSpan = 1}) {
    final local = index % pageSize;
    return Rect.fromLTWH(
      inset + (local % columns) * stepX,
      (local ~/ columns) * stepY,
      colSpan * tileSize.width + (colSpan - 1) * gap,
      rowSpan * tileSize.height + (rowSpan - 1) * gap,
    );
  }

  Rect itemRect(int index, HomeGridItem item) =>
      rectAt(index, colSpan: item.colSpan, rowSpan: item.rowSpan);

  /// The cell of [page] under [point], or null outside the grid.
  int? cellAt(Offset point, int page) {
    final column = ((point.dx - inset + gap / 2) / stepX).floor();
    final row = ((point.dy + gap / 2) / stepY).floor();
    if (column < 0 || column >= columns || row < 0 || row >= rows) {
      return null;
    }
    return page * pageSize + row * columns + column;
  }

  @override
  bool operator ==(Object other) =>
      other is HomeGridGeometry &&
      other.columns == columns &&
      other.rows == rows &&
      other.tileSize == tileSize &&
      other.inset == inset &&
      other.orientation == orientation &&
      other.gap == gap &&
      other.lawnchair == lawnchair;

  @override
  int get hashCode =>
      Object.hash(columns, rows, tileSize, inset, orientation, gap, lawnchair);
}

/// Where the dock draws its apps: below home's pages, or along their right
/// when the screen is sideways.
///
/// Its apps spread along it; with as many apps as the grid has columns,
/// each sits under a column.
@immutable
class HomeDockGeometry {
  const HomeDockGeometry({
    required this.bounds,
    required this.capacity,
    this.gap = HomeGridLayout.gridGap,
  });

  /// The dock's plate, in the coordinates its user works in.
  final Rect bounds;

  /// How many apps it takes.
  final int capacity;
  final double gap;

  static const double padding = 12;

  /// The plate's thickness across its apps.
  static double get thickness => HomeTileMetrics.icon + padding * 2;

  /// The grid columns' inset inside the plate.
  static const double inset = 10;

  /// A sideways dock runs top to bottom.
  bool get vertical => bounds.height > bounds.width;

  double get _length => (vertical ? bounds.height : bounds.width) - inset * 2;

  double _step(int count) => (_length + gap) / math.max(count, 1);

  /// Icons shrink when a short dock holds many.
  double _icon(int count) =>
      math.min(HomeTileMetrics.icon, _step(count) - gap / 2);

  /// The icon of the app at [position] of [count].
  Rect iconRect(int position, int count) {
    final along = inset - gap / 2 + _step(count) * (position + 0.5);
    return Rect.fromCenter(
      center: vertical
          ? Offset(bounds.center.dx, bounds.top + along)
          : Offset(bounds.left + along, bounds.center.dy),
      width: _icon(count),
      height: _icon(count),
    );
  }

  /// The position among [count] places that [point] falls in.
  int positionAt(Offset point, int count) {
    final along = vertical ? point.dy - bounds.top : point.dx - bounds.left;
    final place = ((along - inset + gap / 2) / _step(count)).floor();
    return place.clamp(0, math.max(count - 1, 0));
  }
}
