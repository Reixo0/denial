import 'package:flutter/foundation.dart';

/// EvolutionX's status bar settings (Settings > Evolver > Status bar), kept
/// in the settings document's `statusBar` section under the names below.
/// Each says which EvolutionX setting it copies; values, ranges and
/// defaults are EvolutionX's (Evolution-X/packages_apps_Settings and
/// frameworks_base). The section is kept as written, so keys a newer shell
/// adds survive an older one.
@immutable
class ShellStatusBarSettings {
  const ShellStatusBarSettings([this.values = const <String, Object>{}]);

  factory ShellStatusBarSettings.fromJson(Object? json) {
    if (json is! Map) return const ShellStatusBarSettings();
    return ShellStatusBarSettings(<String, Object>{
      for (final entry in json.entries)
        if (entry.key is String &&
            (entry.value is bool || entry.value is num || entry.value is String))
          entry.key as String: entry.value as Object,
    });
  }

  final Map<String, Object> values;

  Map<String, Object> toJson() => Map<String, Object>.of(values);

  ShellStatusBarSettings copyWithValue(String key, Object value) =>
      ShellStatusBarSettings(<String, Object>{...values, key: value});

  bool _bool(String key, bool fallback) {
    final value = values[key];
    return value is bool ? value : fallback;
  }

  int _int(String key, int fallback, int low, int high) {
    final value = values[key];
    return value is num ? value.round().clamp(low, high) : fallback;
  }

  // Gestures.

  /// double_tap_sleep_gesture: a double tap on the status bar, the lock
  /// screen or empty home turns the screen off.
  bool get tapToSleep => _bool('tapToSleep', true);

  /// status_bar_brightness_control: sliding across the status bar sets the
  /// brightness.
  bool get brightnessControl => _bool('brightnessControl', false);

  /// status_bar_brightness_control_lockscreen: the same on the lock screen.
  bool get brightnessControlLockscreen =>
      brightnessControl && _bool('brightnessControlLockscreen', false);

  /// qs_quick_pulldown: one finger opens the full quick settings when it
  /// pulls from the [QuickPulldown] side.
  QuickPulldown get quickPulldown =>
      QuickPulldown.values[_int('quickPulldown', 0, 0, 3)];

  // Icons.

  /// status_bar_clock: where the clock sits.
  StatusClockPosition get clockPosition =>
      StatusClockPosition.values[_int('clockPosition', 2, 0, 2)];

  /// bluetooth_show_battery: a connected device's battery by its icon.
  bool get bluetoothBattery => _bool('bluetoothBattery', true);

  /// statusbar_colored_icons: notifications show their app's icon.
  bool get coloredIcons => _bool('coloredIcons', false);

  /// statusbar_notif_count: a count on each notification icon.
  bool get notificationCount => _bool('notificationCount', false);

  // Clock & date.

  /// status_bar_clock_auto_hide: no clock while home shows.
  bool get clockAutoHide => _bool('clockAutoHide', false);

  /// status_bar_clock_seconds.
  bool get clockSeconds => _bool('clockSeconds', false);

  /// status_bar_clock_period_separator: 10.45 instead of 10:45.
  bool get clockPeriodSeparator => _bool('clockPeriodSeparator', false);

  /// status_bar_clock_bold.
  bool get clockBold => _bool('clockBold', false);

  /// status_bar_am_pm (12-hour clocks only).
  StatusAmPm get amPm => StatusAmPm.values[_int('amPm', 2, 0, 2)];

  /// status_bar_clock_date_display.
  StatusDateDisplay get dateDisplay =>
      StatusDateDisplay.values[_int('dateDisplay', 0, 0, 2)];

  /// status_bar_clock_date_position: the date before (0) or after (1) the
  /// time.
  bool get dateAfterTime => _int('datePosition', 0, 0, 1) == 1;

  /// status_bar_clock_date_style.
  StatusDateStyle get dateStyle =>
      StatusDateStyle.values[_int('dateStyle', 0, 0, 2)];

  /// status_bar_clock_date_format, a java.text.SimpleDateFormat pattern;
  /// empty is the short weekday (EEE).
  String get dateFormat {
    final value = values['dateFormat'];
    return value is String && value.isNotEmpty ? value : 'EEE';
  }

  // Battery.

  /// status_bar_battery_style.
  StatusBatteryStyle get batteryStyle => switch (_int('batteryStyle', 0, 0, 3)) {
    1 => StatusBatteryStyle.circle,
    2 => StatusBatteryStyle.text,
    3 => StatusBatteryStyle.dottedCircle,
    _ => StatusBatteryStyle.icon,
  };

  /// status_bar_show_battery_percent; the text style always shows it next
  /// to nothing (BatteryRepository).
  StatusBatteryPercent get batteryPercent =>
      batteryStyle == StatusBatteryStyle.text
      ? StatusBatteryPercent.nextTo
      : StatusBatteryPercent.values[_int('batteryPercent', 0, 0, 2)];

  // Carrier label.

  /// lockscreen_show_carrier.
  StatusCarrierLabel get carrierLabel =>
      StatusCarrierLabel.values[_int('carrierLabel', 1, 0, 3)];

  // Extra padding, in dp.

  /// statusbar_extra_padding_start, -30 to 30 dp.
  int get paddingStart => _int('paddingStart', 0, -30, 30);

  /// statusbar_extra_padding_top, -30 to 30 dp.
  int get paddingTop => _int('paddingTop', 0, -30, 30);

  /// statusbar_extra_padding_end, -30 to 30 dp.
  int get paddingEnd => _int('paddingEnd', 0, -30, 30);

  @override
  bool operator ==(Object other) =>
      other is ShellStatusBarSettings && mapEquals(other.values, values);

  @override
  int get hashCode => Object.hashAllUnordered(
    values.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );
}

/// Where one finger opens the full quick settings (qs_quick_pulldown).
enum QuickPulldown { off, right, left, always }

/// status_bar_clock's values, in order.
enum StatusClockPosition { right, center, left }

/// status_bar_am_pm's values, in order.
enum StatusAmPm { normal, small, hidden }

/// status_bar_clock_date_display's values, in order.
enum StatusDateDisplay { none, small, normal }

/// status_bar_clock_date_style's values, in order.
enum StatusDateStyle { regular, lowercase, uppercase }

/// BatteryRepository's icon styles. Their numbers: icon 0, circle 1,
/// text 2, dotted circle 3.
enum StatusBatteryStyle { icon, circle, text, dottedCircle }

/// status_bar_show_battery_percent's values, in order.
enum StatusBatteryPercent { hidden, inside, nextTo }

/// lockscreen_show_carrier's values, in order.
enum StatusCarrierLabel { never, lockScreen, statusBar, both }
