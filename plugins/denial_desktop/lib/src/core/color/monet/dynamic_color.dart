// Ported to Dart for Denial from material-color-utilities (commit 0f07b6875998),
// Apache License 2.0. Hand-written: Java overloads become named parameters.

part of 'monet.dart';

typedef SchemeFn<T> = T Function(DynamicScheme);

class DynamicColor {
  DynamicColor({
    required this.name,
    required this.palette,
    required this.tone,
    this.isBackground = false,
    this.chromaMultiplier,
    this.background,
    this.secondBackground,
    this.contrastCurve,
    this.toneDeltaPair,
    this.opacity,
  });

  final String name;
  final SchemeFn<TonalPalette?> palette;
  final SchemeFn<double?> tone;
  final bool isBackground;
  final SchemeFn<double?>? chromaMultiplier;
  final SchemeFn<DynamicColor?>? background;
  final SchemeFn<DynamicColor?>? secondBackground;
  final SchemeFn<ContrastCurve?>? contrastCurve;
  final SchemeFn<ToneDeltaPair?>? toneDeltaPair;
  final SchemeFn<double?>? opacity;
  final Map<DynamicScheme, Hct> _hctCache = {};

  static DynamicColor fromPalette(
    String name,
    SchemeFn<TonalPalette?> palette,
    SchemeFn<double?> tone, [
    bool isBackground = false,
  ]) => DynamicColor(
    name: name,
    palette: palette,
    tone: tone,
    isBackground: isBackground,
  );

  static DynamicColor fromArgb(String name, int argb) {
    final hct = Hct.fromInt(argb);
    final palette = TonalPalette.fromInt(argb);
    return fromPalette(name, (s) => palette, (s) => hct.tone);
  }

  int getArgb(DynamicScheme scheme) {
    final argb = getHct(scheme).toInt();
    final percentage = opacity?.call(scheme);
    if (percentage == null) return argb;
    final alpha = MathUtils.clampInt(0, 255, _round(percentage * 255));
    return (argb & 0x00ffffff) | (alpha << 24);
  }

  Hct getHct(DynamicScheme scheme) {
    final cached = _hctCache[scheme];
    if (cached != null) return cached;
    final answer = ColorSpecs.get(scheme.specVersion).getHct(scheme, this);
    if (_hctCache.length > 4) _hctCache.clear();
    _hctCache[scheme] = answer;
    return answer;
  }

  double getTone(DynamicScheme scheme) =>
      ColorSpecs.get(scheme.specVersion).getTone(scheme, this);

  static double foregroundTone(double bgTone, double ratio) {
    final lighterTone = Contrast.lighterUnsafe(tone: bgTone, ratio: ratio);
    final darkerTone = Contrast.darkerUnsafe(tone: bgTone, ratio: ratio);
    final lighterRatio = Contrast.ratioOfTones(lighterTone, bgTone);
    final darkerRatio = Contrast.ratioOfTones(darkerTone, bgTone);
    if (tonePrefersLightForeground(bgTone)) {
      final negligibleDifference =
          (lighterRatio - darkerRatio).abs() < 0.1 &&
          lighterRatio < ratio &&
          darkerRatio < ratio;
      return lighterRatio >= ratio ||
              lighterRatio >= darkerRatio ||
              negligibleDifference
          ? lighterTone
          : darkerTone;
    }
    return darkerRatio >= ratio || darkerRatio >= lighterRatio
        ? darkerTone
        : lighterTone;
  }

  static double enableLightForeground(double tone) =>
      tonePrefersLightForeground(tone) && !toneAllowsLightForeground(tone)
      ? 49.0
      : tone;

  static bool tonePrefersLightForeground(double tone) => _round(tone) < 60;

  static bool toneAllowsLightForeground(double tone) => _round(tone) <= 49;

  static SchemeFn<double?> getInitialToneFromBackground(
    SchemeFn<DynamicColor?>? background,
  ) {
    if (background == null) return (s) => 50.0;
    return (s) => background(s)?.getTone(s) ?? 50.0;
  }

  DynamicColorBuilder toBuilder() => DynamicColorBuilder()
      .setName(name)
      .setPalette(palette)
      .setTone(tone)
      .setIsBackground(isBackground)
      .setChromaMultiplier(chromaMultiplier)
      .setBackground(background)
      .setSecondBackground(secondBackground)
      .setContrastCurve(contrastCurve)
      .setToneDeltaPair(toneDeltaPair)
      .setOpacity(opacity);
}

class DynamicColorBuilder {
  String? _name;
  SchemeFn<TonalPalette?>? _palette;
  SchemeFn<double?>? _tone;
  bool _isBackground = false;
  SchemeFn<double?>? _chromaMultiplier;
  SchemeFn<DynamicColor?>? _background;
  SchemeFn<DynamicColor?>? _secondBackground;
  SchemeFn<ContrastCurve?>? _contrastCurve;
  SchemeFn<ToneDeltaPair?>? _toneDeltaPair;
  SchemeFn<double?>? _opacity;

  DynamicColorBuilder setName(String name) => this.._name = name;
  DynamicColorBuilder setPalette(SchemeFn<TonalPalette?>? palette) =>
      this.._palette = palette;
  DynamicColorBuilder setTone(SchemeFn<double?>? tone) => this.._tone = tone;
  DynamicColorBuilder setIsBackground(bool isBackground) =>
      this.._isBackground = isBackground;
  DynamicColorBuilder setChromaMultiplier(SchemeFn<double?>? f) =>
      this.._chromaMultiplier = f;
  DynamicColorBuilder setBackground(SchemeFn<DynamicColor?>? f) =>
      this.._background = f;
  DynamicColorBuilder setSecondBackground(SchemeFn<DynamicColor?>? f) =>
      this.._secondBackground = f;
  DynamicColorBuilder setContrastCurve(SchemeFn<ContrastCurve?>? f) =>
      this.._contrastCurve = f;
  DynamicColorBuilder setToneDeltaPair(SchemeFn<ToneDeltaPair?>? f) =>
      this.._toneDeltaPair = f;
  DynamicColorBuilder setOpacity(SchemeFn<double?>? f) => this.._opacity = f;

  /// From [specVersion] on, every part comes from [extendedColor]; before,
  /// from this builder.
  DynamicColorBuilder extendSpecVersion(
    SpecVersion specVersion,
    DynamicColor extendedColor,
  ) {
    if (_name != extendedColor.name) {
      throw ArgumentError(
        'Attempting to extend color $_name with color ${extendedColor.name} '
        'of different name for spec version $specVersion.',
      );
    }
    if (_isBackground != extendedColor.isBackground) {
      throw ArgumentError(
        'Attempting to extend color $_name with a different background role '
        'for spec version $specVersion.',
      );
    }
    bool extended(DynamicScheme s) => s.specVersion.index >= specVersion.index;
    final palette = _palette;
    final tone = _tone;
    final chromaMultiplier = _chromaMultiplier;
    final background = _background;
    final secondBackground = _secondBackground;
    final contrastCurve = _contrastCurve;
    final toneDeltaPair = _toneDeltaPair;
    final opacity = _opacity;
    return DynamicColorBuilder()
        .setName(_name!)
        .setIsBackground(_isBackground)
        .setPalette(
          (s) => (extended(s) ? extendedColor.palette : palette)?.call(s),
        )
        .setTone((s) => (extended(s) ? extendedColor.tone : tone)?.call(s))
        .setChromaMultiplier(
          (s) =>
              (extended(s) ? extendedColor.chromaMultiplier : chromaMultiplier)
                  ?.call(s) ??
              1.0,
        )
        .setBackground(
          (s) => (extended(s) ? extendedColor.background : background)?.call(s),
        )
        .setSecondBackground(
          (s) =>
              (extended(s) ? extendedColor.secondBackground : secondBackground)
                  ?.call(s),
        )
        .setContrastCurve(
          (s) => (extended(s) ? extendedColor.contrastCurve : contrastCurve)
              ?.call(s),
        )
        .setToneDeltaPair(
          (s) => (extended(s) ? extendedColor.toneDeltaPair : toneDeltaPair)
              ?.call(s),
        )
        .setOpacity(
          (s) => (extended(s) ? extendedColor.opacity : opacity)?.call(s),
        );
  }

  DynamicColor build() {
    if (_background == null && _secondBackground != null) {
      throw ArgumentError(
        'Color $_name has secondBackground defined, but background is not defined.',
      );
    }
    if (_background == null && _contrastCurve != null) {
      throw ArgumentError(
        'Color $_name has contrastCurve defined, but background is not defined.',
      );
    }
    if (_background != null && _contrastCurve == null) {
      throw ArgumentError(
        'Color $_name has background defined, but contrastCurve is not defined.',
      );
    }
    return DynamicColor(
      name: _name!,
      palette: _palette ?? (_) => null,
      tone: _tone ?? DynamicColor.getInitialToneFromBackground(_background),
      isBackground: _isBackground,
      chromaMultiplier: _chromaMultiplier,
      background: _background,
      secondBackground: _secondBackground,
      contrastCurve: _contrastCurve,
      toneDeltaPair: _toneDeltaPair,
      opacity: _opacity,
    );
  }
}
