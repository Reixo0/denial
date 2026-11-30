import 'package:denial_clock_ui/clock_face.dart';
export 'package:denial_clock_ui/clock_face.dart';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/applications.dart';

import '../launcher_profile.dart';
import 'home_app_tile.dart';
import 'home_at_a_glance.dart';

/// Any home item at its tile's size.
class HomeGridItemCard extends ConsumerWidget {
  const HomeGridItemCard({
    super.key,
    required this.item,
    this.merging = false,
    this.iconHidden = false,
  });

  final HomeGridItem item;
  final bool merging;
  final bool iconHidden;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (item.type) {
      // On an upright phone the first row is Lawnchair's At a Glance.
      HomeGridItemType.clock
          when PhoneHomeMetrics.applies(MediaQuery.sizeOf(context)) =>
        HomeAtAGlance(
          clock: ref.watch(homeClockProvider),
          dp: PhoneHomeMetrics(MediaQuery.sizeOf(context)).dp,
        ),
      HomeGridItemType.clock => HomeClockWidget(
        clock: ref.watch(homeClockProvider),
      ),
      HomeGridItemType.app || HomeGridItemType.folder => HomeAppTile(
        item: item,
        merging: merging,
        iconHidden: iconHidden,
      ),
    };
  }
}
