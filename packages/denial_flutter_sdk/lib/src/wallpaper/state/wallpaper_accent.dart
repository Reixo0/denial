import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:denial_flutter_sdk/theme.dart' show WallpaperAccent;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_color_utilities/material_color_utilities.dart'
    show Hct, QuantizerCelebi;

import '../../settings/settings_controller.dart';
import '../../settings/shell_settings.dart';
import '../../state/display_layout.dart';
import '../../state/notifier_lifecycle.dart';


import '../wallpaper.dart';
import 'wallpaper_controller.dart';

export 'package:denial_flutter_sdk/theme.dart' show WallpaperAccent;

/// The wallpaper resource whose colors theme the shell chrome. The system
/// bar's output is authoritative because that is where the themed chrome
/// lives; without a display layout the shared wallpaper decides.
final _accentSourceWallpaperProvider = Provider<WallpaperResource>((ref) {
  final assignment = ref.watch(
    wallpaperControllerProvider.select((state) => state.assignment),
  );
  final fromLock = ref.watch(
    shellSettingsProvider.select(
      (settings) =>
          settings.appearance.accentSource == ShellAccentSource.lockWallpaper,
    ),
  );
  if (fromLock) {
    if (assignment.lock case final lock?) return lock.resource;
  }
  final outputName = ref.watch(
    displayLayoutProvider.select((layout) => layout?.systemBarOutput?.name),
  );
  return outputName == null ? assignment.all : assignment.forOutput(outputName);
});

typedef WallpaperAccentExtractor = Future<Color?> Function(
  WallpaperResource resource,
);

final wallpaperAccentExtractorProvider = Provider<WallpaperAccentExtractor>(
  (ref) => _extractFromResource,
);

final wallpaperAccentProvider =
    NotifierProvider<WallpaperAccentController, WallpaperAccent>(
      WallpaperAccentController.new,
    );

/// Effective shell accent after applying the user's source preference.
///
/// Wallpaper extraction remains independently cached so toggling between a
/// custom color and the wallpaper never decodes the image again.
final shellAccentProvider = Provider<WallpaperAccent>((ref) {
  final appearance = ref.watch(
    shellSettingsProvider.select((settings) => settings.appearance),
  );
  if (appearance.accentSource == ShellAccentSource.custom) {
    return WallpaperAccent(appearance.customAccentColor);
  }
  return ref.watch(wallpaperAccentProvider);
});

class WallpaperAccentController extends Notifier<WallpaperAccent>
    with NotifierLifecycle<WallpaperAccent> {
  @override
  WallpaperAccent build() {
    _extract = ref.watch(wallpaperAccentExtractorProvider);
    _cache.clear();
    _loadGeneration = 0;
    _buildGeneration = beginBuildGeneration();
    final generation = _buildGeneration;
    ref.listen<WallpaperResource>(_accentSourceWallpaperProvider, (
      previous,
      next,
    ) {
      if (isBuildGenerationActive(generation)) {
        unawaited(_load(next, generation));
      }
    }, fireImmediately: true);
    return WallpaperAccent.fallback;
  }

  static const int _maxCacheEntries = 8;

  late WallpaperAccentExtractor _extract;
  final Map<String, WallpaperAccent> _cache = <String, WallpaperAccent>{};
  late int _buildGeneration;
  int _loadGeneration = 0;

  Future<void> load(WallpaperResource resource) =>
      _load(resource, _buildGeneration);

  Future<void> _load(WallpaperResource resource, int buildGeneration) async {
    final key = resource.persistenceValue;
    final cached = _cache[key];
    if (cached != null) {
      state = cached;
      return;
    }
    final generation = ++_loadGeneration;
    Color? color;
    try {
      color = await _extract(resource);
    } on Object {
      color = null;
    }
    if (!isBuildGenerationActive(buildGeneration) ||
        generation != _loadGeneration) {
      return;
    }
    final accent = color == null
        ? WallpaperAccent.resolvedFallback
        : WallpaperAccent(color);
    if (_cache.length >= _maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = accent;
    state = accent;
  }
}

/// Home and lock wallpaper seed lists (Android WallpaperColors + monet
/// ColorScheme.getSeedColors) and top-band dark-text hints
/// (`WallpaperColors.HINT_SUPPORTS_DARK_TEXT`), cached per resource persistence
/// value.
class WallpaperSeedLists {
  const WallpaperSeedLists({
    this.home = const [_googleBlue],
    this.lock = const [],
    this.homeSupportsDarkText = false,
    this.lockSupportsDarkText = false,
  });

  final List<Color> home;
  final List<Color> lock;
  final bool homeSupportsDarkText;
  final bool lockSupportsDarkText;
}

typedef _WallpaperAnalysis = ({List<Color> seeds, bool supportsDarkText});

final wallpaperSeedsProvider =
    NotifierProvider<WallpaperSeedsController, WallpaperSeedLists>(
      WallpaperSeedsController.new,
    );

class WallpaperSeedsController extends Notifier<WallpaperSeedLists>
    with NotifierLifecycle<WallpaperSeedLists> {
  static const int _maxCacheEntries = 8;
  final Map<String, _WallpaperAnalysis> _cache =
      <String, _WallpaperAnalysis>{};
  late int _buildGeneration;
  int _loadGeneration = 0;

  @override
  WallpaperSeedLists build() {
    _cache.clear();
    _loadGeneration = 0;
    _buildGeneration = beginBuildGeneration();
    final generation = _buildGeneration;
    ref.listen<(WallpaperResource, WallpaperResource?)>(
      _homeAndLockWallpapersProvider,
      (_, next) {
        if (isBuildGenerationActive(generation)) {
          unawaited(_load(next.$1, next.$2, generation));
        }
      },
      fireImmediately: true,
    );
    return const WallpaperSeedLists();
  }

  Future<_WallpaperAnalysis> _analyzeFor(WallpaperResource resource) async {
    final key = resource.persistenceValue;
    final cached = _cache[key];
    if (cached != null) return cached;
    final analysis = await _analyzeWallpaperResource(resource);
    if (_cache.length >= _maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = analysis;
    return analysis;
  }

  Future<void> _load(
    WallpaperResource home,
    WallpaperResource? lock,
    int buildGeneration,
  ) async {
    final generation = ++_loadGeneration;
    _WallpaperAnalysis homeAnalysis;
    List<Color> lockSeeds = const [];
    bool lockSupportsDarkText;
    try {
      homeAnalysis = await _analyzeFor(home);
    } on Object {
      homeAnalysis = (seeds: const [_googleBlue], supportsDarkText: false);
    }
    lockSupportsDarkText = homeAnalysis.supportsDarkText;
    if (lock != null && lock != home) {
      try {
        final lockAnalysis = await _analyzeFor(lock);
        lockSeeds = lockAnalysis.seeds;
        lockSupportsDarkText = lockAnalysis.supportsDarkText;
      } on Object {
        lockSeeds = const [];
      }
    }
    if (!isBuildGenerationActive(buildGeneration) ||
        generation != _loadGeneration) {
      return;
    }
    state = WallpaperSeedLists(
      home: homeAnalysis.seeds,
      lock: lockSeeds,
      homeSupportsDarkText: homeAnalysis.supportsDarkText,
      lockSupportsDarkText: lockSupportsDarkText,
    );
  }
}

final _homeAndLockWallpapersProvider =
    Provider<(WallpaperResource, WallpaperResource?)>((ref) {
      final assignment = ref.watch(
        wallpaperControllerProvider.select((state) => state.assignment),
      );
      final outputName = ref.watch(
        displayLayoutProvider.select((layout) => layout?.systemBarOutput?.name),
      );
      final home = outputName == null
          ? assignment.all
          : assignment.forOutput(outputName);
      return (home, assignment.lock?.resource);
    });

Future<_WallpaperAnalysis> _analyzeWallpaperResource(
  WallpaperResource resource,
) async {
  final Uint8List encoded;
  switch (resource.kind) {
    case WallpaperResourceKind.asset:
      encoded = (await rootBundle.load(resource.path)).buffer.asUint8List();
    case WallpaperResourceKind.file:
      encoded = await File(resource.path).readAsBytes();
  }
  return _analyzeWallpaperBytes(encoded);
}

Future<Color?> _extractFromResource(WallpaperResource resource) async {
  final seeds = (await _analyzeWallpaperResource(resource)).seeds;
  return seeds.isEmpty ? null : seeds.first;
}

/// The wallpaper's first seed colour (Android's default wallpaper colour
/// option); Google Blue when it has none worth theming from.
Future<Color?> extractWallpaperAccent(Uint8List encoded) async =>
    (await extractWallpaperSeeds(encoded)).first;

/// Android's wallpaper seed colours, best first, at most four:
/// WallpaperColors.fromBitmap (the picture scaled without filtering to at most
/// 112 x 112 px of area, Celebi-quantized to 5-128 colours) ranked by monet
/// ColorScheme.getSeedColors with its chroma filter.
Future<List<Color>> extractWallpaperSeeds(Uint8List encoded) async =>
    (await _analyzeWallpaperBytes(encoded)).seeds;

Future<_WallpaperAnalysis> _analyzeWallpaperBytes(Uint8List encoded) async {
  final codec = await ui.instantiateImageCodec(encoded);
  final ui.Image image;
  try {
    image = (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
  final int width;
  final int height;
  final ByteData? data;
  try {
    width = image.width;
    height = image.height;
    data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  } finally {
    image.dispose();
  }
  if (data == null || width == 0 || height == 0) {
    return (seeds: const [_googleBlue], supportsDarkText: false);
  }
  final scaled = _scaledPixels(data, width, height);
  final area = scaled.pixels.length;
  final result = await QuantizerCelebi().quantize(
    scaled.pixels,
    math.max(5, math.min(128, area ~/ 16)),
  );
  final seeds = [
    for (final seed in wallpaperSeedColors(result.colorToCount)) Color(seed),
  ];
  final supportsDarkText = _topBandSupportsDarkText(
    scaled.pixels,
    scaled.width,
    scaled.height,
  );
  return (seeds: seeds, supportsDarkText: supportsDarkText);
}

/// AOSP `WallpaperColors.calculateDarkHints` (`BRIGHT_IMAGE_MEAN_LUMINANCE`
/// 0.70, `MAX_DARK_AREA` 0.05, `DARK_PIXEL_CONTRAST` 5.5 -> relative
/// luminance 0.225) evaluated over the top 10% status-bar strip of the
/// scaled wallpaper.
bool _topBandSupportsDarkText(List<int> pixels, int width, int height) {
  if (width <= 0 || height <= 0) return false;
  final bandRows = math.max(2, math.min(height, (height * 0.10).ceil()));
  final total = width * bandRows;
  if (total == 0) return false;
  var hslLightnessSum = 0.0;
  var darkPixels = 0;
  for (var i = 0; i < total; i++) {
    final argb = pixels[i];
    final r = ((argb >> 16) & 0xFF) / 255.0;
    final g = ((argb >> 8) & 0xFF) / 255.0;
    final b = (argb & 0xFF) / 255.0;
    final maxC = math.max(r, math.max(g, b));
    final minC = math.min(r, math.min(g, b));
    hslLightnessSum += (maxC + minC) * 0.5;
    if (Color(argb).computeLuminance() < 0.225) {
      darkPixels++;
    }
  }
  return (hslLightnessSum / total) > 0.70 && (darkPixels / total) < 0.05;
}

/// The picture as ARGB at WallpaperColors' calculateOptimalSize, sampled as
/// Bitmap.createScaledBitmap(..., filter: false) does (nearest pixel).
({List<int> pixels, int width, int height}) _scaledPixels(
  ByteData rgba,
  int width,
  int height,
) {
  const maxArea = 112 * 112;
  final scale = width * height > maxArea
      ? math.sqrt(maxArea / (width * height))
      : 1.0;
  final outWidth = math.max(1, (width * scale).toInt());
  final outHeight = math.max(1, (height * scale).toInt());
  final pixels = List<int>.filled(outWidth * outHeight, 0);
  for (var y = 0; y < outHeight; y++) {
    final sy = math.min(height - 1, ((y + 0.5) * height / outHeight).floor());
    for (var x = 0; x < outWidth; x++) {
      final sx = math.min(width - 1, ((x + 0.5) * width / outWidth).floor());
      final o = (sy * width + sx) * 4;
      pixels[y * outWidth + x] =
          rgba.getUint8(o + 3) << 24 |
          rgba.getUint8(o) << 16 |
          rgba.getUint8(o + 1) << 8 |
          rgba.getUint8(o + 2);
    }
  }
  return (pixels: pixels, width: outWidth, height: outHeight);
}

/// GOOGLE_BLUE: monet's seed when a wallpaper offers none.
const _googleBlue = Color(0xFF1B6EF3);

/// monet ColorScheme.getSeedColors(wallpaperColors, filter: true) over
/// quantized colours and their populations: ARGB seeds, best first, at most
/// four, distinct in hue; Google Blue when none passes.
@visibleForTesting
List<int> wallpaperSeedColors(Map<int, int> populations) {
  const minChroma = 5.0;
  const accent1Chroma = 48.0;
  final total = populations.values.fold<int>(0, (sum, count) => sum + count);
  if (total == 0) return const [0xFF1B6EF3];
  final hcts = {
    for (final color in populations.keys) color: Hct.fromInt(color),
  };
  final hueProportions = List<double>.filled(360, 0);
  populations.forEach((color, count) {
    final hct = hcts[color]!;
    if (hct.chroma <= minChroma) return;
    hueProportions[hct.hue.round() % 360] += count / total;
  });
  final hueProportion = <int, double>{};
  for (final color in populations.keys) {
    final hue = hcts[color]!.hue.round();
    var proportion = 0.0;
    for (var i = hue - 15; i <= hue + 15; i++) {
      proportion += hueProportions[i % 360];
    }
    hueProportion[color] = proportion;
  }
  double score(int color) {
    final chroma = hcts[color]!.chroma;
    final chromaScore = chroma < accent1Chroma
        ? 0.1 * (chroma - accent1Chroma)
        : 0.3 * (chroma - accent1Chroma);
    return chromaScore + 0.7 * 100.0 * hueProportion[color]!;
  }

  final ranked =
      [
        for (final color in populations.keys)
          if (hcts[color]!.chroma >= minChroma && hueProportion[color]! > 0.01)
            color,
      ]..sort((a, b) {
        final byScore = score(b).compareTo(score(a));
        // Java's stable sort keeps HashMap order on ties; the colour value
        // keeps ours deterministic.
        return byScore != 0 ? byScore : a.compareTo(b);
      });
  double hueDiff(double a, double b) => 180 - ((a - b).abs() - 180).abs();
  final seeds = <int>[];
  for (var distance = 90; distance >= 15; distance--) {
    seeds.clear();
    for (final color in ranked) {
      final near = seeds.any(
        (seed) => hueDiff(hcts[color]!.hue, hcts[seed]!.hue) < distance,
      );
      if (near) continue;
      seeds.add(color);
      if (seeds.length >= 4) break;
    }
    if (seeds.isNotEmpty) break;
  }
  return seeds.isEmpty ? const [0xFF1B6EF3] : seeds;
}
