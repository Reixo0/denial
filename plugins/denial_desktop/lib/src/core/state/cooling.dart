import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The fan and the liquid cooling pump as Quick Settings tiles: each is
/// Auto (its thermal zone runs it) or Off (`pwm1_enable` 1 or 0; group
/// video may write it, see the image's 70-nx809j-cooling.rules).
///
/// Game Mode wins: while a game profile sets the fan or pump it keeps
/// `$XDG_RUNTIME_DIR/nx809j/game-cooling`, and the tiles show that and do
/// nothing until it is gone.
enum CoolingPart {
  fan('pwmfan'),
  pump('awp1921');

  const CoolingPart(this.hwmonName);

  final String hwmonName;
}

final coolingProvider = NotifierProvider<CoolingController, CoolingState>(
  CoolingController.new,
);

class CoolingState {
  const CoolingState({this.fan, this.pump, this.gameMode = false});

  /// Auto (true), Off (false), or null when the part is missing.
  final bool? fan;
  final bool? pump;

  /// Game Mode holds the fan and pump.
  final bool gameMode;

  bool? auto(CoolingPart part) => switch (part) {
    CoolingPart.fan => fan,
    CoolingPart.pump => pump,
  };

  @override
  bool operator ==(Object other) =>
      other is CoolingState &&
      other.fan == fan &&
      other.pump == pump &&
      other.gameMode == gameMode;

  @override
  int get hashCode => Object.hash(fan, pump, gameMode);
}

class CoolingController extends Notifier<CoolingState> {
  final Map<CoolingPart, File?> _switches = <CoolingPart, File?>{};

  @override
  CoolingState build() {
    // Game Mode (and a root shell) may change them; sysfs sends no event.
    final timer = Timer.periodic(const Duration(seconds: 2), (_) => refresh());
    ref.onDispose(timer.cancel);
    return _read();
  }

  void refresh() {
    final next = _read();
    if (next != state) state = next;
  }

  Future<void> toggle(CoolingPart part) async {
    final current = _read();
    final auto = current.auto(part);
    if (current.gameMode || auto == null) return;
    try {
      await _switch(part)?.writeAsString(auto ? '0' : '1');
    } on FileSystemException {
      // Not writable: the state read below shows it unchanged.
    }
    state = _read();
  }

  CoolingState _read() => CoolingState(
    fan: _auto(CoolingPart.fan),
    pump: _auto(CoolingPart.pump),
    gameMode: _gameModeHolds(),
  );

  bool? _auto(CoolingPart part) {
    final file = _switch(part);
    if (file == null) return null;
    try {
      return file.readAsStringSync().trim() != '0';
    } on FileSystemException {
      _switches.remove(part);
      return null;
    }
  }

  /// `/sys/class/hwmon/hwmonN/pwm1_enable` of [part]'s driver; the number
  /// changes between boots and module reloads.
  File? _switch(CoolingPart part) {
    final cached = _switches[part];
    if (cached != null && cached.existsSync()) return cached;
    File? found;
    try {
      for (final entry in Directory('/sys/class/hwmon').listSync()) {
        try {
          final name = File('${entry.path}/name').readAsStringSync().trim();
          if (name != part.hwmonName) continue;
          final file = File('${entry.path}/pwm1_enable');
          if (file.existsSync()) found = file;
          break;
        } on FileSystemException {
          continue;
        }
      }
    } on FileSystemException {
      found = null;
    }
    _switches[part] = found;
    return found;
  }

  bool _gameModeHolds() {
    final runtime = Platform.environment['XDG_RUNTIME_DIR'];
    return runtime != null && File('$runtime/nx809j/game-cooling').existsSync();
  }
}
