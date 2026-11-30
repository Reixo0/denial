// Ported to Dart for Denial from material-color-utilities
// java/dynamiccolor/MaterialDynamicColors.java (commit 0f07b6875998), Apache License 2.0.
// ignore_for_file: constant_identifier_names, non_constant_identifier_names

part of 'monet.dart';

/*
 * Copyright 2023 Google LLC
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

/* Named colors, otherwise known as tokens, or roles, in the Material Design system. */
class MaterialDynamicColors {
  static final ColorSpec colorSpec = ColorSpec2026();

  DynamicColor highestSurface(DynamicScheme s) {
    return colorSpec.highestSurface(s);
  }

  ////////////////////////////////////////////////////////////////
  // Main Palettes                                              //
  ////////////////////////////////////////////////////////////////

  DynamicColor primaryPaletteKeyColor() {
    return colorSpec.primaryPaletteKeyColor();
  }

  DynamicColor secondaryPaletteKeyColor() {
    return colorSpec.secondaryPaletteKeyColor();
  }

  DynamicColor tertiaryPaletteKeyColor() {
    return colorSpec.tertiaryPaletteKeyColor();
  }

  DynamicColor neutralPaletteKeyColor() {
    return colorSpec.neutralPaletteKeyColor();
  }

  DynamicColor neutralVariantPaletteKeyColor() {
    return colorSpec.neutralVariantPaletteKeyColor();
  }

  DynamicColor errorPaletteKeyColor() {
    return colorSpec.errorPaletteKeyColor();
  }

  ////////////////////////////////////////////////////////////////
  // Surfaces [S]                                               //
  ////////////////////////////////////////////////////////////////

  DynamicColor background() {
    return colorSpec.background();
  }

  DynamicColor onBackground() {
    return colorSpec.onBackground();
  }

  DynamicColor surface() {
    return colorSpec.surface();
  }

  DynamicColor surfaceDim() {
    return colorSpec.surfaceDim();
  }

  DynamicColor surfaceBright() {
    return colorSpec.surfaceBright();
  }

  DynamicColor surfaceContainerLowest() {
    return colorSpec.surfaceContainerLowest();
  }

  DynamicColor surfaceContainerLow() {
    return colorSpec.surfaceContainerLow();
  }

  DynamicColor surfaceContainer() {
    return colorSpec.surfaceContainer();
  }

  DynamicColor surfaceContainerHigh() {
    return colorSpec.surfaceContainerHigh();
  }

  DynamicColor surfaceContainerHighest() {
    return colorSpec.surfaceContainerHighest();
  }

  DynamicColor onSurface() {
    return colorSpec.onSurface();
  }

  DynamicColor surfaceVariant() {
    return colorSpec.surfaceVariant();
  }

  DynamicColor onSurfaceVariant() {
    return colorSpec.onSurfaceVariant();
  }

  DynamicColor inverseSurface() {
    return colorSpec.inverseSurface();
  }

  DynamicColor inverseOnSurface() {
    return colorSpec.inverseOnSurface();
  }

  DynamicColor outline() {
    return colorSpec.outline();
  }

  DynamicColor outlineVariant() {
    return colorSpec.outlineVariant();
  }

  DynamicColor shadow() {
    return colorSpec.shadow();
  }

  DynamicColor scrim() {
    return colorSpec.scrim();
  }

  DynamicColor surfaceTint() {
    return colorSpec.surfaceTint();
  }

  ////////////////////////////////////////////////////////////////
  // Primaries [P]                                              //
  ////////////////////////////////////////////////////////////////

  DynamicColor primary() {
    return colorSpec.primary();
  }

  DynamicColor? primaryDim() {
    return colorSpec.primaryDim();
  }

  DynamicColor onPrimary() {
    return colorSpec.onPrimary();
  }

  DynamicColor primaryContainer() {
    return colorSpec.primaryContainer();
  }

  DynamicColor onPrimaryContainer() {
    return colorSpec.onPrimaryContainer();
  }

  DynamicColor inversePrimary() {
    return colorSpec.inversePrimary();
  }

  /////////////////////////////////////////////////////////////////
  // Primary Fixed Colors [PF]                                   //
  /////////////////////////////////////////////////////////////////

  DynamicColor primaryFixed() {
    return colorSpec.primaryFixed();
  }

  DynamicColor primaryFixedDim() {
    return colorSpec.primaryFixedDim();
  }

  DynamicColor onPrimaryFixed() {
    return colorSpec.onPrimaryFixed();
  }

  DynamicColor onPrimaryFixedVariant() {
    return colorSpec.onPrimaryFixedVariant();
  }

  ////////////////////////////////////////////////////////////////
  // Secondaries [Q]                                            //
  ////////////////////////////////////////////////////////////////

  DynamicColor secondary() {
    return colorSpec.secondary();
  }

  DynamicColor? secondaryDim() {
    return colorSpec.secondaryDim();
  }

  DynamicColor onSecondary() {
    return colorSpec.onSecondary();
  }

  DynamicColor secondaryContainer() {
    return colorSpec.secondaryContainer();
  }

  DynamicColor onSecondaryContainer() {
    return colorSpec.onSecondaryContainer();
  }

  /////////////////////////////////////////////////////////////////
  // Secondary Fixed Colors [QF]                                 //
  /////////////////////////////////////////////////////////////////

  DynamicColor secondaryFixed() {
    return colorSpec.secondaryFixed();
  }

  DynamicColor secondaryFixedDim() {
    return colorSpec.secondaryFixedDim();
  }

  DynamicColor onSecondaryFixed() {
    return colorSpec.onSecondaryFixed();
  }

  DynamicColor onSecondaryFixedVariant() {
    return colorSpec.onSecondaryFixedVariant();
  }

  ////////////////////////////////////////////////////////////////
  // Tertiaries [T]                                             //
  ////////////////////////////////////////////////////////////////

  DynamicColor tertiary() {
    return colorSpec.tertiary();
  }

  DynamicColor? tertiaryDim() {
    return colorSpec.tertiaryDim();
  }

  DynamicColor onTertiary() {
    return colorSpec.onTertiary();
  }

  DynamicColor tertiaryContainer() {
    return colorSpec.tertiaryContainer();
  }

  DynamicColor onTertiaryContainer() {
    return colorSpec.onTertiaryContainer();
  }

  /////////////////////////////////////////////////////////////////
  // Tertiary Fixed Colors [TF]                                  //
  /////////////////////////////////////////////////////////////////

  DynamicColor tertiaryFixed() {
    return colorSpec.tertiaryFixed();
  }

  DynamicColor tertiaryFixedDim() {
    return colorSpec.tertiaryFixedDim();
  }

  DynamicColor onTertiaryFixed() {
    return colorSpec.onTertiaryFixed();
  }

  DynamicColor onTertiaryFixedVariant() {
    return colorSpec.onTertiaryFixedVariant();
  }

  ////////////////////////////////////////////////////////////////
  // Errors [E]                                                 //
  ////////////////////////////////////////////////////////////////

  DynamicColor error() {
    return colorSpec.error();
  }

  DynamicColor? errorDim() {
    return colorSpec.errorDim();
  }

  DynamicColor onError() {
    return colorSpec.onError();
  }

  DynamicColor errorContainer() {
    return colorSpec.errorContainer();
  }

  DynamicColor onErrorContainer() {
    return colorSpec.onErrorContainer();
  }

  ////////////////////////////////////////////////////////////////
  // Android-only colors                                        //
  ////////////////////////////////////////////////////////////////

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
  DynamicColor controlActivated() {
    return colorSpec.controlActivated();
  }

  // colorControlNormal documented as textColorSecondary in M3 & GM3.
  // In Material, textColorSecondary points to onSurfaceVariant in the non-disabled state,
  // which is Neutral Variant T30/80 in light/dark.
  DynamicColor controlNormal() {
    return colorSpec.controlNormal();
  }

  // colorControlHighlight documented, in both M3 & GM3:
  // Light mode: #1f000000 dark mode: #33ffffff.
  // These are black and white with some alpha.
  // 1F hex = 31 decimal; 31 / 255 = 12% alpha.
  // 33 hex = 51 decimal; 51 / 255 = 20% alpha.
  // DynamicColors do not support alpha currently, and _may_ not need it for this use case,
  // depending on how MDC resolved alpha for the other cases.
  // Returning black in dark mode, white in light mode.
  DynamicColor controlHighlight() {
    return colorSpec.controlHighlight();
  }

  // textColorPrimaryInverse documented, in both M3 & GM3, documented as N10/N90.
  DynamicColor textPrimaryInverse() {
    return colorSpec.textPrimaryInverse();
  }

  // textColorSecondaryInverse and textColorTertiaryInverse both documented, in both M3 & GM3, as
  // NV30/NV80
  DynamicColor textSecondaryAndTertiaryInverse() {
    return colorSpec.textSecondaryAndTertiaryInverse();
  }

  // textColorPrimaryInverseDisableOnly documented, in both M3 & GM3, as N10/N90
  DynamicColor textPrimaryInverseDisableOnly() {
    return colorSpec.textPrimaryInverseDisableOnly();
  }

  // textColorSecondaryInverse and textColorTertiaryInverse in disabled state both documented,
  // in both M3 & GM3, as N10/N90
  DynamicColor textSecondaryAndTertiaryInverseDisabled() {
    return colorSpec.textSecondaryAndTertiaryInverseDisabled();
  }

  // textColorHintInverse documented, in both M3 & GM3, as N10/N90
  DynamicColor textHintInverse() {
    return colorSpec.textHintInverse();
  }

  ////////////////////////////////////////////////////////////////
  // All Colors                                                 //
  ////////////////////////////////////////////////////////////////

  /* All dynamic colors in Material Design system. */
  List<DynamicColor? Function()> allDynamicColors() {
    return <DynamicColor? Function()>[
      primaryPaletteKeyColor,
      secondaryPaletteKeyColor,
      tertiaryPaletteKeyColor,
      neutralPaletteKeyColor,
      neutralVariantPaletteKeyColor,
      errorPaletteKeyColor,
      background,
      onBackground,
      surface,
      surfaceDim,
      surfaceBright,
      surfaceContainerLowest,
      surfaceContainerLow,
      surfaceContainer,
      surfaceContainerHigh,
      surfaceContainerHighest,
      onSurface,
      surfaceVariant,
      onSurfaceVariant,
      outline,
      outlineVariant,
      inverseSurface,
      inverseOnSurface,
      shadow,
      scrim,
      surfaceTint,
      primary,
      primaryDim,
      onPrimary,
      primaryContainer,
      onPrimaryContainer,
      primaryFixed,
      primaryFixedDim,
      onPrimaryFixed,
      onPrimaryFixedVariant,
      inversePrimary,
      secondary,
      secondaryDim,
      onSecondary,
      secondaryContainer,
      onSecondaryContainer,
      secondaryFixed,
      secondaryFixedDim,
      onSecondaryFixed,
      onSecondaryFixedVariant,
      tertiary,
      tertiaryDim,
      onTertiary,
      tertiaryContainer,
      onTertiaryContainer,
      tertiaryFixed,
      tertiaryFixedDim,
      onTertiaryFixed,
      onTertiaryFixedVariant,
      error,
      errorDim,
      onError,
      errorContainer,
      onErrorContainer,
      controlActivated,
      controlNormal,
      controlHighlight,
      textPrimaryInverse,
      textSecondaryAndTertiaryInverse,
      textPrimaryInverseDisableOnly,
      textSecondaryAndTertiaryInverseDisabled,
      textHintInverse,
    ];
  }
}
