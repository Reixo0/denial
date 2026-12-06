import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/settings.dart';
import 'package:denial_flutter_sdk/state.dart';
import 'package:denial_flutter_sdk/system_services.dart';
import 'package:denial_flutter_sdk/tokens.dart' show ShellText;

import '../theme/phone_scheme.dart';

/// EvolutionX's Cutout progress ring (CutoutProgressController): draws a
/// circular progress arc centered on the top camera position for active
/// downloads, media playback (when Music ring is on), or battery/charging.
class StatusCutoutProgressRing extends ConsumerStatefulWidget {
  const StatusCutoutProgressRing({
    super.key,
    required this.dp,
    required this.top,
    required this.barHeight,
    required this.color,
  });

  final double dp;
  final double top;
  final double barHeight;
  final Color color;

  @override
  ConsumerState<StatusCutoutProgressRing> createState() =>
      _StatusCutoutProgressRingState();
}

class _StatusCutoutProgressRingState
    extends ConsumerState<StatusCutoutProgressRing> {
  Timer? _musicTick;

  @override
  void dispose() {
    _musicTick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(shellSettingsProvider.select((x) => x.statusBar));
    if (!s.cutoutProgress) {
      _musicTick?.cancel();
      _musicTick = null;
      return const SizedBox.shrink();
    }

    // Priority: 1) active download, 2) music ring, 3) battery/charging ring.
    double? fraction;
    var needsMusicTick = false;

    final notifications = ref.watch(desktopNotificationsProvider).active.values;
    for (final n in notifications) {
      if (n.hasProgress &&
          (n.resident || !n.clearable) &&
          !n.groupSummary) {
        fraction = (n.progress.clamp(0, 100)) / 100.0;
        break;
      }
    }

    if (fraction == null && s.cutoutMusicRing) {
      final media = ref.watch(mediaPlaybackProvider).value;
      if (media != null &&
          media.available &&
          media.length > Duration.zero &&
          media.status != MprisPlaybackStatus.stopped) {
        final pos = media.positionAt(DateTime.now());
        fraction = (pos.inMicroseconds / media.length.inMicroseconds).clamp(
          0.0,
          1.0,
        );
        needsMusicTick = media.playing;
      }
    }

    if (needsMusicTick && _musicTick == null) {
      _musicTick = Timer.periodic(
        const Duration(milliseconds: 500),
        (_) => setState(() {}),
      );
    } else if (!needsMusicTick && _musicTick != null) {
      _musicTick?.cancel();
      _musicTick = null;
    }

    if (fraction == null) {
      final battery = ref.watch(batteryProvider);
      if (s.cutoutBatteryRing || (s.cutoutChargingRing && battery.charging)) {
        final cap = battery.capacity;
        if (cap != null) {
          fraction = (cap.clamp(0, 100)) / 100.0;
        }
      }
    }

    if (fraction == null) {
      return const SizedBox.shrink();
    }

    final scheme = phoneSchemeOf(context);
    final dp = widget.dp;
    final base = 22.0 * dp;
    final width = base * (s.cutoutScaleX / 1000.0);
    final height = base * (s.cutoutScaleY / 1000.0);
    final dx = (s.cutoutOffsetX / 10.0) * dp;
    final dy = (s.cutoutOffsetY / 10.0) * dp;
    final stroke = (s.cutoutStrokeWidth / 10.0) * dp;
    final opacity = (s.cutoutOpacity / 100.0).clamp(0.0, 1.0);
    final ringColor = switch (s.cutoutRingColorMode) {
      2 => Color(s.cutoutRingColor),
      _ => scheme.primary,
    };
    final rainbow = s.cutoutRingColorMode == 1;
    final pct = (fraction * 100).round();

    return Positioned(
      top: widget.top + (widget.barHeight - height) / 2 + dy,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: Transform.translate(
            offset: Offset(dx, 0),
            child: SizedBox(
              width: width + stroke * 2,
              height: height + stroke * 2,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size(width + stroke * 2, height + stroke * 2),
                    painter: _CutoutRingPainter(
                      fraction: fraction,
                      color: ringColor.withValues(alpha: opacity),
                      rainbow: rainbow,
                      opacity: opacity,
                      stroke: stroke,
                      clockwise: s.cutoutClockwise,
                      showBackground: s.cutoutBgRing,
                      backgroundColor: const Color(0xFF808080).withValues(
                        alpha: (s.cutoutBgRingOpacity / 100.0).clamp(0.0, 1.0),
                      ),
                      glow: s.cutoutGlow,
                    ),
                  ),
                  if (s.cutoutShowPercent)
                    Text(
                      '$pct%',
                      maxLines: 1,
                      textScaler: TextScaler.noScaling,
                      style: ShellText.base.copyWith(
                        fontFamily: 'GoogleSansFlex',
                        fontSize: 7.5 * dp,
                        fontWeight: FontWeight.w700,
                        color: widget.color,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CutoutRingPainter extends CustomPainter {
  const _CutoutRingPainter({
    required this.fraction,
    required this.color,
    required this.rainbow,
    required this.opacity,
    required this.stroke,
    required this.clockwise,
    required this.showBackground,
    required this.backgroundColor,
    required this.glow,
  });

  final double fraction;
  final Color color;
  final bool rainbow;
  final double opacity;
  final double stroke;
  final bool clockwise;
  final bool showBackground;
  final Color backgroundColor;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke);
    if (showBackground) {
      canvas.drawOval(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = backgroundColor,
      );
    }
    if (fraction <= 0) return;
    final sweep = (clockwise ? 1.0 : -1.0) * 2 * math.pi * fraction;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    if (rainbow) {
      paint.shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [
          const Color(0xFFFF3B30).withValues(alpha: opacity),
          const Color(0xFFFF9500).withValues(alpha: opacity),
          const Color(0xFFFFCC00).withValues(alpha: opacity),
          const Color(0xFF34C759).withValues(alpha: opacity),
          const Color(0xFF007AFF).withValues(alpha: opacity),
          const Color(0xFFAF52DE).withValues(alpha: opacity),
          const Color(0xFFFF3B30).withValues(alpha: opacity),
        ],
      ).createShader(rect);
    }
    if (glow) {
      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * 1.8
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: (opacity * 0.45).clamp(0.0, 1.0))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke * 1.5);
      canvas.drawArc(rect, -math.pi / 2, sweep, false, glowPaint);
    }
    canvas.drawArc(rect, -math.pi / 2, sweep, false, paint);
  }

  @override
  bool shouldRepaint(_CutoutRingPainter old) =>
      old.fraction != fraction ||
      old.color != color ||
      old.rainbow != rainbow ||
      old.opacity != opacity ||
      old.stroke != stroke ||
      old.clockwise != clockwise ||
      old.showBackground != showBackground ||
      old.backgroundColor != backgroundColor ||
      old.glow != glow;
}
