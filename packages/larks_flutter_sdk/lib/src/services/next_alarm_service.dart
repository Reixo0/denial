import 'dart:async';

import 'package:dbus/dbus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Android's next alarm clock (AlarmManager.getNextAlarmClock), which
/// LarksDroid publishes as `org.larksdroid.NextAlarm` while it runs: what
/// SystemUI's status bar alarm icon shows.
class NextAlarmService {
  NextAlarmService({DBusClient? client})
    : _client = client ?? DBusClient.session();

  static const String _name = 'org.larksdroid.NextAlarm';
  static const Duration _timeout = Duration(seconds: 3);

  final DBusClient _client;
  late final DBusRemoteObject _object = DBusRemoteObject(
    _client,
    name: _name,
    path: DBusObjectPath('/org/larksdroid/NextAlarm'),
  );
  final StreamController<DateTime?> _changes =
      StreamController<DateTime?>.broadcast();
  StreamSubscription<DBusNameOwnerChangedEvent>? _owner;
  StreamSubscription<DBusPropertiesChangedSignal>? _properties;
  DateTime? _current;
  bool _disposed = false;
  int _reads = 0;

  /// When the next alarm rings, or null when none is set.
  DateTime? get current => _current;
  Stream<DateTime?> get changes => _changes.stream;

  static DateTime? _parse(DBusValue? value) =>
      value is DBusInt64 && value.value > 0
      ? DateTime.fromMillisecondsSinceEpoch(value.value)
      : null;

  Future<void> start() async {
    if (_owner != null || _disposed) return;
    _owner = _client.nameOwnerChanged
        .where((event) => event.name == _name)
        .listen((event) {
          if (event.newOwner == null) {
            _reads++;
            _set(null);
          } else {
            unawaited(_read());
          }
        });
    _properties = _object.propertiesChanged.listen((signal) {
      if (signal.propertiesInterface != _name) return;
      final at = signal.changedProperties['At'];
      if (at != null) {
        _reads++;
        _set(_parse(at));
      }
    });
    await _read();
  }

  Future<void> _read() async {
    final read = ++_reads;
    try {
      final value = await _object.getProperty(_name, 'At').timeout(_timeout);
      if (read == _reads) _set(_parse(value));
    } on Object {
      // LarksDroid does not run, or is older.
      if (read == _reads) _set(null);
    }
  }

  void _set(DateTime? at) {
    if (_disposed || at == _current) return;
    _current = at;
    _changes.add(at);
  }

  Future<void> dispose() async {
    _disposed = true;
    await _owner?.cancel();
    await _properties?.cancel();
    await _changes.close();
    await _client.close();
  }
}

final nextAlarmServiceProvider = Provider<NextAlarmService>((ref) {
  final service = NextAlarmService();
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});

/// The next alarm, or null when none is set or LarksDroid does not run.
final nextAlarmProvider = StreamProvider<DateTime?>((ref) async* {
  final service = ref.watch(nextAlarmServiceProvider);
  await service.start();
  yield service.current;
  yield* service.changes;
});
