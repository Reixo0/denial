import 'package:flutter/widgets.dart';

import 'larks_window.dart';

@immutable
class LarksDragIcon {
  const LarksDragIcon({
    required this.sequence,
    required this.surfaceId,
    required this.offset,
    required this.size,
    required this.layer,
  });

  final int sequence;
  final int surfaceId;
  final Offset offset;
  final Size size;
  final LarksSurfaceLayer layer;
}

@immutable
class LarksDragIconUpdate {
  const LarksDragIconUpdate({required this.sequence, required this.icon});

  final int sequence;
  final LarksDragIcon? icon;
}
