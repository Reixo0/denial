@Plugin()
library;

import 'package:larks_sdk/composition.dart';
import 'package:larks_flutter_sdk/surfaces.dart';
import 'package:flutter/widgets.dart';

import 'src/desktop_system_bar.dart';

export 'src/desktop_system_bar.dart'
    show
        DesktopSystemBar,
        DesktopSystemBarIndicatorSlot,
        systemBarBatteryButtonKey;

@Provides(ShellSurface)
final class TopBarPlugin implements ShellSurface {
  const TopBarPlugin();
  @override
  String get id => 'larks_top_bar.panel';
  @override
  ShellSurfaceLayer get layer => ShellSurfaceLayer.desktopControls;
  @override
  ShellSurfacePlacement? place(ShellSurfaceEnvironment environment) {
    final layout = environment.settings.layout;
    if (layout.systemBarSide == PanelEdge.hidden ||
        !environment.outputSelected(layout.systemBarOutputNames)) {
      return null;
    }
    return ShellSurfacePlacement(
      bounds: ShellSurfacePlacement.edgeBounds(
        environment.output.logicalRect,
        layout.systemBarSide ?? PanelEdge.top,
        layout.systemBarThickness,
      ),
      visible:
          !environment.locked &&
          !environment.wallpaperSelectorVisible &&
          (!environment.fullscreen ||
              environment.overview ||
              environment.desktopVisible),
    );
  }

  @override
  Widget build(BuildContext context, {required ShellSurfaceContext surface}) =>
      DesktopSystemBar(
        monitorId: surface.environment.output.monitorId,
        side:
            surface.environment.settings.layout.systemBarSide ?? PanelEdge.top,
        services: surface.services,
      );
}

@Provides(ShellWorkArea)
final class TopBarWorkArea implements ShellWorkArea {
  const TopBarWorkArea();
  @override
  ShellWorkAreaReservation? reserve(ShellLayoutSettings settings) =>
      settings.systemBarSide == PanelEdge.hidden
      ? null
      : ShellWorkAreaReservation(
          edge: settings.systemBarSide ?? PanelEdge.top,
          thickness: settings.systemBarThickness,
          outputNames: settings.systemBarOutputNames,
        );
}
