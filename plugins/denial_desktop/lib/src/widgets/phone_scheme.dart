import 'package:flutter/material.dart' show ColorScheme, DynamicSchemeVariant;
import 'package:flutter/widgets.dart';
import 'package:material_color_utilities/material_color_utilities.dart';

import 'package:denial_flutter_sdk/settings.dart' show ShellPaletteStyle;
import 'package:denial_flutter_sdk/shell_theme.dart';

/// The phone's palette style (Settings' `appearance.paletteStyle`), above
/// the phone's widgets. The desktop does not read it.
class PhonePalette extends InheritedWidget {
  const PhonePalette({super.key, required this.style, required super.child});

  final ShellPaletteStyle style;

  /// Tonal spot, Android's default, when nothing above sets one.
  static ShellPaletteStyle styleOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PhonePalette>()?.style ??
      ShellPaletteStyle.tonalSpot;

  @override
  bool updateShouldNotify(PhonePalette oldWidget) => oldWidget.style != style;
}

/// Android's theme styles as Material's scheme variants (Spritz is the
/// neutral one, Monochromatic the monochrome one).
DynamicSchemeVariant _variantOf(ShellPaletteStyle style) => switch (style) {
  ShellPaletteStyle.tonalSpot => DynamicSchemeVariant.tonalSpot,
  ShellPaletteStyle.vibrant => DynamicSchemeVariant.vibrant,
  ShellPaletteStyle.expressive => DynamicSchemeVariant.expressive,
  ShellPaletteStyle.spritz => DynamicSchemeVariant.neutral,
  ShellPaletteStyle.rainbow => DynamicSchemeVariant.rainbow,
  ShellPaletteStyle.fruitSalad => DynamicSchemeVariant.fruitSalad,
  ShellPaletteStyle.monochromatic => DynamicSchemeVariant.monochrome,
};

/// The Monet scheme behind [phoneSchemeOf], for the system palettes
/// (Accent1-3, Neutral1-2) Launcher3 and Lawnchair read by tone.
DynamicScheme phoneDynamicScheme(
  Color seed,
  ShellPaletteStyle style, {
  required bool dark,
}) {
  final source = Hct.fromInt(seed.withValues(alpha: 1).toARGB32());
  return switch (style) {
    ShellPaletteStyle.tonalSpot => SchemeTonalSpot(
      sourceColorHct: source,
      isDark: dark,
      contrastLevel: 0,
    ),
    ShellPaletteStyle.vibrant => SchemeVibrant(
      sourceColorHct: source,
      isDark: dark,
      contrastLevel: 0,
    ),
    ShellPaletteStyle.expressive => SchemeExpressive(
      sourceColorHct: source,
      isDark: dark,
      contrastLevel: 0,
    ),
    ShellPaletteStyle.spritz => SchemeNeutral(
      sourceColorHct: source,
      isDark: dark,
      contrastLevel: 0,
    ),
    ShellPaletteStyle.rainbow => SchemeRainbow(
      sourceColorHct: source,
      isDark: dark,
      contrastLevel: 0,
    ),
    ShellPaletteStyle.fruitSalad => SchemeFruitSalad(
      sourceColorHct: source,
      isDark: dark,
      contrastLevel: 0,
    ),
    ShellPaletteStyle.monochromatic => SchemeMonochrome(
      sourceColorHct: source,
      isDark: dark,
      contrastLevel: 0,
    ),
  };
}

/// Material 3 roles as Android's system UI derives its own: from the shell
/// accent seed (the home or lock wallpaper's colour, or the user's, per
/// Settings' accent source) in the phone's palette style, light or dark.
ColorScheme phoneSchemeOf(BuildContext context) {
  final theme = ShellTheme.of(context);
  final brightness = context.shellColors.brightness;
  final style = PhonePalette.styleOf(context);
  final key = (theme.accentSeed, brightness, style);
  final cached = _schemeCache;
  if (cached != null && cached.$1 == key) return cached.$2;
  final scheme = ColorScheme.fromSeed(
    seedColor: theme.accentSeed,
    brightness: brightness,
    dynamicSchemeVariant: _variantOf(style),
  );
  _schemeCache = (key, scheme);
  return scheme;
}

((Color, Brightness, ShellPaletteStyle), ColorScheme)? _schemeCache;

/// Text in the phone's system UI is set in Android's sizes, but Roboto Flex
/// runs larger than Android's Google Sans: this brings it to the same
/// apparent size (the owner's choice, checked against EvolutionX).
const double phoneTextScale = 0.945;

/// Icons in the phone's system UI, in dp. Android draws QS tile icons
/// larger (28 dp, 32 dp in small tiles); the owner prefers these.
const double phoneIconSize = 22;

/// Android 17's custom "surface effect" colours, from the same palettes as
/// [ColorScheme] (looked up on EvolutionX: `cmd overlay lookup android
/// android:color/system_surface_effect_N_dark`). They are see-through: the
/// shade's blur shows behind them.
extension PhoneSurfaceEffects on ColorScheme {
  bool get _light => brightness == Brightness.light;

  /// Tiles, notification cards, the slider's empty track: SystemUI's
  /// surface_effect_1, neutral tone 6 dark (#8a111417 as measured) or 98
  /// light (surfaceBright), at 0.54.
  Color get surfaceEffect1 =>
      (_light ? surfaceBright : surfaceContainerLow).withValues(alpha: 0.54);

  /// A wide tile's inactive icon well: surface_effect_2, primary tone 90 at
  /// 0.15 dark (#26cbe6ff), tone 100 at 0.32 light.
  Color get surfaceEffect2 => _light
      ? onPrimary.withValues(alpha: 0.32)
      : onPrimaryContainer.withValues(alpha: 0x26 / 255);

  /// The PIN bouncer's enter key (pin_bouncer_action_button_bg): dark keeps
  /// the tone measured on EvolutionX's bouncer (primary tone 90 at about
  /// 0x14); light is surface_effect_3, primary tone 40 at 0.15.
  Color get surfaceEffect3 => _light
      ? primary.withValues(alpha: 0.15)
      : onPrimaryContainer.withValues(alpha: 0x14 / 255);
}

/// The scrim Android's classic shade lays over the blurred scene
/// (shade_panel_scrim: #404040 at 0.4). It is a fixed colour in Android
/// too, not a Monet role (Lawnchair's AllAppsScrimColor is the same
/// 0x404040 at 0.4), so it neither follows the seed nor the light theme.
/// The PIN bouncer, the QS panel and `ShadeBackdropScene.dim` all take it
/// from here. Its alpha waits for an EvolutionX capture.
const Color phoneShadeScrim = Color(0x66404040);

/// The shade panel over that scrim (SystemUI ShadeColors.shadePanelStandard):
/// shade_panel_bg (neutral L* 4 dark, 98 light, at 0.32) under shade_panel_fg
/// (accent1_800 dark, accent1_100 light, at 0.32), from framework-res
/// color[-night]/shade_panel_{bg,fg}_color.xml.
Color phoneShadePanel(ColorScheme scheme) {
  final light = scheme.brightness == Brightness.light;
  return Color.alphaBlend(
    (light ? scheme.primaryContainer : scheme.onPrimary).withValues(
      alpha: 0.32,
    ),
    (light ? scheme.surfaceBright : scheme.surfaceContainerLowest).withValues(
      alpha: 0.32,
    ),
  );
}

/// The tint of the panel behind the notifications (SystemUI's notifications
/// scrim: notification_scrim_base at 0.5). Dark is measured on EvolutionX's
/// recording: half of what is behind passes (0.137 of the scene in the
/// panel, 0.277 outside it), and what it adds is customColorSurfaceEffect0's
/// accent1_800 (tone 20) at half its brightness. Light is the base,
/// accent1_100 (tone 90), at 0.5.
Color phoneNotificationPanel(ColorScheme scheme) =>
    scheme.brightness == Brightness.light
    ? scheme.primaryContainer.withValues(alpha: 0.5)
    : Color.lerp(
        const Color(0xFF000000),
        scheme.onPrimary,
        0.5,
      )!.withValues(alpha: 0.5);
