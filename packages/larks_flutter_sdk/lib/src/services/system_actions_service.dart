import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../platform/larks_bridge.dart';
import '../platform/larks_bridge_provider.dart';

final systemActionsServiceProvider = Provider<SystemActionsService>((ref) {
  return SystemActionsService(ref.watch(larksBridgeProvider));
});

/// One-shot system actions triggered from the quick-settings shade.
class SystemActionsService {
  const SystemActionsService(this._bridge);

  final LarksBridge _bridge;

  void takeScreenshot() => _bridge.takeScreenshot();
}
