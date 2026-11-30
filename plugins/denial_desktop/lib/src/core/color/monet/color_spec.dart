// Ported to Dart for Denial from material-color-utilities
// java/dynamiccolor/ColorSpec.java (commit 0f07b6875998), Apache License 2.0.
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

/* An interface defining all the necessary methods that could be different between specs. */
abstract class ColorSpec {
  /* All available spec versions. */

  ////////////////////////////////////////////////////////////////
  // Main Palettes                                              //
  ////////////////////////////////////////////////////////////////

  DynamicColor primaryPaletteKeyColor();

  DynamicColor secondaryPaletteKeyColor();

  DynamicColor tertiaryPaletteKeyColor();

  DynamicColor neutralPaletteKeyColor();

  DynamicColor neutralVariantPaletteKeyColor();

  DynamicColor errorPaletteKeyColor();

  ////////////////////////////////////////////////////////////////
  // Surfaces [S]                                               //
  ////////////////////////////////////////////////////////////////

  DynamicColor background();

  DynamicColor onBackground();

  DynamicColor surface();

  DynamicColor surfaceDim();

  DynamicColor surfaceBright();

  DynamicColor surfaceContainerLowest();

  DynamicColor surfaceContainerLow();

  DynamicColor surfaceContainer();

  DynamicColor surfaceContainerHigh();

  DynamicColor surfaceContainerHighest();

  DynamicColor onSurface();

  DynamicColor surfaceVariant();

  DynamicColor onSurfaceVariant();

  DynamicColor inverseSurface();

  DynamicColor inverseOnSurface();

  DynamicColor outline();

  DynamicColor outlineVariant();

  DynamicColor shadow();

  DynamicColor scrim();

  DynamicColor surfaceTint();

  ////////////////////////////////////////////////////////////////
  // Primaries [P]                                              //
  ////////////////////////////////////////////////////////////////

  DynamicColor primary();

  DynamicColor? primaryDim();

  DynamicColor onPrimary();

  DynamicColor primaryContainer();

  DynamicColor onPrimaryContainer();

  DynamicColor inversePrimary();

  ////////////////////////////////////////////////////////////////
  // Secondaries [Q]                                            //
  ////////////////////////////////////////////////////////////////

  DynamicColor secondary();

  DynamicColor? secondaryDim();

  DynamicColor onSecondary();

  DynamicColor secondaryContainer();

  DynamicColor onSecondaryContainer();

  ////////////////////////////////////////////////////////////////
  // Tertiaries [T]                                             //
  ////////////////////////////////////////////////////////////////

  DynamicColor tertiary();

  DynamicColor? tertiaryDim();

  DynamicColor onTertiary();

  DynamicColor tertiaryContainer();

  DynamicColor onTertiaryContainer();

  ////////////////////////////////////////////////////////////////
  // Errors [E]                                                 //
  ////////////////////////////////////////////////////////////////

  DynamicColor error();

  DynamicColor? errorDim();

  DynamicColor onError();

  DynamicColor errorContainer();

  DynamicColor onErrorContainer();

  ////////////////////////////////////////////////////////////////
  // Primary Fixed Colors [PF]                                  //
  ////////////////////////////////////////////////////////////////

  DynamicColor primaryFixed();

  DynamicColor primaryFixedDim();

  DynamicColor onPrimaryFixed();

  DynamicColor onPrimaryFixedVariant();

  ////////////////////////////////////////////////////////////////
  // Secondary Fixed Colors [QF]                                //
  ////////////////////////////////////////////////////////////////

  DynamicColor secondaryFixed();

  DynamicColor secondaryFixedDim();

  DynamicColor onSecondaryFixed();

  DynamicColor onSecondaryFixedVariant();

  ////////////////////////////////////////////////////////////////
  // Tertiary Fixed Colors [TF]                                 //
  ////////////////////////////////////////////////////////////////

  DynamicColor tertiaryFixed();

  DynamicColor tertiaryFixedDim();

  DynamicColor onTertiaryFixed();

  DynamicColor onTertiaryFixedVariant();

  //////////////////////////////////////////////////////////////////
  // Android-only Colors                                          //
  //////////////////////////////////////////////////////////////////

  DynamicColor controlActivated();

  DynamicColor controlNormal();

  DynamicColor controlHighlight();

  DynamicColor textPrimaryInverse();

  DynamicColor textSecondaryAndTertiaryInverse();

  DynamicColor textPrimaryInverseDisableOnly();

  DynamicColor textSecondaryAndTertiaryInverseDisabled();

  DynamicColor textHintInverse();

  ////////////////////////////////////////////////////////////////
  // Other                                                      //
  ////////////////////////////////////////////////////////////////

  DynamicColor highestSurface(DynamicScheme s);

  /////////////////////////////////////////////////////////////////
  // Color value calculations                                    //
  /////////////////////////////////////////////////////////////////

  Hct getHct(DynamicScheme scheme, DynamicColor color);

  double getTone(DynamicScheme scheme, DynamicColor color);

  //////////////////////////////////////////////////////////////////
  // Scheme Palettes                                              //
  //////////////////////////////////////////////////////////////////

  TonalPalette getPrimaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  );

  TonalPalette getSecondaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  );

  TonalPalette getTertiaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  );

  TonalPalette getNeutralPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  );

  TonalPalette getNeutralVariantPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  );

  TonalPalette? getErrorPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  );
}

enum SpecVersion { SPEC_2021, SPEC_2025, SPEC_2026 }
