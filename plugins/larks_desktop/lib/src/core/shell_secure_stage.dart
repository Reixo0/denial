import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:larks_desktop/src/core/state/reference_shell_controller.dart';
import 'package:larks_desktop/src/core/state/reference_shell_profile.dart';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:larks_flutter_sdk/settings.dart';
import 'package:larks_flutter_sdk/state.dart';

import 'state/over_lock_window.dart';
import '../phone/lock/sim_pin_lock.dart';
import '../phone/theme/phone_scheme.dart' show phoneSchemeOf;

import 'package:larks_flutter_sdk/motion.dart';

import 'motion/android_motion.dart';
import '../phone/lock/lock_screen_layer.dart';

import 'package:larks_flutter_sdk/rendering.dart';

/// Applies Larks's secure lock surface and transition to a feature scene.
///
/// Feature code supplies ordinary [scene] and [chrome] widgets. Lock state,
/// input isolation, and compositor acknowledgement remain core concerns.
class ShellSecureStage extends ConsumerWidget {
  const ShellSecureStage({
    super.key,
    required this.scene,
    this.chrome = const SizedBox.shrink(),
    this.useConfiguredLockAnimation = false,
  });

  final Widget scene;
  final Widget chrome;
  final bool useConfiguredLockAnimation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lock = ref.watch(
      referenceShellProvider.select(
        (state) => (locked: state.locked, visible: state.lockLayerVisible),
      ),
    );
    final animateLock = useConfiguredLockAnimation
        ? ref.watch(
            shellSettingsProvider.select(
              (settings) => settings.animations.animateLockScreen,
            ),
          )
        : false;
    final fingerprint = ref.watch(fingerprintSceneProvider);
    final overLockWindow = ref.watch(overLockWindowProvider);
    final mobile =
        ref.watch(referenceShellProfileProvider) ==
        ReferenceShellProfile.mobile;
    final stage = UnlockTransitionHost(
      mobile: mobile,
      fingerprintBlack: fingerprint.black || fingerprint.reveal,
      lockFrameToken: ref.watch(lockFrameRequestProvider),
      onLockFrameLaidOut: ref.read(lockFrameRequestProvider.notifier).laidOut,
      locked: lock.locked,
      lockLayerVisible: lock.visible,
      animateLock: animateLock,
      onUnlockComplete: ref
          .read(referenceShellProvider.notifier)
          .completeUnlockTransition,
      scene: scene,
      chrome: chrome,
      overLock: overLockWindow == null
          ? null
          : WindowContentRect(
              key: ValueKey<int>(overLockWindow.objectId),
              window: overLockWindow,
              active: true,
            ),
    );
    return mobile ? MobileSimLockGuard(child: stage) : stage;
  }
}

/// Owns the secure-lock transition without ever reparenting [scene].
///
/// Existing desktop window surfaces carry one-shot entrance state, so keeping
/// this topology stable is a correctness requirement rather than merely an
/// animation detail.
class UnlockTransitionHost extends StatefulWidget {
  const UnlockTransitionHost({
    super.key,
    required this.locked,
    required this.lockLayerVisible,
    required this.onUnlockComplete,
    required this.scene,
    required this.chrome,
    this.backdrop = const ShellWallpaper(),
    this.lockLayerBuilder,
    this.animateLock = false,
    this.fingerprintBlack = false,
    this.lockFrameToken = 0,
    this.onLockFrameLaidOut,
    this.overLock,
    this.mobile = false,
  });

  final bool locked;
  final bool lockLayerVisible;
  final VoidCallback onUnlockComplete;
  final Widget scene;
  final Widget chrome;
  final Widget backdrop;
  final Widget Function(Animation<double> progress)? lockLayerBuilder;
  final bool animateLock;
  final bool fingerprintBlack;
  final int lockFrameToken;
  final ValueChanged<int>? onLockFrameLaidOut;

  /// The calls app's window during a call, drawn above the lock screen.
  final Widget? overLock;
  final bool mobile;

  @override
  State<UnlockTransitionHost> createState() => _UnlockTransitionHostState();
}

class _UnlockTransitionHostState extends State<UnlockTransitionHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  var _unlockCompletionScheduled = false;
  var _preparedLockFrame = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.mobile
          ? const Duration(milliseconds: 300)
          : Motion.unlock,
      value: widget.lockLayerVisible ? 0.0 : 1.0,
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener(_handleStatus);
    _prepareLockFrame();
  }

  @override
  void didUpdateWidget(covariant UnlockTransitionHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.lockFrameToken != 0 &&
        widget.locked &&
        (oldWidget.lockFrameToken != widget.lockFrameToken ||
            !oldWidget.locked)) {
      _prepareLockFrame();
      return;
    }
    if (!oldWidget.locked && widget.locked) {
      _startLock();
      return;
    }

    if (oldWidget.locked && !widget.locked && widget.lockLayerVisible) {
      if (oldWidget.fingerprintBlack || widget.fingerprintBlack) {
        _controller
          ..stop()
          ..value = 1.0;
        _scheduleUnlockCompletion();
      } else {
        _startUnlock();
      }
    }

    if (oldWidget.lockLayerVisible && !widget.lockLayerVisible) {
      _controller
        ..stop()
        ..value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lockLayer = widget.lockLayerVisible
        ? widget.lockLayerBuilder?.call(_controller) ??
              LockScreenLayer(
                unlockProgress: _controller,
                animateDesktopEntrance:
                    !_preparedLockFrame && !widget.animateLock,
              )
        : null;
    final stage = AnimatedBuilder(
      animation: _controller,
      child: lockLayer,
      builder: (context, child) {
        final rawProgress = _controller.value;
        final progress = widget.lockLayerVisible ? rawProgress : 1.0;
        return _UnlockVerticalStack(
          mobile: widget.mobile,
          progress: progress,
          backdrop: widget.backdrop,
          scene: widget.scene,
          chrome: widget.chrome,
          lockLayer: child,
          overLock: widget.overLock,
        );
      },
    );
    return stage;
  }

  void _startLock() {
    _preparedLockFrame = false;
    if (!widget.animateLock || MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0.0;
      return;
    }
    if (_controller.value <= 0.0) {
      return;
    }
    MotionTelemetry.observe(
      _controller,
      _controller.reverse(),
      'session_lock',
      target: 0.0,
    );
  }

  void _prepareLockFrame() {
    final token = widget.lockFrameToken;
    if (token == 0 || !widget.locked || !widget.lockLayerVisible) return;
    _preparedLockFrame = true;
    _controller
      ..stop()
      ..value = 0.0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          widget.locked &&
          widget.lockLayerVisible &&
          widget.lockFrameToken == token &&
          _controller.value == 0.0) {
        widget.onLockFrameLaidOut?.call(token);
      }
    });
  }

  void _startUnlock() {
    if (_controller.value >= 1.0) {
      _scheduleUnlockCompletion();
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 1.0;
      _scheduleUnlockCompletion();
      return;
    }
    final transition = MotionTelemetry.observe(
      _controller,
      _controller.forward(),
      'session_unlock',
      target: 1.0,
    );
    transition.whenCompleteOrCancel(_completeUnlockIfSettled);
  }

  void _completeUnlockIfSettled() {
    if (!mounted || widget.locked || !widget.lockLayerVisible) {
      return;
    }
    if (_controller.value >= 1.0) {
      widget.onUnlockComplete();
    }
  }

  void _scheduleUnlockCompletion() {
    if (_unlockCompletionScheduled) {
      return;
    }
    _unlockCompletionScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _unlockCompletionScheduled = false;
      _completeUnlockIfSettled();
    });
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _scheduleUnlockCompletion();
    }
  }
}

class _UnlockVerticalStack extends StatelessWidget {
  const _UnlockVerticalStack({
    required this.mobile,
    required this.progress,
    required this.backdrop,
    required this.scene,
    required this.chrome,
    required this.lockLayer,
    required this.overLock,
  });

  final bool mobile;
  final double progress;
  final Widget backdrop;
  final Widget scene;
  final Widget chrome;
  final Widget? lockLayer;
  final Widget? overLock;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final raw = unit(progress);
        final currentLockLayer = lockLayer;
        if (mobile) {
          // Android KeyguardUnlockAnimationController: surface behind rises
          // from 0.95 scale and 5% height offset (pivot 0.66 down) while the
          // lock screen fades out cleanly in place.
          final behindT = AndroidInterpolators.emphasizedDecelerate.transform(
            raw,
          );
          final scale = 0.95 + 0.05 * behindT;
          final dy = constraints.biggest.height * 0.05 * (1.0 - behindT);
          final lockOpacity = currentLockLayer == null
              ? 0.0
              : (1.0 - (raw / 0.6).clamp(0.0, 1.0));
          return ClipRect(
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                IgnorePointer(
                  ignoring: currentLockLayer != null,
                  child: Offstage(
                    offstage: currentLockLayer != null && raw <= 0,
                    child: Transform.translate(
                      key: const ValueKey<String>('unlock-desktop-stage'),
                      offset: Offset(0, dy),
                      child: Transform.scale(
                        scale: scale,
                        alignment: const Alignment(0.0, 0.32),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (currentLockLayer != null) backdrop,
                            scene,
                            chrome,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (currentLockLayer != null)
                  Opacity(
                    key: const ValueKey<String>('unlock-lock-stage'),
                    opacity: lockOpacity,
                    child: currentLockLayer,
                  ),
                if (currentLockLayer != null && overLock != null) overLock!,
                // Android's alternate bouncer has its own window over the
                // lock screen and the shade (AlternateBouncerViewBinder).
                if (currentLockLayer != null) const AlternateBouncerOverlay(),
              ],
            ),
          );
        }
        final slide = Motion.sessionTransitionCurve.transform(raw);
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              OutputRelativeTranslation(
                key: const ValueKey<String>('unlock-desktop-stage'),
                offsetFactor: Offset(0, 1 - slide),
                fallbackSize: constraints.biggest,
                child: IgnorePointer(
                  ignoring: currentLockLayer != null,
                  // At rest behind the lock the stage is a full output below
                  // the screen. Keep its state and layout, but do not paint
                  // the wallpaper, scene and chrome nobody can see.
                  child: Offstage(
                    offstage: currentLockLayer != null && slide <= 0,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (currentLockLayer != null) backdrop,
                        scene,
                        chrome,
                      ],
                    ),
                  ),
                ),
              ),
              if (currentLockLayer != null)
                OutputRelativeTranslation(
                  key: const ValueKey<String>('unlock-lock-stage'),
                  offsetFactor: Offset(0, -slide),
                  fallbackSize: constraints.biggest,
                  child: currentLockLayer,
                ),
              if (currentLockLayer != null && overLock != null) overLock!,
            ],
          ),
        );
      },
    );
  }
}

/// EvolutionX / Android 16 AuthRipple: luminous radial wave expanding from the
/// under-display fingerprint sensor when unlocking with a fingerprint.
class FingerprintUnlockRipple extends ConsumerStatefulWidget {
  const FingerprintUnlockRipple({super.key});

  @override
  ConsumerState<FingerprintUnlockRipple> createState() =>
      _FingerprintUnlockRippleState();
}

class _FingerprintUnlockRippleState
    extends ConsumerState<FingerprintUnlockRipple>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ripple = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );
  Offset _originFraction = const Offset(0.5, 0.753);
  String _style = 'ripple';

  @override
  void dispose() {
    _ripple.dispose();
    super.dispose();
  }

  void _trigger(Rect? sensor) {
    if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
    final lockScreen = ref.read(shellSettingsProvider).lockScreen;
    if (!lockScreen.fingerprintRipple) return;
    if (lockScreen.udfpsAnimation == 'none') return;
    _style = lockScreen.udfpsAnimation;
    _originFraction = sensor?.center ?? const Offset(0.5, 0.753);
    _ripple.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthenticationState>(authenticationProvider, (previous, next) {
      if ((previous?.locked ?? false) &&
          !next.locked &&
          next.unlockedByFingerprint) {
        _trigger(next.fingerprintSensor ?? previous?.fingerprintSensor);
      }
    });
    final scheme = phoneSchemeOf(context);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ripple,
        builder: (context, _) {
          if (!_ripple.isAnimating) return const SizedBox.shrink();
          return CustomPaint(
            painter: _AuthRipplePainter(
              progress: Curves.easeOutCubic.transform(_ripple.value),
              originFraction: _originFraction,
              color: scheme.primaryContainer,
              accent: scheme.primary,
              style: _style,
            ),
          );
        },
      ),
    );
  }
}

class _AuthRipplePainter extends CustomPainter {
  const _AuthRipplePainter({
    required this.progress,
    required this.originFraction,
    required this.color,
    required this.accent,
    required this.style,
  });

  final double progress;
  final Offset originFraction;
  final Color color;
  final Color accent;
  final String style;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;
    final origin = Offset(
      originFraction.dx * size.width,
      originFraction.dy * size.height,
    );
    final dx = math.max(origin.dx, size.width - origin.dx);
    final dy = math.max(origin.dy, size.height - origin.dy);
    final maxRadius = math.sqrt(dx * dx + dy * dy) * 1.15;
    final fade = (1.0 - progress) * (1.0 - progress * 0.45);
    if (fade <= 0.001) return;

    switch (style) {
      case 'pulse':
        final baseR = size.width * 0.12;
        final outerR = baseR + size.width * 0.58 * progress;
        final innerR = baseR + size.width * 0.36 * progress;
        canvas.drawCircle(
          origin,
          outerR,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6.0 * (1.0 - progress * 0.6)
            ..color = accent.withValues(alpha: 0.78 * fade),
        );
        canvas.drawCircle(
          origin,
          innerR,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5 * (1.0 - progress * 0.5)
            ..color = color.withValues(alpha: 0.65 * fade),
        );
        final bloom = ui.Gradient.radial(
          origin,
          outerR,
          [
            accent.withValues(alpha: 0.40 * fade),
            color.withValues(alpha: 0.16 * fade),
            accent.withValues(alpha: 0.0),
          ],
          [0.0, 0.55, 1.0],
        );
        canvas.drawCircle(origin, outerR, Paint()..shader = bloom);
      case 'orbit':
        final r1 = size.width * (0.11 + 0.44 * progress);
        final r2 = size.width * (0.09 + 0.28 * progress);
        final sweep = math.pi * 0.55 * (1.0 - progress * 0.3);
        final spin = progress * math.pi * 1.6;
        final arcPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 5.0 * (1.0 - progress * 0.55)
          ..color = accent.withValues(alpha: 0.85 * fade);
        for (int i = 0; i < 3; i++) {
          final start = spin + i * (2.0 * math.pi / 3.0);
          canvas.drawArc(
            Rect.fromCircle(center: origin, radius: r1),
            start,
            sweep,
            false,
            arcPaint,
          );
        }
        final innerPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 3.0 * (1.0 - progress * 0.5)
          ..color = color.withValues(alpha: 0.70 * fade);
        for (int i = 0; i < 2; i++) {
          final start = -spin * 1.25 + i * math.pi;
          canvas.drawArc(
            Rect.fromCircle(center: origin, radius: r2),
            start,
            sweep * 0.85,
            false,
            innerPaint,
          );
        }
      case 'glow':
        final r = size.width * (0.20 + 0.65 * progress);
        final shader = ui.Gradient.radial(
          origin,
          r,
          [
            color.withValues(alpha: 0.72 * fade),
            accent.withValues(alpha: 0.42 * fade),
            accent.withValues(alpha: 0.0),
          ],
          [0.0, 0.45, 1.0],
        );
        canvas.drawCircle(origin, r, Paint()..shader = shader);
      case 'ripple':
      default:
        final radius = maxRadius * progress;
        if (radius <= 1.0) return;
        // Luminous expanding ring band (Android AuthRippleView).
        final innerStop = (1.0 - 0.38 * (1.0 - progress * 0.35)).clamp(
          0.0,
          0.92,
        );
        final midStop = (innerStop + (1.0 - innerStop) * 0.55).clamp(0.0, 0.98);
        final shader = ui.Gradient.radial(
          origin,
          radius,
          [
            color.withValues(alpha: 0.0),
            color.withValues(alpha: 0.50 * fade),
            accent.withValues(alpha: 0.68 * fade),
            accent.withValues(alpha: 0.0),
          ],
          [0.0, innerStop, midStop, 1.0],
        );
        canvas.drawCircle(origin, radius, Paint()..shader = shader);
    }
  }

  @override
  bool shouldRepaint(covariant _AuthRipplePainter old) =>
      old.progress != progress ||
      old.originFraction != originFraction ||
      old.color != color ||
      old.accent != accent ||
      old.style != style;
}
