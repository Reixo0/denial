// Ported to Dart for Denial from material-color-utilities (commit 0f07b6875998),
// Apache License 2.0. Hand-written: Java overloads become named parameters.

part of 'monet.dart';

class SchemeTonalSpot extends DynamicScheme {
  SchemeTonalSpot({
    Hct? sourceColorHct,
    List<Hct>? sourceColorHctList,
    required bool isDark,
    required double contrastLevel,
    SpecVersion specVersion = DynamicScheme.DEFAULT_SPEC_VERSION,
    Platform platform = DynamicScheme.DEFAULT_PLATFORM,
  }) : this._(
         sourceColorHctList ?? [sourceColorHct!],
         isDark,
         contrastLevel,
         specVersion,
         platform,
       );

  SchemeTonalSpot._(
    List<Hct> sourceColorHctList,
    bool isDark,
    double contrastLevel,
    SpecVersion specVersion,
    Platform platform,
  ) : super(
        sourceColorHctList: sourceColorHctList,
        variant: Variant.TONAL_SPOT,
        isDark: isDark,
        contrastLevel: contrastLevel,
        platform: platform,
        specVersion: specVersion,
        primaryPalette: ColorSpecs.get(specVersion).getPrimaryPalette(
          Variant.TONAL_SPOT,
          sourceColorHctList.first,
          isDark,
          platform,
          contrastLevel,
        ),
        secondaryPalette: ColorSpecs.get(specVersion).getSecondaryPalette(
          Variant.TONAL_SPOT,
          sourceColorHctList.first,
          isDark,
          platform,
          contrastLevel,
        ),
        tertiaryPalette: ColorSpecs.get(specVersion).getTertiaryPalette(
          Variant.TONAL_SPOT,
          sourceColorHctList.first,
          isDark,
          platform,
          contrastLevel,
        ),
        neutralPalette: ColorSpecs.get(specVersion).getNeutralPalette(
          Variant.TONAL_SPOT,
          sourceColorHctList.first,
          isDark,
          platform,
          contrastLevel,
        ),
        neutralVariantPalette: ColorSpecs.get(specVersion)
            .getNeutralVariantPalette(
              Variant.TONAL_SPOT,
              sourceColorHctList.first,
              isDark,
              platform,
              contrastLevel,
            ),
        errorPalette: ColorSpecs.get(specVersion).getErrorPalette(
          Variant.TONAL_SPOT,
          sourceColorHctList.first,
          isDark,
          platform,
          contrastLevel,
        ),
      );
}
