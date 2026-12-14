import 'dart:async';

import 'package:dbus/dbus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Android's NFC adapter, which LarksDroid publishes as `org.larksdroid.Nfc`
/// while it runs (the NFC stack lives in Android): the Quick Settings NFC
/// tile's state, -1 unavailable, 0 off, 1 on, and its switch.
class AndroidNfcService {
  AndroidNfcService({DBusClient? client})
    : _client = client ?? DBusClient.session();

  static const String _name = 'org.larksdroid.Nfc';
  static const Duration _timeout = Duration(seconds: 3);

  final DBusClient _client;
  late final DBusRemoteObject _object = DBusRemoteObject(
    _client,
    name: _name,
    path: DBusObjectPath('/org/larksdroid/Nfc'),
  );
  final StreamController<int> _changes = StreamController<int>.broadcast();
  StreamSubscription<DBusNameOwnerChangedEvent>? _owner;
  StreamSubscription<DBusPropertiesChangedSignal>? _properties;
  int _current = -1;
  bool _disposed = false;
  int _reads = 0;

  int get current => _current;
  Stream<int> get changes => _changes.stream;

  static int _parse(DBusValue? value) =>
      value is DBusInt32 ? value.value.clamp(-1, 1) : -1;

  Future<void> start() async {
    if (_owner != null || _disposed) return;
    _owner = _client.nameOwnerChanged
        .where((event) => event.name == _name)
        .listen((event) {
          if (event.newOwner == null) {
            _reads++;
            _set(-1);
          } else {
            unawaited(_read());
          }
        });
    _properties = _object.propertiesChanged.listen((signal) {
      if (signal.propertiesInterface != _name) return;
      final state = signal.changedProperties['State'];
      if (state != null) {
        _reads++;
        _set(_parse(state));
      }
    });
    await _read();
  }

  Future<void> setEnabled(bool on) async {
    try {
      await _object
          .callMethod(_name, 'SetEnabled', <DBusValue>[
            DBusBoolean(on),
          ], replySignature: DBusSignature(''))
          .timeout(_timeout);
    } on Object {
      // LarksDroid does not run: the tile shows NFC unavailable.
    }
  }

  Future<void> _read() async {
    final read = ++_reads;
    try {
      final value = await _object.getProperty(_name, 'State').timeout(_timeout);
      if (read == _reads) _set(_parse(value));
    } on Object {
      if (read == _reads) _set(-1);
    }
  }

  void _set(int state) {
    if (_disposed || state == _current) return;
    _current = state;
    _changes.add(state);
  }

  Future<void> dispose() async {
    _disposed = true;
    await _owner?.cancel();
    await _properties?.cancel();
    await _changes.close();
    await _client.close();
  }
}

final androidNfcServiceProvider = Provider<AndroidNfcService>((ref) {
  final service = AndroidNfcService();
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});

/// NFC: -1 unavailable (no adapter, or LarksDroid not running), 0 off, 1 on.
final androidNfcProvider = StreamProvider<int>((ref) async* {
  final service = ref.watch(androidNfcServiceProvider);
  await service.start();
  yield service.current;
  yield* service.changes;
});
