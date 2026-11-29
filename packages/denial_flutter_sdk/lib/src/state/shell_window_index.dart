import 'dart:collection';

import '../models/denial_window.dart';

/// Owns one window snapshot and the lookups shared by event dispatch and UI.
/// Gesture, focus and panel updates retain this index until windows change.
final class ShellWindowIndex {
  factory ShellWindowIndex(Iterable<DenialWindow> source) {
    final windows = List<DenialWindow>.unmodifiable(source);
    final byObjectId = <int, DenialWindow>{};
    final byWindowId = <int, DenialWindow>{};
    final apps = <DenialWindow>[];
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
      List<DenialWindow>.unmodifiable(apps),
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

  final List<DenialWindow> windows;
  final List<DenialWindow> apps;
  // Desktop-only projections are computed on first use, then retained across
  // gesture and placement updates that keep the same native window snapshot.
  late final Map<int, DenialWindow> appsByObjectId = UnmodifiableMapView({
    for (final window in apps) window.objectId: window,
  });
  late final List<DenialWindow> positionedPopupSurfaces = List.unmodifiable(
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
  late final Map<int, List<DenialWindow>> dialogsByRoot = () {
    final byRoot = <int, List<DenialWindow>>{};
    for (final window in apps) {
      final root = dialogRoots[window.objectId];
      if (root != null) (byRoot[root] ??= <DenialWindow>[]).add(window);
    }
    return Map<int, List<DenialWindow>>.unmodifiable({
      for (final MapEntry(:key, :value) in byRoot.entries)
        key: List<DenialWindow>.unmodifiable(value),
    });
  }();

  /// The apps that are tasks of their own: every app but the dialogs.
  late final List<DenialWindow> tasks = dialogRoots.isEmpty
      ? apps
      : List.unmodifiable(
          apps.where((window) => !dialogRoots.containsKey(window.objectId)),
        );
  late final Map<int, DenialWindow> tasksByObjectId = dialogRoots.isEmpty
      ? appsByObjectId
      : UnmodifiableMapView({
          for (final window in tasks) window.objectId: window,
        });

  // These maps are created internally and never exposed or mutated.
  final Map<int, DenialWindow> _byObjectId;
  final Map<int, DenialWindow> _byWindowId;
  final Map<int, int> _appIndices;

  DenialWindow? byObjectId(int? objectId) => _byObjectId[objectId];

  DenialWindow? byWindowId(int windowId) => _byWindowId[windowId];

  int? appIndex(int? objectId) => _appIndices[objectId];
}
