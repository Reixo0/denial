import 'package:flutter/material.dart';

import 'package:denial_flutter_sdk/applications.dart';
import 'package:denial_flutter_sdk/localization.dart';
import 'package:denial_flutter_sdk/tokens.dart';

import '../launcher_profile.dart';

/// Lawnchair's At a Glance on home's first row (BcSmartspaceView,
/// smartspace_enhanced.xml): cards of a title and a subtitle, paged, with
/// Lawnchair's dot indicator under them when there is more than one.
///
/// Cards, as Lawnchair's own provider makes them: the battery while it
/// charges or runs low (BatteryStatusProvider: "Charging" or "Battery low",
/// hidden when full), then the date. The date shows the time too, as the
/// owner had it (smartspace_show_time; ICU skeleton "HH:mm dd MMMM", which
/// English writes "21 November at 00:18").
///
/// Measured in Lawnchair 16 on the emulator, relative to the view, which is
/// centred in its cell: title 18 sp Google Sans at 20.5 dp, subtitle 14 sp
/// at 48.2 dp, dots in a 25.6 dp box at 82.7 dp; the view 108.4 dp tall;
/// text 16 dp in from the cell.
class HomeAtAGlance extends StatefulWidget {
  const HomeAtAGlance({super.key, required this.clock, required this.dp});

  final HomeClockInfo clock;

  /// Logical pixels per Android dp.
  final double dp;

  @override
  State<HomeAtAGlance> createState() => _HomeAtAGlanceState();
}

class _HomeAtAGlanceState extends State<HomeAtAGlance> {
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  List<_Card> _cards(BuildContext context) {
    final power = widget.clock.power;
    final level = power.capacity;
    final charging = power.state == 'Charging';
    final full = power.state == 'Full' || level == 100;
    final now = widget.clock.now;
    final l10n = context.l10n;
    return [
      if (level != null && !full && (charging || level <= 15))
        _Card(
          title: charging ? 'Charging' : 'Battery low',
          subtitle: '$level%',
          icon: charging ? Icons.bolt : Icons.battery_alert,
        ),
      _Card(
        title: LauncherProfile.current.glanceShowsTime
            ? '${now.day} ${localizedMonth(l10n, now.month)} at '
                  '${localizedTime(context, now)}'
            : localizedShortDate(context, now),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final dp = widget.dp;
    final cards = _cards(context);
    final page = _page.clamp(0, cards.length - 1);
    final title = TextStyle(
      fontFamily: ShellText.clockFontFamily,
      fontSize: 18 * dp,
      height: 1.25,
      color: ShellMediaColors.lightForeground,
      shadows: _shadows,
    );
    final subtitle = title.copyWith(
      fontSize: 14 * dp,
      height: 20 / 14,
      color: ShellMediaColors.lightForeground.withValues(alpha: 0.9),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final top = ((constraints.maxHeight - 108.4 * dp) / 2).clamp(
          0.0,
          double.infinity,
        );
        return Stack(
          children: [
            Positioned(
              left: 16 * dp,
              right: 0,
              top: top,
              height: 82.7 * dp,
              child: PageView.builder(
                controller: _pages,
                itemCount: cards.length,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) => _CardView(
                  card: cards[index],
                  title: title,
                  subtitle: subtitle,
                  dp: dp,
                ),
              ),
            ),
            if (cards.length > 1)
              Positioned(
                left: 16 * dp + 2 * dp,
                top: top + 82.7 * dp,
                height: 25.6 * dp,
                child: Center(
                  child: _Dots(count: cards.length, active: page, dp: dp),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Launcher3's double text shadow, as DoubleShadowTextView draws it.
  static const List<Shadow> _shadows = [
    Shadow(color: Color(0x40000000), blurRadius: 4),
    Shadow(color: Color(0x89000000), blurRadius: 1.5, offset: Offset(0, 0.7)),
  ];
}

class _Card {
  const _Card({required this.title, this.subtitle, this.icon});

  final String title;
  final String? subtitle;
  final IconData? icon;
}

class _CardView extends StatelessWidget {
  const _CardView({
    required this.card,
    required this.title,
    required this.subtitle,
    required this.dp,
  });

  final _Card card;
  final TextStyle title;
  final TextStyle subtitle;
  final double dp;

  @override
  Widget build(BuildContext context) {
    final text = card.subtitle;
    return Padding(
      padding: EdgeInsets.only(top: 20.5 * dp, right: 16 * dp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 22.6 * dp,
            child: Text(
              card.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: title,
            ),
          ),
          if (text != null) ...[
            SizedBox(height: 5 * dp),
            Row(
              children: [
                if (card.icon case final icon?) ...[
                  Icon(
                    icon,
                    size: 20 * dp,
                    color: subtitle.color,
                    shadows: subtitle.shadows,
                  ),
                  SizedBox(width: 6 * dp),
                ],
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: subtitle,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Lawnchair's smartspace PageIndicator: 6 dp dots 4 dp apart, the current
/// one twice as wide; the others at half opacity.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.active, required this.dp});

  final int count;
  final int active;
  final double dp;

  @override
  Widget build(BuildContext context) {
    final diameter = 6 * dp;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < count; index++) ...[
          if (index > 0) SizedBox(width: 4 * dp),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: index == active ? diameter * 2 : diameter,
            height: diameter,
            decoration: BoxDecoration(
              color: ShellMediaColors.lightForeground.withValues(
                alpha: index == active ? 1 : 0.5,
              ),
              borderRadius: BorderRadius.circular(diameter / 2),
            ),
          ),
        ],
      ],
    );
  }
}
