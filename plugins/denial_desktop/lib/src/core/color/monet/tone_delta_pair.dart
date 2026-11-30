// Ported to Dart for Denial from material-color-utilities (commit 0f07b6875998),
// Apache License 2.0. Hand-written: Java overloads become named parameters.
// ignore_for_file: constant_identifier_names

part of 'monet.dart';

enum DeltaConstraint { EXACT, NEARER, FARTHER }

class ToneDeltaPair {
  /// Java's two constructors in one: the fifth argument is either
  /// stayTogether (bool, constraint EXACT) or a [DeltaConstraint]
  /// (stayTogether true).
  ToneDeltaPair(
    this.roleA,
    this.roleB,
    this.delta,
    this.polarity,
    Object stayTogetherOrConstraint,
  ) : stayTogether = stayTogetherOrConstraint is bool
          ? stayTogetherOrConstraint
          : true,
      constraint = stayTogetherOrConstraint is DeltaConstraint
          ? stayTogetherOrConstraint
          : DeltaConstraint.EXACT;

  final DynamicColor roleA;
  final DynamicColor roleB;
  final double delta;
  final TonePolarity polarity;
  final bool stayTogether;
  final DeltaConstraint constraint;

  DynamicColor getRoleA() => roleA;
  DynamicColor getRoleB() => roleB;
  double getDelta() => delta;
  TonePolarity getPolarity() => polarity;
  bool getStayTogether() => stayTogether;
  DeltaConstraint getConstraint() => constraint;
}
