import 'dart:collection';

import 'package:larks_flutter_sdk/models.dart';

import 'desktop_held_layers.dart';

/// Input-routing partitions of one immutable layer-surface snapshot.
/// Each partition retains the original order, which determines stacking.
///
/// A layer held by a window (larks-pet-v1) belongs to no layer partition:
/// it is hit with its window, at its window's z, from [held].
final class DesktopInputSurfaceIndex {
  factory DesktopInputSurfaceIndex(List<LarksWindow> source) {
    final positioned = <LarksWindow>[];
    final background = <LarksWindow>[];
    final foreground = <LarksWindow>[];
    final held = <LarksWindow>[];
    for (final surface in source) {
      if (surface.geometry == null) continue;
      if (surface.isHeld) {
        held.add(surface);
        continue;
      }
      positioned.add(surface);
      switch (surface.contentKind) {
        case LarksWindowContentKind.layerShellBackground ||
            LarksWindowContentKind.layerShellBottom:
          background.add(surface);
        case LarksWindowContentKind.layerShellTop ||
            LarksWindowContentKind.layerShellOverlay:
          foreground.add(surface);
        default:
          break;
      }
    }
    return DesktopInputSurfaceIndex._(
      source,
      UnmodifiableListView(positioned),
      UnmodifiableListView(background),
      UnmodifiableListView(foreground),
      desktopHeldLayersByWindow(held),
    );
  }

  const DesktopInputSurfaceIndex._(
    this.source,
    this.positioned,
    this.background,
    this.foreground,
    this.held,
  );

  final List<LarksWindow> source;

  /// Layers placed at their own geometry, in their layer planes.
  final List<LarksWindow> positioned;
  final List<LarksWindow> background;
  final List<LarksWindow> foreground;

  /// Held layers keyed by the object id of the window that holds them.
  final Map<int, List<LarksWindow>> held;
}
