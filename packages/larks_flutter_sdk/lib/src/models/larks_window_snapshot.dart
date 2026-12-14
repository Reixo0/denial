import 'package:flutter/foundation.dart';

import 'larks_window.dart';

@immutable
class LarksWindowSnapshot {
  const LarksWindowSnapshot({required this.sequence, required this.windows});

  final int sequence;
  final List<LarksWindow> windows;
}
