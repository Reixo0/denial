import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/input.dart' show InputEdge;

/// Live predictive-back gesture state shared between [MobileBackGestureLayer]
/// and the phone window/wallpaper layers.
@immutable
class PredictiveBackState {
  const PredictiveBackState({
    this.active = false,
    this.progress = 0.0,
    this.edge = InputEdge.left,
    this.deltaY = 0.0,
  });

  static const idle = PredictiveBackState();

  /// Whether a predictive-back transform is currently visible (dragging or
  /// settling back to rest).
  final bool active;

  /// Decelerated progress from 0 (rest) to 1 (full back stretch).
  final double progress;

  /// Which edge the swipe started from.
  final InputEdge edge;

  /// Vertical finger displacement from gesture origin in logical pixels.
  final double deltaY;
}

/// Drives 144 Hz predictive-back transforms without triggering Riverpod widget
/// rebuilds on every pointer frame.
final predictiveBackProvider = Provider<ValueNotifier<PredictiveBackState>>((
  ref,
) {
  final notifier = ValueNotifier<PredictiveBackState>(PredictiveBackState.idle);
  ref.onDispose(notifier.dispose);
  return notifier;
});
