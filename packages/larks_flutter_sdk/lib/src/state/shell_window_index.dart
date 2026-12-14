import 'dart:collection';

import '../models/larks_window.dart';

/// Owns one window snapshot and the lookups shared by event dispatch and UI.
/// Gesture, focus and panel updates retain this index until windows change.
final class ShellWindowIndex {
  factory ShellWindowIndex(Iterable<LarksWindow> source) {
    final windows = List<LarksWindow>.unmodifiable(source);
    final byObjectId = <int, LarksWindow>{};
    final byWindowId = <int, LarksWindow>{};
    final apps = <LarksWindow>[];
    final appIndices = <int, int>{};
    for (final window in windows) {
      byObjectId[window.objectId] = window;
      // Preserve the first-match semantics of the previous native-ID scan.
      byWindowId.putIfAbsent(window.windowId, () => window);
      if (window.isUserApp) {
        appIndices[window.objectId] = apps.length;
        apps.add(window);
      }
    }
    return ShellWindowIndex._(
      windows,
      List<LarksWindow>.unmodifiable(apps),
      byObjectId,
      byWindowId,
      appIndices,
    );
  }

  ShellWindowIndex._(
    this.windows,
    this.apps,
    this._byObjectId,
    this._byWindowId,
    this._appIndices,
  );

  final List<LarksWindow> windows;
  final List<LarksWindow> apps;
  // Desktop-only projections are computed on first use, then retained across
  // gesture and placement updates that keep the same native window snapshot.
  late final Map<int, LarksWindow> appsByObjectId = UnmodifiableMapView({
    for (final window in apps) window.objectId: window,
  });
  late final List<LarksWindow> positionedPopupSurfaces = List.unmodifiable(
    windows.where((window) => window.isPopupSurface && window.geometry != null),
  );

  /// Each dialog's app: an app window whose transient parents lead to
  /// another app window maps to the last of them. A phone shows a dialog
  /// over its app, as one task, as Android does.
  late final Map<int, int> dialogRoots = () {
    final roots = <int, int>{};
    for (final window in apps) {
      var parentId = window.transientParentObjectId;
      int? root;
      // A malformed transient cycle must not loop: each step is one app.
      for (var step = 0; parentId != null && step < apps.length; step++) {
        final parent = _byObjectId[parentId];
        if (parent == null || !parent.isUserApp) break;
        root = parent.objectId;
        parentId = parent.transientParentObjectId;
      }
      if (root != null && root != window.objectId) {
        roots[window.objectId] = root;
      }
    }
    return Map<int, int>.unmodifiable(roots);
  }();

  /// Each task's dialogs, bottom to top, one list per snapshot.
  late final Map<int, List<LarksWindow>> dialogsByRoot = () {
    final byRoot = <int, List<LarksWindow>>{};
    for (final window in apps) {
      final root = dialogRoots[window.objectId];
      if (root != null) (byRoot[root] ??= <LarksWindow>[]).add(window);
    }
    return Map<int, List<LarksWindow>>.unmodifiable({
      for (final MapEntry(:key, :value) in byRoot.entries)
        key: List<LarksWindow>.unmodifiable(value),
    });
  }();

  /// The apps that are tasks of their own: every app but the dialogs.
  late final List<LarksWindow> tasks = dialogRoots.isEmpty
      ? apps
      : List.unmodifiable(
          apps.where((window) => !dialogRoots.containsKey(window.objectId)),
        );
  late final Map<int, LarksWindow> tasksByObjectId = dialogRoots.isEmpty
      ? appsByObjectId
      : UnmodifiableMapView({
          for (final window in tasks) window.objectId: window,
        });

  // These maps are created internally and never exposed or mutated.
  final Map<int, LarksWindow> _byObjectId;
  final Map<int, LarksWindow> _byWindowId;
  final Map<int, int> _appIndices;

  LarksWindow? byObjectId(int? objectId) => _byObjectId[objectId];

  LarksWindow? byWindowId(int windowId) => _byWindowId[windowId];

  int? appIndex(int? objectId) => _appIndices[objectId];
}
