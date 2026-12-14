import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../core/utf8_size.dart';
import '../bounded_byte_stream.dart';
import '../larks_bridge_models.dart';
import '../larks_wire.dart' as wire;
import 'context.dart';
import 'control_client.dart'
    show BridgeControlClient, LarksOutputControlException;

final class BridgeSettingsDocumentClient {
  BridgeSettingsDocumentClient(this._context) {
    _settingsDocuments.onListen = _startSettingsDocumentSubscription;
    _settingsDocuments.onCancel = _stopSettingsDocumentSubscription;
  }
  final BridgeContext _context;
  final Map<int, Completer<LarksSettingsDocument>>
  _pendingSettingsDocumentRequests = {};
  final Set<int> _settingsDocumentSeedRequestIds = <int>{};
  final StreamController<LarksSettingsDocument> _settingsDocuments =
      StreamController<LarksSettingsDocument>.broadcast(sync: true);
  Socket? _settingsDocumentSubscriptionSocket;
  Timer? _settingsDocumentReconnectTimer;
  int _settingsDocumentSubscriptionGeneration = 0;
  bool _settingsDocumentSubscriptionActive = false;
  int _latestSettingsDocumentRevision = 0;

  void _startSettingsDocumentSubscription() {
    if (_context.platform.isDisposed || _settingsDocumentSubscriptionActive) {
      return;
    }
    _settingsDocumentReconnectTimer?.cancel();
    _settingsDocumentReconnectTimer = null;
    _settingsDocumentSubscriptionActive = true;
    final generation = ++_settingsDocumentSubscriptionGeneration;
    if (_context.useControlSocket) {
      unawaited(_consumeSettingsDocumentSubscription(generation));
    } else {
      unawaited(_seedPlatformSettingsDocument(generation));
    }
  }

  void _stopSettingsDocumentSubscription() {
    _settingsDocumentSubscriptionActive = false;
    _settingsDocumentSubscriptionGeneration += 1;
    _settingsDocumentReconnectTimer?.cancel();
    _settingsDocumentReconnectTimer = null;
    _settingsDocumentSubscriptionSocket?.destroy();
    _settingsDocumentSubscriptionSocket = null;
  }

  Future<void> _seedPlatformSettingsDocument(int generation) async {
    try {
      await _readSettingsDocumentFromPlatform(subscriptionSnapshot: true);
    } on Object catch (error, stackTrace) {
      if (_settingsSubscriptionCurrent(generation) &&
          !_settingsDocuments.isClosed) {
        _settingsDocuments.addError(error, stackTrace);
      }
    } finally {
      if (generation == _settingsDocumentSubscriptionGeneration) {
        _settingsDocumentSubscriptionActive = false;
      }
    }
  }

  Future<void> _consumeSettingsDocumentSubscription(int generation) async {
    Object? failure;
    StackTrace? failureStackTrace;
    Socket? socket;
    try {
      final path = _context.control.socketPath();
      if (path == null ||
          await FileSystemEntity.type(path, followLinks: false) !=
              FileSystemEntityType.unixDomainSock) {
        throw const LarksOutputControlException(
          'unavailable',
          'The Larks control socket is not running.',
        );
      }
      final requestId = _context.platform.nextRequestId();
      final request = jsonEncode(<String, Object>{
        'version': 1,
        'id': requestId,
        'method': 'settings.document.subscribe',
      });
      socket = await Socket.connect(
        InternetAddress(path, type: InternetAddressType.unix),
        0,
        timeout: BridgeControlClient.timeout,
      );
      if (!_settingsSubscriptionCurrent(generation)) {
        socket.destroy();
        return;
      }
      _settingsDocumentSubscriptionSocket = socket;
      socket.add(utf8.encode('$request\n'));
      await socket.flush();
      final lines = StreamIterator<String>(
        decodeBoundedUtf8Lines(
          socket,
          maximumBytes: BridgeControlClient.maximumBytes,
        ),
      );
      try {
        final hasInitial = await lines.moveNext().timeout(
          BridgeControlClient.timeout,
        );
        if (!hasInitial) {
          throw const LarksOutputControlException(
            'unavailable',
            'The Larks settings subscription closed before its snapshot.',
          );
        }
        _publishSettingsDocument(
          _settingsDocumentFromSubscription(lines.current, requestId),
          acceptCurrentRevision: true,
        );
        while (_settingsSubscriptionCurrent(generation) &&
            await lines.moveNext()) {
          _publishSettingsDocument(
            _settingsDocumentFromSubscription(lines.current, requestId),
          );
        }
      } finally {
        await lines.cancel();
      }
      if (_settingsSubscriptionCurrent(generation)) {
        throw const LarksOutputControlException(
          'unavailable',
          'The Larks settings subscription closed.',
        );
      }
    } on ByteStreamLimitExceeded catch (_, stackTrace) {
      failure = const LarksOutputControlException(
        'invalid_response',
        'The Larks settings update is too large.',
      );
      failureStackTrace = stackTrace;
    } on Object catch (error, stackTrace) {
      failure = error;
      failureStackTrace = stackTrace;
    } finally {
      if (identical(_settingsDocumentSubscriptionSocket, socket)) {
        _settingsDocumentSubscriptionSocket = null;
      }
      socket?.destroy();
      if (generation == _settingsDocumentSubscriptionGeneration) {
        _settingsDocumentSubscriptionActive = false;
      }
    }
    if (!_settingsSubscriptionCurrent(generation, requireActive: false)) {
      return;
    }
    if (failure != null && !_settingsDocuments.isClosed) {
      _settingsDocuments.addError(failure, failureStackTrace);
    }
    _settingsDocumentReconnectTimer = Timer(
      const Duration(seconds: 1),
      _startSettingsDocumentSubscription,
    );
  }

  bool _settingsSubscriptionCurrent(
    int generation, {
    bool requireActive = true,
  }) =>
      !_context.platform.isDisposed &&
      _settingsDocuments.hasListener &&
      generation == _settingsDocumentSubscriptionGeneration &&
      (!requireActive || _settingsDocumentSubscriptionActive);

  LarksSettingsDocument _settingsDocumentFromSubscription(
    String line,
    int requestId,
  ) {
    final decoded = jsonDecode(line);
    if (decoded is! Map<String, Object?> ||
        decoded['version'] != 1 ||
        decoded['id'] != requestId ||
        decoded['ok'] != true ||
        decoded['result'] is! Map<String, Object?>) {
      throw const LarksOutputControlException(
        'invalid_response',
        'Larks returned an invalid settings subscription update.',
      );
    }
    return _settingsDocumentFromControl(
      decoded['result']! as Map<String, Object?>,
    );
  }

  void _rememberSettingsDocument(LarksSettingsDocument document) {
    if (document.revision > _latestSettingsDocumentRevision) {
      _latestSettingsDocumentRevision = document.revision;
    }
  }

  void _publishSettingsDocument(
    LarksSettingsDocument document, {
    bool acceptCurrentRevision = false,
  }) {
    if (_context.platform.isDisposed ||
        document.revision < _latestSettingsDocumentRevision ||
        (!acceptCurrentRevision &&
            document.revision == _latestSettingsDocumentRevision)) {
      return;
    }
    _latestSettingsDocumentRevision = document.revision;
    if (!_settingsDocuments.isClosed) {
      _settingsDocuments.add(document);
    }
  }

  Future<LarksSettingsDocument> readSettingsDocument() async {
    if (!_context.useControlSocket) return _readSettingsDocumentFromPlatform();
    try {
      final document = _settingsDocumentFromControl(
        await _context.control.request('settings.document.get'),
      );
      _rememberSettingsDocument(document);
      return document;
    } on LarksOutputControlException catch (error) {
      throw StateError(error.message);
    }
  }

  Future<LarksSettingsDocument> writeSettingsDocument({
    required int expectedRevision,
    required String document,
  }) async {
    if (expectedRevision <= 0 ||
        document.isEmpty ||
        !fitsUtf8ByteLimit(document, wire.larksWireMaxSettingsDocumentBytes)) {
      throw ArgumentError('invalid Larks settings document');
    }
    if (!_context.useControlSocket) {
      return _writeSettingsDocumentToPlatform(
        expectedRevision: expectedRevision,
        document: document,
      );
    }
    try {
      final updated = _settingsDocumentFromControl(
        await _context.control.request(
          'settings.document.apply',
          parameters: <String, Object>{
            'expected_revision': expectedRevision,
            'document': document,
          },
        ),
      );
      _publishSettingsDocument(updated);
      return updated;
    } on LarksOutputControlException catch (error) {
      throw StateError(error.message);
    }
  }

  LarksSettingsDocument _settingsDocumentFromControl(
    Map<String, Object?> result,
  ) {
    final revision = result['revision'];
    final document = result['document'];
    if (revision is! int ||
        revision <= 0 ||
        document is! String ||
        document.isEmpty ||
        !fitsUtf8ByteLimit(document, wire.larksWireMaxSettingsDocumentBytes)) {
      throw StateError('Larks returned an invalid settings document');
    }
    return LarksSettingsDocument(revision: revision, json: document);
  }

  Future<LarksSettingsDocument> _readSettingsDocumentFromPlatform({
    bool subscriptionSnapshot = false,
  }) {
    final requestId = _context.platform.nextRequestId();
    final completer = Completer<LarksSettingsDocument>();
    _pendingSettingsDocumentRequests[requestId] = completer;
    if (subscriptionSnapshot) {
      _settingsDocumentSeedRequestIds.add(requestId);
    }
    _context.sendWire(
      _context.codec.encodeSettingsRead(
        wire.SettingsRequestKind.ReadDocument,
        requestId: requestId,
      ),
    );
    return completer.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () {
        _pendingSettingsDocumentRequests.remove(requestId);
        _settingsDocumentSeedRequestIds.remove(requestId);
        throw TimeoutException('Larks settings read timed out');
      },
    );
  }

  Future<LarksSettingsDocument> _writeSettingsDocumentToPlatform({
    required int expectedRevision,
    required String document,
  }) {
    final requestId = _context.platform.nextRequestId();
    final bytes = _context.codec.encodeSettingsDocumentWrite(
      requestId: requestId,
      expectedRevision: expectedRevision,
      document: document,
    );
    if (bytes == null) {
      return Future<LarksSettingsDocument>.error(
        ArgumentError('invalid Larks settings document'),
      );
    }
    final completer = Completer<LarksSettingsDocument>();
    _pendingSettingsDocumentRequests[requestId] = completer;
    _context.sendWire(bytes);
    return completer.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () {
        _pendingSettingsDocumentRequests.remove(requestId);
        throw TimeoutException('Larks settings write timed out');
      },
    );
  }

  Stream<LarksSettingsDocument> get settingsDocuments =>
      _settingsDocuments.stream;
  void handleResponse(int requestId, wire.SettingsResponse response) {
    if (response.kind == wire.SettingsResponseKind.Document) {
      final completer = _pendingSettingsDocumentRequests.remove(requestId);
      final subscriptionSnapshot = _settingsDocumentSeedRequestIds.remove(
        requestId,
      );
      final document = response.document;
      if (!response.success ||
          response.revision <= 0 ||
          document == null ||
          !fitsUtf8ByteLimit(
            document,
            wire.larksWireMaxSettingsDocumentBytes,
          )) {
        if (completer != null && !completer.isCompleted) {
          completer.completeError(
            StateError(response.error ?? 'Larks settings request failed'),
          );
        }
        return;
      }
      final settings = LarksSettingsDocument(
        revision: response.revision,
        json: document,
      );
      _publishSettingsDocument(
        settings,
        acceptCurrentRevision: subscriptionSnapshot,
      );
      if (requestId != 0 && completer != null && !completer.isCompleted) {
        completer.complete(settings);
      }
      return;
    }
  }

  void dispose() {
    _stopSettingsDocumentSubscription();
    for (final pending in _pendingSettingsDocumentRequests.values) {
      if (!pending.isCompleted) {
        pending.completeError(StateError('Larks bridge disposed'));
      }
    }
    _pendingSettingsDocumentRequests.clear();
    _settingsDocumentSeedRequestIds.clear();
    unawaited(_settingsDocuments.close());
  }
}
