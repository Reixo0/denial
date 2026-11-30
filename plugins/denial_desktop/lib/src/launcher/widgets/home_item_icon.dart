import 'package:flutter/widgets.dart';

import 'package:denial_flutter_sdk/applications.dart';

import '../home_grid_geometry.dart';
import '../launcher_tones.dart';
import 'launcher_icon.dart';

/// The icon of an app or folder on home, filling its parent's square.
class HomeItemIcon extends StatelessWidget {
  const HomeItemIcon({super.key, required this.item, this.rasterize = false});

  final HomeGridItem item;
  final bool rasterize;

  @override
  Widget build(BuildContext context) {
    return item.isFolder
        ? HomeFolderIcon(apps: item.folderApps)
        : LauncherIcon.of(item, rasterize: rasterize);
  }
}

/// A folder's plate, showing its first nine apps in a 3 x 3 grid.
class HomeFolderIcon extends StatelessWidget {
  const HomeFolderIcon({super.key, required this.apps});

  final List<HomeGridItem> apps;

  /// Launcher3's folder icon (ClippedFolderIconLayoutRule): the first four
  /// apps 2 x 2 on a faint circle, measured on Lawnchair 16: each 0.42 of
  /// the icon across, their centres 0.235 of it from the middle; on an
  /// opaque circle of the folder preview colour.
  static const double miniFraction = 0.42;
  static const double miniOffset = 0.235;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest.shortestSide;
        final mini = size * miniFraction;
        final center = size / 2;
        return Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: LauncherTones.of(context).folderPreview,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            for (var index = 0; index < apps.length && index < 4; index++)
              Positioned(
                left:
                    center +
                    (index.isEven ? -1 : 1) * size * miniOffset -
                    mini / 2,
                top:
                    center +
                    (index < 2 ? -1 : 1) * size * miniOffset -
                    mini / 2,
                width: mini,
                height: mini,
                child: LauncherIcon.of(apps[index]),
              ),
          ],
        );
      },
    );
  }
}

class HomeFolderPlate extends StatelessWidget {
  const HomeFolderPlate({super.key, this.child});

  final Widget? child;

  static const Color fill = Color(0x38ffffff);
  static const Color outline = Color(0x2effffff);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: outline),
          borderRadius: BorderRadius.circular(
            constraints.biggest.shortestSide *
                HomeTileMetrics.iconRadiusFraction,
          ),
        ),
        child: child,
      ),
    );
  }
}
