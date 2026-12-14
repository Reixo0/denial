import '../models/larks_window.dart';
import 'shell_window_index.dart';

/// The shared native window snapshot, focus, and authoritative lock state.
/// Root plugins own their gestures, overlays, and presentation transitions.
class ShellState {
  factory ShellState({
    required List<LarksWindow> windows,
    List<LarksWindow> layerSurfaces = const [],
    required int windowSnapshotSequence,
    required bool locked,
    int? foregroundObjectId,
    int activationRevision = 0,
  }) => ShellState._(
    windowIndex: ShellWindowIndex(windows),
    layerSurfaces: List.unmodifiable(layerSurfaces),
    windowSnapshotSequence: windowSnapshotSequence,
    locked: locked,
    foregroundObjectId: foregroundObjectId,
    activationRevision: activationRevision,
  );

  const ShellState._({
    required this._windowIndex,
    required this.layerSurfaces,
    required this.windowSnapshotSequence,
    required this.locked,
    required this.foregroundObjectId,
    required this.activationRevision,
  });

  factory ShellState.initial({bool locked = false}) =>
      ShellState(windows: const [], windowSnapshotSequence: 0, locked: locked);

  final ShellWindowIndex _windowIndex;
  List<LarksWindow> get windows => _windowIndex.windows;
  List<LarksWindow> get openAppWindows => _windowIndex.apps;
  Map<int, LarksWindow> get openAppWindowsByObjectId =>
      _windowIndex.appsByObjectId;
  List<LarksWindow> get positionedPopupSurfaces =>
      _windowIndex.positionedPopupSurfaces;

  /// The open apps that are tasks of their own, without their dialogs.
  List<LarksWindow> get taskWindows => _windowIndex.tasks;
  Map<int, LarksWindow> get taskWindowsByObjectId =>
      _windowIndex.tasksByObjectId;

  /// The task a window belongs to: its app if it is a dialog, else itself.
  int? taskRootOf(int? objectId) =>
      objectId == null ? null : _windowIndex.dialogRoots[objectId] ?? objectId;

  /// A task's dialogs, bottom to top.
  /// The same list for one snapshot, so selectors can compare it.
  List<LarksWindow> dialogsOf(int taskObjectId) =>
      _windowIndex.dialogsByRoot[taskObjectId] ?? const <LarksWindow>[];

  final List<LarksWindow> layerSurfaces;
  final int windowSnapshotSequence;
  final bool locked;
  final int? foregroundObjectId;

  /// Changes for each native activation, including repeated focus on one window.
  final int activationRevision;

  ShellState copyWith({
    List<LarksWindow>? windows,
    List<LarksWindow>? layerSurfaces,
    int? windowSnapshotSequence,
    bool? locked,
    int? foregroundObjectId,
    bool clearForegroundObjectId = false,
    int? activationRevision,
  }) => ShellState._(
    windowIndex: windows == null || identical(windows, this.windows)
        ? _windowIndex
        : ShellWindowIndex(windows),
    layerSurfaces:
        layerSurfaces == null || identical(layerSurfaces, this.layerSurfaces)
        ? this.layerSurfaces
        : List.unmodifiable(layerSurfaces),
    windowSnapshotSequence:
        windowSnapshotSequence ?? this.windowSnapshotSequence,
    locked: locked ?? this.locked,
    foregroundObjectId: clearForegroundObjectId
        ? null
        : foregroundObjectId ?? this.foregroundObjectId,
    activationRevision: activationRevision ?? this.activationRevision,
  );

  LarksWindow? get foregroundWindow {
    final window = windowByObjectId(foregroundObjectId);
    return window != null && window.isUserApp ? window : null;
  }

  LarksWindow? get primaryWindow => foregroundWindow;
  LarksWindow? get inputWindow => locked ? null : foregroundWindow;
  int get openAppWindowCount => openAppWindows.length;

  /// Looks up a neighbor without rebuilding the shared snapshot index.
  LarksWindow? adjacentAppWindow(int? objectId, int direction) {
    if (direction == 0 || openAppWindows.length < 2) return null;
    final currentIndex =
        _windowIndex.appIndex(objectId) ?? openAppWindows.length - 1;
    final targetIndex = currentIndex + direction.sign;
    return targetIndex >= 0 && targetIndex < openAppWindows.length
        ? openAppWindows[targetIndex]
        : null;
  }

  LarksWindow? windowByObjectId(int? objectId) =>
      objectId == null ? null : _windowIndex.byObjectId(objectId);

  LarksWindow? windowByWindowId(int windowId) =>
      _windowIndex.byWindowId(windowId);
}
