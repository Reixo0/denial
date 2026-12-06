import 'package:flutter/foundation.dart';

/// EvolutionX's quick settings settings (Settings > Evolver > Quick
/// settings, evolution_settings_quick_settings), kept in the settings
/// document's `quickSettings` section under the names below. Each says
/// which EvolutionX setting it copies; options and defaults are EvolutionX's
/// (Evolution-X/packages_apps_Settings, frameworks_base). The section is
/// kept as written, so keys a newer shell adds survive an older one.
@immutable
class ShellQuickSettingsSettings {
  const ShellQuickSettingsSettings([this.values = const <String, Object>{}]);

  factory ShellQuickSettingsSettings.fromJson(Object? json) {
    if (json is! Map) return const ShellQuickSettingsSettings();
    return ShellQuickSettingsSettings(<String, Object>{
      for (final entry in json.entries)
        if (entry.key is String &&
            (entry.value is bool ||
                entry.value is num ||
                entry.value is String))
          entry.key as String: entry.value as Object,
    });
  }

  final Map<String, Object> values;

  Map<String, Object> toJson() => Map<String, Object>.of(values);

  ShellQuickSettingsSettings copyWithValue(String key, Object value) =>
      ShellQuickSettingsSettings(<String, Object>{...values, key: value});

  bool _bool(String key, bool fallback) {
    final value = values[key];
    return value is bool ? value : fallback;
  }

  int _int(String key, int fallback, int low, int high) {
    final value = values[key];
    return value is num ? value.round().clamp(low, high) : fallback;
  }

  // Brightness slider.

  /// qs_show_brightness_slider: 0 never, 1 when expanded, 2 always.
  QsBrightnessSliderShown get brightnessSlider =>
      QsBrightnessSliderShown.values[_int('brightnessSlider', 1, 0, 2)];

  /// qs_brightness_slider_haptic: ticks while the slider moves.
  bool get brightnessSliderHaptic => _bool('brightnessSliderHaptic', true);

  /// qs_show_auto_brightness: the adaptive brightness button by the slider.
  bool get autoBrightnessButton => _bool('autoBrightnessButton', true);

  // Layout.

  /// qs_tile_haptic: a tap on a tile vibrates.
  bool get tileHaptic => _bool('tileHaptic', true);

  // Footer.

  /// qs_show_data_usage: data used, left of the page dots. EvolutionX has
  /// it off until set; Settings writes the owner's choice.
  bool get dataUsage => _bool('dataUsage', false);

  /// qs_show_data_usage_window: 0 daily, 1 weekly.
  bool get dataUsageWeekly => _int('dataUsageWindow', 0, 0, 1) == 1;

  /// qs_footer_show_edit: the pencil by the page dots.
  bool get showEdit => _bool('showEdit', true);

  /// qs_footer_show_power_menu: the power button in the footer.
  bool get showPowerMenu => _bool('showPowerMenu', true);

  /// qs_footer_show_settings: the gear in the footer.
  bool get showSettings => _bool('showSettings', true);

  @override
  bool operator ==(Object other) =>
      other is ShellQuickSettingsSettings && mapEquals(other.values, values);

  @override
  int get hashCode => Object.hashAllUnordered(
    values.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );
}

/// qs_show_brightness_slider's options.
enum QsBrightnessSliderShown { never, expanded, always }
