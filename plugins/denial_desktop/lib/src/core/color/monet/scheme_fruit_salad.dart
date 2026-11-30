// Ported to Dart for Denial from material-color-utilities (commit 0f07b6875998),
// Apache License 2.0. Hand-written: Java overloads become named parameters.

part of 'monet.dart';

class SchemeFruitSalad extends DynamicScheme {
  SchemeFruitSalad({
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

  SchemeFruitSalad._(
    List<Hct> sourceColorHctList,
    bool isDark,
    double contrastLevel,
    SpecVersion specVersion,
    Platform platform,
  ) : super(
        sourceColorHctList: sourceColorHctList,
        variant: Variant.FRUIT_SALAD,
        isDark: isDark,
        contrastLevel: contrastLevel,
        platform: platform,
        specVersion: specVersion,
        primaryPalette: ColorSpecs.get(specVersion).getPrimaryPalette(
          Variant.FRUIT_SALAD,
          sourceColorHctList.first,
          isDark,
          platform,
          contrastLevel,
        ),
        secondaryPalette: ColorSpecs.get(specVersion).getSecondaryPalette(
          Variant.FRUIT_SALAD,
          sourceColorHctList.first,
          isDark,
          platform,
          contrastLevel,
        ),
        tertiaryPalette: ColorSpecs.get(specVersion).getTertiaryPalette(
          Variant.FRUIT_SALAD,
          sourceColorHctList.first,
          isDark,
          platform,
          contrastLevel,
        ),
        neutralPalette: ColorSpecs.get(specVersion).getNeutralPalette(
          Variant.FRUIT_SALAD,
          sourceColorHctList.first,
          isDark,
          platform,
          contrastLevel,
        ),
        neutralVariantPalette: ColorSpecs.get(specVersion)
            .getNeutralVariantPalette(
              Variant.FRUIT_SALAD,
              sourceColorHctList.first,
              isDark,
              platform,
              contrastLevel,
            ),
        errorPalette: ColorSpecs.get(specVersion).getErrorPalette(
          Variant.FRUIT_SALAD,
          sourceColorHctList.first,
          isDark,
          platform,
          contrastLevel,
        ),
      );
}
