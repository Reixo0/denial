import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/larks_window.dart';
import '../state/shell_controller.dart';

/// The user-facing application windows currently known to the compositor.
///
/// Custom shell features can watch this provider without reproducing Larks's
/// filtering rules for protocol helper surfaces.
final userAppWindowsProvider = Provider<List<LarksWindow>>((ref) {
  return ref.watch(
    shellControllerProvider.select((state) => state.openAppWindows),
  );
});
