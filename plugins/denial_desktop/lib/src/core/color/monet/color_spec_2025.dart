// Ported to Dart for Denial from material-color-utilities
// java/dynamiccolor/ColorSpec2025.java (commit 0f07b6875998), Apache License 2.0.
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

/* {@link ColorSpec} implementation for the 2025 spec. */
class ColorSpec2025 extends ColorSpec2021 {
  ////////////////////////////////////////////////////////////////
  // Surfaces [S]                                               //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor background() {
    // Remapped to surface for 2025 spec.
    DynamicColor color2025 = surface()
        .toBuilder()
        .setName("background")
        .build();
    return super
        .background()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor onBackground() {
    // Remapped to onSurface for 2025 spec.
    DynamicColorBuilder color2025Builder = onSurface().toBuilder().setName(
      "on_background",
    );
    color2025Builder.setTone((s) {
      return s.platform == Platform.WATCH ? 100.0 : onSurface().getTone(s);
    });
    return super
        .onBackground()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025Builder.build())
        .build();
  }

  @override
  DynamicColor surface() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("surface")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) {
          if (s.platform == Platform.PHONE) {
            if (s.isDark) {
              return 4.0;
            } else {
              if (HctHue.isYellow(s.neutralPalette.hue)) {
                return 99.0;
              } else if (s.variant == Variant.VIBRANT) {
                return 97.0;
              } else {
                return 98.0;
              }
            }
          } else {
            return 0.0;
          }
        })
        .setIsBackground(true)
        .build();
    return super
        .surface()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor surfaceDim() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("surface_dim")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) {
          if (s.isDark || s.platform == Platform.WATCH) {
            return 4.0;
          } else {
            if (HctHue.isYellow(s.neutralPalette.hue)) {
              return 90.0;
            } else if (s.variant == Variant.VIBRANT) {
              return 85.0;
            } else {
              return 87.0;
            }
          }
        })
        .setIsBackground(true)
        .setChromaMultiplier((s) {
          if (!s.isDark && s.platform == Platform.PHONE) {
            if (s.variant == Variant.NEUTRAL) {
              return 2.5;
            } else if (s.variant == Variant.TONAL_SPOT) {
              return 1.7;
            } else if (s.variant == Variant.EXPRESSIVE) {
              return HctHue.isYellow(s.neutralPalette.hue) ? 2.7 : 1.75;
            } else if (s.variant == Variant.VIBRANT) {
              return 1.36;
            }
          }
          return 1.0;
        })
        .build();
    return super
        .surfaceDim()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor surfaceBright() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("surface_bright")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) {
          if (s.isDark || s.platform == Platform.WATCH) {
            return 18.0;
          } else {
            if (HctHue.isYellow(s.neutralPalette.hue)) {
              return 99.0;
            } else if (s.variant == Variant.VIBRANT) {
              return 97.0;
            } else {
              return 98.0;
            }
          }
        })
        .setIsBackground(true)
        .setChromaMultiplier((s) {
          if (s.isDark || s.platform == Platform.WATCH) {
            if (s.variant == Variant.NEUTRAL) {
              return 2.5;
            } else if (s.variant == Variant.TONAL_SPOT) {
              return 1.7;
            } else if (s.variant == Variant.EXPRESSIVE) {
              return HctHue.isYellow(s.neutralPalette.hue) ? 2.7 : 1.75;
            } else if (s.variant == Variant.VIBRANT) {
              return 1.36;
            }
          }
          return 1.0;
        })
        .build();
    return super
        .surfaceBright()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor surfaceContainerLowest() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("surface_container_lowest")
        .setPalette((s) => s.neutralPalette)
        .setTone(
          (s) => (s.isDark || s.platform == Platform.WATCH) ? 0.0 : 100.0,
        )
        .setIsBackground(true)
        .build();
    return super
        .surfaceContainerLowest()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor surfaceContainerLow() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("surface_container_low")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) {
          if (s.platform == Platform.PHONE) {
            if (s.isDark) {
              return 6.0;
            } else {
              if (HctHue.isYellow(s.neutralPalette.hue)) {
                return 98.0;
              } else if (s.variant == Variant.VIBRANT) {
                return 95.0;
              } else {
                return 96.0;
              }
            }
          } else {
            return 15.0;
          }
        })
        .setIsBackground(true)
        .setChromaMultiplier((s) {
          if (s.platform == Platform.PHONE) {
            if (s.variant == Variant.NEUTRAL) {
              return 1.3;
            } else if (s.variant == Variant.TONAL_SPOT) {
              return 1.25;
            } else if (s.variant == Variant.EXPRESSIVE) {
              return HctHue.isYellow(s.neutralPalette.hue) ? 1.3 : 1.15;
            } else if (s.variant == Variant.VIBRANT) {
              return 1.08;
            }
          }
          return 1.0;
        })
        .build();
    return super
        .surfaceContainerLow()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor surfaceContainer() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("surface_container")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) {
          if (s.platform == Platform.PHONE) {
            if (s.isDark) {
              return 9.0;
            } else {
              if (HctHue.isYellow(s.neutralPalette.hue)) {
                return 96.0;
              } else if (s.variant == Variant.VIBRANT) {
                return 92.0;
              } else {
                return 94.0;
              }
            }
          } else {
            return 20.0;
          }
        })
        .setIsBackground(true)
        .setChromaMultiplier((s) {
          if (s.platform == Platform.PHONE) {
            if (s.variant == Variant.NEUTRAL) {
              return 1.6;
            } else if (s.variant == Variant.TONAL_SPOT) {
              return 1.4;
            } else if (s.variant == Variant.EXPRESSIVE) {
              return HctHue.isYellow(s.neutralPalette.hue) ? 1.6 : 1.3;
            } else if (s.variant == Variant.VIBRANT) {
              return 1.15;
            }
          }
          return 1.0;
        })
        .build();
    return super
        .surfaceContainer()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor surfaceContainerHigh() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("surface_container_high")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) {
          if (s.platform == Platform.PHONE) {
            if (s.isDark) {
              return 12.0;
            } else {
              if (HctHue.isYellow(s.neutralPalette.hue)) {
                return 94.0;
              } else if (s.variant == Variant.VIBRANT) {
                return 90.0;
              } else {
                return 92.0;
              }
            }
          } else {
            return 25.0;
          }
        })
        .setIsBackground(true)
        .setChromaMultiplier((s) {
          if (s.platform == Platform.PHONE) {
            if (s.variant == Variant.NEUTRAL) {
              return 1.9;
            } else if (s.variant == Variant.TONAL_SPOT) {
              return 1.5;
            } else if (s.variant == Variant.EXPRESSIVE) {
              return HctHue.isYellow(s.neutralPalette.hue) ? 1.95 : 1.45;
            } else if (s.variant == Variant.VIBRANT) {
              return 1.22;
            }
          }
          return 1.0;
        })
        .build();
    return super
        .surfaceContainerHigh()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor surfaceContainerHighest() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("surface_container_highest")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) {
          if (s.isDark || s.platform == Platform.WATCH) {
            return 15.0;
          } else {
            if (HctHue.isYellow(s.neutralPalette.hue)) {
              return 92.0;
            } else if (s.variant == Variant.VIBRANT) {
              return 88.0;
            } else {
              return 90.0;
            }
          }
        })
        .setIsBackground(true)
        .setChromaMultiplier((s) {
          if (s.variant == Variant.NEUTRAL) {
            return 2.2;
          } else if (s.variant == Variant.TONAL_SPOT) {
            return 1.7;
          } else if (s.variant == Variant.EXPRESSIVE) {
            return HctHue.isYellow(s.neutralPalette.hue) ? 2.3 : 1.6;
          } else if (s.variant == Variant.VIBRANT) {
            return 1.29;
          }
          return 1.0;
        })
        .build();
    return super
        .surfaceContainerHighest()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor onSurface() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_surface")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) {
          if (s.platform == Platform.PHONE && s.variant == Variant.VIBRANT) {
            return tMaxC(s.neutralPalette, 0, 100, 1.1);
          } else {
            return DynamicColor.getInitialToneFromBackground((scheme) {
              if (scheme.platform == Platform.PHONE) {
                return scheme.isDark ? surfaceBright() : surfaceDim();
              } else {
                return surfaceContainerHigh();
              }
            })(s);
          }
        })
        .setChromaMultiplier((s) {
          if (s.platform == Platform.PHONE) {
            if (s.variant == Variant.NEUTRAL) {
              return 2.2;
            } else if (s.variant == Variant.TONAL_SPOT) {
              return 1.7;
            } else if (s.variant == Variant.EXPRESSIVE) {
              return HctHue.isYellow(s.neutralPalette.hue)
                  ? (s.isDark ? 3.0 : 2.3)
                  : 1.6;
            }
          }
          return 1.0;
        })
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? (s.isDark ? getContrastCurve(11) : getContrastCurve(9))
              : ContrastCurve(4.5, 9.0, 11.0, 21.0),
        )
        .build();
    return super
        .onSurface()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor surfaceVariant() {
    // Remapped to surfaceContainerHighest for 2025 spec.
    DynamicColor color2025 = surfaceContainerHighest()
        .toBuilder()
        .setName("surface_variant")
        .build();
    return super
        .surfaceVariant()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor onSurfaceVariant() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_surface_variant")
        .setPalette(
          (s) => s.platform == Platform.WATCH
              ? s.neutralVariantPalette
              : s.neutralPalette,
        )
        .setChromaMultiplier((s) {
          if (s.platform == Platform.PHONE) {
            if (s.variant == Variant.NEUTRAL) {
              return 2.2;
            } else if (s.variant == Variant.TONAL_SPOT) {
              return 1.7;
            } else if (s.variant == Variant.EXPRESSIVE) {
              return HctHue.isYellow(s.neutralPalette.hue)
                  ? (s.isDark ? 3.0 : 2.3)
                  : 1.6;
            }
          }
          return 1.0;
        })
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? (s.isDark ? getContrastCurve(6) : getContrastCurve(4.5))
              : ContrastCurve(3.0, 7.0, 7.0, 11.0),
        )
        .build();
    return super
        .onSurfaceVariant()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor inverseSurface() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("inverse_surface")
        .setPalette((s) => s.neutralPalette)
        .setTone((s) => (s.isDark || s.platform == Platform.WATCH) ? 98.0 : 4.0)
        .setIsBackground(true)
        .build();
    return super
        .inverseSurface()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor inverseOnSurface() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("inverse_on_surface")
        .setPalette((s) => s.neutralPalette)
        .setBackground((s) => inverseSurface())
        .setContrastCurve((s) => getContrastCurve(7))
        .build();
    return super
        .inverseOnSurface()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor outline() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("outline")
        .setPalette(
          (s) => s.platform == Platform.WATCH
              ? s.neutralVariantPalette
              : s.neutralPalette,
        )
        .setChromaMultiplier((s) {
          if (s.platform == Platform.PHONE) {
            if (s.variant == Variant.NEUTRAL) {
              return 2.2;
            } else if (s.variant == Variant.TONAL_SPOT) {
              return 1.7;
            } else if (s.variant == Variant.EXPRESSIVE) {
              return HctHue.isYellow(s.neutralPalette.hue)
                  ? (s.isDark ? 3.0 : 2.3)
                  : 1.6;
            }
          }
          return 1.0;
        })
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(3)
              : ContrastCurve(1.5, 4.5, 4.5, 7.0),
        )
        .build();
    return super
        .outline()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor outlineVariant() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("outline_variant")
        .setPalette(
          (s) => s.platform == Platform.WATCH
              ? s.neutralVariantPalette
              : s.neutralPalette,
        )
        .setChromaMultiplier((s) {
          if (s.platform == Platform.PHONE) {
            if (s.variant == Variant.NEUTRAL) {
              return 2.2;
            } else if (s.variant == Variant.TONAL_SPOT) {
              return 1.7;
            } else if (s.variant == Variant.EXPRESSIVE) {
              return HctHue.isYellow(s.neutralPalette.hue)
                  ? (s.isDark ? 3.0 : 2.3)
                  : 1.6;
            }
          }
          return 1.0;
        })
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(1.5)
              : ContrastCurve(1.0, 3.0, 3.0, 4.5),
        )
        .build();
    return super
        .outlineVariant()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor surfaceTint() {
    // Remapped to primary for 2025 spec.
    DynamicColor color2025 = primary()
        .toBuilder()
        .setName("surface_tint")
        .build();
    return super
        .surfaceTint()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Primaries [P]                                              //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor primary() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("primary")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return s.variant == Variant.NEUTRAL
                ? 90.0
                : mainTone(
                    s.primaryPalette,
                    s.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
                  );
          } else if (s.variant == Variant.NEUTRAL) {
            return s.isDark ? 80.0 : 40.0;
          } else if (s.variant == Variant.TONAL_SPOT) {
            return s.isDark ? 80.0 : tMaxC(s.primaryPalette);
          } else if (s.variant == Variant.EXPRESSIVE) {
            return tMaxC(
              s.primaryPalette,
              0,
              s.isDark
                  ? (HctHue.isCyan(s.primaryPalette.hue) ? 88 : 98)
                  : (HctHue.isYellow(s.primaryPalette.hue) ? 25 : 98),
            );
          } else {
            // Variant.VIBRANT
            return tMaxC(
              s.primaryPalette,
              0,
              HctHue.isCyan(s.primaryPalette.hue) ? 88 : 98,
            );
          }
        })
        .setIsBackground(true)
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(4.5)
              : getContrastCurve(7),
        )
        .setToneDeltaPair(
          (s) => s.platform == Platform.PHONE
              ? ToneDeltaPair(
                  primaryContainer(),
                  primary(),
                  5.0,
                  TonePolarity.RELATIVE_LIGHTER,
                  DeltaConstraint.FARTHER,
                )
              : null,
        )
        .build();
    return super
        .primary()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor primaryDim() {
    return DynamicColorBuilder()
        .setName("primary_dim")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return s.variant == Variant.NEUTRAL
                ? 85.0
                : dimTone(
                    s.primaryPalette,
                    s.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
                  );
          } else if (s.variant == Variant.NEUTRAL) {
            return 85.0;
          } else if (s.variant == Variant.TONAL_SPOT) {
            return tMaxC(s.primaryPalette, 0, 90);
          } else {
            return tMaxC(s.primaryPalette);
          }
        })
        .setIsBackground(true)
        .setBackground((s) => surfaceContainerHigh())
        .setContrastCurve(
          (s) => s.platform == Platform.WATCH
              ? ContrastCurve(4.5, 4.5, 4.5, 4.5)
              : getContrastCurve(4.5),
        )
        .setToneDeltaPair(
          (s) => s.platform == Platform.WATCH
              ? null
              : ToneDeltaPair(
                  primaryDim(),
                  primary(),
                  5.0,
                  TonePolarity.DARKER,
                  DeltaConstraint.FARTHER,
                ),
        )
        .build();
  }

  @override
  DynamicColor onPrimary() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_primary")
        .setPalette((s) => s.primaryPalette)
        .setBackground(
          (s) => s.platform == Platform.PHONE ? primary() : primaryDim(),
        )
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(6)
              : getContrastCurve(7),
        )
        .build();
    return super
        .onPrimary()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor primaryContainer() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("primary_container")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return 30.0;
          } else if (s.variant == Variant.NEUTRAL) {
            return s.isDark ? 30.0 : 90.0;
          } else if (s.variant == Variant.TONAL_SPOT) {
            return s.isDark
                ? tMinC(s.primaryPalette, 35, 93)
                : tMaxC(s.primaryPalette, 0, 90);
          } else if (s.variant == Variant.EXPRESSIVE) {
            return s.isDark
                ? tMinC(s.primaryPalette, 30, 93)
                : tMaxC(
                    s.primaryPalette,
                    78,
                    HctHue.isCyan(s.primaryPalette.hue) ? 88 : 90,
                  );
          } else {
            // Variant.VIBRANT
            return s.isDark
                ? tMinC(s.primaryPalette, 66, 93)
                : tMaxC(
                    s.primaryPalette,
                    66,
                    HctHue.isCyan(s.primaryPalette.hue) ? 88 : 93,
                  );
          }
        })
        .setIsBackground(true)
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setToneDeltaPair(
          (s) => s.platform == Platform.WATCH
              ? ToneDeltaPair(
                  primaryContainer(),
                  primaryDim(),
                  10.0,
                  TonePolarity.DARKER,
                  DeltaConstraint.FARTHER,
                )
              : null,
        )
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? (s.contrastLevel > 0 ? getContrastCurve(1.5) : null)
              : ContrastCurve(1.0, 1.0, 3.0, 4.5),
        )
        .build();
    return super
        .primaryContainer()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor onPrimaryContainer() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_primary_container")
        .setPalette((s) => s.primaryPalette)
        .setBackground((s) => primaryContainer())
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(6)
              : ContrastCurve(3.0, 7.0, 7.0, 11.0),
        )
        .build();
    return super
        .onPrimaryContainer()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor inversePrimary() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("inverse_primary")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) => tMaxC(s.primaryPalette))
        .setBackground((s) => inverseSurface())
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(6)
              : getContrastCurve(7),
        )
        .build();
    return super
        .inversePrimary()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Secondaries [Q]                                            //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor secondary() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("secondary")
        .setPalette((s) => s.secondaryPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return s.variant == Variant.NEUTRAL
                ? 90.0
                : mainTone(s.secondaryPalette, 90.0);
          } else if (s.variant == Variant.NEUTRAL) {
            return s.isDark
                ? tMinC(s.secondaryPalette, 0, 98)
                : tMaxC(s.secondaryPalette);
          } else if (s.variant == Variant.VIBRANT) {
            return tMaxC(s.secondaryPalette, 0, s.isDark ? 90 : 98);
          } else {
            // Variant.EXPRESSIVE and Variant.TONAL_SPOT
            return s.isDark ? 80.0 : tMaxC(s.secondaryPalette);
          }
        })
        .setIsBackground(true)
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(4.5)
              : getContrastCurve(7),
        )
        .setToneDeltaPair(
          (s) => s.platform == Platform.PHONE
              ? ToneDeltaPair(
                  secondaryContainer(),
                  secondary(),
                  5.0,
                  TonePolarity.RELATIVE_LIGHTER,
                  DeltaConstraint.FARTHER,
                )
              : null,
        )
        .build();
    return super
        .secondary()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  /*?*/
  @override
  DynamicColor secondaryDim() {
    return DynamicColorBuilder()
        .setName("secondary_dim")
        .setPalette((s) => s.secondaryPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return s.variant == Variant.NEUTRAL
                ? 85.0
                : dimTone(s.secondaryPalette, 90.0);
          } else if (s.variant == Variant.NEUTRAL) {
            return 85.0;
          } else {
            return tMaxC(s.secondaryPalette, 0, 90);
          }
        })
        .setIsBackground(true)
        .setBackground((s) => surfaceContainerHigh())
        .setContrastCurve(
          (s) => s.platform == Platform.WATCH
              ? ContrastCurve(4.5, 4.5, 4.5, 4.5)
              : getContrastCurve(4.5),
        )
        .setToneDeltaPair(
          (s) => s.platform == Platform.WATCH
              ? null
              : ToneDeltaPair(
                  secondaryDim(),
                  secondary(),
                  5.0,
                  TonePolarity.DARKER,
                  DeltaConstraint.FARTHER,
                ),
        )
        .build();
  }

  @override
  DynamicColor onSecondary() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_secondary")
        .setPalette((s) => s.secondaryPalette)
        .setBackground(
          (s) => s.platform == Platform.PHONE ? secondary() : secondaryDim(),
        )
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(6)
              : getContrastCurve(7),
        )
        .build();
    return super
        .onSecondary()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor secondaryContainer() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("secondary_container")
        .setPalette((s) => s.secondaryPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return 30.0;
          } else if (s.variant == Variant.VIBRANT) {
            return s.isDark
                ? tMinC(s.secondaryPalette, 30, 40)
                : tMaxC(s.secondaryPalette, 84, 90);
          } else if (s.variant == Variant.EXPRESSIVE) {
            return s.isDark ? 15.0 : tMaxC(s.secondaryPalette, 90, 95);
          } else {
            return s.isDark ? 25.0 : 90.0;
          }
        })
        .setIsBackground(true)
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setToneDeltaPair(
          (s) => s.platform == Platform.WATCH
              ? ToneDeltaPair(
                  secondaryContainer(),
                  secondaryDim(),
                  10.0,
                  TonePolarity.DARKER,
                  DeltaConstraint.FARTHER,
                )
              : null,
        )
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? (s.contrastLevel > 0 ? getContrastCurve(1.5) : null)
              : ContrastCurve(1.0, 1.0, 3.0, 4.5),
        )
        .build();
    return super
        .secondaryContainer()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor onSecondaryContainer() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_secondary_container")
        .setPalette((s) => s.secondaryPalette)
        .setBackground((s) => secondaryContainer())
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(6)
              : ContrastCurve(3.0, 7.0, 7.0, 11.0),
        )
        .build();
    return super
        .onSecondaryContainer()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Tertiaries [T]                                             //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor tertiary() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("tertiary")
        .setPalette((s) => s.tertiaryPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return mainTone(
              s.tertiaryPalette,
              s.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
            );
          } else if (s.variant == Variant.EXPRESSIVE ||
              s.variant == Variant.VIBRANT) {
            return tMaxC(
              s.tertiaryPalette,
              /* lowerBound= */ 0,
              /* upperBound= */ HctHue.isCyan(s.tertiaryPalette.hue)
                  ? 88
                  : (s.isDark ? 98 : 100),
            );
          } else {
            // Variant.NEUTRAL and Variant.TONAL_SPOT
            return s.isDark
                ? tMaxC(s.tertiaryPalette, 0, 98)
                : tMaxC(s.tertiaryPalette);
          }
        })
        .setIsBackground(true)
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(4.5)
              : getContrastCurve(7),
        )
        .setToneDeltaPair(
          (s) => s.platform == Platform.PHONE
              ? ToneDeltaPair(
                  tertiaryContainer(),
                  tertiary(),
                  5.0,
                  TonePolarity.RELATIVE_LIGHTER,
                  DeltaConstraint.FARTHER,
                )
              : null,
        )
        .build();
    return super
        .tertiary()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  /*?*/
  @override
  DynamicColor tertiaryDim() {
    return DynamicColorBuilder()
        .setName("tertiary_dim")
        .setPalette((s) => s.tertiaryPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return dimTone(
              s.tertiaryPalette,
              s.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
            );
          } else if (s.variant == Variant.TONAL_SPOT) {
            return tMaxC(s.tertiaryPalette, 0, 90);
          } else {
            return tMaxC(s.tertiaryPalette);
          }
        })
        .setIsBackground(true)
        .setBackground((s) => surfaceContainerHigh())
        .setContrastCurve(
          (s) => s.platform == Platform.WATCH
              ? ContrastCurve(4.5, 4.5, 4.5, 4.5)
              : getContrastCurve(4.5),
        )
        .setToneDeltaPair(
          (s) => s.platform == Platform.WATCH
              ? null
              : ToneDeltaPair(
                  tertiaryDim(),
                  tertiary(),
                  5.0,
                  TonePolarity.DARKER,
                  DeltaConstraint.FARTHER,
                ),
        )
        .build();
  }

  @override
  DynamicColor onTertiary() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_tertiary")
        .setPalette((s) => s.tertiaryPalette)
        .setBackground(
          (s) => s.platform == Platform.PHONE ? tertiary() : tertiaryDim(),
        )
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(6)
              : getContrastCurve(7),
        )
        .build();
    return super
        .onTertiary()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor tertiaryContainer() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("tertiary_container")
        .setPalette((s) => s.tertiaryPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return containerTone(
              s.tertiaryPalette,
              s.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
            );
          } else {
            if (s.variant == Variant.NEUTRAL) {
              return s.isDark
                  ? tMaxC(s.tertiaryPalette, 0, 93)
                  : tMaxC(s.tertiaryPalette, 0, 96);
            } else if (s.variant == Variant.TONAL_SPOT) {
              return tMaxC(s.tertiaryPalette, 0, s.isDark ? 93 : 100);
            } else if (s.variant == Variant.EXPRESSIVE) {
              return tMaxC(
                s.tertiaryPalette,
                /* lowerBound= */ 75,
                /* upperBound= */ HctHue.isCyan(s.tertiaryPalette.hue)
                    ? 88
                    : (s.isDark ? 93 : 100),
              );
            } else {
              // Variant.VIBRANT
              return s.isDark
                  ? tMaxC(s.tertiaryPalette, 0, 93)
                  : tMaxC(s.tertiaryPalette, 72, 100);
            }
          }
        })
        .setIsBackground(true)
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? (s.contrastLevel > 0 ? getContrastCurve(1.5) : null)
              : ContrastCurve(1.0, 1.0, 3.0, 4.5),
        )
        .build();
    return super
        .tertiaryContainer()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor onTertiaryContainer() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_tertiary_container")
        .setPalette((s) => s.tertiaryPalette)
        .setBackground((s) => tertiaryContainer())
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(6)
              : ContrastCurve(3.0, 7.0, 7.0, 11.0),
        )
        .build();
    return super
        .onTertiaryContainer()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Errors [E]                                                 //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor error() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("error")
        .setPalette((s) => s.errorPalette)
        .setTone((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark
                ? tMinC(s.errorPalette, 0, 98)
                : tMaxC(s.errorPalette);
          } else {
            double startingTone = DynamicColor.foregroundTone(
              25.0,
              /* ratio= */ 7.0,
            );
            return findDesiredChromaByTone(
              s.errorPalette.hue,
              s.errorPalette.chroma,
              startingTone,
              100.0,
            );
          }
        })
        .setIsBackground(true)
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(4.5)
              : ContrastCurve(3.0, 7.0, 7.0, 7.0),
        )
        .setToneDeltaPair(
          (s) => s.platform == Platform.PHONE
              ? ToneDeltaPair(
                  errorContainer(),
                  error(),
                  5.0,
                  TonePolarity.RELATIVE_LIGHTER,
                  DeltaConstraint.FARTHER,
                )
              : null,
        )
        .build();
    return super
        .error()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  /*?*/
  @override
  DynamicColor errorDim() {
    return DynamicColorBuilder()
        .setName("error_dim")
        .setPalette((s) => s.errorPalette)
        .setTone((s) => tMinC(s.errorPalette))
        .setIsBackground(true)
        .setBackground((s) => surfaceContainerHigh())
        .setContrastCurve((s) => getContrastCurve(4.5))
        .setToneDeltaPair(
          (s) => ToneDeltaPair(
            errorDim(),
            error(),
            5.0,
            TonePolarity.DARKER,
            DeltaConstraint.FARTHER,
          ),
        )
        .build();
  }

  @override
  DynamicColor onError() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_error")
        .setPalette((s) => s.errorPalette)
        .setBackground(
          (s) => s.platform == Platform.PHONE ? error() : errorDim(),
        )
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(6)
              : ContrastCurve(4.5, 7.0, 11.0, 21.0),
        )
        .build();
    return super
        .onError()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor errorContainer() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("error_container")
        .setPalette((s) => s.errorPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return 30.0;
          } else {
            return s.isDark
                ? tMinC(s.errorPalette, 30, 93)
                : tMaxC(s.errorPalette, 0, 90);
          }
        })
        .setIsBackground(true)
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setToneDeltaPair(
          (s) => s.platform == Platform.WATCH
              ? ToneDeltaPair(
                  errorContainer(),
                  errorDim(),
                  10.0,
                  TonePolarity.DARKER,
                  DeltaConstraint.FARTHER,
                )
              : null,
        )
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? (s.contrastLevel > 0 ? getContrastCurve(1.5) : null)
              : ContrastCurve(1.0, 1.0, 3.0, 4.5),
        )
        .build();
    return super
        .errorContainer()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor onErrorContainer() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_error_container")
        .setPalette((s) => s.errorPalette)
        .setBackground((s) => errorContainer())
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? getContrastCurve(4.5)
              : ContrastCurve(3.0, 7.0, 7.0, 11.0),
        )
        .build();
    return super
        .onErrorContainer()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Primary Fixed Colors [PF]                                  //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor primaryFixed() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("primary_fixed")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return s.variant == Variant.NEUTRAL
                ? 90.0
                : mainTone(
                    s.primaryPalette,
                    s.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
                  );
          }
          DynamicScheme tempS = DynamicScheme.from(
            s,
            /* isDark= */ false,
            /* contrastLevel= */ 0.0,
          );
          return primaryContainer().getTone(tempS);
        })
        .setIsBackground(true)
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? (s.contrastLevel > 0 ? getContrastCurve(1.5) : null)
              : ContrastCurve(7.0, 7.0, 7.0, 7.0),
        )
        .build();
    return super
        .primaryFixed()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor primaryFixedDim() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("primary_fixed_dim")
        .setPalette((s) => s.primaryPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return s.variant == Variant.NEUTRAL
                ? 85.0
                : dimTone(
                    s.primaryPalette,
                    s.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
                  );
          }
          return primaryFixed().getTone(s);
        })
        .setIsBackground(true)
        .setBackground(
          (s) => s.platform == Platform.WATCH ? surfaceContainerHigh() : null,
        )
        .setContrastCurve(
          (s) => s.platform == Platform.WATCH
              ? ContrastCurve(4.5, 4.5, 4.5, 4.5)
              : null,
        )
        .setToneDeltaPair(
          (s) => s.platform == Platform.WATCH
              ? null
              : ToneDeltaPair(
                  primaryFixedDim(),
                  primaryFixed(),
                  5.0,
                  TonePolarity.DARKER,
                  DeltaConstraint.EXACT,
                ),
        )
        .build();
    return super
        .primaryFixedDim()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor onPrimaryFixed() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_primary_fixed")
        .setPalette((s) => s.primaryPalette)
        .setBackground((s) => primaryFixedDim())
        .setSecondBackground(
          (s) => s.platform == Platform.WATCH ? primaryFixed() : null,
        )
        .setContrastCurve(
          (s) => s.platform == Platform.WATCH
              ? ContrastCurve(4.5, 7.0, 11.0, 21.0)
              : getContrastCurve(7),
        )
        .build();
    return super
        .onPrimaryFixed()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor onPrimaryFixedVariant() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_primary_fixed_variant")
        .setPalette((s) => s.primaryPalette)
        .setTone(
          (s) => s.platform == Platform.WATCH
              ? 30.0
              : DynamicColor.getInitialToneFromBackground(
                  (scheme) => primaryFixedDim(),
                )(s),
        )
        .setBackground((s) => primaryFixedDim())
        .setSecondBackground(
          (s) => s.platform == Platform.WATCH ? primaryFixed() : null,
        )
        .setContrastCurve(
          (s) => s.platform == Platform.WATCH
              ? ContrastCurve(3.0, 4.5, 7.0, 11.0)
              : getContrastCurve(4.5),
        )
        .build();
    return super
        .onPrimaryFixedVariant()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Secondary Fixed Colors [QF]                                //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor secondaryFixed() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("secondary_fixed")
        .setPalette((s) => s.secondaryPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return s.variant == Variant.NEUTRAL
                ? 90.0
                : mainTone(s.secondaryPalette, 90.0);
          }
          DynamicScheme tempS = DynamicScheme.from(
            s,
            /* isDark= */ false,
            /* contrastLevel= */ 0.0,
          );
          return secondaryContainer().getTone(tempS);
        })
        .setIsBackground(true)
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? (s.contrastLevel > 0 ? getContrastCurve(1.5) : null)
              : ContrastCurve(7.0, 7.0, 7.0, 7.0),
        )
        .build();
    return super
        .secondaryFixed()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor secondaryFixedDim() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("secondary_fixed_dim")
        .setPalette((s) => s.secondaryPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return s.variant == Variant.NEUTRAL
                ? 85.0
                : dimTone(s.secondaryPalette, 90.0);
          }
          return secondaryFixed().getTone(s);
        })
        .setIsBackground(true)
        .setBackground(
          (s) => s.platform == Platform.WATCH ? surfaceContainerHigh() : null,
        )
        .setContrastCurve(
          (s) => s.platform == Platform.WATCH
              ? ContrastCurve(4.5, 4.5, 4.5, 4.5)
              : null,
        )
        .setToneDeltaPair(
          (s) => s.platform == Platform.WATCH
              ? null
              : ToneDeltaPair(
                  secondaryFixedDim(),
                  secondaryFixed(),
                  5.0,
                  TonePolarity.DARKER,
                  DeltaConstraint.EXACT,
                ),
        )
        .build();
    return super
        .secondaryFixedDim()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor onSecondaryFixed() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_secondary_fixed")
        .setPalette((s) => s.secondaryPalette)
        .setBackground((s) => secondaryFixedDim())
        .setSecondBackground(
          (s) => s.platform == Platform.WATCH ? secondaryFixed() : null,
        )
        .setContrastCurve(
          (s) => s.platform == Platform.WATCH
              ? ContrastCurve(4.5, 7.0, 11.0, 21.0)
              : getContrastCurve(7),
        )
        .build();
    return super
        .onSecondaryFixed()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor onSecondaryFixedVariant() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_secondary_fixed_variant")
        .setPalette((s) => s.secondaryPalette)
        .setTone(
          (s) => s.platform == Platform.WATCH
              ? 30.0
              : DynamicColor.getInitialToneFromBackground(
                  (scheme) => secondaryFixedDim(),
                )(s),
        )
        .setBackground((s) => secondaryFixedDim())
        .setSecondBackground(
          (s) => s.platform == Platform.WATCH ? secondaryFixed() : null,
        )
        .setContrastCurve(
          (s) => s.platform == Platform.WATCH
              ? ContrastCurve(3.0, 4.5, 7.0, 11.0)
              : getContrastCurve(4.5),
        )
        .build();
    return super
        .onSecondaryFixedVariant()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Tertiary Fixed Colors [TF]                                 //
  ////////////////////////////////////////////////////////////////

  @override
  DynamicColor tertiaryFixed() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("tertiary_fixed")
        .setPalette((s) => s.tertiaryPalette)
        .setTone((s) {
          if (s.platform == Platform.WATCH) {
            return mainTone(
              s.tertiaryPalette,
              s.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
            );
          }
          DynamicScheme tempS = DynamicScheme.from(
            s,
            /* isDark= */ false,
            /* contrastLevel= */ 0.0,
          );
          return tertiaryContainer().getTone(tempS);
        })
        .setIsBackground(true)
        .setBackground((s) {
          if (s.platform == Platform.PHONE) {
            return s.isDark ? surfaceBright() : surfaceDim();
          } else {
            return surfaceContainerHigh();
          }
        })
        .setContrastCurve(
          (s) => s.platform == Platform.PHONE
              ? (s.contrastLevel > 0 ? getContrastCurve(1.5) : null)
              : ContrastCurve(7.0, 7.0, 7.0, 7.0),
        )
        .build();
    return super
        .tertiaryFixed()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor tertiaryFixedDim() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("tertiary_fixed_dim")
        .setPalette((s) => s.tertiaryPalette)
        .setTone(
          (s) => s.platform == Platform.WATCH
              ? dimTone(
                  s.tertiaryPalette,
                  s.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
                )
              : tertiaryFixed().getTone(s),
        )
        .setIsBackground(true)
        .setBackground(
          (s) => s.platform == Platform.WATCH ? surfaceContainerHigh() : null,
        )
        .setContrastCurve(
          (s) => s.platform == Platform.WATCH
              ? ContrastCurve(4.5, 4.5, 4.5, 4.5)
              : null,
        )
        .setToneDeltaPair(
          (s) => s.platform == Platform.WATCH
              ? null
              : ToneDeltaPair(
                  tertiaryFixedDim(),
                  tertiaryFixed(),
                  5.0,
                  TonePolarity.DARKER,
                  DeltaConstraint.EXACT,
                ),
        )
        .build();
    return super
        .tertiaryFixedDim()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor onTertiaryFixed() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_tertiary_fixed")
        .setPalette((s) => s.tertiaryPalette)
        .setBackground((s) => tertiaryFixedDim())
        .setSecondBackground(
          (s) => s.platform == Platform.WATCH ? tertiaryFixed() : null,
        )
        .setContrastCurve(
          (s) => s.platform == Platform.WATCH
              ? ContrastCurve(4.5, 7.0, 11.0, 21.0)
              : getContrastCurve(7),
        )
        .build();
    return super
        .onTertiaryFixed()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor onTertiaryFixedVariant() {
    DynamicColor color2025 = DynamicColorBuilder()
        .setName("on_tertiary_fixed_variant")
        .setPalette((s) => s.tertiaryPalette)
        .setTone(
          (s) => s.platform == Platform.WATCH
              ? 30.0
              : DynamicColor.getInitialToneFromBackground(
                  (scheme) => tertiaryFixedDim(),
                )(s),
        )
        .setBackground((s) => tertiaryFixedDim())
        .setSecondBackground(
          (s) => s.platform == Platform.WATCH ? tertiaryFixed() : null,
        )
        .setContrastCurve(
          (s) => s.platform == Platform.WATCH
              ? ContrastCurve(3.0, 4.5, 7.0, 11.0)
              : getContrastCurve(4.5),
        )
        .build();
    return super
        .onTertiaryFixedVariant()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  //////////////////////////////////////////////////////////////////
  // Android-only Colors                                          //
  //////////////////////////////////////////////////////////////////

  @override
  DynamicColor controlActivated() {
    // Remapped to primaryContainer for 2025 spec.
    DynamicColor color2025 = primaryContainer()
        .toBuilder()
        .setName("control_activated")
        .build();
    return super
        .controlActivated()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor controlNormal() {
    // Remapped to onSurfaceVariant for 2025 spec.
    DynamicColor color2025 = onSurfaceVariant()
        .toBuilder()
        .setName("control_normal")
        .build();
    return super
        .controlNormal()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  @override
  DynamicColor textPrimaryInverse() {
    // Remapped to inverseOnSurface for 2025 spec.
    DynamicColor color2025 = inverseOnSurface()
        .toBuilder()
        .setName("text_primary_inverse")
        .build();
    return super
        .textPrimaryInverse()
        .toBuilder()
        .extendSpecVersion(SpecVersion.SPEC_2025, color2025)
        .build();
  }

  ////////////////////////////////////////////////////////////////
  // Other                                                      //
  ////////////////////////////////////////////////////////////////

  static bool isCloseToChroma(Hct hct, double chroma) {
    return (hct.chroma - chroma).abs() < 0.4;
  }

  static double findDesiredChromaByTone(
    double hue,
    double chroma,
    double startingTone,
    double endingTone,
  ) {
    if (endingTone == startingTone) {
      return startingTone;
    }

    double answer = startingTone;
    double potentialAnswer = answer;

    Hct closestToChroma = Hct.from(hue, chroma, startingTone);
    if (closestToChroma.chroma < chroma &&
        !isCloseToChroma(closestToChroma, chroma)) {
      while (closestToChroma.chroma < chroma) {
        double increment = endingTone < startingTone ? -1.0 : 1.0;
        potentialAnswer += increment;
        if (potentialAnswer < endingTone && endingTone < startingTone) {
          return answer;
        } else if (potentialAnswer > endingTone && endingTone > startingTone) {
          return answer;
        }
        Hct potentialSolution = Hct.from(hue, chroma, potentialAnswer);
        if (isCloseToChroma(potentialSolution, chroma)) {
          return potentialAnswer;
        }

        double potentialDelta = (potentialSolution.chroma - chroma).abs();
        double currentDelta = (closestToChroma.chroma - chroma).abs();
        if (potentialDelta < currentDelta) {
          closestToChroma = potentialSolution;
          answer = potentialAnswer;
        }
      }
    }

    return answer;
  }

  static double mainTone(TonalPalette tonalPalette, double maxTone) {
    double initialTone = maxTone;
    double endingTone = DynamicColor.foregroundTone(25.0, /* ratio= */ 7.0);
    return findDesiredChromaByTone(
      tonalPalette.hue,
      tonalPalette.chroma,
      initialTone,
      endingTone,
    );
  }

  static double dimTone(TonalPalette tonalPalette, double maxTone) {
    double initialTone = math.min(
      mainTone(tonalPalette, maxTone) - 5.0,
      maxTone,
    );
    double endingTone = DynamicColor.foregroundTone(25.0, /* ratio= */ 4.5);
    return findDesiredChromaByTone(
      tonalPalette.hue,
      tonalPalette.chroma,
      initialTone,
      endingTone,
    );
  }

  static double containerTone(TonalPalette tonalPalette, double maxTone) {
    double initialTone = math.min(
      dimTone(tonalPalette, maxTone) - 5.0,
      maxTone,
    );
    double endingTone = DynamicColor.foregroundTone(0.0, /* ratio= */ 7.0);
    return findDesiredChromaByTone(
      tonalPalette.hue,
      tonalPalette.chroma,
      initialTone,
      endingTone,
    );
  }

  static double findBestToneForChroma(
    double hue,
    double chroma,
    double tone,
    bool byDecreasingTone,
  ) {
    double answer = tone;
    Hct bestCandidate = Hct.from(hue, chroma, answer);
    while (bestCandidate.chroma < chroma) {
      if (tone < 0 || tone > 100) {
        break;
      }
      tone += byDecreasingTone ? -1.0 : 1.0;
      Hct newCandidate = Hct.from(hue, chroma, tone);
      if (bestCandidate.chroma < newCandidate.chroma) {
        bestCandidate = newCandidate;
        answer = tone;
      }
    }
    return answer;
  }

  static double tMaxC(
    TonalPalette palette, [
    double lowerBound = 0,
    double upperBound = 100,
    double chromaMultiplier = 1,
  ]) {
    final answer = findBestToneForChroma(
      palette.hue,
      palette.chroma * chromaMultiplier,
      100,
      true,
    );
    return MathUtils.clampDouble(lowerBound, upperBound, answer);
  }

  static double tMinC(
    TonalPalette palette, [
    double lowerBound = 0,
    double upperBound = 100,
  ]) {
    final answer = findBestToneForChroma(palette.hue, palette.chroma, 0, false);
    return MathUtils.clampDouble(lowerBound, upperBound, answer);
  }

  static ContrastCurve getContrastCurve(double defaultContrast) {
    if (defaultContrast == 1.5) {
      return ContrastCurve(1.5, 1.5, 3, 5.5);
    } else if (defaultContrast == 3) {
      return ContrastCurve(3, 3, 4.5, 7);
    } else if (defaultContrast == 4.5) {
      return ContrastCurve(4.5, 4.5, 7, 11);
    } else if (defaultContrast == 6) {
      return ContrastCurve(6, 6, 7, 11);
    } else if (defaultContrast == 7) {
      return ContrastCurve(7, 7, 11, 21);
    } else if (defaultContrast == 9) {
      return ContrastCurve(9, 9, 11, 21);
    } else if (defaultContrast == 11) {
      return ContrastCurve(11, 11, 21, 21);
    } else if (defaultContrast == 21) {
      return ContrastCurve(21, 21, 21, 21);
    } else {
      // Shouldn't happen.
      return ContrastCurve(defaultContrast, defaultContrast, 7, 21);
    }
  }

  /////////////////////////////////////////////////////////////////
  // Color value calculations                                    //
  /////////////////////////////////////////////////////////////////

  @override
  Hct getHct(DynamicScheme scheme, DynamicColor color) {
    // Find the tone for contrast, then use the palette's chroma (times the
    // multiplier) at that tone.
    final palette = color.palette(scheme)!;
    final tone = getTone(scheme, color);
    final chromaMultiplier = color.chromaMultiplier?.call(scheme) ?? 1.0;
    if (chromaMultiplier == 1.0) return palette.getHct(tone);
    final chroma = palette.chroma * chromaMultiplier;
    if (tone == 99.0 && HctHue.isYellow(palette.hue)) {
      return TonalPalette.fromHueAndChroma(palette.hue, chroma).getHct(tone);
    }
    return Hct.from(palette.hue, chroma, tone);
  }

  @override
  double getTone(DynamicScheme scheme, DynamicColor color) {
    final toneDeltaPair = color.toneDeltaPair?.call(scheme);

    // Case 0: tone delta pair.
    if (toneDeltaPair != null) {
      final roleA = toneDeltaPair.roleA;
      final roleB = toneDeltaPair.roleB;
      final polarity = toneDeltaPair.polarity;
      final constraint = toneDeltaPair.constraint;
      final absoluteDelta =
          polarity == TonePolarity.DARKER ||
              (polarity == TonePolarity.RELATIVE_LIGHTER && scheme.isDark) ||
              (polarity == TonePolarity.RELATIVE_DARKER && !scheme.isDark)
          ? -toneDeltaPair.delta
          : toneDeltaPair.delta;

      final amRoleA = color.name == roleA.name;
      final selfRole = amRoleA ? roleA : roleB;
      final referenceRole = amRoleA ? roleB : roleA;
      var selfTone = selfRole.tone(scheme)!;
      final referenceTone = referenceRole.getTone(scheme);
      final relativeDelta = absoluteDelta * (amRoleA ? 1 : -1);

      switch (constraint) {
        case DeltaConstraint.EXACT:
          selfTone = MathUtils.clampDouble(
            0,
            100,
            referenceTone + relativeDelta,
          );
        case DeltaConstraint.NEARER:
          if (relativeDelta > 0) {
            selfTone = MathUtils.clampDouble(
              0,
              100,
              MathUtils.clampDouble(
                referenceTone,
                referenceTone + relativeDelta,
                selfTone,
              ),
            );
          } else {
            selfTone = MathUtils.clampDouble(
              0,
              100,
              MathUtils.clampDouble(
                referenceTone + relativeDelta,
                referenceTone,
                selfTone,
              ),
            );
          }
        case DeltaConstraint.FARTHER:
          if (relativeDelta > 0) {
            selfTone = MathUtils.clampDouble(
              referenceTone + relativeDelta,
              100,
              selfTone,
            );
          } else {
            selfTone = MathUtils.clampDouble(
              0,
              referenceTone + relativeDelta,
              selfTone,
            );
          }
      }

      final background = color.background?.call(scheme);
      final contrastCurve = color.contrastCurve?.call(scheme);
      if (background != null && contrastCurve != null) {
        final bgTone = background.getTone(scheme);
        final selfContrast = contrastCurve.get(scheme.contrastLevel);
        selfTone =
            Contrast.ratioOfTones(bgTone, selfTone) >= selfContrast &&
                scheme.contrastLevel >= 0
            ? selfTone
            : DynamicColor.foregroundTone(bgTone, selfContrast);
      }

      // Avoids awkward tones for background colours; accent fixed dim colours
      // are not adjusted.
      if (scheme.platform == Platform.PHONE &&
          color.isBackground &&
          !color.name.endsWith('_fixed_dim')) {
        selfTone = selfTone >= 57
            ? MathUtils.clampDouble(65, 100, selfTone)
            : MathUtils.clampDouble(0, 49, selfTone);
      }
      return selfTone;
    }

    // Case 1: no tone delta pair; solve for itself.
    var answer = color.tone(scheme)!;
    final background = color.background?.call(scheme);
    final contrastCurve = color.contrastCurve?.call(scheme);
    if (background == null || contrastCurve == null) return answer;

    final bgTone = background.getTone(scheme);
    final desiredRatio = contrastCurve.get(scheme.contrastLevel);
    answer =
        Contrast.ratioOfTones(bgTone, answer) >= desiredRatio &&
            scheme.contrastLevel >= 0
        ? answer
        : DynamicColor.foregroundTone(bgTone, desiredRatio);

    if (scheme.platform == Platform.PHONE &&
        color.isBackground &&
        !color.name.endsWith('_fixed_dim')) {
      answer = answer >= 57
          ? MathUtils.clampDouble(65, 100, answer)
          : MathUtils.clampDouble(0, 49, answer);
    } else if (scheme.platform == Platform.WATCH &&
        color.isBackground &&
        50 <= answer &&
        answer < 60) {
      answer = Contrast.ratioOfTones(49, bgTone) >= desiredRatio ? 49 : 60;
    }

    final secondBackground = color.secondBackground?.call(scheme);
    if (secondBackground == null) return answer;

    // Case 2: adjust for dual backgrounds.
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
    if (prefersLight) return lightOption < 0 ? 100 : lightOption;
    if (availables.length == 1) return availables[0];
    return darkOption < 0 ? 0 : darkOption;
  }

  //////////////////////////////////////////////////////////////////
  // Scheme Palettes                                              //
  //////////////////////////////////////////////////////////////////

  @override
  TonalPalette getPrimaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        platform == Platform.PHONE
            ? (HctHue.isBlue(sourceColorHct.hue) ? 12 : 8)
            : (isWatchBlueHue(sourceColorHct) ? 16 : 12),
      ),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        platform == Platform.PHONE && isDark ? 26 : 32,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        platform == Platform.PHONE ? (isDark ? 36 : 48) : 40,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        platform == Platform.PHONE ? 74 : 48,
      ),
      Variant.CONTENT =>
        platform == Platform.WATCH
            ? TonalPalette.fromHueAndChroma(
                sourceColorHct.hue,
                sourceColorHct.chroma,
              )
            : super.getPrimaryPalette(
                variant,
                sourceColorHct,
                isDark,
                platform,
                contrastLevel,
              ),
      _ => super.getPrimaryPalette(
        variant,
        sourceColorHct,
        isDark,
        platform,
        contrastLevel,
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
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        platform == Platform.PHONE
            ? (HctHue.isBlue(sourceColorHct.hue) ? 6 : 4)
            : (isWatchBlueHue(sourceColorHct) ? 10 : 6),
      ),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        16,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        platform == Platform.WATCH
            ? DynamicScheme.getRotatedHue(
                sourceColorHct,
                <double>[0, 21, 51, 121, 151, 191, 271, 321, 360],
                <double>[204, 175, 155, 150, 204, 260, 204, 204, 204],
              )
            : DynamicScheme.getRotatedHue(
                sourceColorHct,
                <double>[0, 105, 140, 204, 253, 278, 300, 333, 360],
                <double>[-160, 155, -100, 96, -96, -156, -165, -160],
              ),
        platform == Platform.PHONE ? (isDark ? 16 : 24) : 24,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        platform == Platform.WATCH
            ? DynamicScheme.getRotatedHue(
                sourceColorHct,
                <double>[0, 41, 61, 101, 131, 181, 251, 301, 360],
                <double>[-14, 0, 355, 357, 0, 3, 10, 331, 331],
              )
            : DynamicScheme.getRotatedHue(
                sourceColorHct,
                <double>[0, 38, 105, 140, 333, 360],
                <double>[-14, 10, -14, 10, -14],
              ),
        platform == Platform.PHONE ? 56 : 36,
      ),
      Variant.CONTENT =>
        platform == Platform.WATCH
            ? TonalPalette.fromHueAndChroma(
                sourceColorHct.hue,
                MathUtils.clampDouble(16.0, 36.0, sourceColorHct.chroma * 0.5),
              )
            : super.getSecondaryPalette(
                variant,
                sourceColorHct,
                isDark,
                platform,
                contrastLevel,
              ),
      _ => super.getSecondaryPalette(
        variant,
        sourceColorHct,
        isDark,
        platform,
        contrastLevel,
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
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(
        platform == Platform.WATCH
            ? DynamicScheme.getRotatedHue(
                sourceColorHct,
                <double>[0, 41, 61, 101, 131, 181, 250, 270, 360],
                <double>[25, 25, 26, 25, -39, 25, 28, 25, 25],
              )
            : DynamicScheme.getRotatedHue(
                sourceColorHct,
                <double>[0, 38, 105, 161, 204, 278, 333, 360],
                <double>[-32, 26, 10, -39, 24, -15, -32],
              ),
        platform == Platform.PHONE ? 20 : 36,
      ),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        platform == Platform.WATCH
            ? DynamicScheme.getRotatedHue(
                sourceColorHct,
                <double>[0, 40, 101, 210, 301, 360],
                <double>[-32, 32, -32, 32, -32, -32],
              )
            : DynamicScheme.getRotatedHue(
                sourceColorHct,
                <double>[0, 20, 71, 161, 333, 360],
                <double>[-40, 48, -32, 40, -32],
              ),
        platform == Platform.PHONE ? 28 : 32,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        platform == Platform.WATCH
            ? DynamicScheme.getRotatedHue(
                sourceColorHct,
                <double>[0, 21, 51, 121, 151, 191, 271, 321, 360],
                <double>[200, 200, 160, 169, 200, 220, 200, 200, 200],
              )
            : DynamicScheme.getRotatedHue(
                sourceColorHct,
                <double>[0, 105, 140, 204, 253, 278, 300, 333, 360],
                <double>[-165, 160, -105, 101, -101, -160, -170, -165],
              ),
        48,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        platform == Platform.WATCH
            ? DynamicScheme.getRotatedHue(
                sourceColorHct,
                <double>[0, 41, 61, 101, 131, 181, 251, 301, 360],
                <double>[-72, 55, 45, 50, 55, 50, 62, 303, 303],
              )
            : DynamicScheme.getRotatedHue(
                sourceColorHct,
                <double>[0, 38, 71, 105, 140, 161, 253, 333, 360],
                <double>[-72, 35, 24, -24, 62, 50, 62, -72],
              ),
        platform == Platform.PHONE ? 56 : 48,
      ),
      Variant.CONTENT =>
        platform == Platform.WATCH
            ? TonalPalette.fromHueAndChroma(
                DynamicScheme.getRotatedHue(
                  sourceColorHct,
                  <double>[0, 40, 101, 210, 301, 360],
                  <double>[-32, 32, -32, 32, -32, -32],
                ),
                sourceColorHct.chroma,
              )
            : super.getTertiaryPalette(
                variant,
                sourceColorHct,
                isDark,
                platform,
                contrastLevel,
              ),
      _ => super.getTertiaryPalette(
        variant,
        sourceColorHct,
        isDark,
        platform,
        contrastLevel,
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
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        platform == Platform.PHONE ? 1.4 : 6,
      ),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        platform == Platform.PHONE ? 5 : 10,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        getExpressiveNeutralHue(sourceColorHct, platform),
        getExpressiveNeutralChroma(sourceColorHct, isDark, platform),
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        getVibrantNeutralHue(sourceColorHct, platform),
        getVibrantNeutralChroma(sourceColorHct, platform),
      ),
      Variant.CONTENT =>
        platform == Platform.WATCH
            ? TonalPalette.fromHueAndChroma(
                sourceColorHct.hue,
                MathUtils.clampDouble(6.0, 20.0, sourceColorHct.chroma * 0.333),
              )
            : super.getNeutralPalette(
                variant,
                sourceColorHct,
                isDark,
                platform,
                contrastLevel,
              ),
      _ => super.getNeutralPalette(
        variant,
        sourceColorHct,
        isDark,
        platform,
        contrastLevel,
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
    if (platform == Platform.WATCH) {
      return switch (variant) {
        Variant.NEUTRAL ||
        Variant.TONAL_SPOT ||
        Variant.EXPRESSIVE ||
        Variant.VIBRANT ||
        Variant.CONTENT => getNeutralPalette(
          variant,
          sourceColorHct,
          isDark,
          platform,
          contrastLevel,
        ),
        _ => super.getNeutralVariantPalette(
          variant,
          sourceColorHct,
          isDark,
          platform,
          contrastLevel,
        ),
      };
    }
    switch (variant) {
      case Variant.NEUTRAL:
        {
          return TonalPalette.fromHueAndChroma(
            sourceColorHct.hue,
            (platform == Platform.PHONE ? 1.4 : 6) * 2.2,
          );
        }
      case Variant.TONAL_SPOT:
        {
          return TonalPalette.fromHueAndChroma(
            sourceColorHct.hue,
            (platform == Platform.PHONE ? 5 : 10) * 1.7,
          );
        }
      case Variant.EXPRESSIVE:
        {
          double expressiveNeutralHue = getExpressiveNeutralHue(
            sourceColorHct,
            platform,
          );
          double expressiveNeutralChroma = getExpressiveNeutralChroma(
            sourceColorHct,
            isDark,
            platform,
          );
          return TonalPalette.fromHueAndChroma(
            expressiveNeutralHue,
            expressiveNeutralChroma *
                (expressiveNeutralHue >= 105 && expressiveNeutralHue < 125
                    ? 1.6
                    : 2.3),
          );
        }
      case Variant.VIBRANT:
        {
          double vibrantNeutralHue = getVibrantNeutralHue(
            sourceColorHct,
            platform,
          );
          double vibrantNeutralChroma = getVibrantNeutralChroma(
            sourceColorHct,
            platform,
          );
          return TonalPalette.fromHueAndChroma(
            vibrantNeutralHue,
            vibrantNeutralChroma * 1.29,
          );
        }
      default:
        {
          return super.getNeutralVariantPalette(
            variant,
            sourceColorHct,
            isDark,
            platform,
            contrastLevel,
          );
        }
    }
  }

  @override
  TonalPalette? getErrorPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    double errorHue = DynamicScheme.getPiecewiseValue(
      sourceColorHct,
      <double>[0, 3, 13, 23, 33, 43, 153, 273, 360],
      <double>[12, 22, 32, 12, 22, 32, 22, 12],
    );
    return switch (variant) {
      Variant.NEUTRAL => (TonalPalette.fromHueAndChroma(
        errorHue,
        platform == Platform.PHONE ? 50 : 40,
      )),
      Variant.TONAL_SPOT => (TonalPalette.fromHueAndChroma(
        errorHue,
        platform == Platform.PHONE ? 60 : 48,
      )),
      Variant.EXPRESSIVE => (TonalPalette.fromHueAndChroma(
        errorHue,
        platform == Platform.PHONE ? 64 : 48,
      )),
      Variant.VIBRANT => (TonalPalette.fromHueAndChroma(
        errorHue,
        platform == Platform.PHONE ? 80 : 48,
      )),
      Variant.CONTENT =>
        platform == Platform.WATCH
            ? (TonalPalette.fromHueAndChroma(
                errorHue,
                math.max(40.0, sourceColorHct.chroma),
              ))
            : super.getErrorPalette(
                variant,
                sourceColorHct,
                isDark,
                platform,
                contrastLevel,
              ),
      _ => super.getErrorPalette(
        variant,
        sourceColorHct,
        isDark,
        platform,
        contrastLevel,
      ),
    };
  }

  static bool isWatchBlueHue(Hct sourceColorHct) {
    return 250 <= sourceColorHct.hue && sourceColorHct.hue <= 270;
  }

  static double getExpressiveNeutralHue(Hct sourceColorHct, Platform platform) {
    if (platform == Platform.WATCH) {
      return DynamicScheme.getRotatedHue(
        sourceColorHct,
        <double>[0, 21, 51, 121, 151, 191, 271, 321, 360],
        <double>[0, 0, 0, 0, 0, 0, 10, 0, 0],
      );
    }
    return DynamicScheme.getRotatedHue(
      sourceColorHct,
      <double>[0, 71, 124, 253, 278, 300, 360],
      <double>[10, 0, 10, 0, 10, 0],
    );
  }

  static double getExpressiveNeutralChroma(
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
  ) {
    double neutralHue = getExpressiveNeutralHue(sourceColorHct, platform);
    return platform == Platform.PHONE
        ? (isDark ? (HctHue.isYellow(neutralHue) ? 6 : 14) : 18)
        : 12;
  }

  static double getVibrantNeutralHue(Hct sourceColorHct, Platform platform) {
    if (platform == Platform.WATCH) {
      return DynamicScheme.getRotatedHue(
        sourceColorHct,
        <double>[0, 41, 61, 101, 131, 181, 251, 301, 360],
        <double>[-14, 0, 355, 357, 0, 3, 10, 331, 331],
      );
    }
    return DynamicScheme.getRotatedHue(
      sourceColorHct,
      <double>[0, 38, 105, 140, 333, 360],
      <double>[-14, 10, -14, 10, -14],
    );
  }

  static double getVibrantNeutralChroma(Hct sourceColorHct, Platform platform) {
    return platform == Platform.PHONE
        ? 28
        : (isWatchBlueHue(sourceColorHct) ? 28 : 20);
  }
}
