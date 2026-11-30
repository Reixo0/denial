import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:denial_flutter_sdk/rendering.dart';

/// What Launcher3's IconNormalizer finds in an icon without an adaptive
/// version: where its visible pixels are, how much of the image they
/// cover, and whether they make a circle.
@immutable
class LauncherIconShape {
  const LauncherIconShape({
    required this.bounds,
    required this.area,
    required this.round,
  });

  /// The visible pixels' bounds, as fractions of the image.
  final Rect bounds;

  /// The visible share of the image.
  final double area;

  /// Whether the visible pixels fill a circle (a disc filling [bounds]).
  final bool round;

  /// The scale that gives the icon the visible area of Android's circle
  /// icons: IconNormalizer's MAX_CIRCLE_AREA_FACTOR (380 / 576 of the
  /// box), never letting its bounds outgrow the 0.92 the circle takes.
  double get scale {
    final side = math.max(bounds.width, bounds.height);
    if (area <= 0 || side <= 0) return 1;
    return math.min(math.sqrt((380 / 576) / area), 0.92 / side);
  }

  static const _size = 48;

  /// Measures [image], drawn at [_size] square.
  static Future<LauncherIconShape?> _measure(ui.Image image) async {
    final data = await image.toByteData();
    if (data == null) return null;
    var left = _size, top = _size, right = -1, bottom = -1;
    var covered = 0.0;
    for (var y = 0; y < _size; y++) {
      for (var x = 0; x < _size; x++) {
        final alpha = data.getUint8((y * _size + x) * 4 + 3) / 255;
        covered += alpha;
        if (alpha > 0.15) {
          left = math.min(left, x);
          top = math.min(top, y);
          right = math.max(right, x);
          bottom = math.max(bottom, y);
        }
      }
    }
    if (right < left || bottom < top) return null;
    final box = Rect.fromLTRB(
      left.toDouble(),
      top.toDouble(),
      right + 1.0,
      bottom + 1.0,
    );
    // A disc filling the bounds: (nearly) opaque inside its circle, clear
    // in the corners outside it.
    var inside = 0, insideFilled = 0, corners = 0, cornersFilled = 0;
    final radius = math.min(box.width, box.height) / 2;
    for (var y = top; y <= bottom; y++) {
      for (var x = left; x <= right; x++) {
        final alpha = data.getUint8((y * _size + x) * 4 + 3) / 255;
        final distance = (Offset(x + 0.5, y + 0.5) - box.center).distance;
        if (distance < radius - 1.5) {
          inside++;
          if (alpha > 0.85) insideFilled++;
        } else if (distance > radius + 1.5) {
          corners++;
          if (alpha > 0.3) cornersFilled++;
        }
      }
    }
    final square = (box.width - box.height).abs() <= 2;
    final round =
        square &&
        inside > 0 &&
        insideFilled / inside > 0.95 &&
        (corners == 0 || cornersFilled / corners < 0.15);
    return LauncherIconShape(
      bounds: Rect.fromLTRB(
        box.left / _size,
        box.top / _size,
        box.right / _size,
        box.bottom / _size,
      ),
      area: covered / (_size * _size),
      round: round,
    );
  }
}

/// [LauncherIconShape] of the icon file at a path; null while it loads or
/// when it cannot be read.
final launcherIconShapeProvider =
    FutureProvider.family<LauncherIconShape?, String>((ref, path) async {
      try {
        final ui.Image image;
        if (path.toLowerCase().endsWith('.svg')) {
          final info = await vg.loadPicture(DesktopAppSvgLoader(path), null);
          final recorder = ui.PictureRecorder();
          final size = info.size;
          final fit =
              LauncherIconShape._size / math.max(size.width, size.height);
          Canvas(recorder)
            ..scale(fit)
            ..translate(
              (LauncherIconShape._size / fit - size.width) / 2,
              (LauncherIconShape._size / fit - size.height) / 2,
            )
            ..drawPicture(info.picture);
          info.picture.dispose();
          final picture = recorder.endRecording();
          image = await picture.toImage(
            LauncherIconShape._size,
            LauncherIconShape._size,
          );
          picture.dispose();
        } else {
          final codec = await ui.instantiateImageCodec(
            await File(path).readAsBytes(),
            targetWidth: LauncherIconShape._size,
            targetHeight: LauncherIconShape._size,
          );
          image = (await codec.getNextFrame()).image;
          codec.dispose();
        }
        try {
          return await LauncherIconShape._measure(image);
        } finally {
          image.dispose();
        }
      } on Object {
        return null;
      }
    });

/// An icon with no adaptive version drawn as Lawnchair does with "Auto-adapt
/// icons" off: as it is, scaled by IconNormalizer so it looks as big as
/// the circle icons around it. A round one fills the circle exactly, as an
/// Android icon does.
class LauncherUnwrappedIcon extends ConsumerWidget {
  const LauncherUnwrappedIcon({super.key, required this.iconPath});

  final String iconPath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shape = ref.watch(launcherIconShapeProvider(iconPath)).asData?.value;
    return LayoutBuilder(
      builder: (context, constraints) {
        final box = constraints.biggest.shortestSide;
        if (shape == null) {
          // A full square until it is measured, as most icons are close to.
          return Center(
            child: SizedBox.square(
              dimension: box * 0.807,
              child: AppIconImage(iconPath: iconPath),
            ),
          );
        }
        final side = box * shape.scale;
        final shift = (const Offset(0.5, 0.5) - shape.bounds.center) * side;
        Widget icon = SizedBox.square(
          dimension: side,
          child: AppIconImage(iconPath: iconPath),
        );
        if (shape.round) {
          // Clip the disc's soft edge to the same circle Android's icons get.
          final disc = shape.bounds.width * side;
          icon = ClipPath(
            clipper: _DiscClipper(
              Rect.fromCenter(
                center: shape.bounds.center * side,
                width: disc,
                height: disc,
              ),
            ),
            child: icon,
          );
        }
        return OverflowBox(
          minWidth: side,
          maxWidth: side,
          minHeight: side,
          maxHeight: side,
          child: Transform.translate(offset: shift, child: icon),
        );
      },
    );
  }
}

class _DiscClipper extends CustomClipper<Path> {
  const _DiscClipper(this.disc);

  final Rect disc;

  @override
  Path getClip(Size size) => Path()..addOval(disc);

  @override
  bool shouldReclip(_DiscClipper oldClipper) => oldClipper.disc != disc;
}
