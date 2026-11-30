// Ported to Dart for Denial from material-color-utilities (commit 0f07b6875998),
// Apache License 2.0. Hand-written: Java overloads become named parameters.
// ignore_for_file: constant_identifier_names

part of 'monet.dart';

class TonalPalette {
  TonalPalette._(this.hue, this.chroma, this.keyColor);

  factory TonalPalette.fromInt(int argb) =>
      TonalPalette.fromHct(Hct.fromInt(argb));

  factory TonalPalette.fromHct(Hct hct) =>
      TonalPalette._(hct.hue, hct.chroma, hct);

  factory TonalPalette.fromHueAndChroma(double hue, double chroma) =>
      TonalPalette._(hue, chroma, _KeyColor(hue, chroma).create());

  final double hue;
  final double chroma;
  final Hct keyColor;
  final Map<int, int> _cache = {};

  int tone(int tone) => _cache.putIfAbsent(tone, () {
    if (tone == 99 && HctHue.isYellow(hue)) {
      return _averageArgb(this.tone(98), this.tone(100));
    }
    return Hct.from(hue, chroma, tone.toDouble()).toInt();
  });

  Hct getHct(double tone) {
    if (tone == 99.0 && HctHue.isYellow(hue)) return Hct.fromInt(this.tone(99));
    return Hct.from(hue, chroma, tone);
  }

  double getChroma() => chroma;
  double getHue() => hue;
  Hct getKeyColor() => keyColor;

  static int _averageArgb(int argb1, int argb2) {
    int half(int a, int b) => _round((a + b) / 2);
    final red = half((argb1 >> 16) & 0xff, (argb2 >> 16) & 0xff);
    final green = half((argb1 >> 8) & 0xff, (argb2 >> 8) & 0xff);
    final blue = half(argb1 & 0xff, argb2 & 0xff);
    return 0xff000000 | (red & 255) << 16 | (green & 255) << 8 | (blue & 255);
  }
}

class _KeyColor {
  _KeyColor(this.hue, this.requestedChroma);

  final double hue;
  final double requestedChroma;
  final Map<int, double> _chromaCache = {};
  static const double _maxChromaValue = 200.0;

  Hct create() {
    const pivotTone = 50;
    const toneStepSize = 1;
    const epsilon = 0.01;
    var lowerTone = 0;
    var upperTone = 100;
    while (lowerTone < upperTone) {
      final midTone = (lowerTone + upperTone) ~/ 2;
      final isAscending =
          _maxChroma(midTone) < _maxChroma(midTone + toneStepSize);
      final sufficientChroma = _maxChroma(midTone) >= requestedChroma - epsilon;
      if (sufficientChroma) {
        if ((lowerTone - pivotTone).abs() < (upperTone - pivotTone).abs()) {
          upperTone = midTone;
        } else {
          if (lowerTone == midTone) {
            return Hct.from(hue, requestedChroma, lowerTone.toDouble());
          }
          lowerTone = midTone;
        }
      } else {
        if (isAscending) {
          lowerTone = midTone + toneStepSize;
        } else {
          upperTone = midTone;
        }
      }
    }
    return Hct.from(hue, requestedChroma, lowerTone.toDouble());
  }

  double _maxChroma(int tone) => _chromaCache.putIfAbsent(
    tone,
    () => Hct.from(hue, _maxChromaValue, tone.toDouble()).chroma,
  );
}
