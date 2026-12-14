import 'package:larks_flutter_sdk/models.dart';

bool desktopWindowNeedsBackdropTexture({
  required LarksWindow window,
  required double shellOpacity,
  bool localContentTranslucent = false,
}) {
  if (shellOpacity <= 0.0) {
    return false;
  }

  if (window.isLocalFlutter) {
    return localContentTranslucent || shellOpacity < 1.0;
  }
  return !window.isOpaque || shellOpacity < 1.0;
}
