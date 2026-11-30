// Ported to Dart for Denial from material-color-utilities (commit 0f07b6875998),
// Apache License 2.0. Hand-written: Java overloads become named parameters.
// ignore_for_file: constant_identifier_names

part of 'monet.dart';

abstract final class ColorSpecs {
  static final ColorSpec _spec2021 = ColorSpec2021();
  static final ColorSpec _spec2025 = ColorSpec2025();
  static final ColorSpec _spec2026 = ColorSpec2026();

  static ColorSpec get([
    SpecVersion specVersion = SpecVersion.SPEC_2021,
    bool isExtendedFidelity = false,
  ]) => switch (specVersion) {
    SpecVersion.SPEC_2025 => _spec2025,
    SpecVersion.SPEC_2026 => _spec2026,
    _ => _spec2021,
  };
}
