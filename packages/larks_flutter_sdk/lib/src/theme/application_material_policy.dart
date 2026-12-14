import 'glass_configuration.dart';

/// Choose a material by purpose, never by a desired translucency or color.
enum LarksMaterialRole {
  window,
  content,
  card,
  sidebar,
  toolbar,
  dialog,
  popover,
}

/// Client-side backdrop filtering. Where the client remains translucent,
/// Larks separately supplies desktop pixels during final window composition.
enum LarksMaterialBackdrop { none, content }

/// Pure policy shared by Flutter presentation and non-rendering validation.
class LarksMaterialPolicy {
  const LarksMaterialPolicy._(this.backdrop, this.opacity);

  /// Nonzero coverage keeps floating shadows from becoming isolated patches
  /// of compositor glass at a zero cutoff. This applies only to the window.
  static const minimumWindowOpacity = 3 / 255;

  factory LarksMaterialPolicy.resolve({
    required LarksMaterialRole role,
    required ShellTransparencyMode transparency,
    required double windowOpacity,
    required double appPanelOpacity,
  }) {
    if (transparency == ShellTransparencyMode.off ||
        (role != LarksMaterialRole.window &&
            role != LarksMaterialRole.sidebar &&
            role != LarksMaterialRole.toolbar)) {
      return const LarksMaterialPolicy._(LarksMaterialBackdrop.none, 1);
    }
    final requestedOpacity = role == LarksMaterialRole.window
        ? windowOpacity
        : appPanelOpacity;
    final opacity = requestedOpacity.isFinite
        ? requestedOpacity.clamp(0.0, 1.0).toDouble()
        : 1.0;
    if (role == LarksMaterialRole.window) {
      // Desktop sampling belongs to the compositor, not a second client-side
      // backdrop filter covering the whole application.
      return LarksMaterialPolicy._(
        LarksMaterialBackdrop.none,
        opacity.clamp(minimumWindowOpacity, 1.0).toDouble(),
      );
    }
    if (opacity == 1) {
      return const LarksMaterialPolicy._(LarksMaterialBackdrop.none, 1);
    }
    return LarksMaterialPolicy._(LarksMaterialBackdrop.content, opacity);
  }

  final LarksMaterialBackdrop backdrop;
  final double opacity;
}
