// Ported to Dart for Denial from material-color-utilities (commit 0f07b6875998),
// Apache License 2.0. Hand-written: Java overloads become named parameters.
// ignore_for_file: constant_identifier_names

part of 'monet.dart';

enum Platform { PHONE, WATCH }

class DynamicScheme {
  DynamicScheme({
    required this.sourceColorHctList,
    required this.variant,
    required this.isDark,
    required this.contrastLevel,
    this.platform = DEFAULT_PLATFORM,
    SpecVersion specVersion = DEFAULT_SPEC_VERSION,
    required this.primaryPalette,
    required this.secondaryPalette,
    required this.tertiaryPalette,
    required this.neutralPalette,
    required this.neutralVariantPalette,
    TonalPalette? errorPalette,
  }) : assert(sourceColorHctList.isNotEmpty),
       sourceColorHct = sourceColorHctList.first,
       sourceColorArgb = sourceColorHctList.first.toInt(),
       specVersion = _maybeFallbackSpecVersion(specVersion, variant, platform),
       errorPalette = errorPalette ?? TonalPalette.fromHueAndChroma(25.0, 84.0);

  static const SpecVersion DEFAULT_SPEC_VERSION = SpecVersion.SPEC_2021;
  static const Platform DEFAULT_PLATFORM = Platform.PHONE;

  final int sourceColorArgb;
  final Hct sourceColorHct;
  final List<Hct> sourceColorHctList;
  final Variant variant;
  final bool isDark;
  final Platform platform;
  final double contrastLevel;
  final SpecVersion specVersion;
  final TonalPalette primaryPalette;
  final TonalPalette secondaryPalette;
  final TonalPalette tertiaryPalette;
  final TonalPalette neutralPalette;
  final TonalPalette neutralVariantPalette;
  final TonalPalette errorPalette;

  static DynamicScheme from(
    DynamicScheme other,
    bool isDark, [
    double? contrastLevel,
  ]) => DynamicScheme(
    sourceColorHctList: other.sourceColorHctList,
    variant: other.variant,
    isDark: isDark,
    contrastLevel: contrastLevel ?? other.contrastLevel,
    platform: other.platform,
    specVersion: other.specVersion,
    primaryPalette: other.primaryPalette,
    secondaryPalette: other.secondaryPalette,
    tertiaryPalette: other.tertiaryPalette,
    neutralPalette: other.neutralPalette,
    neutralVariantPalette: other.neutralVariantPalette,
    errorPalette: other.errorPalette,
  );

  static SpecVersion _maybeFallbackSpecVersion(
    SpecVersion specVersion,
    Variant variant,
    Platform platform,
  ) {
    if (variant == Variant.CMF) return specVersion;
    if (variant == Variant.EXPRESSIVE ||
        variant == Variant.VIBRANT ||
        variant == Variant.TONAL_SPOT ||
        variant == Variant.NEUTRAL ||
        (platform == Platform.WATCH && variant == Variant.CONTENT)) {
      return specVersion == SpecVersion.SPEC_2026
          ? SpecVersion.SPEC_2025
          : specVersion;
    }
    return SpecVersion.SPEC_2021;
  }

  static double getPiecewiseValue(
    Hct sourceColorHct,
    List<double> hueBreakpoints,
    List<double> hues,
  ) {
    final size = math.min(hueBreakpoints.length - 1, hues.length);
    final sourceHue = sourceColorHct.hue;
    for (var i = 0; i < size; i++) {
      if (sourceHue >= hueBreakpoints[i] && sourceHue < hueBreakpoints[i + 1]) {
        return MathUtils.sanitizeDegreesDouble(hues[i]);
      }
    }
    return sourceHue;
  }

  static double getRotatedHue(
    Hct sourceColorHct,
    List<double> hueBreakpoints,
    List<double> rotations,
  ) {
    var rotation = getPiecewiseValue(sourceColorHct, hueBreakpoints, rotations);
    if (math.min(hueBreakpoints.length - 1, rotations.length) <= 0) {
      rotation = 0;
    }
    return MathUtils.sanitizeDegreesDouble(sourceColorHct.hue + rotation);
  }

  Hct getHct(DynamicColor dynamicColor) => dynamicColor.getHct(this);

  int getArgb(DynamicColor dynamicColor) => dynamicColor.getArgb(this);
}
