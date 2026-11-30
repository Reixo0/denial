// Ported to Dart for Denial from material-color-utilities
// java/dynamiccolor/ColorSpec2021.java (commit 0f07b6875998), Apache License 2.0.
// ignore_for_file: constant_identifier_names, non_constant_identifier_names

part of 'monet.dart';

/*
 * Copyright 2025 Google LLC
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

/* {@link ColorSpec} implementation for the 2021 spec. */
class ColorSpec2021 implements ColorSpec {
  ////////////////////////////////////////////////////////////////
  // Main Palettes                                              //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor primaryPaletteKeyColor() {
    return DynamicColorBuilder()
        .setName("primary_palette_key_color")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) => s.primaryPalette.getKeyColor().tone)
        .build();
  }

  @override
  DynamicColor secondaryPaletteKeyColor() {
    return DynamicColorBuilder()
        .setName("secondary_palette_key_color")
        .setPalette((s) => s.secondaryPalette)
        .setTone((s) => s.secondaryPalette.getKeyColor().tone)
        .build();
  }

  @override
  DynamicColor tertiaryPaletteKeyColor() {
    return DynamicColorBuilder()
        .setName("tertiary_palette_key_color")
        .setPalette((s) => s.tertiaryPalette)
        .setTone((s) => s.tertiaryPalette.getKeyColor().tone)
        .build();
  }

  @override
  DynamicColor neutralPaletteKeyColor() {
    return DynamicColorBuilder()
        .setName("neutral_palette_key_color")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) => s.neutralPalette.getKeyColor().tone)
        .build();
  }

  @override
  DynamicColor neutralVariantPaletteKeyColor() {
    return DynamicColorBuilder()
        .setName("neutral_variant_palette_key_color")
        .setPalette((s) => s.neutralVariantPalette)
        .setTone((s) => s.neutralVariantPalette.getKeyColor().tone)
        .build();
  }

  @override
  DynamicColor errorPaletteKeyColor() {
    return DynamicColorBuilder()
        .setName("error_palette_key_color")
        .setPalette((s) => s.errorPalette)
        .setTone((s) => s.errorPalette.getKeyColor().tone)
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Surfaces [S]                                               //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor background() {
    return DynamicColorBuilder()
        .setName("background")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) => s.isDark ? 6.0 : 98.0)
        .setIsBackground(true)
        .build();
  }

  @override
  DynamicColor onBackground() {
    return DynamicColorBuilder()
        .setName("on_background")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) => s.isDark ? 90.0 : 10.0)
        .setBackground((s) => background())
        .setContrastCurve((s) => ContrastCurve(3.0, 3.0, 4.5, 7.0))
        .build();
  }

  @override
  DynamicColor surface() {
    return DynamicColorBuilder()
        .setName("surface")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) => s.isDark ? 6.0 : 98.0)
        .setIsBackground(true)
        .build();
  }

  @override
  DynamicColor surfaceDim() {
    return DynamicColorBuilder()
        .setName("surface_dim")
        .setPalette((s) => s.neutralPalette)
        .setTone(
          (s) => s.isDark
              ? 6.0
              : ContrastCurve(87.0, 87.0, 80.0, 75.0).get(s.contrastLevel),
        )
        .setIsBackground(true)
        .build();
  }

  @override
  DynamicColor surfaceBright() {
    return DynamicColorBuilder()
        .setName("surface_bright")
        .setPalette((s) => s.neutralPalette)
        .setTone(
          (s) => s.isDark
              ? ContrastCurve(24.0, 24.0, 29.0, 34.0).get(s.contrastLevel)
              : 98.0,
        )
        .setIsBackground(true)
        .build();
  }

  @override
  DynamicColor surfaceContainerLowest() {
    return DynamicColorBuilder()
        .setName("surface_container_lowest")
        .setPalette((s) => s.neutralPalette)
        .setTone(
          (s) => s.isDark
              ? ContrastCurve(4.0, 4.0, 2.0, 0.0).get(s.contrastLevel)
              : 100.0,
        )
        .setIsBackground(true)
        .build();
  }

  @override
  DynamicColor surfaceContainerLow() {
    return DynamicColorBuilder()
        .setName("surface_container_low")
        .setPalette((s) => s.neutralPalette)
        .setTone(
          (s) => s.isDark
              ? ContrastCurve(10.0, 10.0, 11.0, 12.0).get(s.contrastLevel)
              : ContrastCurve(96.0, 96.0, 96.0, 95.0).get(s.contrastLevel),
        )
        .setIsBackground(true)
        .build();
  }

  @override
  DynamicColor surfaceContainer() {
    return DynamicColorBuilder()
        .setName("surface_container")
        .setPalette((s) => s.neutralPalette)
        .setTone(
          (s) => s.isDark
              ? ContrastCurve(12.0, 12.0, 16.0, 20.0).get(s.contrastLevel)
              : ContrastCurve(94.0, 94.0, 92.0, 90.0).get(s.contrastLevel),
        )
        .setIsBackground(true)
        .build();
  }

  @override
  DynamicColor surfaceContainerHigh() {
    return DynamicColorBuilder()
        .setName("surface_container_high")
        .setPalette((s) => s.neutralPalette)
        .setTone(
          (s) => s.isDark
              ? ContrastCurve(17.0, 17.0, 21.0, 25.0).get(s.contrastLevel)
              : ContrastCurve(92.0, 92.0, 88.0, 85.0).get(s.contrastLevel),
        )
        .setIsBackground(true)
        .build();
  }

  @override
  DynamicColor surfaceContainerHighest() {
    return DynamicColorBuilder()
        .setName("surface_container_highest")
        .setPalette((s) => s.neutralPalette)
        .setTone(
          (s) => s.isDark
              ? ContrastCurve(22.0, 22.0, 26.0, 30.0).get(s.contrastLevel)
              : ContrastCurve(90.0, 90.0, 84.0, 80.0).get(s.contrastLevel),
        )
        .setIsBackground(true)
        .build();
  }

  @override
  DynamicColor onSurface() {
    return DynamicColorBuilder()
        .setName("on_surface")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) => s.isDark ? 90.0 : 10.0)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(4.5, 7.0, 11.0, 21.0))
        .build();
  }

  @override
  DynamicColor surfaceVariant() {
    return DynamicColorBuilder()
        .setName("surface_variant")
        .setPalette((s) => s.neutralVariantPalette)
        .setTone((s) => s.isDark ? 30.0 : 90.0)
        .setIsBackground(true)
        .build();
  }

  @override
  DynamicColor onSurfaceVariant() {
    return DynamicColorBuilder()
        .setName("on_surface_variant")
        .setPalette((s) => s.neutralVariantPalette)
        .setTone((s) => s.isDark ? 80.0 : 30.0)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(3.0, 4.5, 7.0, 11.0))
        .build();
  }

  @override
  DynamicColor inverseSurface() {
    return DynamicColorBuilder()
        .setName("inverse_surface")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) => s.isDark ? 90.0 : 20.0)
        .setIsBackground(true)
        .build();
  }

  @override
  DynamicColor inverseOnSurface() {
    return DynamicColorBuilder()
        .setName("inverse_on_surface")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) => s.isDark ? 20.0 : 95.0)
        .setBackground((s) => inverseSurface())
        .setContrastCurve((s) => ContrastCurve(4.5, 7.0, 11.0, 21.0))
        .build();
  }

  @override
  DynamicColor outline() {
    return DynamicColorBuilder()
        .setName("outline")
        .setPalette((s) => s.neutralVariantPalette)
        .setTone((s) => s.isDark ? 60.0 : 50.0)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(1.5, 3.0, 4.5, 7.0))
        .build();
  }

  @override
  DynamicColor outlineVariant() {
    return DynamicColorBuilder()
        .setName("outline_variant")
        .setPalette((s) => s.neutralVariantPalette)
        .setTone((s) => s.isDark ? 30.0 : 80.0)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(1.0, 1.0, 3.0, 4.5))
        .build();
  }

  @override
  DynamicColor shadow() {
    return DynamicColorBuilder()
        .setName("shadow")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) => 0.0)
        .build();
  }

  @override
  DynamicColor scrim() {
    return DynamicColorBuilder()
        .setName("scrim")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) => 0.0)
        .build();
  }

  @override
  DynamicColor surfaceTint() {
    return DynamicColorBuilder()
        .setName("surface_tint")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) => s.isDark ? 80.0 : 40.0)
        .setIsBackground(true)
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Primaries [P]                                              //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor primary() {
    return DynamicColorBuilder()
        .setName("primary")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) {
          if (isMonochrome(s)) {
            return s.isDark ? 100.0 : 0.0;
          }
          return s.isDark ? 80.0 : 40.0;
        })
        .setIsBackground(true)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(3.0, 4.5, 7.0, 7.0))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            primaryContainer(),
            primary(),
            10.0,
            TonePolarity.NEARER,
            false,
          ),
        )
        .build();
  }

  /*?*/
  @override
  DynamicColor? primaryDim() {
    return null;
  }

  @override
  DynamicColor onPrimary() {
    return DynamicColorBuilder()
        .setName("on_primary")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) {
          if (isMonochrome(s)) {
            return s.isDark ? 10.0 : 90.0;
          }
          return s.isDark ? 20.0 : 100.0;
        })
        .setBackground((s) => primary())
        .setContrastCurve((s) => ContrastCurve(4.5, 7.0, 11.0, 21.0))
        .build();
  }

  @override
  DynamicColor primaryContainer() {
    return DynamicColorBuilder()
        .setName("primary_container")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) {
          if (isFidelity(s)) {
            return s.sourceColorHct.tone;
          }
          if (isMonochrome(s)) {
            return s.isDark ? 85.0 : 25.0;
          }
          return s.isDark ? 30.0 : 90.0;
        })
        .setIsBackground(true)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(1.0, 1.0, 3.0, 4.5))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            primaryContainer(),
            primary(),
            10.0,
            TonePolarity.NEARER,
            false,
          ),
        )
        .build();
  }

  @override
  DynamicColor onPrimaryContainer() {
    return DynamicColorBuilder()
        .setName("on_primary_container")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) {
          if (isFidelity(s)) {
            return DynamicColor.foregroundTone(
              primaryContainer().tone(s)!,
              4.5,
            );
          }
          if (isMonochrome(s)) {
            return s.isDark ? 0.0 : 100.0;
          }
          return s.isDark ? 90.0 : 30.0;
        })
        .setBackground((s) => primaryContainer())
        .setContrastCurve((s) => ContrastCurve(3.0, 4.5, 7.0, 11.0))
        .build();
  }

  @override
  DynamicColor inversePrimary() {
    return DynamicColorBuilder()
        .setName("inverse_primary")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) => s.isDark ? 40.0 : 80.0)
        .setBackground((s) => inverseSurface())
        .setContrastCurve((s) => ContrastCurve(3.0, 4.5, 7.0, 7.0))
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Secondaries [Q]                                            //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor secondary() {
    return DynamicColorBuilder()
        .setName("secondary")
        .setPalette((s) => s.secondaryPalette)
        .setTone((s) => s.isDark ? 80.0 : 40.0)
        .setIsBackground(true)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(3.0, 4.5, 7.0, 7.0))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            secondaryContainer(),
            secondary(),
            10.0,
            TonePolarity.NEARER,
            false,
          ),
        )
        .build();
  }

  /*?*/
  @override
  DynamicColor? secondaryDim() {
    return null;
  }

  @override
  DynamicColor onSecondary() {
    return DynamicColorBuilder()
        .setName("on_secondary")
        .setPalette((s) => s.secondaryPalette)
        .setTone((s) {
          if (isMonochrome(s)) {
            return s.isDark ? 10.0 : 100.0;
          }
          return s.isDark ? 20.0 : 100.0;
        })
        .setBackground((s) => secondary())
        .setContrastCurve((s) => ContrastCurve(4.5, 7.0, 11.0, 21.0))
        .build();
  }

  @override
  DynamicColor secondaryContainer() {
    return DynamicColorBuilder()
        .setName("secondary_container")
        .setPalette((s) => s.secondaryPalette)
        .setTone((s) {
          final double initialTone = s.isDark ? 30.0 : 90.0;
          if (isMonochrome(s)) {
            return s.isDark ? 30.0 : 85.0;
          }
          if (!isFidelity(s)) {
            return initialTone;
          }
          return findDesiredChromaByTone(
            s.secondaryPalette.hue,
            s.secondaryPalette.chroma,
            initialTone,
            !s.isDark,
          );
        })
        .setIsBackground(true)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(1.0, 1.0, 3.0, 4.5))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            secondaryContainer(),
            secondary(),
            10.0,
            TonePolarity.NEARER,
            false,
          ),
        )
        .build();
  }

  @override
  DynamicColor onSecondaryContainer() {
    return DynamicColorBuilder()
        .setName("on_secondary_container")
        .setPalette((s) => s.secondaryPalette)
        .setTone((s) {
          if (isMonochrome(s)) {
            return s.isDark ? 90.0 : 10.0;
          }
          if (!isFidelity(s)) {
            return s.isDark ? 90.0 : 30.0;
          }
          return DynamicColor.foregroundTone(
            secondaryContainer().tone(s)!,
            4.5,
          );
        })
        .setBackground((s) => secondaryContainer())
        .setContrastCurve((s) => ContrastCurve(3.0, 4.5, 7.0, 11.0))
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Tertiaries [T]                                             //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor tertiary() {
    return DynamicColorBuilder()
        .setName("tertiary")
        .setPalette((s) => s.tertiaryPalette)
        .setTone((s) {
          if (isMonochrome(s)) {
            return s.isDark ? 90.0 : 25.0;
          }
          return s.isDark ? 80.0 : 40.0;
        })
        .setIsBackground(true)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(3.0, 4.5, 7.0, 7.0))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            tertiaryContainer(),
            tertiary(),
            10.0,
            TonePolarity.NEARER,
            false,
          ),
        )
        .build();
  }

  /*?*/
  @override
  DynamicColor? tertiaryDim() {
    return null;
  }

  @override
  DynamicColor onTertiary() {
    return DynamicColorBuilder()
        .setName("on_tertiary")
        .setPalette((s) => s.tertiaryPalette)
        .setTone((s) {
          if (isMonochrome(s)) {
            return s.isDark ? 10.0 : 90.0;
          }
          return s.isDark ? 20.0 : 100.0;
        })
        .setBackground((s) => tertiary())
        .setContrastCurve((s) => ContrastCurve(4.5, 7.0, 11.0, 21.0))
        .build();
  }

  @override
  DynamicColor tertiaryContainer() {
    return DynamicColorBuilder()
        .setName("tertiary_container")
        .setPalette((s) => s.tertiaryPalette)
        .setTone((s) {
          if (isMonochrome(s)) {
            return s.isDark ? 60.0 : 49.0;
          }
          if (!isFidelity(s)) {
            return s.isDark ? 30.0 : 90.0;
          }
          final Hct proposedHct = s.tertiaryPalette.getHct(
            s.sourceColorHct.tone,
          );
          return DislikeAnalyzer.fixIfDisliked(proposedHct).tone;
        })
        .setIsBackground(true)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(1.0, 1.0, 3.0, 4.5))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            tertiaryContainer(),
            tertiary(),
            10.0,
            TonePolarity.NEARER,
            false,
          ),
        )
        .build();
  }

  @override
  DynamicColor onTertiaryContainer() {
    return DynamicColorBuilder()
        .setName("on_tertiary_container")
        .setPalette((s) => s.tertiaryPalette)
        .setTone((s) {
          if (isMonochrome(s)) {
            return s.isDark ? 0.0 : 100.0;
          }
          if (!isFidelity(s)) {
            return s.isDark ? 90.0 : 30.0;
          }
          return DynamicColor.foregroundTone(tertiaryContainer().tone(s)!, 4.5);
        })
        .setBackground((s) => tertiaryContainer())
        .setContrastCurve((s) => ContrastCurve(3.0, 4.5, 7.0, 11.0))
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Errors [E]                                                 //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor error() {
    return DynamicColorBuilder()
        .setName("error")
        .setPalette((s) => s.errorPalette)
        .setTone((s) => s.isDark ? 80.0 : 40.0)
        .setIsBackground(true)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(3.0, 4.5, 7.0, 7.0))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            errorContainer(),
            error(),
            10.0,
            TonePolarity.NEARER,
            false,
          ),
        )
        .build();
  }

  /*?*/
  @override
  DynamicColor? errorDim() {
    return null;
  }

  @override
  DynamicColor onError() {
    return DynamicColorBuilder()
        .setName("on_error")
        .setPalette((s) => s.errorPalette)
        .setTone((s) => s.isDark ? 20.0 : 100.0)
        .setBackground((s) => error())
        .setContrastCurve((s) => ContrastCurve(4.5, 7.0, 11.0, 21.0))
        .build();
  }

  @override
  DynamicColor errorContainer() {
    return DynamicColorBuilder()
        .setName("error_container")
        .setPalette((s) => s.errorPalette)
        .setTone((s) => s.isDark ? 30.0 : 90.0)
        .setIsBackground(true)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(1.0, 1.0, 3.0, 4.5))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            errorContainer(),
            error(),
            10.0,
            TonePolarity.NEARER,
            false,
          ),
        )
        .build();
  }

  @override
  DynamicColor onErrorContainer() {
    return DynamicColorBuilder()
        .setName("on_error_container")
        .setPalette((s) => s.errorPalette)
        .setTone((s) {
          if (isMonochrome(s)) {
            return s.isDark ? 90.0 : 10.0;
          }
          return s.isDark ? 90.0 : 30.0;
        })
        .setBackground((s) => errorContainer())
        .setContrastCurve((s) => ContrastCurve(3.0, 4.5, 7.0, 11.0))
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Primary Fixed Colors [PF]                                  //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor primaryFixed() {
    return DynamicColorBuilder()
        .setName("primary_fixed")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) => isMonochrome(s) ? 40.0 : 90.0)
        .setIsBackground(true)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(1.0, 1.0, 3.0, 4.5))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            primaryFixed(),
            primaryFixedDim(),
            10.0,
            TonePolarity.LIGHTER,
            true,
          ),
        )
        .build();
  }

  @override
  DynamicColor primaryFixedDim() {
    return DynamicColorBuilder()
        .setName("primary_fixed_dim")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) => isMonochrome(s) ? 30.0 : 80.0)
        .setIsBackground(true)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(1.0, 1.0, 3.0, 4.5))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            primaryFixed(),
            primaryFixedDim(),
            10.0,
            TonePolarity.LIGHTER,
            true,
          ),
        )
        .build();
  }

  @override
  DynamicColor onPrimaryFixed() {
    return DynamicColorBuilder()
        .setName("on_primary_fixed")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) => isMonochrome(s) ? 100.0 : 10.0)
        .setBackground((s) => primaryFixedDim())
        .setSecondBackground((s) => primaryFixed())
        .setContrastCurve((s) => ContrastCurve(4.5, 7.0, 11.0, 21.0))
        .build();
  }

  @override
  DynamicColor onPrimaryFixedVariant() {
    return DynamicColorBuilder()
        .setName("on_primary_fixed_variant")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) => isMonochrome(s) ? 90.0 : 30.0)
        .setBackground((s) => primaryFixedDim())
        .setSecondBackground((s) => primaryFixed())
        .setContrastCurve((s) => ContrastCurve(3.0, 4.5, 7.0, 11.0))
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Secondary Fixed Colors [QF]                                //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor secondaryFixed() {
    return DynamicColorBuilder()
        .setName("secondary_fixed")
        .setPalette((s) => s.secondaryPalette)
        .setTone((s) => isMonochrome(s) ? 80.0 : 90.0)
        .setIsBackground(true)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(1.0, 1.0, 3.0, 4.5))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            secondaryFixed(),
            secondaryFixedDim(),
            10.0,
            TonePolarity.LIGHTER,
            true,
          ),
        )
        .build();
  }

  @override
  DynamicColor secondaryFixedDim() {
    return DynamicColorBuilder()
        .setName("secondary_fixed_dim")
        .setPalette((s) => s.secondaryPalette)
        .setTone((s) => isMonochrome(s) ? 70.0 : 80.0)
        .setIsBackground(true)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(1.0, 1.0, 3.0, 4.5))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            secondaryFixed(),
            secondaryFixedDim(),
            10.0,
            TonePolarity.LIGHTER,
            true,
          ),
        )
        .build();
  }

  @override
  DynamicColor onSecondaryFixed() {
    return DynamicColorBuilder()
        .setName("on_secondary_fixed")
        .setPalette((s) => s.secondaryPalette)
        .setTone((s) => 10.0)
        .setBackground((s) => secondaryFixedDim())
        .setSecondBackground((s) => secondaryFixed())
        .setContrastCurve((s) => ContrastCurve(4.5, 7.0, 11.0, 21.0))
        .build();
  }

  @override
  DynamicColor onSecondaryFixedVariant() {
    return DynamicColorBuilder()
        .setName("on_secondary_fixed_variant")
        .setPalette((s) => s.secondaryPalette)
        .setTone((s) => isMonochrome(s) ? 25.0 : 30.0)
        .setBackground((s) => secondaryFixedDim())
        .setSecondBackground((s) => secondaryFixed())
        .setContrastCurve((s) => ContrastCurve(3.0, 4.5, 7.0, 11.0))
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Tertiary Fixed Colors [TF]                                 //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor tertiaryFixed() {
    return DynamicColorBuilder()
        .setName("tertiary_fixed")
        .setPalette((s) => s.tertiaryPalette)
        .setTone((s) => isMonochrome(s) ? 40.0 : 90.0)
        .setIsBackground(true)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(1.0, 1.0, 3.0, 4.5))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            tertiaryFixed(),
            tertiaryFixedDim(),
            10.0,
            TonePolarity.LIGHTER,
            true,
          ),
        )
        .build();
  }

  @override
  DynamicColor tertiaryFixedDim() {
    return DynamicColorBuilder()
        .setName("tertiary_fixed_dim")
        .setPalette((s) => s.tertiaryPalette)
        .setTone((s) => isMonochrome(s) ? 30.0 : 80.0)
        .setIsBackground(true)
        .setBackground(highestSurface)
        .setContrastCurve((s) => ContrastCurve(1.0, 1.0, 3.0, 4.5))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            tertiaryFixed(),
            tertiaryFixedDim(),
            10.0,
            TonePolarity.LIGHTER,
            true,
          ),
        )
        .build();
  }

  @override
  DynamicColor onTertiaryFixed() {
    return DynamicColorBuilder()
        .setName("on_tertiary_fixed")
        .setPalette((s) => s.tertiaryPalette)
        .setTone((s) => isMonochrome(s) ? 100.0 : 10.0)
        .setBackground((s) => tertiaryFixedDim())
        .setSecondBackground((s) => tertiaryFixed())
        .setContrastCurve((s) => ContrastCurve(4.5, 7.0, 11.0, 21.0))
        .build();
  }

  @override
  DynamicColor onTertiaryFixedVariant() {
    return DynamicColorBuilder()
        .setName("on_tertiary_fixed_variant")
        .setPalette((s) => s.tertiaryPalette)
        .setTone((s) => isMonochrome(s) ? 90.0 : 30.0)
        .setBackground((s) => tertiaryFixedDim())
        .setSecondBackground((s) => tertiaryFixed())
        .setContrastCurve((s) => ContrastCurve(3.0, 4.5, 7.0, 11.0))
        .build();
  }

  //////////////////////////////////////////////////////////////////
  // Android-only Colors                                          //
  //////////////////////////////////////////////////////////////////

  /*
   * These colors were present in Android framework before Android U, and used by MDC controls. They
   * should be avoided, if possible. It's unclear if they're used on multiple backgrounds, and if
   * they are, they can't be adjusted for contrast.* For now, they will be set with no background,
   * and those won't adjust for contrast, avoiding issues.
   *
   * <p>* For example, if the same color is on a white background _and_ black background, there's no
   * way to increase contrast with either without losing contrast with the other.
   */
  // colorControlActivated documented as colorAccent in M3 & GM3.
  // colorAccent documented as colorSecondary in M3 and colorPrimary in GM3.
  // Android used Material's Container as Primary/Secondary/Tertiary at launch.
  // Therefore, this is a duplicated version of Primary Container.
  @override
  DynamicColor controlActivated() {
    return DynamicColorBuilder()
        .setName("control_activated")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) => s.isDark ? 30.0 : 90.0)
        .setIsBackground(true)
        .build();
  }

  // colorControlNormal documented as textColorSecondary in M3 & GM3.
  // In Material, textColorSecondary points to onSurfaceVariant in the non-disabled state,
  // which is Neutral Variant T30/80 in light/dark.
  @override
  DynamicColor controlNormal() {
    return DynamicColorBuilder()
        .setName("control_normal")
        .setPalette((s) => s.neutralVariantPalette)
        .setTone((s) => s.isDark ? 80.0 : 30.0)
        .build();
  }

  // colorControlHighlight documented, in both M3 & GM3:
  // Light mode: #1f000000 dark mode: #33ffffff.
  // These are black and white with some alpha.
  // 1F hex = 31 decimal; 31 / 255 = 12% alpha.
  // 33 hex = 51 decimal; 51 / 255 = 20% alpha.
  // DynamicColors do not support alpha currently, and _may_ not need it for this use case,
  // depending on how MDC resolved alpha for the other cases.
  // Returning black in dark mode, white in light mode.
  @override
  DynamicColor controlHighlight() {
    return DynamicColorBuilder()
        .setName("control_highlight")
        .setPalette((s) => s.neutralPalette)
        .setTone(
          (s) => (s.isDark || s.platform == Platform.WATCH) ? 100.0 : 0.0,
        )
        .setOpacity(
          (s) => (s.isDark || s.platform == Platform.WATCH) ? 0.20 : 0.12,
        )
        .build();
  }

  // textColorPrimaryInverse documented, in both M3 & GM3, documented as N10/N90.
  @override
  DynamicColor textPrimaryInverse() {
    return DynamicColorBuilder()
        .setName("text_primary_inverse")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) => s.isDark ? 10.0 : 90.0)
        .build();
  }

  // textColorSecondaryInverse and textColorTertiaryInverse both documented, in both M3 & GM3, as
  // NV30/NV80
  @override
  DynamicColor textSecondaryAndTertiaryInverse() {
    return DynamicColorBuilder()
        .setName("text_secondary_and_tertiary_inverse")
        .setPalette((s) => s.neutralVariantPalette)
        .setTone(
          (s) => (s.isDark || s.platform == Platform.WATCH) ? 30.0 : 80.0,
        )
        .build();
  }

  // textColorPrimaryInverseDisableOnly documented, in both M3 & GM3, as N10/N90
  @override
  DynamicColor textPrimaryInverseDisableOnly() {
    return DynamicColorBuilder()
        .setName("text_primary_inverse_disable_only")
        .setPalette((s) => s.neutralPalette)
        .setTone(
          (s) => (s.isDark || s.platform == Platform.WATCH) ? 10.0 : 90.0,
        )
        .build();
  }

  // textColorSecondaryInverse and textColorTertiaryInverse in disabled state both documented,
  // in both M3 & GM3, as N10/N90
  @override
  DynamicColor textSecondaryAndTertiaryInverseDisabled() {
    return DynamicColorBuilder()
        .setName("text_secondary_and_tertiary_inverse_disabled")
        .setPalette((s) => s.neutralPalette)
        .setTone(
          (s) => (s.isDark || s.platform == Platform.WATCH) ? 10.0 : 90.0,
        )
        .build();
  }

  // textColorHintInverse documented, in both M3 & GM3, as N10/N90
  @override
  DynamicColor textHintInverse() {
    return DynamicColorBuilder()
        .setName("text_hint_inverse")
        .setPalette((s) => s.neutralPalette)
        .setTone(
          (s) => (s.isDark || s.platform == Platform.WATCH) ? 10.0 : 90.0,
        )
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Other                                                      //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor highestSurface(DynamicScheme s) {
    return s.isDark ? surfaceBright() : surfaceDim();
  }

  bool isFidelity(DynamicScheme scheme) {
    return scheme.variant == Variant.FIDELITY ||
        scheme.variant == Variant.CONTENT;
  }

  static bool isMonochrome(DynamicScheme scheme) {
    return scheme.variant == Variant.MONOCHROME;
  }

  static double findDesiredChromaByTone(
    double hue,
    double chroma,
    double tone,
    bool byDecreasingTone,
  ) {
    double answer = tone;

    Hct closestToChroma = Hct.from(hue, chroma, tone);
    if (closestToChroma.chroma < chroma) {
      double chromaPeak = closestToChroma.chroma;
      while (closestToChroma.chroma < chroma) {
        answer += byDecreasingTone ? -1.0 : 1.0;
        Hct potentialSolution = Hct.from(hue, chroma, answer);
        if (chromaPeak > potentialSolution.chroma) {
          break;
        }
        if ((potentialSolution.chroma - chroma).abs() < 0.4) {
          break;
        }

        double potentialDelta = (potentialSolution.chroma - chroma).abs();
        double currentDelta = (closestToChroma.chroma - chroma).abs();
        if (potentialDelta < currentDelta) {
          closestToChroma = potentialSolution;
        }
        chromaPeak = math.max(chromaPeak, potentialSolution.chroma);
      }
    }

    return answer;
  }

  /////////////////////////////////////////////////////////////////
  // Color value calculations                                    //
  /////////////////////////////////////////////////////////////////

  @override
  Hct getHct(DynamicScheme scheme, DynamicColor color) {
    final tone = getTone(scheme, color);
    return color.palette(scheme)!.getHct(tone);
  }

  @override
  double getTone(DynamicScheme scheme, DynamicColor color) {
    final decreasingContrast = scheme.contrastLevel < 0;
    final toneDeltaPair = color.toneDeltaPair?.call(scheme);
    if (toneDeltaPair != null) {
      final roleA = toneDeltaPair.roleA;
      final roleB = toneDeltaPair.roleB;
      final delta = toneDeltaPair.delta;
      final polarity = toneDeltaPair.polarity;
      final stayTogether = toneDeltaPair.stayTogether;
      final aIsNearer =
          polarity == TonePolarity.NEARER ||
          (polarity == TonePolarity.LIGHTER && !scheme.isDark) ||
          (polarity == TonePolarity.DARKER && !scheme.isDark);
      final nearer = aIsNearer ? roleA : roleB;
      final farther = aIsNearer ? roleB : roleA;
      final amNearer = color.name == nearer.name;
      final double expansionDir = scheme.isDark ? 1 : -1;
      var nTone = nearer.tone(scheme)!;
      var fTone = farther.tone(scheme)!;
      final bg = color.background?.call(scheme);
      final nContrastCurve = nearer.contrastCurve?.call(scheme);
      final fContrastCurve = farther.contrastCurve?.call(scheme);
      if (bg != null && nContrastCurve != null && fContrastCurve != null) {
        final nContrast = nContrastCurve.get(scheme.contrastLevel);
        final fContrast = fContrastCurve.get(scheme.contrastLevel);
        final bgTone = bg.getTone(scheme);
        if (Contrast.ratioOfTones(bgTone, nTone) < nContrast) {
          nTone = DynamicColor.foregroundTone(bgTone, nContrast);
        }
        if (Contrast.ratioOfTones(bgTone, fTone) < fContrast) {
          fTone = DynamicColor.foregroundTone(bgTone, fContrast);
        }
        if (decreasingContrast) {
          nTone = DynamicColor.foregroundTone(bgTone, nContrast);
          fTone = DynamicColor.foregroundTone(bgTone, fContrast);
        }
      }
      if ((fTone - nTone) * expansionDir < delta) {
        fTone = MathUtils.clampDouble(0, 100, nTone + delta * expansionDir);
        if ((fTone - nTone) * expansionDir < delta) {
          nTone = MathUtils.clampDouble(0, 100, fTone - delta * expansionDir);
        }
      }
      if (50 <= nTone && nTone < 60) {
        if (expansionDir > 0) {
          nTone = 60;
          fTone = math.max(fTone, nTone + delta * expansionDir);
        } else {
          nTone = 49;
          fTone = math.min(fTone, nTone + delta * expansionDir);
        }
      } else if (50 <= fTone && fTone < 60) {
        if (stayTogether) {
          if (expansionDir > 0) {
            nTone = 60;
            fTone = math.max(fTone, nTone + delta * expansionDir);
          } else {
            nTone = 49;
            fTone = math.min(fTone, nTone + delta * expansionDir);
          }
        } else {
          fTone = expansionDir > 0 ? 60 : 49;
        }
      }
      return amNearer ? nTone : fTone;
    }

    var answer = color.tone(scheme)!;
    final background = color.background?.call(scheme);
    final contrastCurve = color.contrastCurve?.call(scheme);
    if (background == null || contrastCurve == null) return answer;
    final bgTone = background.getTone(scheme);
    final desiredRatio = contrastCurve.get(scheme.contrastLevel);
    if (Contrast.ratioOfTones(bgTone, answer) < desiredRatio) {
      answer = DynamicColor.foregroundTone(bgTone, desiredRatio);
    }
    if (decreasingContrast) {
      answer = DynamicColor.foregroundTone(bgTone, desiredRatio);
    }
    if (color.isBackground && 50 <= answer && answer < 60) {
      answer = Contrast.ratioOfTones(49, bgTone) >= desiredRatio ? 49 : 60;
    }
    final secondBackground = color.secondBackground?.call(scheme);
    if (secondBackground == null) return answer;
    final bgTone1 = background.getTone(scheme);
    final bgTone2 = secondBackground.getTone(scheme);
    final upper = math.max(bgTone1, bgTone2);
    final lower = math.min(bgTone1, bgTone2);
    if (Contrast.ratioOfTones(upper, answer) >= desiredRatio &&
        Contrast.ratioOfTones(lower, answer) >= desiredRatio) {
      return answer;
    }
    final lightOption = Contrast.lighter(tone: upper, ratio: desiredRatio);
    final darkOption = Contrast.darker(tone: lower, ratio: desiredRatio);
    final availables = <double>[
      if (lightOption != -1) lightOption,
      if (darkOption != -1) darkOption,
    ];
    final prefersLight =
        DynamicColor.tonePrefersLightForeground(bgTone1) ||
        DynamicColor.tonePrefersLightForeground(bgTone2);
    if (prefersLight) return lightOption == -1 ? 100 : lightOption;
    if (availables.length == 1) return availables[0];
    return darkOption == -1 ? 0 : darkOption;
  }

  @override
  TonalPalette getPrimaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.CONTENT || Variant.FIDELITY => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        sourceColorHct.chroma,
      ),
      Variant.FRUIT_SALAD => TonalPalette.fromHueAndChroma(
        MathUtils.sanitizeDegreesDouble(sourceColorHct.hue - 50.0),
        48.0,
      ),
      Variant.MONOCHROME => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        0.0,
      ),
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        12.0,
      ),
      Variant.RAINBOW => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        48.0,
      ),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        36.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        MathUtils.sanitizeDegreesDouble(sourceColorHct.hue + 240),
        40,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        200.0,
      ),
      _ => throw ArgumentError(
        "$variant variant is not supported in current spec.",
      ),
    };
  }

  @override
  TonalPalette getSecondaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.CONTENT || Variant.FIDELITY => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        math.max(sourceColorHct.chroma - 32.0, sourceColorHct.chroma * 0.5),
      ),
      Variant.FRUIT_SALAD => TonalPalette.fromHueAndChroma(
        MathUtils.sanitizeDegreesDouble(sourceColorHct.hue - 50.0),
        36.0,
      ),
      Variant.MONOCHROME => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        0.0,
      ),
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(sourceColorHct.hue, 8.0),
      Variant.RAINBOW => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        16.0,
      ),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        16.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        DynamicScheme.getRotatedHue(
          sourceColorHct,
          <double>[0, 21, 51, 121, 151, 191, 271, 321, 360],
          <double>[45, 95, 45, 20, 45, 90, 45, 45, 45],
        ),
        24.0,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        DynamicScheme.getRotatedHue(
          sourceColorHct,
          <double>[0, 41, 61, 101, 131, 181, 251, 301, 360],
          <double>[18, 15, 10, 12, 15, 18, 15, 12, 12],
        ),
        24.0,
      ),
      _ => throw ArgumentError(
        "$variant variant is not supported in current spec.",
      ),
    };
  }

  @override
  TonalPalette getTertiaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.CONTENT => TonalPalette.fromHct(
        DislikeAnalyzer.fixIfDisliked(
          TemperatureCache(sourceColorHct).analogous(count: 3, divisions: 6)[2],
        ),
      ),
      Variant.FIDELITY => TonalPalette.fromHct(
        DislikeAnalyzer.fixIfDisliked(
          TemperatureCache(sourceColorHct).complement,
        ),
      ),
      Variant.FRUIT_SALAD => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        36.0,
      ),
      Variant.MONOCHROME => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        0.0,
      ),
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        16.0,
      ),
      Variant.RAINBOW || Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        MathUtils.sanitizeDegreesDouble(sourceColorHct.hue + 60.0),
        24.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        DynamicScheme.getRotatedHue(
          sourceColorHct,
          <double>[0, 21, 51, 121, 151, 191, 271, 321, 360],
          <double>[120, 120, 20, 45, 20, 15, 20, 120, 120],
        ),
        32.0,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        DynamicScheme.getRotatedHue(
          sourceColorHct,
          <double>[0, 41, 61, 101, 131, 181, 251, 301, 360],
          <double>[35, 30, 20, 25, 30, 35, 30, 25, 25],
        ),
        32.0,
      ),
      _ => throw ArgumentError(
        "$variant variant is not supported in current spec.",
      ),
    };
  }

  @override
  TonalPalette getNeutralPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.CONTENT || Variant.FIDELITY => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        sourceColorHct.chroma / 8.0,
      ),
      Variant.FRUIT_SALAD => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        10.0,
      ),
      Variant.MONOCHROME => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        0.0,
      ),
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(sourceColorHct.hue, 2.0),
      Variant.RAINBOW => TonalPalette.fromHueAndChroma(sourceColorHct.hue, 0.0),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        6.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        MathUtils.sanitizeDegreesDouble(sourceColorHct.hue + 15),
        8,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(sourceColorHct.hue, 10),
      _ => throw ArgumentError(
        "$variant variant is not supported in current spec.",
      ),
    };
  }

  @override
  TonalPalette getNeutralVariantPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.CONTENT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        (sourceColorHct.chroma / 8.0) + 4.0,
      ),
      Variant.FIDELITY => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        (sourceColorHct.chroma / 8.0) + 4.0,
      ),
      Variant.FRUIT_SALAD => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        16.0,
      ),
      Variant.MONOCHROME => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        0.0,
      ),
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(sourceColorHct.hue, 2.0),
      Variant.RAINBOW => TonalPalette.fromHueAndChroma(sourceColorHct.hue, 0.0),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        8.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        MathUtils.sanitizeDegreesDouble(sourceColorHct.hue + 15),
        12,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(sourceColorHct.hue, 12),
      _ => throw ArgumentError(
        "$variant variant is not supported in current spec.",
      ),
    };
  }

  @override
  TonalPalette? getErrorPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.CONTENT ||
      Variant.FIDELITY ||
      Variant.FRUIT_SALAD ||
      Variant.MONOCHROME ||
      Variant.NEUTRAL ||
      Variant.RAINBOW ||
      Variant.TONAL_SPOT ||
      Variant.EXPRESSIVE ||
      Variant.VIBRANT => null,
      _ => throw ArgumentError(
        "$variant variant is not supported in current spec.",
      ),
    };
  }
}
