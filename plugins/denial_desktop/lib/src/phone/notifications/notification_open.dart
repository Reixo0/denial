import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/applications.dart';
import 'package:denial_flutter_sdk/models.dart' show DenialWindow;
import 'package:denial_flutter_sdk/state.dart';

import '../../core/state/notification_groups.dart';
import '../../core/state/reference_shell_controller.dart';
import '../shade/shade_launch.dart';

/// Opens what a notification belongs to. Its default action asks the app
/// itself; without one, the app its desktop entry names is focused or
/// started, and the notification closes as a default action would close it.
bool openNotification(WidgetRef ref, int notificationId) {
  final notifications = ref.read(desktopNotificationsProvider.notifier);
  final notification = ref
      .read(desktopNotificationsProvider)
      .active[notificationId];
  if (notification == null) return false;
  if (notification.actions.any((action) => action.key == 'default')) {
    final ok = notifications.invokeDefaultAction(notificationId);
    unawaited(
      _focusRunningNotificationApp(
        desktopEntry: notification.desktopEntry,
        appPackage: notification.appPackage,
        repository: ref.read(desktopAppsRepositoryProvider),
        launcher: ref.read(appLauncherProvider),
        shell: ref.read(referenceShellProvider.notifier),
        windows: ref.read(referenceShellProvider).allOpenAppWindows,
      ),
    );
    return ok;
  }
  if (notification.desktopEntry.isEmpty) return false;
  unawaited(
    _openApp(
      notification.desktopEntry,
      repository: ref.read(desktopAppsRepositoryProvider),
      launcher: ref.read(appLauncherProvider),
      shell: ref.read(referenceShellProvider.notifier),
      windows: ref.read(referenceShellProvider).allOpenAppWindows,
    ),
  );
  if (notification.resident) {
    notifications.hideBanner(notificationId);
  } else {
    notifications.dismiss(notificationId);
  }
  return true;
}

/// Opens what a notification in the shade belongs to, its app growing out
/// of the row that was tapped (Android's NotificationTransitionAnimator-
/// Controller); as [openNotification] otherwise, the shade closing.
Future<void> openNotificationFromShade(WidgetRef ref, int notificationId) {
  final notifications = ref.read(desktopNotificationsProvider.notifier);
  final notification = ref
      .read(desktopNotificationsProvider)
      .active[notificationId];
  if (notification == null) return Future<void>.value();
  final hasDefault = notification.actions.any(
    (action) => action.key == 'default',
  );
  final shell = ref.read(referenceShellProvider.notifier);
  final launcher = ref.read(appLauncherProvider);
  final repository = ref.read(desktopAppsRepositoryProvider);
  return launchEntryFromShade(
    ref,
    desktopEntry: notification.desktopEntry,
    start: (requestId, running) async {
      if (hasDefault) {
        final ok = notifications.invokeDefaultAction(notificationId);
        if (running != null) {
          shell.focusWindow(running);
        } else {
          unawaited(
            _focusRunningNotificationApp(
              desktopEntry: notification.desktopEntry,
              appPackage: notification.appPackage,
              repository: repository,
              launcher: launcher,
              shell: shell,
              windows: shell.state.allOpenAppWindows,
            ),
          );
        }
        return ok;
      }
      if (notification.desktopEntry.isEmpty) return false;
      final bool started;
      if (requestId != null) {
        // A running app was brought forward by the launch itself.
        final app = running != null
            ? null
            : await repository.loadApplication(notification.desktopEntry);
        started =
            running != null ||
            (app != null &&
                await launcher.launch(app, launchRequestId: requestId));
      } else {
        await _openApp(
          notification.desktopEntry,
          repository: repository,
          launcher: launcher,
          shell: shell,
          windows: shell.state.allOpenAppWindows,
        );
        started = true;
      }
      if (notification.resident) {
        notifications.hideBanner(notificationId);
      } else {
        notifications.dismiss(notificationId);
      }
      return started;
    },
  );
}

/// Focuses or starts the app [desktopEntry] names (the media player's tap).
void openDesktopEntry(WidgetRef ref, String desktopEntry) {
  if (desktopEntry.isEmpty) return;
  unawaited(
    _openApp(
      desktopEntry,
      repository: ref.read(desktopAppsRepositoryProvider),
      launcher: ref.read(appLauncherProvider),
      shell: ref.read(referenceShellProvider.notifier),
      windows: ref.read(referenceShellProvider).allOpenAppWindows,
    ),
  );
}

/// Opens what a lock-screen tap asked for, once the session is unlocked: a
/// stacked group opens the shade with the group expanded, anything else its
/// app.
void openLockNotification(WidgetRef ref) {
  final key = ref.read(lockNotificationOpenProvider);
  if (key == null) return;
  ref.read(lockNotificationOpenProvider.notifier).clear();
  final group = ref
      .read(desktopNotificationsProvider)
      .groups
      .where((candidate) => candidate.key == key)
      .firstOrNull;
  if (group == null) return;
  if (group.stacked) {
    ref.read(expandedNotificationGroupsProvider.notifier).expand(key);
    ref.read(referenceShellProvider.notifier).openNotificationShade();
  } else {
    openNotification(ref, group.newest.notification.id);
  }
}

Future<void> _focusRunningNotificationApp({
  required String desktopEntry,
  required String appPackage,
  required DesktopAppsRepository repository,
  required AppLauncher launcher,
  required ReferenceShellController shell,
  required Iterable<DenialWindow> windows,
}) async {
  if (desktopEntry.isNotEmpty) {
    final app = await repository.loadApplication(desktopEntry);
    if (app != null) {
      final running = launcher.findOpenWindow(app, windows);
      if (running != null) {
        shell.focusWindow(running);
        return;
      }
    }
  }
  final pkg = appPackage.trim().toLowerCase();
  if (pkg.isEmpty) return;
  for (final window in windows) {
    if (!window.isUserApp) continue;
    final id = window.appId.trim().toLowerCase();
    if (id == pkg || id == 'droidloom.$pkg' || id == 'droidloom-$pkg') {
      shell.focusWindow(window);
      return;
    }
  }
}

Future<void> _openApp(
  String desktopEntry, {
  required DesktopAppsRepository repository,
  required AppLauncher launcher,
  required ReferenceShellController shell,
  required Iterable<DenialWindow> windows,
}) async {
  final app = await repository.loadApplication(desktopEntry);
  if (app == null) return;
  final running = launcher.findOpenWindow(app, windows);
  if (running != null) {
    shell.focusWindow(running);
  } else {
    await launcher.launch(app);
  }
}
