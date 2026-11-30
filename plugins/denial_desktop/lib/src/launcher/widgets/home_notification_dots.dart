import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/applications.dart';
import 'package:denial_flutter_sdk/state.dart';

import '../home_grid_geometry.dart';
import '../launcher_tones.dart';

/// The apps with a notification dot: Launcher3's NotificationListener keeps
/// one for every notification in the shade that is not a group summary and
/// has a title or text, by the app that posted it (here its desktop entry).
final homeNotificationDotsProvider = Provider<Set<String>>((ref) {
  final history = ref.watch(
    desktopNotificationsProvider.select((state) => state.history),
  );
  return {
    for (final record in history)
      if (record.notification case final notification
          when !notification.groupSummary &&
              notification.desktopEntry.isNotEmpty &&
              (notification.summary.isNotEmpty || notification.body.isNotEmpty))
        notification.desktopEntry.endsWith('.desktop')
            ? notification.desktopEntry
            : '${notification.desktopEntry}.desktop',
  };
});

/// Whether [item] shows a dot: an app with notifications, or a folder
/// holding one.
bool homeItemHasDot(HomeGridItem item, Set<String> dotted) {
  if (item.isFolder) {
    return item.folderApps.any((app) => homeItemHasDot(app, dotted));
  }
  final id = item.app?.id;
  return id != null && dotted.contains(id);
}

/// Launcher3's notification dot (DotRenderer) over an icon: 0.228 of the
/// icon's 65 dp box across, centred where the diagonal from the middle to
/// the top right corner meets the circle shape (0.854, 0.146 of the box),
/// with a soft shadow.
class HomeNotificationDot extends ConsumerWidget {
  const HomeNotificationDot({
    super.key,
    required this.item,
    required this.stack,
  });

  final HomeGridItem item;

  /// The side of the square Stack this sits in, centred on the icon.
  final double stack;

  /// The icon's whole box (Lawnchair's 65 dp), whose shape fills 0.92.
  static double get box => HomeTileMetrics.iconBox;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dotted = ref.watch(homeNotificationDotsProvider);
    if (!homeItemHasDot(item, dotted)) return const SizedBox.shrink();
    // Launcher3's notificationDotColor.
    final color = LauncherTones.of(context).dot;
    final size = box * 0.228;
    final offset = box * (0.854 - 0.5);
    return Positioned(
      left: stack / 2 + offset - size / 2,
      top: stack / 2 - offset - size / 2,
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0x33000000),
              blurRadius: math.max(1, size * 0.08),
              offset: Offset(0, size * 0.04),
            ),
          ],
        ),
      ),
    );
  }
}
