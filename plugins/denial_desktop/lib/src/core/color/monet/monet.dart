/// Material You colour, as Android 17 computes it: a Dart port of
/// material-color-utilities' Java `dynamiccolor`, `scheme` and `palettes`
/// (color specs 2021, 2025 and 2026, phone and watch platforms), which the
/// Dart package (0.13) does not have yet. SystemUI 17 builds its scheme with
/// `ColorSpec.SpecVersion.SPEC_2026` on the phone platform.
///
/// Apache License 2.0; see the headers of the part files.
library;

import 'dart:math' as math;

import 'package:material_color_utilities/contrast/contrast.dart';
import 'package:material_color_utilities/dislike/dislike_analyzer.dart';
import 'package:material_color_utilities/hct/hct.dart';
import 'package:material_color_utilities/temperature/temperature_cache.dart';
import 'package:material_color_utilities/utils/math_utils.dart';

part 'color_spec.dart';
part 'color_spec_2021.dart';
part 'color_spec_2025.dart';
part 'color_spec_2026.dart';
part 'color_specs.dart';
part 'contrast_curve.dart';
part 'dynamic_color.dart';
part 'dynamic_scheme.dart';
part 'material_dynamic_colors.dart';
part 'tone_delta_pair.dart';
part 'tone_polarity.dart';
part 'variant.dart';
part 'tonal_palette.dart';
part 'scheme_tonal_spot.dart';
part 'scheme_vibrant.dart';
part 'scheme_expressive.dart';
part 'scheme_neutral.dart';
part 'scheme_rainbow.dart';
part 'scheme_fruit_salad.dart';
part 'scheme_monochrome.dart';
part 'scheme_content.dart';
part 'scheme_fidelity.dart';

/// Hct.isBlue / isYellow / isCyan from the Java Hct.
abstract final class HctHue {
  static bool isBlue(double hue) => hue >= 250 && hue < 270;
  static bool isYellow(double hue) => hue >= 105 && hue < 125;
  static bool isCyan(double hue) => hue >= 170 && hue < 207;
}

/// Java's Math.round: half up, toward positive infinity.
int _round(num x) => (x + 0.5).floor();
