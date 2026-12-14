import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'larks_bridge.dart';

/// The connected platform client, independent of any window/UI controller.
final larksBridgeProvider = Provider<LarksBridge>((ref) {
  final bridge = LarksBridge();
  ref.onDispose(bridge.dispose);
  return bridge;
});
