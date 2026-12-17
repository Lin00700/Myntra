import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/core/desktop/concord_rpc.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeTransport implements ConcordFrameTransport {
  final _incoming = StreamController<Uint8List>();
  final List<Map<String, Object?>> sent = [];
  final void Function(Map<String, Object?> msg)? onSent;
  bool closed = false;

  _FakeTransport({this.onSent});

  late final StreamIterator<Uint8List> _reader = StreamIterator<Uint8List>(
    _incoming.stream,
  );

  void push(Map<String, Object?> message) {
    _incoming.add(Uint8List.fromList(utf8.encode(jsonEncode(message))));
  }

  void pushClose() {
    unawaited(_incoming.close());
  }

  @override
  Future<Uint8List> readFrame(int maxBytes) async {
    if (await _reader.moveNext()) {
      return _reader.current;
    }
    throw const FormatException('EOF');
  }

  @override
  Future<void> writeFrame(List<int> body) async {
    final decoded = Map<String, Object?>.from(
      jsonDecode(utf8.decode(body)) as Map,
    );
    sent.add(decoded);
    onSent?.call(decoded);
  }

  @override
  Future<void> close() async {
    closed = true;
    await _reader.cancel();
    if (!_incoming.isClosed) {
      await _incoming.close();
    }
  }
}

void main() {
  test('correlates concurrent out-of-order unary RPC replies', () async {
    late final _FakeTransport transport;
    final pending = <int, String>{};
    transport = _FakeTransport(
      onSent: (msg) {
        final id = (msg['id'] as num?)?.toInt();
        if (id != null) {
          pending[id] = msg['method'] as String;
        }
        if (pending.length == 2) {
          final ids = pending.keys.toList();
          transport.push({
            'jsonrpc': '2.0',
            'id': ids[1],
            'result': {'which': 'second'},
          });
          transport.push({
            'jsonrpc': '2.0',
            'id': ids[0],
            'result': {'which': 'first'},
          });
        }
      },
    );
    final client = ConcordRpcClient(transport);
    addTearDown(client.close);

    final results = await Future.wait([
      client.call('core.stats'),
      client.call('core.capabilities'),
    ]);
    expect(results[0]['which'], 'first');
    expect(results[1]['which'], 'second');
  });

  test(
    'streams snapshot, auto-credits batches, handles dropped and resync',
    () async {
      late final _FakeTransport transport;
      transport = _FakeTransport(
        onSent: (msg) {
          if (msg['method'] == 'log.watch') {
            transport.push({
              'jsonrpc': '2.0',
              'id': msg['id'],
              'result': {
                'sub': 7,
                'snapshot': {'ok': true},
              },
            });
          }
        },
      );
      final client = ConcordRpcClient(transport);
      addTearDown(client.close);

      final sub = await client.subscribe('log.watch', credit: 2);
      expect(sub.sub, 7);
      expect(sub.snapshot, {'ok': true});

      final batches = <ConcordStreamBatch>[];
      final done = Completer<void>();
      sub.batches.listen(batches.add, onDone: done.complete);

      transport.push({
        'jsonrpc': '2.0',
        'method': r'$/event',
        'params': {
          'sub': 7,
          'seq': 1,
          'dropped': 3,
          'data': [
            {'level': 'info', 'time': 1000, 'text': 'hello'},
          ],
        },
      });
      transport.push({
        'jsonrpc': '2.0',
        'method': r'$/event',
        'params': {'sub': 7, 'seq': 2, 'resync': true},
      });

      await done.future;
      expect(batches.length, 2);
      expect(batches[0].dropped, 3);
      expect(batches[0].items.length, 1);
      expect(batches[1].resync, isTrue);

      final credits = transport.sent
          .where((m) => m['method'] == r'$/credit')
          .toList();
      expect(credits.length, 1);
      expect(credits.single['params'], {'sub': 7, 'n': 1});
    },
  );

  test('cancel sends \$/cancel with original request id', () async {
    late final _FakeTransport transport;
    int? watchRequestId;
    transport = _FakeTransport(
      onSent: (msg) {
        if (msg['method'] == 'dns.watch') {
          watchRequestId = (msg['id'] as num).toInt();
          transport.push({
            'jsonrpc': '2.0',
            'id': watchRequestId,
            'result': {'sub': 12},
          });
        }
      },
    );
    final client = ConcordRpcClient(transport);
    addTearDown(client.close);

    final sub = await client.subscribe('dns.watch');
    await sub.cancel();

    final cancels = transport.sent
        .where((m) => m['method'] == r'$/cancel')
        .toList();
    expect(cancels.length, 1);
    expect(cancels.single['params'], {'id': watchRequestId});
  });

  test(
    'fails pending calls and notifies onDisconnect when transport drops',
    () async {
      final transport = _FakeTransport();
      var disconnected = false;
      final client = ConcordRpcClient(
        transport,
        onDisconnect: (_) => disconnected = true,
      );
      final future = client.call('core.stats');
      transport.pushClose();
      await expectLater(future, throwsA(isA<Object>()));
      expect(disconnected, isTrue);
    },
  );

  test(
    'propagates ConcordRpcException with kind and rejects closed calls',
    () async {
      late final _FakeTransport transport;
      transport = _FakeTransport(
        onSent: (msg) {
          if (msg['method'] == 'provider.update') {
            transport.push({
              'jsonrpc': '2.0',
              'id': msg['id'],
              'error': {
                'code': -32001,
                'message': 'not found',
                'data': {'kind': 'notFound'},
              },
            });
          }
        },
      );
      final client = ConcordRpcClient(transport);
      await expectLater(
        client.call('provider.update', {'name': 'missing'}),
        throwsA(
          isA<ConcordRpcException>()
              .having((e) => e.code, 'code', -32001)
              .having((e) => e.kind, 'kind', 'notFound')
              .having((e) => e.toString(), 'toString', contains('notFound')),
        ),
      );
      await client.cancelRequest(99);
      expect(
        transport.sent.any(
          (m) => m['method'] == r'$/cancel' && (m['params'] as Map)['id'] == 99,
        ),
        isTrue,
      );
      await client.close();
      await expectLater(
        client.call('core.stats'),
        throwsA(isA<ConcordRpcException>()),
      );
      await expectLater(
        client.subscribe('log.watch'),
        throwsA(isA<ConcordRpcException>()),
      );
    },
  );

  test(
    'SocketConcordTransport frames length-prefixed JSON-RPC over loopback',
    () async {
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      final serverConn = server.first;
      final clientSocket = await Socket.connect(
        InternetAddress.loopbackIPv4,
        server.port,
      );
      final peerSocket = await serverConn;
      final peer = SocketConcordTransport(peerSocket);
      addTearDown(peer.close);

      final client = ConcordRpcClient.socket(clientSocket);
      addTearDown(client.close);

      final replyFuture = client.call('core.stats');
      final requestFrame = await peer.readFrame(1 << 20);
      final request = jsonDecode(utf8.decode(requestFrame)) as Map;
      expect(request['method'], 'core.stats');
      await peer.writeFrame(
        utf8.encode(
          jsonEncode({
            'jsonrpc': '2.0',
            'id': request['id'],
            'result': {'rss': 1234},
          }),
        ),
      );
      final result = await replyFuture;
      expect(result['rss'], 1234);
    },
  );
}
