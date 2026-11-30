// Ported to Dart for Denial from material-color-utilities (commit 0f07b6875998),
// Apache License 2.0. Hand-written: Java overloads become named parameters.
// ignore_for_file: constant_identifier_names

part of 'monet.dart';

class ContrastCurve {
  const ContrastCurve(this.low, this.normal, this.medium, this.high);

  final double low;
  final double normal;
  final double medium;
  final double high;

  double get(double contrastLevel) {
    if (contrastLevel <= -1.0) return low;
    if (contrastLevel < 0.0) {
      return MathUtils.lerp(low, normal, (contrastLevel - -1) / 1);
    }
    if (contrastLevel < 0.5) {
      return MathUtils.lerp(normal, medium, (contrastLevel - 0) / 0.5);
    }
    if (contrastLevel < 1.0) {
      return MathUtils.lerp(medium, high, (contrastLevel - 0.5) / 0.5);
    }
    return high;
  }
}
