import 'package:flutter/widgets.dart';
import 'package:denial_flutter_sdk/theme.dart';

/// The phone's material is Android's, not the shell's glass setting.
///
/// SystemUI blurs what lies behind the shade, the bouncer and heads-up
/// notifications with a plain window blur (no glass edge, refraction or
/// tint) and colours each surface itself: the shade with shade_panel_* and
/// notification_scrim_base, a notification card with surface_effect_1
/// ([PhoneSurfaceEffects]). Everything else, dialogs and the keyboard among
/// them, is opaque. So the phone ignores the appearance's transparency
/// mode, opacities, frost and blur strength; the monitor keeps them.
ShellThemeData phoneShellTheme(ShellThemeData base, Brightness brightness) =>
    base.copyWith(
      colors: brightness == Brightness.light
          ? ShellColorScheme.light
          : ShellColorScheme.dark,
      transparencyMode: ShellTransparencyMode.blur,
      backdropBlurLevel: ShellBackdropBlurLevel.best,
      blurStrength: 1,
      panelOpacity: 1,
      cardOpacity: 1,
    );

/// Android's shade window blur (SystemUI max_shade_window_blur_radius,
/// 34 dp) as a Gaussian sigma, by Skia's radius-to-sigma rule
/// (0.57735 r + 0.5): about 20.
const double phoneShadeBlurSigma = 0.57735 * 34 + 0.5;

/// [phoneShadeBlurSigma] as a multiple of the phone theme's own blur.
final double phoneShadeBlurScale =
    phoneShadeBlurSigma / ShellBackdropBlurLevel.best.sigma;
