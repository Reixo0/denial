import 'dart:async';

import '../../models/input_device_capabilities.dart';
import '../../models/keyboard_configuration.dart';
import '../../models/shortcut_configuration.dart';
import '../larks_wire.dart' as wire;
import 'context.dart';
import 'control_client.dart' show LarksOutputControlException;

final class BridgeConfigurationClient {
  BridgeConfigurationClient(this._context);

  final BridgeContext _context;
  final Map<int, Completer<LarksKeyboardConfiguration>>
  _pendingKeyboardSettingsRequests = {};
  final Map<int, Completer<LarksInputDeviceCapabilities>>
  _pendingInputDeviceRequests = {};
  final Map<int, Completer<LarksShortcutConfiguration>>
  _pendingShortcutRequests = {};
  final Map<int, Completer<LarksShortcutValidation>>
  _pendingShortcutValidationRequests = {};
  final StreamController<LarksKeyboardConfiguration> _keyboardConfigurations =
      StreamController<LarksKeyboardConfiguration>.broadcast(sync: true);
  final StreamController<LarksInputDeviceCapabilities>
  _inputDeviceCapabilities =
      StreamController<LarksInputDeviceCapabilities>.broadcast(sync: true);
  final StreamController<LarksShortcutConfiguration> _shortcutConfigurations =
      StreamController<LarksShortcutConfiguration>.broadcast(sync: true);

  Future<LarksKeyboardConfiguration> readKeyboardConfiguration() async {
    if (!_context.useControlSocket) {
      return _readKeyboardConfigurationFromPlatform();
    }
    final configuration = LarksKeyboardConfiguration.fromJson(
      await _sendSettingsControlRequest('settings.keyboard.get'),
    );
    _keyboardConfigurations.add(configuration);
    return configuration;
  }

  Future<LarksInputDeviceCapabilities> readInputDeviceCapabilities() async {
    if (!_context.useControlSocket) {
      return _readInputDeviceCapabilitiesFromPlatform();
    }
    final capabilities = LarksInputDeviceCapabilities.fromJson(
      await _sendSettingsControlRequest('settings.input.get'),
    );
    _inputDeviceCapabilities.add(capabilities);
    return capabilities;
  }

  Future<LarksInputDeviceCapabilities> configureTouchpad(
    LarksInputDeviceCapabilities capabilities,
  ) async {
    if (!_context.useControlSocket) {
      return _configureTouchpadThroughPlatform(capabilities);
    }
    final applied = LarksInputDeviceCapabilities.fromJson(
      await _sendSettingsControlRequest(
        'settings.touchpad.apply',
        parameters: <String, Object>{
          'expected_revision': capabilities.revision,
          'touchpad': capabilities.toApplyJson(),
        },
      ),
    );
    _inputDeviceCapabilities.add(applied);
    return applied;
  }

  Future<LarksInputDeviceCapabilities> configureMouse(
    LarksInputDeviceCapabilities capabilities,
  ) async {
    if (!_context.useControlSocket) {
      return _configureMouseThroughPlatform(capabilities);
    }
    final applied = LarksInputDeviceCapabilities.fromJson(
      await _sendSettingsControlRequest(
        'settings.mouse.apply',
        parameters: <String, Object>{
          'expected_revision': capabilities.revision,
          'mouse': capabilities.mouseToApplyJson(),
        },
      ),
    );
    _inputDeviceCapabilities.add(applied);
    return applied;
  }

  Future<LarksKeyboardConfiguration> configureKeyboard(
    LarksKeyboardConfiguration configuration,
  ) async {
    if (!_context.useControlSocket) {
      return _configureKeyboardThroughPlatform(configuration);
    }
    final applied = LarksKeyboardConfiguration.fromJson(
      await _sendSettingsControlRequest(
        'settings.keyboard.apply',
        parameters: <String, Object>{
          'expected_revision': configuration.revision,
          'keyboard': configuration.toApplyJson(),
        },
      ),
    );
    _keyboardConfigurations.add(applied);
    return applied;
  }

  Future<LarksShortcutConfiguration> readShortcutConfiguration() async {
    if (!_context.useControlSocket) return _readShortcutsFromPlatform();
    final configuration = LarksShortcutConfiguration.fromJson(
      await _sendSettingsControlRequest('settings.shortcuts.get'),
    );
    _shortcutConfigurations.add(configuration);
    return configuration;
  }

  Future<LarksShortcutValidation> validateShortcut({
    required LarksShortcutBinding shortcut,
    String? existingShortcut,
  }) async {
    if (!_context.useControlSocket) {
      return _validateShortcutThroughPlatform(
        shortcut: shortcut,
        existingShortcut: existingShortcut,
      );
    }
    return LarksShortcutValidation.fromJson(
      await _sendSettingsControlRequest(
        'settings.shortcuts.validate',
        parameters: <String, Object>{
          'shortcut': shortcut.toJson(),
          'existing_shortcut': ?existingShortcut,
        },
      ),
    );
  }

  Future<LarksShortcutConfiguration> addShortcut({
    required int expectedRevision,
    required LarksShortcutBinding shortcut,
  }) {
    return _mutateShortcuts(
      kind: wire.SettingsRequestKind.AddShortcut,
      expectedRevision: expectedRevision,
      shortcut: shortcut,
    );
  }

  Future<LarksShortcutConfiguration> updateShortcut({
    required int expectedRevision,
    required String existingShortcut,
    required LarksShortcutBinding shortcut,
  }) {
    return _mutateShortcuts(
      kind: wire.SettingsRequestKind.UpdateShortcut,
      expectedRevision: expectedRevision,
      shortcut: shortcut,
      existingShortcut: existingShortcut,
    );
  }

  Future<LarksShortcutConfiguration> removeShortcut({
    required int expectedRevision,
    required String shortcut,
  }) {
    return _mutateShortcuts(
      kind: wire.SettingsRequestKind.RemoveShortcut,
      expectedRevision: expectedRevision,
      existingShortcut: shortcut,
    );
  }

  Future<LarksShortcutConfiguration> restoreDefaultShortcuts({
    required int expectedRevision,
  }) {
    return _mutateShortcuts(
      kind: wire.SettingsRequestKind.RestoreShortcuts,
      expectedRevision: expectedRevision,
    );
  }

  Future<LarksShortcutConfiguration> _mutateShortcuts({
    required wire.SettingsRequestKind kind,
    required int expectedRevision,
    LarksShortcutBinding? shortcut,
    String? existingShortcut,
  }) async {
    if (!_context.useControlSocket) {
      return _mutateShortcutsThroughPlatform(
        kind: kind,
        expectedRevision: expectedRevision,
        shortcut: shortcut,
        existingShortcut: existingShortcut,
      );
    }
    final method = switch (kind) {
      wire.SettingsRequestKind.AddShortcut => 'settings.shortcuts.add',
      wire.SettingsRequestKind.UpdateShortcut => 'settings.shortcuts.update',
      wire.SettingsRequestKind.RemoveShortcut => 'settings.shortcuts.remove',
      wire.SettingsRequestKind.RestoreShortcuts => 'settings.shortcuts.restore',
      _ => throw ArgumentError.value(kind, 'kind', 'invalid shortcut mutation'),
    };
    final parameters = <String, Object>{
      'expected_revision': expectedRevision,
      if (shortcut != null) 'shortcut': shortcut.toJson(),
    };
    if (existingShortcut != null) {
      parameters[kind == wire.SettingsRequestKind.RemoveShortcut
              ? 'shortcut'
              : 'existing_shortcut'] =
          existingShortcut;
    }
    final configuration = LarksShortcutConfiguration.fromJson(
      await _sendSettingsControlRequest(method, parameters: parameters),
    );
    _shortcutConfigurations.add(configuration);
    return configuration;
  }

  Future<Map<String, Object?>> _sendSettingsControlRequest(
    String method, {
    Map<String, Object>? parameters,
  }) async {
    try {
      return await _context.control.request(method, parameters: parameters);
    } on LarksOutputControlException catch (error) {
      throw StateError(error.message);
    }
  }

  Future<LarksKeyboardConfiguration> _readKeyboardConfigurationFromPlatform() {
    final requestId = _context.platform.nextRequestId();
    final completer = Completer<LarksKeyboardConfiguration>();
    _pendingKeyboardSettingsRequests[requestId] = completer;
    _context.sendWire(
      _context.codec.encodeSettingsRead(
        wire.SettingsRequestKind.ReadKeyboard,
        requestId: requestId,
      ),
    );
    return completer.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () {
        _pendingKeyboardSettingsRequests.remove(requestId);
        throw TimeoutException('Larks keyboard settings read timed out');
      },
    );
  }

  Future<LarksInputDeviceCapabilities>
  _readInputDeviceCapabilitiesFromPlatform() {
    final requestId = _context.platform.nextRequestId();
    final completer = Completer<LarksInputDeviceCapabilities>();
    _pendingInputDeviceRequests[requestId] = completer;
    _context.sendWire(
      _context.codec.encodeSettingsRead(
        wire.SettingsRequestKind.ReadInputDevices,
        requestId: requestId,
      ),
    );
    return completer.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () {
        _pendingInputDeviceRequests.remove(requestId);
        throw TimeoutException('Larks input device detection timed out');
      },
    );
  }

  Future<LarksInputDeviceCapabilities> _configureTouchpadThroughPlatform(
    LarksInputDeviceCapabilities capabilities,
  ) {
    final requestId = _context.platform.nextRequestId();
    final bytes = _context.codec.encodeTouchpadConfiguration(
      requestId: requestId,
      capabilities: capabilities,
    );
    if (bytes == null) {
      return Future<LarksInputDeviceCapabilities>.error(
        ArgumentError('invalid Larks touchpad configuration'),
      );
    }
    final completer = Completer<LarksInputDeviceCapabilities>();
    _pendingInputDeviceRequests[requestId] = completer;
    _context.sendWire(bytes);
    return completer.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () {
        _pendingInputDeviceRequests.remove(requestId);
        throw TimeoutException('Larks touchpad settings update timed out');
      },
    );
  }

  Future<LarksInputDeviceCapabilities> _configureMouseThroughPlatform(
    LarksInputDeviceCapabilities capabilities,
  ) {
    final requestId = _context.platform.nextRequestId();
    final bytes = _context.codec.encodeMouseConfiguration(
      requestId: requestId,
      capabilities: capabilities,
    );
    if (bytes == null) {
      return Future<LarksInputDeviceCapabilities>.error(
        ArgumentError('invalid Larks mouse configuration'),
      );
    }
    final completer = Completer<LarksInputDeviceCapabilities>();
    _pendingInputDeviceRequests[requestId] = completer;
    _context.sendWire(bytes);
    return completer.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () {
        _pendingInputDeviceRequests.remove(requestId);
        throw TimeoutException('Larks mouse settings update timed out');
      },
    );
  }

  Future<LarksKeyboardConfiguration> _configureKeyboardThroughPlatform(
    LarksKeyboardConfiguration configuration,
  ) {
    final requestId = _context.platform.nextRequestId();
    final bytes = _context.codec.encodeKeyboardConfiguration(
      requestId: requestId,
      configuration: configuration,
    );
    if (bytes == null) {
      return Future<LarksKeyboardConfiguration>.error(
        ArgumentError('invalid Larks keyboard configuration'),
      );
    }
    final completer = Completer<LarksKeyboardConfiguration>();
    _pendingKeyboardSettingsRequests[requestId] = completer;
    _context.sendWire(bytes);
    return completer.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () {
        _pendingKeyboardSettingsRequests.remove(requestId);
        throw TimeoutException('Larks keyboard settings update timed out');
      },
    );
  }

  Future<LarksShortcutConfiguration> _readShortcutsFromPlatform() {
    final requestId = _context.platform.nextRequestId();
    final completer = Completer<LarksShortcutConfiguration>();
    _pendingShortcutRequests[requestId] = completer;
    _context.sendWire(_context.codec.encodeShortcutRead(requestId: requestId));
    return completer.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () {
        _pendingShortcutRequests.remove(requestId);
        throw TimeoutException('Larks shortcut settings read timed out');
      },
    );
  }

  Future<LarksShortcutValidation> _validateShortcutThroughPlatform({
    required LarksShortcutBinding shortcut,
    String? existingShortcut,
  }) {
    final requestId = _context.platform.nextRequestId();
    final bytes = _context.codec.encodeShortcutValidation(
      requestId: requestId,
      shortcut: shortcut,
      existingShortcut: existingShortcut,
    );
    if (bytes == null) {
      return Future<LarksShortcutValidation>.error(
        ArgumentError('shortcut validation request exceeds wire bounds'),
      );
    }
    final completer = Completer<LarksShortcutValidation>();
    _pendingShortcutValidationRequests[requestId] = completer;
    _context.sendWire(bytes);
    return completer.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () {
        _pendingShortcutValidationRequests.remove(requestId);
        throw TimeoutException('Larks shortcut validation timed out');
      },
    );
  }

  Future<LarksShortcutConfiguration> _mutateShortcutsThroughPlatform({
    required wire.SettingsRequestKind kind,
    required int expectedRevision,
    LarksShortcutBinding? shortcut,
    String? existingShortcut,
  }) {
    final requestId = _context.platform.nextRequestId();
    final bytes = _context.codec.encodeShortcutMutation(
      kind: kind,
      requestId: requestId,
      expectedRevision: expectedRevision,
      shortcut: shortcut,
      existingShortcut: existingShortcut,
    );
    if (bytes == null) {
      return Future<LarksShortcutConfiguration>.error(
        ArgumentError('shortcut mutation request exceeds wire bounds'),
      );
    }
    final completer = Completer<LarksShortcutConfiguration>();
    _pendingShortcutRequests[requestId] = completer;
    _context.sendWire(bytes);
    return completer.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () {
        _pendingShortcutRequests.remove(requestId);
        throw TimeoutException('Larks shortcut update timed out');
      },
    );
  }

  Stream<LarksKeyboardConfiguration> get keyboardConfigurations =>
      _keyboardConfigurations.stream;

  Stream<LarksInputDeviceCapabilities> get inputDeviceCapabilities =>
      _inputDeviceCapabilities.stream;

  Stream<LarksShortcutConfiguration> get shortcutConfigurations =>
      _shortcutConfigurations.stream;
  void handleResponse(int requestId, wire.SettingsResponse response) {
    if (response.kind == wire.SettingsResponseKind.Shortcuts) {
      final configuration = _context.codec.decodeShortcutConfiguration(
        response,
      );
      final completer = _pendingShortcutRequests.remove(requestId);
      if (configuration != null && !_shortcutConfigurations.isClosed) {
        _shortcutConfigurations.add(configuration);
      }
      if (requestId == 0 || completer == null || completer.isCompleted) {
        return;
      }
      if (!response.success || configuration == null) {
        completer.completeError(
          StateError(response.error ?? 'Larks shortcut request failed'),
        );
      } else {
        completer.complete(configuration);
      }
      return;
    }

    if (response.kind == wire.SettingsResponseKind.ShortcutValidation) {
      final validation = _context.codec.decodeShortcutValidation(response);
      final completer = _pendingShortcutValidationRequests.remove(requestId);
      if (completer == null || completer.isCompleted) {
        return;
      }
      if (!response.success || validation == null) {
        completer.completeError(
          StateError(response.error ?? 'Larks shortcut validation failed'),
        );
      } else {
        completer.complete(validation);
      }
      return;
    }

    if (response.kind == wire.SettingsResponseKind.InputDevices) {
      final capabilities = _context.codec.decodeInputDeviceCapabilities(
        response,
      );
      final completer = _pendingInputDeviceRequests.remove(requestId);
      if (capabilities != null && !_inputDeviceCapabilities.isClosed) {
        _inputDeviceCapabilities.add(capabilities);
      }
      if (requestId == 0 || completer == null || completer.isCompleted) {
        return;
      }
      if (capabilities == null) {
        completer.completeError(
          StateError(response.error ?? 'Larks input device detection failed'),
        );
      } else {
        completer.complete(capabilities);
      }
      return;
    }

    if (response.kind != wire.SettingsResponseKind.Keyboard) {
      return;
    }

    final configuration = _context.codec.decodeKeyboardConfiguration(response);
    final completer = _pendingKeyboardSettingsRequests.remove(requestId);
    if (configuration != null && !_keyboardConfigurations.isClosed) {
      _keyboardConfigurations.add(configuration);
    }
    if (requestId == 0) {
      return;
    }
    if (completer == null || completer.isCompleted) {
      return;
    }
    if (!response.success || configuration == null) {
      completer.completeError(
        StateError(response.error ?? 'Larks keyboard settings request failed'),
      );
    } else {
      completer.complete(configuration);
    }
  }

  void dispose() {
    for (final pending in _pendingKeyboardSettingsRequests.values) {
      if (!pending.isCompleted) {
        pending.completeError(StateError('Larks bridge disposed'));
      }
    }
    _pendingKeyboardSettingsRequests.clear();
    for (final pending in _pendingInputDeviceRequests.values) {
      if (!pending.isCompleted) {
        pending.completeError(StateError('Larks bridge disposed'));
      }
    }
    _pendingInputDeviceRequests.clear();
    for (final pending in _pendingShortcutRequests.values) {
      if (!pending.isCompleted) {
        pending.completeError(StateError('Larks bridge disposed'));
      }
    }
    _pendingShortcutRequests.clear();
    for (final pending in _pendingShortcutValidationRequests.values) {
      if (!pending.isCompleted) {
        pending.completeError(StateError('Larks bridge disposed'));
      }
    }
    _pendingShortcutValidationRequests.clear();
    unawaited(_keyboardConfigurations.close());
    unawaited(_inputDeviceCapabilities.close());
    unawaited(_shortcutConfigurations.close());
  }
}
