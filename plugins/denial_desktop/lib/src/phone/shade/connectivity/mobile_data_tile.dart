import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/localization.dart';
import 'package:denial_flutter_sdk/settings.dart' show shellSettingsProvider;
import 'package:denial_flutter_sdk/system_services.dart';

import '../../state/unlock_then.dart';
import '../qs_tile_icons.dart';
import '../quick_settings_dialogs.dart' show toggleMobileDataFromTile;
import '../quick_settings_tiles.dart';

class MobileDataTile extends ConsumerStatefulWidget {
  const MobileDataTile({
    super.key,
    this.onSettings,
    this.onDetails,
    this.wide = true,
  });

  /// Opens mobile data's page in Settings (a long press).
  final VoidCallback? onSettings;

  /// Opens the Internet dialog from the tile at this place (a tap on a
  /// large tile's body).
  final ValueChanged<Rect>? onDetails;

  /// A large tile (two columns) or an icon tile.
  final bool wide;
  @override
  ConsumerState<MobileDataTile> createState() => _MobileDataTileState();
}

class _MobileDataTileState extends ConsumerState<MobileDataTile> {
  bool _busy = false;
  bool _failed = false;

  @override
  Widget build(BuildContext context) {
    final state =
        ref.watch(mobileNetworkProvider).value ?? const MobileNetworkSnapshot();
    final l10n = context.l10n;
    final subtitle = _failed
        ? l10n.mobileChangeFailed
        // CellularTile: unavailable, "Airplane mode", while it is on.
        : state.airplane
        ? l10n.quickSettingsAirplane
        : state.modemPath == null
        ? l10n.mobileUnavailable
        : state.locked
        ? l10n.simLocked
        : !state.enabled
        ? l10n.commonOff
        : state.connected
        ? (state.operatorName.isEmpty
              ? l10n.mobileConnected
              : state.operatorName)
        : l10n.mobileDisconnected;
    return QuickTile(
      icon: Icons.network_cell_rounded,
      iconSvg: state.enabled && !state.airplane
          ? QsTileIcons.cellOn
          : QsTileIcons.cellOff,
      title: l10n.mobileData,
      subtitle: subtitle,
      active: state.enabled && !state.airplane,
      enabled: state.canToggle && !state.airplane && !_busy,
      busy: _busy,
      wide: widget.wide,
      onSettings: widget.onSettings,
      onDetails: widget.onDetails,
      onTap: () async {
        // Android's Internet tile asks for the unlock first when
        // EvolutionX's qstile_requires_unlocking is enabled.
        final requireUnlock = ref
            .read(shellSettingsProvider)
            .quickSettings
            .secureTilesRequireUnlock;
        final gate = ref.read(unlockThenProvider.notifier);
        if (requireUnlock && gate.locked) {
          gate.run();
          return;
        }
        // MobileDataTileUserActionInteractor: off at once, on after
        // "Turn on mobile data?".
        if (!state.enabled) {
          final box = context.findRenderObject() as RenderBox?;
          final origin = box == null || !box.hasSize
              ? Rect.zero
              : box.localToGlobal(Offset.zero) & box.size;
          await toggleMobileDataFromTile(ref, origin);
          return;
        }
        setState(() {
          _busy = true;
          _failed = false;
        });
        try {
          await ref.read(mobileNetworkServiceProvider).setEnabled(false);
        } on Object {
          if (mounted) setState(() => _failed = true);
        } finally {
          if (mounted) setState(() => _busy = false);
        }
      },
    );
  }
}
