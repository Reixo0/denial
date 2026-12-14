import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the system Back action acts on while the shell shows a page of its
/// own over the app, such as the clipboard editor (an activity on Android).
/// It takes Back before the system's targets; the page handles its own
/// keyboard and the shade over it.
final overlayBackProvider = NotifierProvider<OverlayBack, VoidCallback?>(
  OverlayBack.new,
);

class OverlayBack extends Notifier<VoidCallback?> {
  @override
  VoidCallback? build() => null;

  void set(VoidCallback back) => state = back;

  /// Clears it only if [back] still holds it.
  void clear(VoidCallback back) {
    if (state == back) state = null;
  }
}
