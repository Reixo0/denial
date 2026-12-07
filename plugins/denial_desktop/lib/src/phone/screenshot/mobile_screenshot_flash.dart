import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/input.dart'
    show ShellInputRegion, ShellPointerPolicy;
import 'package:denial_flutter_sdk/platform.dart';
import 'package:denial_flutter_sdk/settings.dart' show shellSettingsProvider;
import 'package:denial_flutter_sdk/state.dart';
import 'package:denial_flutter_sdk/system_services.dart';

import '../../core/motion/android_motion.dart';
import '../shade/quick_settings_panel.dart' show PixelShadeViewport;
import '../theme/phone_scheme.dart';

/// Android 15/16 `ScreenshotShelfView` + EvolutionX optional shutter flash.
///
/// When `deniald` emits [DenialShellAction.screenshotCaptured]:
/// - Plays `Haptic.click` and (when EvolutionX `screenshotFlash` is enabled)
///   a brief white shutter flash.
/// - Polls the screenshots directory for the newly written PNG, then animates
///   the bottom-left preview card (`80 dp` wide, `4 dp` `surfaceBright` border,
///   `16 dp`/`12 dp` radii) and stadium-pill action shelf (`Open`, `Copy`,
///   `Delete`) onto screen.
/// - Auto-dismisses after 6 seconds or on swipe-left / action tap.
class MobileScreenshotFlash extends ConsumerStatefulWidget {
  const MobileScreenshotFlash({super.key});

  @override
  ConsumerState<MobileScreenshotFlash> createState() =>
      _MobileScreenshotFlashState();
}

class _MobileScreenshotFlashState extends ConsumerState<MobileScreenshotFlash>
    with TickerProviderStateMixin {
  static const _flashDuration = Duration(milliseconds: 260);
  static const _autoDismissDelay = Duration(seconds: 6);

  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: _flashDuration,
  );

  late final Animation<double> _flashAlpha = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 0.0,
        end: 1.0,
      ).chain(CurveTween(curve: AndroidInterpolators.linear)),
      weight: 15,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 0.0,
      ).chain(CurveTween(curve: AndroidInterpolators.standardDecelerate)),
      weight: 85,
    ),
  ]).animate(_flash);

  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: androidDuration(420),
  );

  late final AnimationController _dismissal = AnimationController(
    vsync: this,
    duration: androidDuration(240),
  );

  late final StreamSubscription<DenialShellActionEvent> _shellActions;

  int _captureSerial = 0;
  bool _shelfVisible = false;
  bool _dismissing = false;
  bool _copiedFeedback = false;
  bool _viewerOpen = false;
  String? _filePath;
  Uint8List? _imageBytes;
  double _aspectRatio = 1216 / 2688;
  double _dragOffsetX = 0.0;
  double _dismissStartX = 0.0;
  Timer? _autoDismissTimer;
  Timer? _copiedTimer;

  @override
  void initState() {
    super.initState();
    _shellActions = ref.read(denialBridgeProvider).shellActions.listen((event) {
      if (event.action != DenialShellAction.screenshotCaptured) return;
      _onScreenshotCaptured();
    });
    _flash.addStatusListener((_) {
      if (mounted) setState(() {});
    });
    _dismissal.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _shelfVisible = false;
          _dismissing = false;
          _copiedFeedback = false;
          _dragOffsetX = 0.0;
          if (!_viewerOpen) {
            _imageBytes = null;
            _filePath = null;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _copiedTimer?.cancel();
    unawaited(_shellActions.cancel());
    _flash.dispose();
    _entrance.dispose();
    _dismissal.dispose();
    super.dispose();
  }

  void _onScreenshotCaptured() {
    final serial = ++_captureSerial;
    final captureTime = DateTime.now();
    final previousPath = _filePath;
    Haptic.click.play();
    final showFlash = ref.read(shellSettingsProvider).gestures.screenshotFlash;
    if (showFlash) {
      _flash.forward(from: 0);
    }
    _autoDismissTimer?.cancel();
    _copiedTimer?.cancel();
    _dismissal.reset();
    setState(() {
      _shelfVisible = true;
      _dismissing = false;
      _copiedFeedback = false;
      _viewerOpen = false;
      _dragOffsetX = 0.0;
      _imageBytes = null;
      _filePath = null;
    });
    _entrance
      ..duration = androidDuration(420)
      ..forward(from: 0);
    _scheduleAutoDismiss();
    unawaited(_loadCapturedPng(serial, captureTime, previousPath));
  }

  void _scheduleAutoDismiss() {
    _autoDismissTimer?.cancel();
    _autoDismissTimer = Timer(_autoDismissDelay, _startDismiss);
  }

  void _startDismiss() {
    if (!_shelfVisible || _dismissing) return;
    _autoDismissTimer?.cancel();
    _dismissStartX = _dragOffsetX;
    setState(() => _dismissing = true);
    _dismissal
      ..duration = androidDuration(240)
      ..forward(from: 0);
  }

  Future<void> _loadCapturedPng(
    int serial,
    DateTime captureTime,
    String? previousPath,
  ) async {
    final dirPath = _screenshotDirectory();
    if (dirPath == null) return;
    final dir = Directory(dirPath);
    // Only match screenshots created at or after this capture (250 ms slack
    // for IPC latency between deniald capture and Flutter receipt).
    final minEpochMs = captureTime.millisecondsSinceEpoch - 250;
    // High-detail wallpaper PNGs (4.5 MB at 1216x2688) take ~1.1 s to encode
    // on the phone, so allow up to 3.5 s for the writer thread to finish.
    for (var attempt = 0; attempt < 70; attempt++) {
      if (!mounted || serial != _captureSerial) return;
      try {
        if (await dir.exists()) {
          File? newest;
          int? newestMs;
          await for (final entity in dir.list(followLinks: false)) {
            if (entity is! File) continue;
            final name = entity.uri.pathSegments.last;
            final tsMs = _parseScreenshotEpochMs(name);
            if (tsMs == null || tsMs < minEpochMs) continue;
            if (entity.path == previousPath) continue;
            if (newestMs == null || tsMs > newestMs) {
              newest = entity;
              newestMs = tsMs;
            }
          }
          if (newest != null) {
            final bytes = await newest.readAsBytes();
            if (_isCompletePng(bytes)) {
              final ratio = _pngAspectRatio(bytes);
              if (!mounted || serial != _captureSerial) return;
              setState(() {
                _filePath = newest!.path;
                _imageBytes = bytes;
                if (ratio != null && ratio > 0.2 && ratio < 5.0) {
                  _aspectRatio = ratio;
                }
              });
              return;
            }
          }
        }
      } catch (_) {
        // Retry on transient filesystem error while writer flushes.
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  /// Parses `Screenshot-<secs>-<millis>[-n].png` into epoch milliseconds.
  static int? _parseScreenshotEpochMs(String name) {
    if (!name.startsWith('Screenshot-') || !name.endsWith('.png')) return null;
    final body = name.substring('Screenshot-'.length, name.length - 4);
    final parts = body.split('-');
    if (parts.length < 2) return null;
    final secs = int.tryParse(parts[0]);
    final millis = int.tryParse(parts[1]);
    if (secs == null || millis == null) return null;
    return secs * 1000 + millis;
  }

  String? _screenshotDirectory() {
    final envDir = Platform.environment['DENIAL_SCREENSHOT_DIR'];
    if (envDir != null && envDir.isNotEmpty) return envDir;
    final home = Platform.environment['HOME'];
    if (home == null || home.isEmpty) return null;
    return '$home/Pictures/Screenshots';
  }

  static bool _isCompletePng(Uint8List bytes) {
    if (bytes.length < 33) return false;
    // PNG magic header + IEND chunk trailer (IEND + CRC32).
    if (bytes[0] != 0x89 ||
        bytes[1] != 0x50 ||
        bytes[2] != 0x4E ||
        bytes[3] != 0x47) {
      return false;
    }
    final n = bytes.length;
    return bytes[n - 8] == 0x49 &&
        bytes[n - 7] == 0x45 &&
        bytes[n - 6] == 0x4E &&
        bytes[n - 5] == 0x44 &&
        bytes[n - 4] == 0xAE &&
        bytes[n - 3] == 0x42 &&
        bytes[n - 2] == 0x60 &&
        bytes[n - 1] == 0x82;
  }

  static double? _pngAspectRatio(Uint8List bytes) {
    if (bytes.length < 24) return null;
    final data = ByteData.sublistView(bytes, 16, 24);
    final w = data.getUint32(0);
    final h = data.getUint32(4);
    if (w == 0 || h == 0) return null;
    return w / h;
  }

  void _openScreenshot() {
    if (_imageBytes == null) return;
    Haptic.click.play();
    _autoDismissTimer?.cancel();
    _copiedTimer?.cancel();
    setState(() {
      _viewerOpen = true;
      _shelfVisible = false;
      _dismissing = false;
      _copiedFeedback = false;
      _dragOffsetX = 0.0;
    });
  }

  void _closeViewer() {
    Haptic.click.play();
    _copiedTimer?.cancel();
    setState(() {
      _viewerOpen = false;
      _copiedFeedback = false;
      _imageBytes = null;
      _filePath = null;
    });
  }

  void _copyScreenshot() {
    Haptic.click.play();
    setState(() => _copiedFeedback = true);
    _autoDismissTimer?.cancel();
    _copiedTimer?.cancel();
    _copiedTimer = Timer(
      const Duration(milliseconds: 650),
      _viewerOpen
          ? () {
              if (mounted) setState(() => _copiedFeedback = false);
            }
          : _startDismiss,
    );
  }

  void _deleteScreenshot() {
    final path = _filePath;
    Haptic.click.play();
    if (path != null) {
      unawaited(File(path).delete().catchError((Object _) => File(path)));
    }
    if (_viewerOpen) {
      _closeViewer();
    } else {
      _startDismiss();
    }
  }

  @override
  Widget build(BuildContext context) {
    final flashActive = _flash.isAnimating;
    if (!flashActive && !_shelfVisible && !_viewerOpen) {
      return const SizedBox.shrink();
    }

    final size = MediaQuery.sizeOf(context);
    final dp = PixelShadeViewport.scaleFor(size);
    final padding = MediaQuery.paddingOf(context);
    final bottomInset = padding.bottom;
    final scheme = phoneSchemeOf(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    // Android ScreenshotShelfView dimens: overlay_x_scale = 80 dp,
    // overlay_border_width = 4 dp, corner radii 16 dp / 12 dp.
    final previewWidth = 80.0 * dp;
    final previewHeight = (previewWidth / _aspectRatio).clamp(
      64.0 * dp,
      188.0 * dp,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        if (_shelfVisible)
          Positioned(
            left: 12.0 * dp,
            bottom: math.max(bottomInset, 18.0 * dp) + 12.0 * dp,
            child: ShellInputRegion(
              debugLabel: 'screenshot shelf',
              active: _shelfVisible && !_dismissing,
              child: AnimatedBuilder(
                animation: Listenable.merge([_entrance, _dismissal]),
                builder: (context, child) {
                  final enterT = AndroidInterpolators.emphasizedDecelerate
                      .transform(_entrance.value);
                  final dismissT = _dismissing
                      ? AndroidInterpolators.emphasizedAccelerate.transform(
                          _dismissal.value,
                        )
                      : 0.0;
                  final slideOut = lerpDouble(
                    _dismissStartX,
                    -280.0 * dp,
                    dismissT,
                  )!;
                  final tx = _dismissing ? slideOut : _dragOffsetX;
                  final dragFade =
                      1.0 - ((-tx) / (260.0 * dp)).clamp(0.0, 0.85);
                  final opacity = (enterT.clamp(0.0, 1.0) *
                          (1.0 - dismissT) *
                          dragFade)
                      .clamp(0.0, 1.0);
                  return Transform.translate(
                    offset: Offset(tx, 0),
                    child: Opacity(opacity: opacity, child: child),
                  );
                },
                child: GestureDetector(
                  onHorizontalDragStart: (_) => _autoDismissTimer?.cancel(),
                  onHorizontalDragUpdate: (details) {
                    if (_dismissing) return;
                    setState(() {
                      final next = _dragOffsetX + details.delta.dx;
                      _dragOffsetX = next > 0 ? next * 0.25 : next;
                    });
                  },
                  onHorizontalDragEnd: (details) {
                    if (_dismissing) return;
                    final velocity = details.velocity.pixelsPerSecond.dx;
                    if (_dragOffsetX < -64.0 * dp || velocity < -450.0) {
                      _startDismiss();
                    } else {
                      setState(() => _dragOffsetX = 0.0);
                      _scheduleAutoDismiss();
                    }
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Preview thumbnail shrinking into bottom-left corner.
                      AnimatedBuilder(
                        animation: _entrance,
                        builder: (context, preview) {
                          final t = AndroidInterpolators.emphasizedDecelerate
                              .transform(_entrance.value);
                          final scale = reducedMotion
                              ? 1.0
                              : lerpDouble(2.1, 1.0, t)!;
                          final dx = reducedMotion
                              ? 0.0
                              : lerpDouble(56.0 * dp, 0.0, t)!;
                          final dy = reducedMotion
                              ? 0.0
                              : lerpDouble(-110.0 * dp, 0.0, t)!;
                          return Transform.translate(
                            offset: Offset(dx, dy),
                            child: Transform.scale(
                              scale: scale,
                              alignment: Alignment.bottomLeft,
                              child: preview,
                            ),
                          );
                        },
                        child: GestureDetector(
                          onTap: _openScreenshot,
                          child: Container(
                            padding: EdgeInsets.all(4.0 * dp),
                            decoration: BoxDecoration(
                              color: scheme.surfaceBright,
                              borderRadius: BorderRadius.circular(16.0 * dp),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0x3D000000),
                                  blurRadius: 12.0 * dp,
                                  offset: Offset(0, 4.0 * dp),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12.0 * dp),
                              child: SizedBox(
                                width: previewWidth,
                                height: previewHeight,
                                child: _imageBytes != null
                                    ? Image.memory(
                                        _imageBytes!,
                                        fit: BoxFit.cover,
                                        gaplessPlayback: true,
                                      )
                                    : ColoredBox(
                                        color: scheme.surfaceContainerHighest,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 8.0 * dp),
                      // Stadium-pill action shelf.
                      AnimatedBuilder(
                        animation: _entrance,
                        builder: (context, shelf) {
                          final raw = ((_entrance.value - 0.20) / 0.80).clamp(
                            0.0,
                            1.0,
                          );
                          final t = AndroidInterpolators.standardDecelerate
                              .transform(raw);
                          return Transform.translate(
                            offset: Offset(
                              0,
                              reducedMotion ? 0.0 : (1.0 - t) * 14.0 * dp,
                            ),
                            child: Opacity(opacity: t, child: shelf),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.0 * dp,
                            vertical: 6.0 * dp,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceBright,
                            borderRadius: BorderRadius.circular(999.0),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0x3D000000),
                                blurRadius: 12.0 * dp,
                                offset: Offset(0, 4.0 * dp),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ActionChip(
                                icon: Icons.open_in_new_rounded,
                                label: 'Open',
                                dp: dp,
                                fg: scheme.onSurface,
                                bg: scheme.surfaceContainerHigh,
                                onTap: _openScreenshot,
                              ),
                              SizedBox(width: 6.0 * dp),
                              _ActionChip(
                                icon: _copiedFeedback
                                    ? Icons.check_rounded
                                    : Icons.content_copy_rounded,
                                label: _copiedFeedback ? 'Copied' : 'Copy',
                                dp: dp,
                                fg: _copiedFeedback
                                    ? scheme.onPrimaryContainer
                                    : scheme.onSurface,
                                bg: _copiedFeedback
                                    ? scheme.primaryContainer
                                    : scheme.surfaceContainerHigh,
                                onTap: _copyScreenshot,
                              ),
                              SizedBox(width: 6.0 * dp),
                              _ActionChip(
                                icon: Icons.delete_outline_rounded,
                                label: 'Delete',
                                dp: dp,
                                fg: scheme.onSurface,
                                bg: scheme.surfaceContainerHigh,
                                onTap: _deleteScreenshot,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (_viewerOpen && _imageBytes != null)
          Positioned.fill(
            child: ShellInputRegion(
              debugLabel: 'screenshot viewer',
              active: _viewerOpen,
              pointerPolicy: ShellPointerPolicy.fullScene,
              child: ColoredBox(
                color: const Color(0xFF000000),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    InteractiveViewer(
                      minScale: 1.0,
                      maxScale: 5.0,
                      child: Center(
                        child: Image.memory(
                          _imageBytes!,
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                        ),
                      ),
                    ),
                    Positioned(
                      top: math.max(padding.top, 24.0 * dp) + 8.0 * dp,
                      left: 16.0 * dp,
                      child: _ActionChip(
                        icon: Icons.close_rounded,
                        label: 'Close',
                        dp: dp,
                        fg: scheme.onSurface,
                        bg: scheme.surfaceBright.withValues(alpha: 0.88),
                        onTap: _closeViewer,
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: math.max(bottomInset, 18.0 * dp) + 16.0 * dp,
                      child: Center(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.0 * dp,
                            vertical: 6.0 * dp,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceBright.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(999.0),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ActionChip(
                                icon: _copiedFeedback
                                    ? Icons.check_rounded
                                    : Icons.content_copy_rounded,
                                label: _copiedFeedback ? 'Copied' : 'Copy',
                                dp: dp,
                                fg: _copiedFeedback
                                    ? scheme.onPrimaryContainer
                                    : scheme.onSurface,
                                bg: _copiedFeedback
                                    ? scheme.primaryContainer
                                    : scheme.surfaceContainerHigh,
                                onTap: _copyScreenshot,
                              ),
                              SizedBox(width: 8.0 * dp),
                              _ActionChip(
                                icon: Icons.delete_outline_rounded,
                                label: 'Delete',
                                dp: dp,
                                fg: scheme.onSurface,
                                bg: scheme.surfaceContainerHigh,
                                onTap: _deleteScreenshot,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (flashActive)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _flashAlpha,
                builder: (context, _) {
                  final peak = reducedMotion ? 0.35 : 0.75;
                  return ColoredBox(
                    color: const Color(
                      0xFFFFFFFF,
                    ).withValues(alpha: _flashAlpha.value * peak),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.dp,
    required this.fg,
    required this.bg,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final double dp;
  final Color fg;
  final Color bg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 12.0 * dp,
          vertical: 8.0 * dp,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18.0 * dp, color: fg),
            SizedBox(width: 6.0 * dp),
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: 13.0 * dp,
                fontWeight: FontWeight.w500,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
