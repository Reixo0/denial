import 'dart:async';

import 'package:dbus/dbus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The ambient light sensor of LarksPhone's sensor daemon (steinerd,
/// org.steinerd on the system bus), for adaptive brightness: claimed only
/// while it is wanted, as Android listens only while the screen is on.
class AmbientLightService {
  AmbientLightService({DBusClient? client}) : _given = client;

  static const String _name = 'org.steinerd';
  static const String _interface = 'org.steinerd.Sensors1';
  static const String _sensor = 'light';
  static const Duration _timeout = Duration(seconds: 3);

  final DBusClient? _given;
  DBusClient? _client;
  DBusRemoteObject? _object;
  StreamSubscription<DBusPropertiesChangedSignal>? _changes;
  bool _claimed = false;

  DBusRemoteObject _remote() => _object ??= DBusRemoteObject(
    _client ??= _given ?? DBusClient.system(),
    name: _name,
    path: DBusObjectPath('/org/steinerd'),
  );

  /// Whether the phone has the sensor; false when steinerd does not answer.
  Future<bool> available() async {
    try {
      final has = await _remote()
          .getProperty(_interface, 'HasLight', signature: DBusSignature('b'))
          .timeout(_timeout);
      return has.asBoolean();
    } on Object {
      return false;
    }
  }

  /// Starts the sensor; [onLux] gets each reading in lux, the current one
  /// first. False if it could not start.
  Future<bool> start(void Function(double lux) onLux) async {
    if (_claimed) return true;
    try {
      final object = _remote();
      await _changes?.cancel();
      _changes = object.propertiesChanged.listen((signal) {
        if (signal.propertiesInterface != _interface) return;
        final light = signal.changedProperties['Light'];
        if (light is DBusDouble) onLux(light.value);
      });
      await object
          .callMethod(_interface, 'Claim', <DBusValue>[
            const DBusString(_sensor),
          ], replySignature: DBusSignature(''))
          .timeout(_timeout);
      _claimed = true;
      final now = await object
          .getProperty(_interface, 'Light', signature: DBusSignature('d'))
          .timeout(_timeout);
      onLux(now.asDouble());
      return true;
    } on Object {
      await stop();
      return false;
    }
  }

  Future<void> stop() async {
    await _changes?.cancel();
    _changes = null;
    if (!_claimed) return;
    _claimed = false;
    try {
      await _object
          ?.callMethod(_interface, 'Release', <DBusValue>[
            const DBusString(_sensor),
          ], replySignature: DBusSignature(''))
          .timeout(_timeout);
    } on Object {
      // The daemon drops a claim when its holder leaves the bus anyway.
    }
  }

  Future<void> dispose() async {
    await stop();
    if (_given == null) await _client?.close();
    _client = null;
    _object = null;
  }
}

final ambientLightServiceProvider = Provider<AmbientLightService>((ref) {
  final service = AmbientLightService();
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});
