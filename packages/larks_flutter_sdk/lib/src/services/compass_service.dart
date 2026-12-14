import 'dart:async';

import 'package:dbus/dbus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';

/// The compass of LarksPhone's sensor daemon (steinerd, org.steinerd on the
/// system bus), for the Quick Settings Compass tile: the sensor runs only
/// while the tile is on, as EvolutionX's CompassTile listens only while
/// active.
@immutable
class CompassState {
  const CompassState({
    this.available = false,
    this.active = false,
    this.heading,
  });

  final bool available;
  final bool active;

  /// Degrees clockwise from north; null until the first reading.
  final double? heading;

  CompassState copyWith({
    bool? available,
    bool? active,
    double? heading,
    bool clearHeading = false,
  }) => CompassState(
    available: available ?? this.available,
    active: active ?? this.active,
    heading: clearHeading ? null : heading ?? this.heading,
  );

  @override
  bool operator ==(Object other) =>
      other is CompassState &&
      other.available == available &&
      other.active == active &&
      other.heading == heading;

  @override
  int get hashCode => Object.hash(available, active, heading);
}

final compassProvider = NotifierProvider<CompassController, CompassState>(
  CompassController.new,
);

class CompassController extends Notifier<CompassState> {
  static const String _name = 'org.steinerd';
  static const String _interface = 'org.steinerd.Sensors1';
  static const String _sensor = 'compass';

  DBusClient? _client;
  DBusRemoteObject? _object;
  StreamSubscription<DBusPropertiesChangedSignal>? _changes;

  @override
  CompassState build() {
    ref.onDispose(() => unawaited(_close()));
    unawaited(_probe());
    return const CompassState();
  }

  DBusRemoteObject _remote() => _object ??= DBusRemoteObject(
    _client ??= DBusClient.system(),
    name: _name,
    path: DBusObjectPath('/org/steinerd'),
  );

  Future<void> _probe() async {
    try {
      final has = await _remote()
          .getProperty(_interface, 'HasCompass', signature: DBusSignature('b'))
          .timeout(const Duration(seconds: 3));
      state = state.copyWith(available: has.asBoolean());
    } on Object {
      state = state.copyWith(available: false);
    }
  }

  Future<void> toggle() => state.active ? stop() : start();

  Future<void> start() async {
    if (state.active || !state.available) return;
    state = state.copyWith(active: true, clearHeading: true);
    try {
      final object = _remote();
      _changes ??= object.propertiesChanged.listen((signal) {
        if (signal.propertiesInterface != _interface) return;
        final heading = signal.changedProperties['Heading'];
        if (heading is DBusDouble && state.active) {
          state = state.copyWith(heading: heading.value);
        }
      });
      await object
          .callMethod(_interface, 'Claim', <DBusValue>[
            const DBusString(_sensor),
          ], replySignature: DBusSignature(''))
          .timeout(const Duration(seconds: 3));
    } on Object {
      state = state.copyWith(active: false);
    }
  }

  Future<void> stop() async {
    if (!state.active) return;
    state = state.copyWith(active: false, clearHeading: true);
    await _changes?.cancel();
    _changes = null;
    try {
      await _object
          ?.callMethod(_interface, 'Release', <DBusValue>[
            const DBusString(_sensor),
          ], replySignature: DBusSignature(''))
          .timeout(const Duration(seconds: 3));
    } on Object {
      // The daemon drops a claim when its holder leaves the bus anyway.
    }
  }

  Future<void> _close() async {
    await _changes?.cancel();
    _changes = null;
    await _client?.close();
    _client = null;
    _object = null;
  }
}
