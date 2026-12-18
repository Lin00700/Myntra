import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:async/async.dart';

import 'ipc_auth.dart';

const int _defaultMaxFrameBytes = 64 << 20;
const Duration _defaultRpcTimeout = Duration(seconds: 10);

final class ConcordRpcException implements Exception {
  final int code;
  final String message;
  final String? kind;
  final Object? data;

  const ConcordRpcException({
    required this.code,
    required this.message,
    this.kind,
    this.data,
  });

  factory ConcordRpcException.fromJson(Map<String, Object?> json) {
    final data = json['data'];
    final kind = data is Map ? data['kind'] as String? : null;
    return ConcordRpcException(
      code: (json['code'] as num?)?.toInt() ?? -32603,
      message: (json['message'] as String?) ?? 'Concord RPC error',
      kind: kind,
      data: data,
    );
  }

  bool get isCancelled => kind == 'cancelled';
  bool get isUnavailable => kind == 'unavailable';
  bool get isPayloadTooLarge => kind == 'payload_too_large';

  @override
  String toString() => kind == null
      ? 'ConcordRpcException($code: $message)'
      : 'ConcordRpcException($code/$kind: $message)';
}

final class ConcordStreamBatch {
  final int sub;
  final int seq;
  final List<Object?> items;
  final int dropped;
  final bool resync;

  const ConcordStreamBatch({
    required this.sub,
    required this.seq,
    this.items = const [],
    this.dropped = 0,
    this.resync = false,
  });
}

abstract interface class ConcordFrameTransport {
  Future<Uint8List> readFrame(int maxBytes);
  Future<void> writeFrame(List<int> body);
  Future<void> close();
}

final class SocketConcordTransport implements ConcordFrameTransport {
  final Socket socket;
  final ChunkedStreamReader<int> _input;
  bool _closed = false;

  SocketConcordTransport(this.socket)
    : _input = ChunkedStreamReader<int>(socket);

  @override
  Future<Uint8List> readFrame(int maxBytes) async {
    final header = await _input.readBytes(4);
    if (header.length != 4) {
      throw const FormatException('Missing Concord frame header');
    }
    final length = ByteData.sublistView(header).getUint32(0, Endian.little);
    if (length == 0 || length > maxBytes) {
      throw const FormatException('Invalid Concord frame length');
    }
    final body = await _input.readBytes(length);
    if (body.length != length) {
      throw const FormatException('Truncated Concord frame');
    }
    return body;
  }

  @override
  Future<void> writeFrame(List<int> body) {
    final header = ByteData(4)..setUint32(0, body.length, Endian.little);
    socket.add(header.buffer.asUint8List());
    socket.add(body);
    return socket.flush();
  }

  @override
  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    socket.destroy();
    await _input.cancel();
  }
}

abstract interface class ConcordStreamRpc {
  Future<Map<String, Object?>> call(
    String method, [
    Map<String, Object?> params,
    Duration timeout,
  ]);

  Future<ConcordSubscription> subscribe(
    String method, {
    Map<String, Object?> params,
    int credit,
  });
}

final class ConcordSubscription {
  final int requestId;
  final int sub;
  final Object? snapshot;
  final bool _autoCredit;
  final StreamController<ConcordStreamBatch> _controller;
  final Future<void> Function(int sub, int n) _sendCredit;
  final Future<void> Function(int requestId, int sub) _sendCancel;
  bool _closed = false;

  ConcordSubscription({
    required this.requestId,
    required this.sub,
    required this.snapshot,
    bool autoCredit = true,
    required Future<void> Function(int sub, int n) sendCredit,
    required Future<void> Function(int requestId, int sub) sendCancel,
  }) : _autoCredit = autoCredit,
       _sendCredit = sendCredit,
       _sendCancel = sendCancel,
       _controller = StreamController<ConcordStreamBatch>();

  Stream<ConcordStreamBatch> get batches => _controller.stream;

  bool get isClosed => _closed;

  Future<void> grantCredit(int n) async {
    if (_closed || n <= 0) {
      return;
    }
    await _sendCredit(sub, n);
  }

  Future<void> cancel() async {
    if (_closed) {
      return;
    }
    _closed = true;
    await _sendCancel(requestId, sub);
    if (_controller.hasListener) {
      await _controller.close();
    } else {
      unawaited(_controller.close());
    }
  }

  void deliver(ConcordStreamBatch batch) {
    if (_closed) {
      return;
    }
    _controller.add(batch);
    if (batch.resync) {
      _closed = true;
      unawaited(_controller.close());
      return;
    }
    if (_autoCredit) {
      unawaited(_sendCredit(sub, 1).catchError((Object _) {}));
    }
  }

  void closeRemote() {
    if (_closed) {
      return;
    }
    _closed = true;
    unawaited(_controller.close());
  }
}

final class ConcordRpcClient implements ConcordStreamRpc {
  final ConcordFrameTransport _transport;
  final int maxFrameBytes;
  final void Function(Object? error)? onDisconnect;

  final Map<int, Completer<Map<String, Object?>>> _pending = {};
  final Map<int, ConcordSubscription> _subscriptions = {};
  int _nextId = 0;
  bool _started = false;
  bool _closed = false;
  Future<void> _writeTail = Future<void>.value();
  Future<void>? _closing;

  ConcordRpcClient(
    this._transport, {
    this.maxFrameBytes = _defaultMaxFrameBytes,
    this.onDisconnect,
  });

  factory ConcordRpcClient.socket(
    Socket socket, {
    int maxFrameBytes = _defaultMaxFrameBytes,
    void Function(Object? error)? onDisconnect,
  }) => ConcordRpcClient(
    SocketConcordTransport(socket),
    maxFrameBytes: maxFrameBytes,
    onDisconnect: onDisconnect,
  );

  bool get isClosed => _closed;

  Future<void> authenticate(String token) async {
    if (_started) {
      throw StateError('ConcordRpcClient already started');
    }
    final auth = IpcHandshake(token);
    await _transport.writeFrame(auth.receive(await _transport.readFrame(16))!);
    auth.receive(await _transport.readFrame(32));
    start();
  }

  void start() {
    if (_started || _closed) {
      return;
    }
    _started = true;
    unawaited(_readLoop());
  }

  @override
  Future<Map<String, Object?>> call(
    String method, [
    Map<String, Object?> params = const {},
    Duration timeout = _defaultRpcTimeout,
  ]) async {
    if (_closed) {
      throw const ConcordRpcException(
        code: -32000,
        message: 'Concord RPC client is closed',
        kind: 'unavailable',
      );
    }
    if (!_started) {
      start();
    }
    final id = ++_nextId;
    final completer = Completer<Map<String, Object?>>();
    _pending[id] = completer;
    try {
      await _enqueueWrite(
        utf8.encode(
          jsonEncode({
            'jsonrpc': '2.0',
            'id': id,
            'method': method,
            'params': params,
          }),
        ),
      );
      return await completer.future.timeout(timeout);
    } catch (_) {
      _pending.remove(id);
      if (!_closed) {
        unawaited(cancelRequest(id).catchError((Object _) {}));
      }
      rethrow;
    }
  }

  @override
  Future<ConcordSubscription> subscribe(
    String method, {
    Map<String, Object?> params = const {},
    int credit = 4,
    int? maxBatchMs,
    int? maxBatchBytes,
    bool autoCredit = true,
    Duration timeout = _defaultRpcTimeout,
  }) async {
    if (_closed) {
      throw const ConcordRpcException(
        code: -32000,
        message: 'Concord RPC client is closed',
        kind: 'unavailable',
      );
    }
    if (!_started) {
      start();
    }
    final id = ++_nextId;
    final completer = Completer<Map<String, Object?>>();
    _pending[id] = completer;
    final wireParams = <String, Object?>{
      ...params,
      'credit': credit,
      'maxBatchMs': ?maxBatchMs,
      'maxBatchBytes': ?maxBatchBytes,
    };
    try {
      await _enqueueWrite(
        utf8.encode(
          jsonEncode({
            'jsonrpc': '2.0',
            'id': id,
            'method': method,
            'params': wireParams,
          }),
        ),
      );
      final result = await completer.future.timeout(timeout);
      final sub = (result['sub'] as num?)?.toInt();
      if (sub == null) {
        throw const FormatException('Concord stream reply missing sub');
      }
      final subscription = ConcordSubscription(
        requestId: id,
        sub: sub,
        snapshot: result['snapshot'],
        autoCredit: autoCredit,
        sendCredit: _sendCredit,
        sendCancel: _cancelSubscription,
      );
      _subscriptions[sub] = subscription;
      return subscription;
    } catch (_) {
      _pending.remove(id);
      if (!_closed) {
        unawaited(cancelRequest(id).catchError((Object _) {}));
      }
      rethrow;
    }
  }

  Future<void> cancelRequest(int requestId) =>
      _sendNotification(r'$/cancel', {'id': requestId});

  Future<void> _sendCredit(int sub, int n) =>
      _sendNotification(r'$/credit', {'sub': sub, 'n': n});

  Future<void> _cancelSubscription(int requestId, int sub) async {
    _subscriptions.remove(sub);
    if (_closed) {
      return;
    }
    await cancelRequest(requestId).catchError((Object _) {});
  }

  Future<void> _sendNotification(String method, Map<String, Object?> params) {
    if (_closed) {
      return Future<void>.value();
    }
    return _enqueueWrite(
      utf8.encode(
        jsonEncode({'jsonrpc': '2.0', 'method': method, 'params': params}),
      ),
    );
  }

  Future<void> _enqueueWrite(List<int> body) {
    final next = _writeTail.then((_) {
      if (_closed) {
        throw const ConcordRpcException(
          code: -32000,
          message: 'Concord RPC client is closed',
          kind: 'unavailable',
        );
      }
      return _transport.writeFrame(body);
    });
    _writeTail = next.catchError((Object _) {});
    return next;
  }

  Future<void> _readLoop() async {
    Object? disconnectError;
    try {
      while (!_closed) {
        final raw = await _transport.readFrame(maxFrameBytes);
        final decoded = jsonDecode(utf8.decode(raw));
        if (decoded is! Map) {
          throw const FormatException('Concord frame is not a JSON object');
        }
        final message = Map<String, Object?>.from(decoded);
        if (message['jsonrpc'] != '2.0') {
          throw const FormatException('Unexpected JSON-RPC version');
        }
        if (message.containsKey('id') && message['id'] != null) {
          _handleResponse(message);
        } else if (message['method'] == r'$/event') {
          _handleEvent(message['params']);
        }
      }
    } catch (error) {
      disconnectError = error;
    } finally {
      final wasClosed = _closed;
      _failAll(
        disconnectError ??
            const ConcordRpcException(
              code: -32000,
              message: 'Concord IPC connection closed',
              kind: 'unavailable',
            ),
      );
      if (!wasClosed) {
        onDisconnect?.call(disconnectError);
      }
    }
  }

  void _handleResponse(Map<String, Object?> message) {
    final id = (message['id'] as num?)?.toInt();
    if (id == null) {
      return;
    }
    final completer = _pending.remove(id);
    if (completer == null || completer.isCompleted) {
      return;
    }
    final error = message['error'];
    if (error is Map) {
      completer.completeError(
        ConcordRpcException.fromJson(Map<String, Object?>.from(error)),
      );
      return;
    }
    final result = message['result'];
    if (result is Map) {
      completer.complete(Map<String, Object?>.from(result));
      return;
    }
    completer.complete(<String, Object?>{});
  }

  void _handleEvent(Object? rawParams) {
    if (rawParams is! Map) {
      return;
    }
    final params = Map<String, Object?>.from(rawParams);
    final sub = (params['sub'] as num?)?.toInt();
    if (sub == null) {
      return;
    }
    final subscription = _subscriptions[sub];
    if (subscription == null) {
      return;
    }
    final seq = (params['seq'] as num?)?.toInt() ?? 0;
    final resync = params['resync'] == true;
    final dropped = (params['dropped'] as num?)?.toInt() ?? 0;
    final rawData = params['data'];
    final items = rawData is List
        ? List<Object?>.unmodifiable(rawData)
        : const <Object?>[];
    if (resync) {
      _subscriptions.remove(sub);
    }
    subscription.deliver(
      ConcordStreamBatch(
        sub: sub,
        seq: seq,
        items: items,
        dropped: dropped,
        resync: resync,
      ),
    );
  }

  void _failAll(Object error) {
    _closed = true;
    final pending = Map<int, Completer<Map<String, Object?>>>.of(_pending);
    _pending.clear();
    for (final completer in pending.values) {
      if (!completer.isCompleted) {
        completer.completeError(error);
      }
    }
    final subs = Map<int, ConcordSubscription>.of(_subscriptions);
    _subscriptions.clear();
    for (final sub in subs.values) {
      sub.closeRemote();
    }
  }

  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    _failAll(
      const ConcordRpcException(
        code: -32000,
        message: 'Concord RPC client closed',
        kind: 'cancelled',
      ),
    );
    await _transport.close();
  }
}
