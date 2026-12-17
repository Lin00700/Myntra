import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:fl_clash/models/capabilities.dart';

import '../method.dart';
import 'concord_rpc.dart';
import 'concord_transport.dart';
import 'transport.dart';

typedef ConcordJson = Map<String, Object?>;

final class ConcordRpcError extends CoreMethodException {
  final String method;
  final int rpcCode;

  ConcordRpcError(this.method, ConcordJson error)
    : rpcCode = error['code'] as int,
      super(
        code:
            (error['data'] as ConcordJson?)?['kind'] as String? ?? 'rpc_error',
        message: 'Concord rejected $method',
        details: error['data'],
      );

  bool get fellBack => (details as ConcordJson?)?['fellBack'] == true;

  @override
  String toString() => 'ConcordRpcError($method, $code, $rpcCode)';
}

final class ConcordCapabilities {
  final Set<String> methods;
  final ConcordJson features;
  final CoreCapabilities core;

  ConcordCapabilities(ConcordJson hello, ConcordJson capabilities)
    : methods = Set.unmodifiable((hello['methods'] as List).cast<String>()),
      features = Map.unmodifiable(capabilities['features'] as ConcordJson),
      core = CoreCapabilities.fromJson({
        ...capabilities,
        'impl': capabilities['implementation'],
        'proxy-types': capabilities['proxyTypes'],
        'rule-types': capabilities['ruleTypes'],
        'ss-plugins': capabilities['ssPlugins'],
        'congestion-controllers': capabilities['congestionControllers'],
      });
}

enum ConcordEnginePhase { created, initialized, configured, running, failed }

final class ConcordServiceFault {
  final String service;
  final String? name;
  final String? address;
  final String reason;
  final String message;

  ConcordServiceFault.fromJson(ConcordJson json)
    : service = json['service'] as String,
      name = json['name'] as String?,
      address = json['address'] as String?,
      reason = json['reason'] as String,
      message = json['message'] as String;
}

final class ConcordEngineStatus {
  final ConcordEnginePhase phase;
  final String? kind;
  final List<ConcordServiceFault> faults;

  ConcordEngineStatus.fromJson(ConcordJson json)
    : phase = ConcordEnginePhase.values.byName(json['state'] as String),
      kind = json['kind'] as String?,
      faults = List.unmodifiable([
        for (final fault in (json['faults'] as List? ?? const []))
          ConcordServiceFault.fromJson(fault as ConcordJson),
      ]);

  bool get isReady => phase == ConcordEnginePhase.running && faults.isEmpty;
}

final class _Request {
  final completer = Completer<ConcordJson>();
  final String method;
  final void Function(ConcordJson)? onResult;

  _Request(this.method, this.onResult);
}

final class ConcordRpc implements ConcordStreamRpc {
  final DesktopCoreTransport _transport;
  final _pending = <int, _Request>{};
  final _watches =
      <
        int,
        ({void Function(ConcordJson) receive, void Function() disconnect})
      >{};
  late final StreamSubscription<Uint8List> _frames;
  late final StreamSubscription<DesktopTransportEvent> _events;
  int _nextId = 0;
  int _maxRequest = concordMaxRequest;

  ConcordRpc(this._transport) {
    _frames = _transport.frames.listen(_receive);
    _events = _transport.events.listen((event) {
      if (event is TransportDisconnected || event is TransportFailed) {
        _disconnect();
      }
    });
  }

  Future<ConcordCapabilities> negotiate() async {
    _maxRequest = concordMaxRequest;
    final hello = await call('core.hello', {
      'protocol': {'min': 1, 'max': 1},
      'client': {'name': 'Myntra', 'version': 'developer'},
    });
    if (hello['protocol'] != 1) {
      throw const FormatException('Unsupported Concord protocol');
    }
    final limits = hello['limits'] as ConcordJson;
    _maxRequest = limits['maxMessage'] as int;
    return ConcordCapabilities(hello, await call('core.capabilities'));
  }

  @override
  Future<ConcordJson> call(
    String method, [
    ConcordJson params = const {},
    Duration timeout = concordTimeout,
  ]) => _request(++_nextId, method, params, timeout);

  Future<ConcordJson> _request(
    int id,
    String method,
    ConcordJson params,
    Duration timeout, {
    void Function(ConcordJson)? onResult,
  }) async {
    final request = _Request(method, onResult);
    _pending[id] = request;
    try {
      _send(method, params, id: id);
      return await request.completer.future.timeout(
        timeout,
        onTimeout: () {
          _notify('\$/cancel', {'id': id});
          throw TimeoutException('Concord did not answer $method', timeout);
        },
      );
    } finally {
      _pending.remove(id);
    }
  }

  @override
  Future<ConcordSubscription> subscribe(
    String method, {
    ConcordJson params = const {},
    int credit = 4,
  }) async {
    final id = ++_nextId;
    late final ConcordSubscription subscription;
    await _request(
      id,
      method,
      {...params, 'credit': credit},
      concordTimeout,
      onResult: (result) {
        final sub = result['sub'] as int;
        subscription = ConcordSubscription(
          requestId: id,
          sub: sub,
          snapshot: result['snapshot'],
          sendCredit: (sub, n) async =>
              _notify('\$/credit', {'sub': sub, 'n': n}),
          sendCancel: (requestId, sub) async {
            if (_watches.remove(sub) != null) {
              _notify('\$/cancel', {'id': requestId});
            }
          },
        );
        _watches[sub] = (
          receive: (message) {
            final resync = message['resync'] == true;
            if (resync) _watches.remove(sub);
            subscription.deliver(
              ConcordStreamBatch(
                sub: sub,
                seq: message['seq'] as int? ?? 0,
                items: message['data'] as List? ?? const [],
                dropped: message['dropped'] as int? ?? 0,
                resync: resync,
              ),
            );
          },
          disconnect: subscription.closeRemote,
        );
      },
    );
    return subscription;
  }

  Stream<Object?> watch(String method, [ConcordJson params = const {}]) {
    final output = StreamController<Object?>(sync: true);
    int? generation;
    int? id;
    int? sub;
    var credits = 0;
    var cancelled = false;

    void cancel() {
      if (sub != null) _watches.remove(sub);
      if (id != null && generation == _transport.connection?.generation) {
        _notify('\$/cancel', {'id': id});
      }
      sub = null;
      id = null;
      credits = 0;
    }

    void credit() {
      if (credits == 0 || cancelled || output.isPaused) return;
      _notify('\$/credit', {'sub': sub, 'n': credits});
      credits = 0;
    }

    Future<void> open() async {
      final requestId = ++_nextId;
      id = requestId;
      try {
        await _request(
          requestId,
          method,
          params,
          concordTimeout,
          onResult: (result) {
            if (cancelled) return;
            sub = result['sub'] as int;
            _watches[sub!] = (
              receive: (message) {
                if (message['resync'] == true) {
                  cancel();
                  unawaited(open());
                  return;
                }
                for (final event in message['data'] as List) {
                  if (cancelled) return;
                  output.add(event);
                }
                credits++;
                credit();
              },
              disconnect: () => unawaited(output.close()),
            );
            if (result.containsKey('snapshot')) output.add(result['snapshot']);
          },
        );
      } catch (error, stack) {
        if (!cancelled && !output.isClosed) {
          output.addError(error, stack);
          unawaited(output.close());
        }
      }
    }

    output
      ..onListen = () {
        generation = _transport.connection?.generation;
        unawaited(open());
      }
      ..onResume = credit
      ..onCancel = () {
        cancelled = true;
        cancel();
      };
    return output.stream;
  }

  void _send(String method, ConcordJson params, {int? id}) {
    if (_transport.connection == null) {
      throw const CoreMethodException(
        code: 'transport_disconnected',
        message: 'Concord is not connected',
      );
    }
    final data = utf8.encode(
      jsonEncode({
        'jsonrpc': '2.0',
        'id': ?id,
        'method': method,
        'params': params,
      }),
    );
    if (data.length > _maxRequest) {
      throw const CoreMethodException(
        code: 'payload_too_large',
        message: 'Concord request exceeds its message limit',
      );
    }
    _transport.send(data);
  }

  void _notify(String method, ConcordJson params) {
    try {
      _send(method, params);
    } on CoreMethodException {
      return;
    } on StateError {
      return;
    }
  }

  void _receive(Uint8List frame) {
    try {
      final message = jsonDecode(utf8.decode(frame)) as ConcordJson;
      if (message['jsonrpc'] != '2.0') {
        throw const FormatException('Invalid Concord RPC response');
      }
      if (message['method'] == '\$/event') {
        final params = message['params'] as ConcordJson;
        _watches[params['sub']]?.receive(params);
        return;
      }
      final request = _pending[message['id']];
      if (request == null || request.completer.isCompleted) return;
      final error = message['error'] as ConcordJson?;
      if (error != null) {
        request.completer.completeError(ConcordRpcError(request.method, error));
      } else {
        final result = message['result'] as ConcordJson;
        request.onResult?.call(result);
        request.completer.complete(result);
      }
    } catch (_) {
      _disconnect();
      _transport.reset().ignore();
    }
  }

  void _disconnect() {
    for (final request in _pending.values) {
      if (!request.completer.isCompleted) {
        request.completer.completeError(
          const CoreMethodException(
            code: 'transport_disconnected',
            message: 'Concord disconnected',
          ),
        );
      }
    }
    _pending.clear();
    final watches = _watches.values.toList(growable: false);
    _watches.clear();
    for (final watch in watches) {
      watch.disconnect();
    }
  }

  Future<void> close() async {
    _disconnect();
    await _frames.cancel();
    await _events.cancel();
  }
}
