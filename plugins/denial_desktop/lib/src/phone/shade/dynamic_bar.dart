import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/models.dart';
import 'package:denial_flutter_sdk/settings.dart';
import 'package:denial_flutter_sdk/state.dart';
import 'package:denial_flutter_sdk/system_services.dart';
import 'package:denial_flutter_sdk/tokens.dart' show ShellText;

import '../../core/state/flashlight.dart';
import '../../core/state/reference_shell_controller.dart';
import '../notifications/notification_media.dart'
    show
        NotificationAppIcon,
        NotificationIconRequest,
        NotificationSmallIcon,
        notificationIconPathProvider;
import 'dynamic_bar_colors.dart';

// EvolutionX's Dynamic Bar (frameworks_base cnb, SystemUI axdynamicbar):
// events from the system and from notifications, ranked by priority, shown
// one at a time as a chip on the status bar's start side after the clock
// (where AOSP's ongoing-activity chips go). Swiping the chip sideways
// cycles the events. Stage 1 of Denial's port: the events Denial has a
// source for (media, charging, ringer, Bluetooth, torch, notifications)
// and the collapsed chip; the expanded panel, the lock screen chip and the
// remaining events come later.

/// One Dynamic Bar event (IslandEvent), with what its chip shows.
class DynamicBarEvent {
  const DynamicBarEvent({
    required this.id,
    required this.type,
    required this.priority,
    this.accent = dynamicBarBlue,
    this.icon,
    this.text = '',
    this.owner = '',
    this.media,
    this.notification,
    this.plainText = false,
    this.label = '',
    this.detail = '',
  });

  final String id;
  final DynamicBarEventType type;
  final int priority;

  /// The event's colour (EventStyle.accent).
  final Color accent;
  final IconData? icon;
  final String text;

  /// The desktop entry of the app the event belongs to.
  final String owner;
  final MprisPlaybackState? media;
  final DesktopNotification? notification;

  /// labelSmall instead of labelSmallEmphasized (Bluetooth with battery).
  final bool plainText;

  /// The lock screen chip's own text (KeyguardPrimaryText) and the dimmer
  /// text after it (secondaryTextFor), where they differ from [text].
  final String label;
  final String detail;
}

class DynamicBarState {
  const DynamicBarState({
    this.events = const [],
    this.pinned = 0,
    this.alert,
    this.locked = false,
    this.expanded = false,
    this.keyguardExpanded = false,
  });

  /// Highest priority first.
  final List<DynamicBarEvent> events;
  final int pinned;

  /// The new notification's alert (chip and card), for 4.5 s.
  final DesktopNotification? alert;
  final bool locked;

  /// The expanded panel is open (the chip was tapped).
  final bool expanded;

  /// The lock screen chip's card is open (AxDynamicBarKeyguardExpansion).
  final bool keyguardExpanded;

  /// What the lock screen chip shows (AxDynamicBarKeyguardChip): the top
  /// event, but with the music pill off (ax_dynamic_bar_keyguard_music_pill,
  /// 0 and no setting in Evolver) media gives way to the first other event.
  DynamicBarEvent? get keyguardEvent {
    final first = top;
    if (first == null || first.type != DynamicBarEventType.media) return first;
    return events
        .where((event) => event.type != DynamicBarEventType.media)
        .firstOrNull;
  }

  /// What the expanded panel lists: the events other than notifications,
  /// the one on the chip first (ExpandedIslandContent).
  List<DynamicBarEvent> get panel {
    final base = [
      for (final event in events)
        if (event.type != DynamicBarEventType.notification) event,
    ];
    final first = top;
    if (first == null || first.type == DynamicBarEventType.notification) {
      return base;
    }
    return [first, ...base.where((event) => event.id != first.id)];
  }

  DynamicBarState copyWith({int? pinned, bool? expanded}) => DynamicBarState(
    events: events,
    pinned: pinned ?? this.pinned,
    alert: alert,
    locked: locked,
    expanded: expanded ?? this.expanded,
    keyguardExpanded: keyguardExpanded,
  );

  DynamicBarEvent? get top =>
      events.isEmpty ? null : events[pinned.clamp(0, events.length - 1)];

  /// The chip's badge counts events other than notifications.
  int get count => events.where((event) => event.notification == null).length;
}

final dynamicBarProvider =
    NotifierProvider<DynamicBarController, DynamicBarState>(
      DynamicBarController.new,
    );

class DynamicBarController extends Notifier<DynamicBarState> {
  // IslandEvent priorities and EventBehavior.autoDismissMs.
  static const int _torch = 97;
  static const int _freshNotification = 75;
  static const int _staleNotification = 15;
  static const int _mediaPlaying = 70;
  static const int _mediaPaused = 20;
  static const int _bluetooth = 60;
  static const int _charging = 50;
  static const int _ringer = 40;
  static const int _promoted = 72;

  /// Settings arrive from disk just after the shell starts; a ringer
  /// "change" then is the saved mode loading, not the user.
  final DateTime _started = DateTime.now();
  static const Duration _chargingFor = Duration(milliseconds: 3000);
  static const Duration _ringerFor = Duration(milliseconds: 2500);
  static const Duration _notificationDecay = Duration(milliseconds: 5000);
  static const Duration _alertFor = Duration(milliseconds: 4500);

  /// Charging and ringer events, shown for a while.
  final Map<String, (DynamicBarEvent, Timer)> _timed = {};

  /// Devices that connected while the shell watched, newest last.
  final List<String> _newDevices = [];

  /// Notifications that became events, with when they last alerted.
  final Map<int, DateTime> _notified = {};
  Timer? _decay;
  Timer? _alertTimer;
  DesktopNotification? _alert;

  /// A finger is on the alert card: it stays.
  bool _alertHeld = false;
  bool _expanded = false;
  bool _keyguardExpanded = false;

  /// The charging event's time ran out while the panel showed it.
  bool _chargingPending = false;

  /// Events swiped away; each stays away until its source drops it.
  final Set<String> _dismissed = {};
  Timer? _emptyPanel;

  /// What the chip showed last (state cannot be read while building).
  DynamicBarState _last = const DynamicBarState();

  @override
  DynamicBarState build() {
    ref.onDispose(() {
      for (final (_, timer) in _timed.values) {
        timer.cancel();
      }
      _decay?.cancel();
      _alertTimer?.cancel();
      _emptyPanel?.cancel();
    });
    // The shade opening closes the panel.
    ref.listen(referenceShellProvider.select((s) => s.quickSettingsEngaged), (
      _,
      engaged,
    ) {
      if (!engaged) return;
      collapse();
      _clearAlert();
    });
    ref.listen(
      shellSettingsProvider.select((s) => s.statusBar),
      (_, _) => _update(),
    );
    ref.listen(mediaPlaybackProvider, (_, _) => _update());
    ref.listen(flashlightProvider.select((s) => s.on), (_, _) => _update());
    ref.listen(
      referenceShellProvider.select((s) => s.lockLayerVisible),
      (_, _) => _update(),
    );
    ref.listen(batteryProvider, (previous, next) {
      if (previous != null && !previous.charging && next.charging) {
        _show(
          DynamicBarEvent(
            id: 'charging',
            type: DynamicBarEventType.charging,
            priority: _charging,
            accent: dynamicBarGreen,
            icon: Icons.battery_charging_full,
            text: '${next.capacity ?? 0}%',
          ),
          _chargingFor,
        );
      }
      if (previous?.charging == true && !next.charging) {
        _drop('charging');
      }
    });
    ref.listen(shellSettingsProvider.select((s) => s.sound.ringerMode), (
      previous,
      next,
    ) {
      if (previous == null || previous == next) return;
      if (DateTime.now().difference(_started) < const Duration(seconds: 5)) {
        return;
      }
      final (icon, label, tone) = switch (next) {
        PhoneRingerMode.silent => (Icons.volume_off, 'Silent', dynamicBarRed),
        PhoneRingerMode.vibrate => (
          Icons.vibration,
          'Vibrate',
          dynamicBarOrange,
        ),
        PhoneRingerMode.normal => (Icons.volume_up, 'Ring', dynamicBarBlue),
      };
      _show(
        DynamicBarEvent(
          id: 'ringer_mode',
          type: DynamicBarEventType.ringer,
          priority: _ringer,
          accent: tone,
          icon: icon,
          text: label,
        ),
        _ringerFor,
      );
    });
    ref.listen(bluetoothProvider, (previous, next) {
      final connected = {
        for (final device in next.devices)
          if (device.connected) device.address,
      };
      _newDevices.removeWhere((address) => !connected.contains(address));
      if (previous != null) {
        final before = {
          for (final device in previous.devices)
            if (device.connected) device.address,
        };
        for (final address in connected.difference(before)) {
          _newDevices
            ..remove(address)
            ..add(address);
        }
      }
      _update();
    });
    ref.listen(desktopNotificationsProvider, (previous, next) {
      _notified.removeWhere((id, _) => !next.active.containsKey(id));
      if (_alert case final alert? when !next.active.containsKey(alert.id)) {
        _clearAlert();
      }
      if (previous != null) {
        for (final notification in next.active.values) {
          if (identical(previous.active[notification.id], notification) ||
              !notification.alert ||
              !_eligible(notification)) {
            continue;
          }
          _notified[notification.id] = DateTime.now();
          _raiseAlert(notification, next);
        }
      }
      _update();
    });
    return _compute();
  }

  /// NotificationIslandManager: which notifications become events.
  bool _eligible(DesktopNotification notification) {
    // Ongoing ones (downloads among them) are never notification events.
    if (notification.resident ||
        !notification.clearable ||
        notification.groupSummary) {
      return false;
    }
    if (notification.urgency == DesktopNotificationUrgency.low) return false;
    final category = notification.category;
    if (category == 'transport') return false;
    if (category == 'service' && !notification.hasProgress) return false;
    // Calls and alarms are events of their own (later).
    if (notification.call || category == 'alarm') return false;
    final media = ref.read(mediaPlaybackProvider).value;
    if (media != null &&
        media.available &&
        media.desktopEntry.isNotEmpty &&
        media.desktopEntry == notification.desktopEntry) {
      return false;
    }
    return true;
  }

  /// showNotificationAlert: the compact chip for a new notification, unless
  /// Do not disturb or the silent ringer holds it back.
  void _raiseAlert(
    DesktopNotification notification,
    DesktopNotificationsState notifications,
  ) {
    final settings = ref.read(shellSettingsProvider);
    final bar = settings.statusBar;
    if (!bar.dynamicBar ||
        !bar.dynamicBarShows(DynamicBarEventType.notification)) {
      return;
    }
    if (ref.read(referenceShellProvider).lockLayerVisible) return;
    if (notifications.doNotDisturb ||
        settings.sound.ringerMode == PhoneRingerMode.silent) {
      return;
    }
    _alertTimer?.cancel();
    _alert = notification;
    if (!notification.hasProgress && !_alertHeld) {
      _alertTimer = Timer(_alertFor, _clearAlert);
    }
  }

  /// The alert card is touched (true) or let go: it stays while touched and
  /// times out afresh after.
  void holdAlert(bool held) {
    _alertHeld = held;
    _alertTimer?.cancel();
    _alertTimer = null;
    final alert = _alert;
    if (!held && alert != null && !alert.hasProgress) {
      _alertTimer = Timer(_alertFor, _clearAlert);
    }
  }

  /// The alert card was swiped away or acted on.
  void dismissAlert() => _clearAlert();

  /// A tap on the chip: the panel, when there is anything to list.
  void expand() {
    if (_last.locked || _last.panel.isEmpty) return;
    _expanded = true;
    _update();
  }

  /// A tap on the lock screen chip opens or closes its card.
  void toggleKeyguard() {
    if (_keyguardExpanded) {
      collapseKeyguard();
      return;
    }
    if (!_last.locked || _last.keyguardEvent == null) return;
    _keyguardExpanded = true;
    _update();
  }

  void collapseKeyguard() {
    if (!_keyguardExpanded) return;
    _keyguardExpanded = false;
    _update();
  }

  void collapse() {
    if (!_expanded) return;
    _expanded = false;
    _emptyPanel?.cancel();
    if (_chargingPending) {
      _chargingPending = false;
      _drop('charging');
      return;
    }
    _update();
  }

  /// A card swiped away: the flashlight goes off; any other event stays
  /// hidden until its source drops it (EventBehavior.suppressOnDismiss).
  void dismiss(DynamicBarEvent event) {
    if (event.type == DynamicBarEventType.torch) {
      unawaited(ref.read(flashlightProvider.notifier).toggle());
      return;
    }
    _timed.remove(event.id)?.$2.cancel();
    _dismissed.add(event.id);
    _update();
  }

  void _clearAlert() {
    _alertTimer?.cancel();
    _alertTimer = null;
    if (_alert == null) return;
    _alert = null;
    _update();
  }

  void _show(DynamicBarEvent event, Duration duration) {
    _timed.remove(event.id)?.$2.cancel();
    _timed[event.id] = (event, Timer(duration, () => _drop(event.id)));
    _update();
  }

  void _drop(String id) {
    // Open cards do not time out while they are read.
    if (_expanded && id == 'charging' && _timed.containsKey(id)) {
      _chargingPending = true;
      return;
    }
    final removed = _timed.remove(id);
    if (removed == null) return;
    removed.$2.cancel();
    _update();
  }

  /// Swipes: the next or the previous event.
  void cycle(int step) {
    final events = _last.events;
    if (events.length <= 1) return;
    state = _last = _last.copyWith(
      pinned: (_last.pinned + step) % events.length,
    );
  }

  void _update() {
    state = _last = _compute();
  }

  DynamicBarState _compute() {
    final settings = ref.read(shellSettingsProvider).statusBar;
    final shell = ref.read(referenceShellProvider);
    final locked = shell.lockLayerVisible;
    if (!settings.dynamicBar) {
      _decay?.cancel();
      _expanded = false;
      _keyguardExpanded = false;
      return _last = DynamicBarState(locked: locked);
    }
    final now = DateTime.now();
    final events = <DynamicBarEvent>[..._timed.values.map((entry) => entry.$1)];

    final media = ref.read(mediaPlaybackProvider).value;
    if (media != null &&
        media.available &&
        media.title.isNotEmpty &&
        media.status != MprisPlaybackStatus.stopped) {
      final artist = media.artistLabel;
      events.add(
        DynamicBarEvent(
          id: 'media',
          type: DynamicBarEventType.media,
          priority: media.playing ? _mediaPlaying : _mediaPaused,
          icon: Icons.music_note,
          text: artist.isEmpty ? media.title : '${media.title} - $artist',
          owner: media.desktopEntry,
          media: media,
        ),
      );
    }

    if (ref.read(flashlightProvider).on) {
      events.add(
        const DynamicBarEvent(
          id: 'torch',
          type: DynamicBarEventType.torch,
          priority: _torch,
          accent: dynamicBarYellow,
          icon: Icons.flashlight_on,
          text: 'ON',
        ),
      );
    }

    if (_newDevices.isNotEmpty) {
      final address = _newDevices.last;
      final device = ref
          .read(bluetoothProvider)
          .devices
          .where((device) => device.address == address)
          .firstOrNull;
      if (device != null) {
        final name = device.name.isEmpty ? device.address : device.name;
        final battery = device.battery;
        events.add(
          DynamicBarEvent(
            id: 'bluetooth',
            type: DynamicBarEventType.bluetooth,
            priority: _bluetooth,
            icon: Icons.bluetooth,
            text: battery == null
                ? _take(name, 12)
                : '${_take(name, 8)} $battery%',
            plainText: battery != null,
            label: _take(name, 12),
            detail: battery == null ? '' : '$battery%',
          ),
        );
      }
    }

    final active = ref.read(desktopNotificationsProvider).active;
    // NotificationIslandManager: an ongoing notification with progress (a
    // download, an upload) is a promoted ongoing event while it lasts.
    for (final notification in active.values) {
      if (!notification.hasProgress ||
          (notification.clearable && !notification.resident) ||
          notification.groupSummary) {
        continue;
      }
      final base = notification.summary.isNotEmpty
          ? notification.summary
          : notification.appName;
      final percent = '${notification.progress.clamp(0, 100)}%';
      final body = notification.body.trim();
      events.add(
        DynamicBarEvent(
          id: 'promoted_${notification.id}',
          type: DynamicBarEventType.promoted,
          priority: _promoted,
          text: base.isEmpty ? percent : '$base \u00b7 $percent',
          label: base,
          detail:
              body.isEmpty ||
                  body.toLowerCase() == base.toLowerCase() ||
                  body.toLowerCase() == notification.appName.toLowerCase()
              ? ''
              : _take(body, 20),
          owner: notification.desktopEntry,
          notification: notification,
        ),
      );
    }
    DateTime? nextDecay;
    for (final MapEntry(key: id, value: at) in _notified.entries) {
      final notification = active[id];
      if (notification == null) continue;
      final fresh = now.difference(at) < _notificationDecay;
      if (fresh) {
        final decay = at.add(_notificationDecay);
        if (nextDecay == null || decay.isBefore(nextDecay)) nextDecay = decay;
      }
      events.add(
        DynamicBarEvent(
          id: 'notification_$id',
          type: DynamicBarEventType.notification,
          priority: fresh ? _freshNotification : _staleNotification,
          icon: Icons.notifications,
          text: notification.summary,
          owner: notification.desktopEntry,
          notification: notification,
        ),
      );
    }
    _decay?.cancel();
    _decay = nextDecay == null
        ? null
        : Timer(nextDecay.difference(now), _update);

    _dismissed.retainWhere((id) => events.any((event) => event.id == id));
    events.removeWhere((event) => _dismissed.contains(event.id));

    final shown =
        events
            .where(
              (event) =>
                  settings.dynamicBarShows(event.type) &&
                  !(locked &&
                      (event.type == DynamicBarEventType.notification ||
                          event.type == DynamicBarEventType.charging)),
            )
            .toList()
          ..sort((a, b) => b.priority.compareTo(a.priority));

    // AxDynamicBarInteractor: a new event takes the chip; otherwise the
    // shown one stays where it went.
    final before = _last;
    final oldIds = {for (final event in before.events) event.id};
    final pinnedId = before.top?.id;
    var pinned = shown.indexWhere((event) => !oldIds.contains(event.id));
    if (pinned < 0) {
      pinned = pinnedId == null
          ? 0
          : shown.indexWhere((event) => event.id == pinnedId);
    }
    if (pinned < 0) pinned = 0;
    if (locked) _expanded = false;
    var next = DynamicBarState(
      events: shown,
      pinned: pinned,
      alert: _alert,
      locked: locked,
      expanded: _expanded,
    );
    if (!locked || next.keyguardEvent == null) _keyguardExpanded = false;
    next = DynamicBarState(
      events: shown,
      pinned: pinned,
      alert: _alert,
      locked: locked,
      expanded: _expanded,
      keyguardExpanded: _keyguardExpanded,
    );
    // Nothing left to list: the panel closes a moment later.
    _emptyPanel?.cancel();
    if (_expanded && next.panel.isEmpty) {
      _emptyPanel = Timer(const Duration(milliseconds: 200), collapse);
    }
    return _last = next;
  }

  static String _take(String text, int count) =>
      text.characters.take(count).toString();
}

/// The collapsed chip (AxDynamicBarChip), for the status bar's start side.
class StatusDynamicBar extends ConsumerStatefulWidget {
  const StatusDynamicBar({super.key, required this.dp, this.gap = 0});

  final double dp;

  /// Space before the chip (ongoing_activity_chip_margin_start when
  /// something stands before it).
  final double gap;

  @override
  ConsumerState<StatusDynamicBar> createState() => _StatusDynamicBarState();
}

class _StatusDynamicBarState extends ConsumerState<StatusDynamicBar> {
  /// The media progress moves on its own: redraw while it plays.
  Timer? _tick;
  double _dragX = 0;

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dynamicBarProvider);
    final alert = state.alert;
    final event = state.top;
    // AxDynamicBarInteractor.onPanelExpandedChanged: the shade hides the
    // chip while it is open.
    final shade = ref.watch(
      referenceShellProvider.select((s) => s.quickSettingsEngaged),
    );
    final visible = !state.locked && !shade && (alert != null || event != null);
    final dp = widget.dp;
    Widget chip = const SizedBox.shrink(key: ValueKey('none'));
    if (visible) {
      chip = _DynamicChip(
        key: ValueKey(alert == null ? event!.id : 'alert:${alert.id}'),
        event: alert == null ? event : null,
        alert: alert,
        count: state.count,
        dp: dp,
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // A tap opens the panel, or closes it when open.
      onTap: visible
          ? () {
              final controller = ref.read(dynamicBarProvider.notifier);
              if (state.expanded) {
                controller.collapse();
              } else {
                controller.expand();
              }
            }
          : null,
      onHorizontalDragStart: (_) => _dragX = 0,
      onHorizontalDragUpdate: (details) => _dragX += details.delta.dx,
      onHorizontalDragEnd: (_) {
        if (_dragX.abs() < 8 * dp) return;
        ref.read(dynamicBarProvider.notifier).cycle(_dragX > 0 ? -1 : 1);
      },
      child: AnimatedSize(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        alignment: AlignmentDirectional.centerStart,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          reverseDuration: const Duration(milliseconds: 150),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (current, previous) => Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [...previous, ?current],
          ),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1).animate(animation),
              child: child,
            ),
          ),
          child: visible
              ? Padding(
                  key: chip.key,
                  // The chip's own 4 dp before and 2 dp after it.
                  padding: EdgeInsetsDirectional.only(
                    start: 4 * dp,
                    end: 2 * dp,
                  ),
                  child: chip,
                )
              : chip,
        ),
      ),
    );
  }
}

/// AxDynamicBarChip as the owner's build draws it (2026-09-11): a 24 dp
/// pill in the event's colour (solid), 6 dp before and 8 dp after its
/// content, at least 25 and at most 90 dp wide: an icon, 4 dp, the text
/// (labelSmall semi-bold) and the event count; a 2 dp progress line along
/// the bottom for downloads and notifications with progress.
class _DynamicChip extends ConsumerWidget {
  const _DynamicChip({
    super.key,
    required this.event,
    required this.alert,
    required this.count,
    required this.dp,
  });

  final DynamicBarEvent? event;
  final DesktopNotification? alert;
  final int count;
  final double dp;

  // AOSP ongoing_activity_chip_max_text_width.
  static const double _maxText = 74;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notification = alert ?? event?.notification;
    final accent = dynamicBarAccent(ref, event, alert: alert);
    final content = dynamicBarContentOn(accent);
    final progress = _progress(notification);
    Widget body = Padding(
      padding: EdgeInsetsDirectional.only(start: 6 * dp, end: 8 * dp),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: alert != null
            ? [
                _appIcon(alert!),
                SizedBox(width: 4 * dp),
                _label(alert!.appName, content),
              ]
            : _eventRow(event!, content, accent),
      ),
    );
    if (progress != null) {
      body = CustomPaint(
        foregroundPainter: _ProgressPainter(
          progress: progress,
          track: Color.lerp(accent, content, 0.2)!,
          fill: Color.lerp(accent, content, 0.6)!,
          height: 2 * dp,
        ),
        child: body,
      );
    }
    return Center(
      widthFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: 25 * dp, maxWidth: 90 * dp),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 24 * dp,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(12 * dp),
          ),
          clipBehavior: Clip.antiAlias,
          child: body,
        ),
      ),
    );
  }

  /// chipProgressFor without the media's: downloads and notifications.
  static double? _progress(DesktopNotification? notification) {
    if (notification == null || !notification.hasProgress) return null;
    return (notification.progress / 100).clamp(0.0, 1.0);
  }

  /// PillPrimary: labelSmall (11 sp) semi-bold, no font padding.
  TextStyle _text(Color color) => ShellText.base.copyWith(
    fontFamily: ShellText.clockFontFamily,
    fontSize: 11 * dp,
    height: 16 / 11,
    letterSpacing: 0.5 * dp,
    color: color,
    fontVariations: const [
      FontVariation('wght', 600),
      FontVariation('ROND', 100),
    ],
  );

  Widget _label(String text, Color color, {double? max}) => Flexible(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: (max ?? _maxText) * dp),
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.clip,
        textScaler: TextScaler.noScaling,
        style: _text(color),
      ),
    ),
  );

  Widget _appIcon(DesktopNotification notification) => SizedBox.square(
    dimension: 16 * dp,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(8 * dp),
      child: NotificationAppIcon(notification: notification),
    ),
  );

  List<Widget> _eventRow(DynamicBarEvent event, Color content, Color accent) {
    final Widget icon;
    final notification = event.notification;
    final media = event.media;
    var text = event.text;
    var textColor = content;
    if (media != null) {
      icon = _MediaIcon(media: media, dp: dp);
      // MediaTitleText: the track (else the artist), dimmed while paused.
      text = media.title.isNotEmpty
          ? media.title
          : (media.artistLabel.isNotEmpty ? media.artistLabel : 'Music');
      if (!media.playing) textColor = content.withValues(alpha: 0.4);
    } else if (event.type == DynamicBarEventType.promoted &&
        notification != null) {
      // The notification's own icon, in the chip's text colour.
      final small = notification.smallIcon;
      icon = SizedBox.square(
        dimension: 16 * dp,
        child: small != null
            ? NotificationSmallIcon(image: small, color: content)
            : _appIcon(notification),
      );
    } else if (notification != null) {
      icon = _appIcon(notification);
    } else {
      icon = Icon(event.icon, size: 14 * dp, color: content);
    }
    return [
      icon,
      SizedBox(width: 4 * dp),
      if (notification != null &&
          event.type == DynamicBarEventType.notification &&
          event.text.isEmpty)
        Icon(Icons.notifications, size: 14 * dp, color: dynamicBarBlue)
      else
        _label(text, textColor, max: media != null ? 90 : null),
      if (count > 1) ...[
        SizedBox(width: 4 * dp),
        Container(
          height: 14 * dp,
          constraints: BoxConstraints(minWidth: 14 * dp),
          padding: EdgeInsets.symmetric(horizontal: 3 * dp),
          decoration: BoxDecoration(
            color: Color.lerp(accent, content, 0.3),
            borderRadius: BorderRadius.circular(7 * dp),
          ),
          alignment: Alignment.center,
          child: Text(
            '$count',
            maxLines: 1,
            textScaler: TextScaler.noScaling,
            style: _text(content).copyWith(fontSize: 8 * dp, height: 1),
          ),
        ),
      ],
    ];
  }
}

/// The colour of [event]'s chip and cards (chipAccentColorFor): the
/// media's colour darkened to 0.35 (the default purple without one); a
/// notification's app icon colour, kept readable; else the event's own.
Color dynamicBarAccent(
  WidgetRef ref,
  DynamicBarEvent? event, {
  DesktopNotification? alert,
  bool chip = true,
}) {
  final notification = alert ?? event?.notification;
  if (alert != null || event?.type == DynamicBarEventType.notification) {
    final path = ref
        .watch(
          notificationIconPathProvider(
            NotificationIconRequest(
              appIcon: notification!.appIcon,
              desktopEntry: notification.desktopEntry,
              appName: notification.appName,
            ),
          ),
        )
        .value;
    final color = path == null
        ? null
        : ref.watch(dynamicBarIconColorProvider(path)).value;
    if (color != null) return dynamicBarEnsureContrast(color, dark: true);
    return dynamicBarBlue;
  }
  final media = event?.media;
  if (media != null) {
    final color = ref.watch(dynamicBarMediaColorProvider(media.artUrl)).value;
    if (color == null) return dynamicBarMediaDefault;
    return chip ? dynamicBarDarken(color) : color;
  }
  return event?.accent ?? dynamicBarBlue;
}

/// MediaPillIcon: the album art in a 16 dp circle, else the orange
/// waveform on orange at 0.42.
class _MediaIcon extends StatelessWidget {
  const _MediaIcon({required this.media, required this.dp});

  final MprisPlaybackState media;
  final double dp;

  @override
  Widget build(BuildContext context) {
    final art = _art(media.artUrl);
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: dynamicBarOrange.withValues(alpha: 0.42),
      ),
      child: Center(
        child: Icon(Icons.graphic_eq, size: 10 * dp, color: dynamicBarOrange),
      ),
    );
    return SizedBox.square(
      dimension: 16 * dp,
      child: art == null
          ? fallback
          : ClipOval(
              child: Image(
                image: ResizeImage(
                  art,
                  width: (16 * dp * 3).round(),
                  allowUpscaling: false,
                ),
                fit: BoxFit.cover,
                gaplessPlayback: true,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => fallback,
              ),
            ),
    );
  }

  static ImageProvider? _art(String url) {
    if (url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    if (uri.scheme == 'file') return FileImage(File(uri.toFilePath()));
    if (uri.scheme.isEmpty && url.startsWith('/')) return FileImage(File(url));
    return null;
  }
}

/// The 2 dp progress line along the chip's bottom.
class _ProgressPainter extends CustomPainter {
  const _ProgressPainter({
    required this.progress,
    required this.track,
    required this.fill,
    required this.height,
  });

  final double progress;
  final Color track;
  final Color fill;
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    final top = size.height - height;
    canvas.drawRect(
      Rect.fromLTWH(0, top, size.width, height),
      Paint()..color = track,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, top, size.width * progress, height),
      Paint()..color = fill,
    );
  }

  @override
  bool shouldRepaint(_ProgressPainter old) =>
      old.progress != progress || old.track != track || old.fill != fill;
}
