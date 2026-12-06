import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:denial_flutter_sdk/state.dart';
import 'package:denial_flutter_sdk/system_services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Airplane mode, as Android's (ConnectivityService.setAirplaneMode with
/// BluetoothAirplaneModeListener and Wi-Fi's apm state): the modem's radio
/// goes off, and so do Wi-Fi and Bluetooth, except
/// - Bluetooth while a media device (headset, earbuds, speaker, hearing aid)
///   is connected;
/// - a radio the user turned back on during the last airplane mode (Android
///   14's apm_wifi_enabled / apm_bt_enabled), until they turn it off in one.
/// Turning it off brings back what it turned off. dmail keeps the modem's
/// switch across restarts; the rest is in
/// `$XDG_STATE_HOME/denial/airplane.json`.
class AirplaneModeState {
  const AirplaneModeState({
    this.on = false,
    this.available = false,
    this.changing = false,
  });

  final bool on;

  /// A modem service answers.
  final bool available;
  final bool changing;

  @override
  bool operator ==(Object other) =>
      other is AirplaneModeState &&
      other.on == on &&
      other.available == available &&
      other.changing == changing;

  @override
  int get hashCode => Object.hash(on, available, changing);
}

final airplaneModeProvider =
    NotifierProvider<AirplaneModeController, AirplaneModeState>(
      AirplaneModeController.new,
    );

class AirplaneModeController extends Notifier<AirplaneModeState> {
  bool _changing = false;

  @override
  AirplaneModeState build() {
    final mobile = ref.watch(mobileNetworkProvider).value;
    return AirplaneModeState(
      on: mobile?.airplane ?? false,
      available: mobile != null && mobile.managerAvailable,
      changing: _changing,
    );
  }

  Future<void> toggle() => setOn(!state.on);

  Future<void> setOn(bool on) async {
    if (_changing || !state.available || state.on == on) return;
    _setChanging(true);
    try {
      final network = ref.read(networkConnectivityProvider.notifier);
      final bluetooth = ref.read(bluetoothProvider.notifier);
      final memory = await _load();
      final keep = _flags(memory['keep']);
      if (on) {
        final wifiOn = ref
            .read(networkConnectivityProvider)
            .snapshot
            .wirelessEnabled;
        final bt = ref.read(bluetoothProvider);
        final media = bt.devices.any(
          (d) => d.connected && d.icon.startsWith('audio-'),
        );
        final turnOff = <String, bool>{
          'wifi': wifiOn && !(keep['wifi'] ?? false),
          'bluetooth': bt.powered && !media && !(keep['bluetooth'] ?? false),
        };
        // Refused during a call: nothing else changes then.
        await ref.read(mobileNetworkServiceProvider).setAirplane(true);
        await _save({
          'keep': keep,
          'restore': turnOff,
          'left': {
            'wifi': wifiOn && !turnOff['wifi']!,
            'bluetooth': bt.powered && !turnOff['bluetooth']!,
          },
        });
        if (turnOff['wifi']!) await network.setWirelessEnabled(false);
        if (turnOff['bluetooth']!) await bluetooth.setPowered(false);
      } else {
        await ref.read(mobileNetworkServiceProvider).setAirplane(false);
        final restore = _flags(memory['restore']);
        final left = _flags(memory['left']);
        // A radio switched during airplane mode is remembered for the next.
        final now = <String, bool>{
          'wifi': ref
              .read(networkConnectivityProvider)
              .snapshot
              .wirelessEnabled,
          'bluetooth': ref.read(bluetoothProvider).powered,
        };
        for (final radio in now.keys) {
          if (left.containsKey(radio) && now[radio] != left[radio]) {
            keep[radio] = now[radio]!;
          }
        }
        if ((restore['wifi'] ?? false) && !now['wifi']!) {
          await network.setWirelessEnabled(true);
        }
        if ((restore['bluetooth'] ?? false) && !now['bluetooth']!) {
          await bluetooth.setPowered(true);
        }
        await _save({'keep': keep});
      }
    } on Object {
      // The modem refused (a call is on) or went away: the tile shows the
      // state dmail reports.
    } finally {
      _setChanging(false);
    }
  }

  void _setChanging(bool changing) {
    _changing = changing;
    state = AirplaneModeState(
      on: state.on,
      available: state.available,
      changing: changing,
    );
  }

  static File _file() {
    final env = Platform.environment;
    final base = env['XDG_STATE_HOME'] ?? '${env['HOME']}/.local/state';
    return File('$base/denial/airplane.json');
  }

  static Map<String, bool> _flags(Object? value) => {
    if (value is Map)
      for (final MapEntry(:key, :value) in value.entries)
        if (key is String && value is bool) key: value,
  };

  static Future<Map<String, Object?>> _load() async {
    try {
      final decoded = jsonDecode(await _file().readAsString());
      return decoded is Map<String, Object?> ? decoded : const {};
    } on Object {
      return const {};
    }
  }

  static Future<void> _save(Map<String, Object?> memory) async {
    try {
      final file = _file();
      await file.parent.create(recursive: true);
      await file.writeAsString(jsonEncode(memory), flush: true);
    } on FileSystemException {
      // Not remembered: airplane mode off leaves Wi-Fi and Bluetooth off.
    }
  }
}
