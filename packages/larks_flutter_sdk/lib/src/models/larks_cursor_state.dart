import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'larks_window.dart';

enum LarksCursorStateKind { hidden, named, surface }

@immutable
class LarksCursorState {
  const LarksCursorState({
    required this.epoch,
    required this.kind,
    this.shape = '',
    this.hotspot = Offset.zero,
    this.surfaceLayers = const <LarksSurfaceLayer>[],
    this.dragActive = false,
    this.dragSurfaceLayers = const <LarksSurfaceLayer>[],
  });

  final int epoch;
  final LarksCursorStateKind kind;
  final String shape;
  final Offset hotspot;
  final List<LarksSurfaceLayer> surfaceLayers;
  final bool dragActive;
  final List<LarksSurfaceLayer> dragSurfaceLayers;

  bool get hasSurfaceArtwork =>
      kind == LarksCursorStateKind.surface &&
      surfaceLayers.any((layer) => layer.textureId > 0);

  @override
  bool operator ==(Object other) {
    return other is LarksCursorState &&
        other.epoch == epoch &&
        other.kind == kind &&
        other.shape == shape &&
        other.hotspot == hotspot &&
        listEquals(other.surfaceLayers, surfaceLayers) &&
        other.dragActive == dragActive &&
        listEquals(other.dragSurfaceLayers, dragSurfaceLayers);
  }

  @override
  int get hashCode => Object.hash(
    epoch,
    kind,
    shape,
    hotspot,
    Object.hashAll(surfaceLayers),
    dragActive,
    Object.hashAll(dragSurfaceLayers),
  );
}
