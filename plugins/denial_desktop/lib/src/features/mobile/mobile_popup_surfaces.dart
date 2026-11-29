import 'dart:ui' show Rect, Size;

import 'package:denial_flutter_sdk/models.dart';

/// Where a positioned popup window (an X11 override-redirect menu, tooltip or
/// drop-down) lies over the app in front, in the mobile scene's coordinates.
///
/// X11 clients place these themselves in screen coordinates, beside their
/// toplevel rather than inside it, so the mobile stage, which draws only the
/// app's own surface tree, never shows them. They follow the app's frame the
/// way the stage maps it ([mobileWindowFrameRect]) below [topInset].
Rect? mobilePopupSurfaceRect({
  required DenialWindow app,
  required DenialWindow popup,
  required Size viewSize,
  required double topInset,
}) {
  final geometry = popup.geometry;
  final appGeometry = app.geometry;
  final frame = app.presentationCoordinateRect;
  if (geometry == null ||
      appGeometry == null ||
      frame.isEmpty ||
      viewSize.isEmpty) {
    return null;
  }
  // Another app's menus stay with that app (X11 sets WM_CLASS on them too).
  if (popup.appId.isNotEmpty && popup.appId != app.appId) return null;
  final placed = mobileWindowFrameRect(
    frame.size,
    Size(
      viewSize.width,
      (viewSize.height - topInset).clamp(0.0, viewSize.height),
    ),
  );
  final scale = placed.width / frame.width;
  final left = placed.left;
  // The popup lies in screen coordinates, the app's frame in the window's
  // own: its content starts at the content rect's origin, on screen at the
  // app's geometry.
  final content = app.contentCoordinateRect;
  final x = geometry.left - appGeometry.left + content.left - frame.left;
  final y = geometry.top - appGeometry.top + content.top - frame.top;
  return Rect.fromLTWH(
    left + x * scale,
    topInset + placed.top + y * scale,
    geometry.width * scale,
    geometry.height * scale,
  );
}
