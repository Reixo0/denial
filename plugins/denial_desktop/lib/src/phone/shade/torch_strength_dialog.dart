import 'package:flutter/material.dart' show ColorScheme;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/localization.dart';
import 'package:denial_flutter_sdk/system_services.dart' show Haptic;

import '../../core/state/flashlight.dart';
import '../theme/phone_scheme.dart';
import 'quick_settings_dialogs.dart' show QsDialogClose;

// EvolutionX's flashlight strength dialog (Evolution-X frameworks_base:
// qs/tiles/dialog/FlashlightDialogDelegate, opened by a long press on the
// flashlight tile when the torch has levels) in SystemUIDialog's layout
// (alert_dialog_systemui): "Flashlight Strength" centred, a Material 3
// slider from 1 to the top level (ticks only up to ten levels, the value as
// a percent while dragging, a low tick per level scaled 0.12..1 by the
// level), "Turn on"/"Turn off" bordered at the start (the dialog stays) and
// Done filled at the end.

/// The dialog's card, for [showQuickSettingsDialog].
class TorchStrengthDialog extends ConsumerStatefulWidget {
  const TorchStrengthDialog({super.key, required this.close});

  final QsDialogClose close;

  @override
  ConsumerState<TorchStrengthDialog> createState() =>
      _TorchStrengthDialogState();
}

class _TorchStrengthDialogState extends ConsumerState<TorchStrengthDialog> {
  /// The level under the finger, until the controller reports it.
  int? _held;
  int _lastLevel = -1;

  void _changed(int level) {
    if (level != _lastLevel) {
      _lastLevel = level;
      // vibrateForLevel: PRIMITIVE_LOW_TICK at 0.12..1 by the level.
      const max = FlashlightController.maxLevel;
      final t = ((level - 1) / (max - 1)).clamp(0.0, 1.0);
      Haptic.tick.play(scale: 0.12 + 0.88 * t);
    }
    setState(() => _held = level);
    ref.read(flashlightProvider.notifier).setLevel(level);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = phoneSchemeOf(context);
    final l10n = context.l10n;
    final torch = ref.watch(flashlightProvider);
    const max = FlashlightController.maxLevel;
    final level = _held ?? torch.level;
    return Padding(
      // dialog_top_padding 24, dialog_bottom_padding 18, sides 24.
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // TextAppearance.Dialog.Title: 24 sp on 32, centred.
          Text(
            l10n.flashlightStrengthTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              height: 32 / 24,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          // customPanel: at least 48 dp.
          SizedBox(
            height: 48,
            child: M3LevelSlider(
              value: level,
              min: 1,
              max: max,
              scheme: scheme,
              label: (value) => '${(value / max * 100).round().clamp(0, 100)}%',
              onChanged: _changed,
              onEnd: () => setState(() => _held = null),
            ),
          ),
          Row(
            children: <Widget>[
              _DialogButton(
                label: torch.on
                    ? l10n.flashlightStrengthTurnOff
                    : l10n.flashlightStrengthTurnOn,
                filled: false,
                scheme: scheme,
                onTap: () =>
                    ref.read(flashlightProvider.notifier).setOn(!torch.on),
              ),
              const Spacer(),
              _DialogButton(
                label: l10n.quickSettingsDone,
                filled: true,
                scheme: scheme,
                onTap: widget.close.call,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Widget.Dialog.Button (filled primary) and its BorderButton (1 dp
/// primary edge, onSurface text): 36 dp inside a 48 dp touch, 16 dp sides.
class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.filled,
    required this.scheme,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: filled ? scheme.primary : null,
            border: filled ? null : Border.all(color: scheme.primary),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w500,
                  color: filled ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Material Components' Widget.Material3.Slider with whole steps: a 16 dp
/// track (primary up to the value, secondaryContainer after), a 4 x 44 dp
/// handle with 6 dp gaps, 2 dp inside corners, a 4 dp stop dot at the end,
/// and the value in a label over the handle while it is dragged.
class M3LevelSlider extends StatefulWidget {
  const M3LevelSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.scheme,
    required this.label,
    required this.onChanged,
    required this.onEnd,
  });

  final int value;
  final int min;
  final int max;
  final ColorScheme scheme;
  final String Function(int value) label;
  final ValueChanged<int> onChanged;
  final VoidCallback onEnd;

  @override
  State<M3LevelSlider> createState() => _M3LevelSliderState();
}

class _M3LevelSliderState extends State<M3LevelSlider> {
  bool _dragging = false;

  /// Half the handle: the value's ends keep it inside.
  static const double _inset = 2;

  int _valueAt(double x, double width) {
    final span = (width - 2 * _inset).clamp(1.0, double.infinity);
    final t = ((x - _inset) / span).clamp(0.0, 1.0);
    return (widget.min + t * (widget.max - widget.min)).round();
  }

  void _move(double x, double width) {
    final value = _valueAt(x, width);
    if (value != widget.value) widget.onChanged(value);
  }

  void _end() {
    if (_dragging) setState(() => _dragging = false);
    widget.onEnd();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = widget.scheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final span = widget.max - widget.min;
        final t = span <= 0 ? 0.0 : (widget.value - widget.min) / span;
        final x = _inset + t * (width - 2 * _inset);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (details) {
            setState(() => _dragging = true);
            _move(details.localPosition.dx, width);
          },
          onHorizontalDragUpdate: (details) =>
              _move(details.localPosition.dx, width),
          onHorizontalDragEnd: (_) => _end(),
          onHorizontalDragCancel: _end,
          onTapDown: (details) {
            setState(() => _dragging = true);
            _move(details.localPosition.dx, width);
          },
          onTapUp: (_) => _end(),
          onTapCancel: _end,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned.fill(
                child: CustomPaint(
                  painter: _M3SliderPainter(
                    x: x,
                    active: scheme.primary,
                    inactive: scheme.secondaryContainer,
                    handle: scheme.primary,
                    stop: scheme.primary,
                  ),
                ),
              ),
              // The value label (floating, over the handle).
              if (_dragging)
                Positioned(
                  left: x - 40,
                  width: 80,
                  bottom: 48 - 2 + 4,
                  child: Center(
                    child: Container(
                      height: 44,
                      constraints: const BoxConstraints(minWidth: 48),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.inverseSurface,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Text(
                        widget.label(widget.value),
                        style: TextStyle(
                          fontSize: 14,
                          height: 20 / 14,
                          fontWeight: FontWeight.w500,
                          color: scheme.onInverseSurface,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _M3SliderPainter extends CustomPainter {
  _M3SliderPainter({
    required this.x,
    required this.active,
    required this.inactive,
    required this.handle,
    required this.stop,
  });

  final double x;
  final Color active;
  final Color inactive;
  final Color handle;
  final Color stop;

  static const double _track = 16;
  static const double _gap = 6;
  static const double _handleWidth = 4;
  static const double _handleHeight = 44;
  static const double _inner = 2;
  static const double _stop = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final top = cy - _track / 2;
    const outer = Radius.circular(_track / 2);
    const inner = Radius.circular(_inner);
    final activeEnd = x - _handleWidth / 2 - _gap;
    if (activeEnd > 0) {
      canvas.drawRRect(
        RRect.fromLTRBAndCorners(
          0,
          top,
          activeEnd,
          top + _track,
          topLeft: outer,
          bottomLeft: outer,
          topRight: inner,
          bottomRight: inner,
        ),
        Paint()..color = active,
      );
    }
    final inactiveStart = x + _handleWidth / 2 + _gap;
    if (inactiveStart < size.width) {
      canvas.drawRRect(
        RRect.fromLTRBAndCorners(
          inactiveStart,
          top,
          size.width,
          top + _track,
          topLeft: inner,
          bottomLeft: inner,
          topRight: outer,
          bottomRight: outer,
        ),
        Paint()..color = inactive,
      );
      // trackStopIndicatorSize: a dot at the end of the track.
      final stopX = size.width - _track / 2;
      if (stopX - _stop / 2 > inactiveStart) {
        canvas.drawCircle(Offset(stopX, cy), _stop / 2, Paint()..color = stop);
      }
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x, cy),
          width: _handleWidth,
          height: _handleHeight,
        ),
        const Radius.circular(_handleWidth / 2),
      ),
      Paint()..color = handle,
    );
  }

  @override
  bool shouldRepaint(_M3SliderPainter old) =>
      old.x != x ||
      old.active != active ||
      old.inactive != inactive ||
      old.handle != handle ||
      old.stop != stop;
}
