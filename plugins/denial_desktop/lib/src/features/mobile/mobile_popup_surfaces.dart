import 'dart:ui' show Offset, Rect, Size;

import 'package:denial_flutter_sdk/models.dart';

/// Where [window]'s frame lies in the mobile scene: the app in front fills
/// the area below [topInset], a dialog sits centred over it at its own size,
/// shrunk only to fit ([mobileWindowFrameRect]).
Rect? mobileWindowSceneFrame({
  required DenialWindow window,
  required Size viewSize,
  required double topInset,
}) {
  final frame = window.presentationCoordinateRect;
  if (frame.isEmpty || viewSize.isEmpty) return null;
  final placed = mobileWindowFrameRect(
    frame.size,
    Size(
      viewSize.width,
      (viewSize.height - topInset).clamp(0.0, viewSize.height),
    ),
  );
  return placed.shift(Offset(0.0, topInset));
}

/// Where a dialog's content (its client area, without a title bar) lies in
/// the mobile scene, over its app.
Rect? mobileDialogRect({
  required DenialWindow dialog,
  required Size viewSize,
  required double topInset,
}) {
  final placed = mobileWindowSceneFrame(
    window: dialog,
    viewSize: viewSize,
    topInset: topInset,
  );
  final frame = dialog.presentationCoordinateRect;
  final content = dialog.contentCoordinateRect;
  if (placed == null || content.isEmpty) return null;
  final scale = placed.width / frame.width;
  return Rect.fromLTWH(
    placed.left + (content.left - frame.left) * scale,
    placed.top + (content.top - frame.top) * scale,
    content.width * scale,
    content.height * scale,
  );
}

/// Where a positioned popup window (an X11 override-redirect menu, tooltip or
/// drop-down) lies over the app in front, in the mobile scene's coordinates.
///
/// X11 clients place these themselves in screen coordinates, beside their
/// toplevel rather than inside it, so the mobile stage, which draws only the
/// app's own surface tree, never shows them. They follow the frame of the
/// window they open from, the app or one of its [dialogs], the way the stage
/// maps it.
Rect? mobilePopupSurfaceRect({
  required DenialWindow app,
  required DenialWindow popup,
  required Size viewSize,
  required double topInset,
  List<DenialWindow> dialogs = const <DenialWindow>[],
}) {
  final geometry = popup.geometry;
  if (geometry == null) return null;
  // Another app's menus stay with that app (X11 sets WM_CLASS on them too).
  if (popup.appId.isNotEmpty && popup.appId != app.appId) return null;
  // A dialog's drop-down opens over the dialog.
  var anchor = app;
  for (final dialog in dialogs.reversed) {
    final bounds = dialog.geometry;
    if (bounds != null && bounds.inflate(4.0).contains(geometry.topLeft)) {
      anchor = dialog;
      break;
    }
  }
  final anchorGeometry = anchor.geometry;
  final frame = anchor.presentationCoordinateRect;
  final placed = mobileWindowSceneFrame(
    window: anchor,
    viewSize: viewSize,
    topInset: topInset,
  );
  if (anchorGeometry == null || placed == null) return null;
  final scale = placed.width / frame.width;
  // The popup lies in screen coordinates, the frame in the window's own: its
  // content starts at the content rect's origin, on screen at the window's
  // geometry.
  final content = anchor.contentCoordinateRect;
  final x = geometry.left - anchorGeometry.left + content.left - frame.left;
  final y = geometry.top - anchorGeometry.top + content.top - frame.top;
  return Rect.fromLTWH(
    placed.left + x * scale,
    placed.top + y * scale,
    geometry.width * scale,
    geometry.height * scale,
  );
}
