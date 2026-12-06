import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart' show ColorScheme, DynamicSchemeVariant;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// The Dynamic Bar's colours as the owner's EvolutionX build (2026-09-11
// design, IslandContentTokens) has them: a fixed colour per event, the
// media's own colour, and a colour picked from the app icon for
// notifications.

const Color dynamicBarRed = Color(0xFFFF3B30);
const Color dynamicBarOrange = Color(0xFFFF9500);
const Color dynamicBarYellow = Color(0xFFFFCC00);
const Color dynamicBarGreen = Color(0xFF34C759);
const Color dynamicBarMediaDefault = Color(0xFFAB47BC);
const Color dynamicBarMint = Color(0xFF63E6BE);
const Color dynamicBarTeal = Color(0xFF5AC8FA);
const Color dynamicBarBlue = Color(0xFF007AFF);
const Color dynamicBarIndigo = Color(0xFF5856D6);
const Color dynamicBarPurple = Color(0xFFAF52DE);
const Color dynamicBarPausedGray = Color(0xFF8E8E93);

/// ChipContentDark.
const Color dynamicBarDarkContent = Color(0xFF1B1B1B);

/// chipContentColorOn: dark text on a light colour, else white.
Color dynamicBarContentOn(Color background) =>
    background.computeLuminance() > 0.4
    ? dynamicBarDarkContent
    : const Color(0xFFFFFFFF);

/// darkenColor: the colour's channels scaled by [keep].
Color dynamicBarDarken(Color color, [double keep = 0.35]) => Color.from(
  alpha: 1,
  red: color.r * keep,
  green: color.g * keep,
  blue: color.b * keep,
);

/// ensureContrast (the chip's): in the dark theme a colour darker than
/// 0.15 luminance is lifted by 0.15 lightness (at most 0.65); in the light
/// theme one lighter than 0.4 is lowered (at least 0.25).
Color dynamicBarEnsureContrast(Color color, {required bool dark}) {
  final lum = color.computeLuminance();
  if (dark && lum >= 0.15) return color;
  if (!dark && lum <= 0.4) return color;
  final hsl = HSLColor.fromColor(color);
  final lightness = dark
      ? math.min(hsl.lightness + 0.15, 0.65)
      : math.max(hsl.lightness - 0.15, 0.25);
  return hsl.withLightness(lightness).toColor();
}

/// The media's colour (MediaDataListener.onMediaColorsChanged), as the
/// shade's media card takes it from the album art: the content scheme's
/// primaryFixed.
final dynamicBarMediaColorProvider = FutureProvider.family<Color?, String>((
  ref,
  url,
) async {
  final image = _fileImage(url);
  if (image == null) return null;
  try {
    final scheme = await ColorScheme.fromImageProvider(
      provider: image,
      brightness: Brightness.light,
      dynamicSchemeVariant: DynamicSchemeVariant.content,
    );
    return scheme.primaryFixed;
  } on Object {
    return null;
  }
});

/// The app icon's colour (rememberPaletteColor): the dark vibrant swatch,
/// else vibrant, dark muted, then the dominant one, of the icon drawn at
/// 24 x 24.
final dynamicBarIconColorProvider = FutureProvider.family<Color?, String>((
  ref,
  path,
) async {
  if (path.isEmpty || path.toLowerCase().endsWith('.svg')) return null;
  try {
    final bytes = await File(path).readAsBytes();
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: 24,
      targetHeight: 24,
    );
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    frame.image.dispose();
    if (data == null) return null;
    return _palette(data.buffer.asUint8List());
  } on Object {
    return null;
  }
});

ImageProvider? _fileImage(String url) {
  if (url.isEmpty) return null;
  final uri = Uri.tryParse(url);
  if (uri == null) return null;
  if (uri.scheme == 'file') return FileImage(File(uri.toFilePath()));
  if (uri.scheme.isEmpty && url.startsWith('/')) return FileImage(File(url));
  return null;
}

/// A small version of androidx Palette: colours quantised to 5 bits a
/// channel, each bucket a swatch of its pixels' mean, scored against the
/// targets' lightness and saturation ranges and by population.
Color? _palette(List<int> rgba) {
  final buckets = <int, List<int>>{};
  for (var i = 0; i + 3 < rgba.length; i += 4) {
    if (rgba[i + 3] < 128) continue;
    final r = rgba[i], g = rgba[i + 1], b = rgba[i + 2];
    final key = (r >> 3) << 10 | (g >> 3) << 5 | (b >> 3);
    final sum = buckets.putIfAbsent(key, () => [0, 0, 0, 0]);
    sum[0] += r;
    sum[1] += g;
    sum[2] += b;
    sum[3]++;
  }
  if (buckets.isEmpty) return null;
  final swatches = [
    for (final sum in buckets.values)
      (
        color: Color.fromARGB(
          255,
          sum[0] ~/ sum[3],
          sum[1] ~/ sum[3],
          sum[2] ~/ sum[3],
        ),
        population: sum[3],
      ),
  ];
  final maxPopulation = swatches.map((s) => s.population).reduce(math.max);
  Color? pick({
    required double minLight,
    required double targetLight,
    required double maxLight,
    required double minSat,
    required double targetSat,
    required double maxSat,
  }) {
    Color? best;
    var bestScore = -1.0;
    for (final s in swatches) {
      final hsl = HSLColor.fromColor(s.color);
      final l = hsl.lightness, sat = hsl.saturation;
      if (l < minLight || l > maxLight || sat < minSat || sat > maxSat) {
        continue;
      }
      final score =
          (1 - (sat - targetSat).abs()) * 0.24 +
          (1 - (l - targetLight).abs()) * 0.52 +
          s.population / maxPopulation * 0.24;
      if (score > bestScore) {
        bestScore = score;
        best = s.color;
      }
    }
    return best;
  }

  return pick(
        minLight: 0,
        targetLight: 0.26,
        maxLight: 0.45,
        minSat: 0.35,
        targetSat: 1,
        maxSat: 1,
      ) ??
      pick(
        minLight: 0.3,
        targetLight: 0.5,
        maxLight: 0.7,
        minSat: 0.35,
        targetSat: 1,
        maxSat: 1,
      ) ??
      pick(
        minLight: 0,
        targetLight: 0.26,
        maxLight: 0.45,
        minSat: 0,
        targetSat: 0.3,
        maxSat: 0.4,
      ) ??
      swatches.reduce((a, b) => a.population >= b.population ? a : b).color;
}
