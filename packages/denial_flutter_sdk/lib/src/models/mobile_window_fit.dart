import 'dart:math' as math;
import 'dart:ui' show Offset, Rect, Size;

/// Where a phone draws a window frame of [frame] logical size in [parent].
///
/// An app that took the phone's size (in at least one dimension, which also
/// covers the moment between a rotation and its new buffer) covers the
/// parent from the top, centred. A window that kept a smaller size of its
/// own, such as a fixed-size dialog, shows at that size, centred, as Android
/// shows a dialog; one larger than the parent shrinks to fit.
Rect mobileWindowFrameRect(Size frame, Size parent) {
  if (frame.isEmpty || parent.isEmpty) return Offset.zero & parent;
  if (mobileWindowFillsParent(frame, parent)) {
    final scale = math.max(
      parent.width / frame.width,
      parent.height / frame.height,
    );
    return Rect.fromLTWH(
      (parent.width - frame.width * scale) / 2.0,
      0.0,
      frame.width * scale,
      frame.height * scale,
    );
  }
  final scale = math.min(
    1.0,
    math.min(parent.width / frame.width, parent.height / frame.height),
  );
  return Rect.fromCenter(
    center: parent.center(Offset.zero),
    width: frame.width * scale,
    height: frame.height * scale,
  );
}

/// Whether [frame] took the phone's size in at least one dimension.
bool mobileWindowFillsParent(Size frame, Size parent) =>
    (frame.width - parent.width).abs() <= 2.0 ||
    (frame.height - parent.height).abs() <= 2.0;
