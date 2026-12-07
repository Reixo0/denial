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

  // Interface (media).

  /// media_waveform_seekbar: animated waveform seekbar on the media card.
  bool get mediaWaveform => _bool('mediaWaveform', true);

  /// media_squiggle_animation: squiggle animation when waveform is off.
  bool get mediaSquiggle => _bool('mediaSquiggle', true);

  /// qs_compact_media_player_mode: compact media player height.
  bool get compactMedia => _bool('compactMedia', false);

  // Brightness slider.

  /// qs_show_brightness_slider: 0 never, 1 when expanded, 2 always.
  QsBrightnessSliderShown get brightnessSlider =>
      QsBrightnessSliderShown.values[_int('brightnessSlider', 1, 0, 2)];

  /// qs_show_volume_slider: 0 brightness only, 1 both side by side,
  /// 2 volume below brightness, 3 volume only.
  QsSliderMode get sliderMode =>
      QsSliderMode.values[_int('sliderMode', 0, 0, 3)];

  /// qs_brightness_slider_shape: 0 default, 1 circle, 2 rounded square, 3 square.
  QsBrightnessSliderShape get brightnessSliderShape =>
      QsBrightnessSliderShape.values[_int('brightnessSliderShape', 0, 0, 3)];

  /// qs_brightness_slider_position: 0 top, 1 bottom.
  QsSliderPosition get sliderPosition =>
      QsSliderPosition.values[_int('sliderPosition', 0, 0, 1)];

  /// qs_brightness_slider_haptic: ticks while the slider moves.
  bool get brightnessSliderHaptic => _bool('brightnessSliderHaptic', true);

  /// qs_show_auto_brightness: the adaptive brightness button by the slider.
  bool get autoBrightnessButton => _bool('autoBrightnessButton', true);

  /// qs_show_ringer_mode: ringer mode button next to the volume slider.
  bool get showRingerMode => _bool('showRingerMode', true);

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

  // Lock screen.

  /// enable_lockscreen_quick_settings: allow swiping down on the lock screen.
  bool get lockPull => _bool('lockPull', true);

  /// qstile_requires_unlocking: secure tiles require unlock on lock screen.
  bool get secureTilesRequireUnlock => _bool('secureTilesRequireUnlock', true);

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

/// qs_show_volume_slider's options.
enum QsSliderMode { brightnessOnly, sideBySide, volumeBelow, volumeOnly }

/// qs_brightness_slider_shape's options.
enum QsBrightnessSliderShape { standard, circle, roundedSquare, square }

/// qs_brightness_slider_position's options.
enum QsSliderPosition { top, bottom }
