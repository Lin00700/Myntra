import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:async/async.dart';
import 'package:crypto/crypto.dart';
import 'package:fl_clash/core/concord/concord.dart';
import 'package:fl_clash/core/desktop/model.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeCoreLease implements CoreProcessLease {
  @override
  final String sessionId;

  @override
  CoreProcessOwner get owner => CoreProcessOwner.direct;

  @override
  int get pid => 0;

  final Future<void> Function() _onStop;
  final bool _confirmExit;

  _FakeCoreLease(this.sessionId, this._onStop, {bool confirmExit = true})
    : _confirmExit = confirmExit;

  @override
  Future<CoreProcessStopResult> stop(Duration timeout) async {
    await _onStop();
    return CoreProcessStopResult(stopped: true, exitConfirmed: _confirmExit);
  }
}

final class _MockConcordPeer {
  final Map<String, Map<String, dynamic> Function(Map<String, dynamic>)>
  handlers;
  final List<String> methodsCalled = [];
  final Completer<int> _exitCode = Completer<int>();
  String? initHome;
  String selectedMain = 'NodeNaive';
  String selectedUdp = 'REJECT';

  _MockConcordPeer({
    Map<String, Map<String, dynamic> Function(Map<String, dynamic>)>? handlers,
  }) : handlers = handlers ?? {};

  Future<({CoreProcessLease lease, Future<int> exitCode})> launch(
    int port,
    String token,
  ) async {
    final socket = await Socket.connect(InternetAddress.loopbackIPv4, port);
    unawaited(_serve(socket, token));
    return (
      lease: _FakeCoreLease(token, () async {
        socket.destroy();
        if (!_exitCode.isCompleted) _exitCode.complete(0);
      }),
      exitCode: _exitCode.future,
    );
  }

  Future<void> _serve(Socket socket, String token) async {
    final reader = ChunkedStreamReader<int>(socket);
    final key = utf8.encode(token);
    try {
      final initNonce = Uint8List.fromList(List<int>.generate(16, (i) => i));
      await _writeFrame(socket, initNonce);
      final reply = await _readFrame(reader);
      final respNonce = reply.sublist(0, 16);
      final proof = _hmac(key, 1, initNonce, respNonce);
      await _writeFrame(socket, proof);

      while (true) {
        final raw = await _readFrame(reader);
        final req = jsonDecode(utf8.decode(raw)) as Map<String, dynamic>;
        final id = req['id'];
        final method = req['method'] as String;
        final params =
            (req['params'] as Map?)?.cast<String, dynamic>() ?? const {};
        methodsCalled.add(method);

        final custom = handlers[method];
        Map<String, dynamic> response;
        if (custom != null) {
          response = custom(params);
        } else {
          response = _defaultHandle(method, params);
        }
        await _writeFrame(
          socket,
          utf8.encode(jsonEncode({'jsonrpc': '2.0', 'id': id, ...response})),
        );
      }
    } catch (_) {
      if (!_exitCode.isCompleted) _exitCode.complete(0);
    } finally {
      await reader.cancel();
    }
  }

  Map<String, dynamic> _defaultHandle(
    String method,
    Map<String, dynamic> params,
  ) {
    switch (method) {
      case 'core.hello':
        return {
          'result': {
            'protocol': 1,
            'engine': {'state': 'running', 'faults': const <Object>[]},
          },
        };
      case 'core.init':
        initHome = params['home'] as String?;
        return {'result': const <String, dynamic>{}};
      case 'core.capabilities':
        return {
          'result': {'version': 'concord-test'},
        };
      case 'core.lastWarnings':
        return {
          'result': {
            'warnings': [
              {'code': 'test_warning', 'message': 'sample'},
            ],
          },
        };
      case 'config.validate':
        return {
          'result': {'issues': const <Object>[]},
        };
      case 'config.apply':
      case 'engine.start':
      case 'provider.update':
      case 'provider.sideLoad':
      case 'provider.healthCheck':
        return {'result': const <String, dynamic>{}};
      case 'proxy.select':
        if (params['group'] == concordLockdownGroup) {
          selectedMain = params['proxy'] as String;
        } else if (params['group'] == concordUdpCarrierGroup) {
          selectedUdp = params['proxy'] as String;
        }
        return {'result': const <String, dynamic>{}};
      case 'proxy.groups':
        return {
          'result': {
            'nodes': [
              {'name': 'NodeNaive', 'type': 'naive'},
              {'name': 'NodeHy2', 'type': 'hysteria2'},
              {'name': 'NodeNoUdp', 'type': 'http'},
              {'name': 'REJECT', 'type': 'reject'},
            ],
            'groups': [
              {
                'name': concordLockdownGroup,
                'type': 'select',
                'now': selectedMain,
                'all': ['Nested', 'NodeNaive', 'NodeNoUdp'],
              },
              {
                'name': 'Nested',
                'type': 'select',
                'now': 'NodeNaive',
                'all': ['NodeNaive'],
              },
              {
                'name': concordUdpCarrierGroup,
                'type': 'select',
                'now': selectedUdp,
                'all': ['NodeHy2', 'REJECT'],
                'hidden': true,
              },
            ],
            'order': [concordLockdownGroup, 'Nested', concordUdpCarrierGroup],
          },
        };
      case 'proxy.states':
        return {
          'result': {
            'proxies': [
              {'name': 'NodeNaive', 'udp': false, 'alive': true},
              {'name': 'NodeHy2', 'udp': true, 'alive': true},
              {'name': 'NodeNoUdp', 'udp': false, 'alive': true},
            ],
          },
        };
      case 'proxy.definition':
        final name = params['name'] as String;
        if (name == 'NodeNaive' || name == 'NodeHy2') {
          return {
            'result': {
              'proxy': {'server': 'edge.example.com'},
            },
          };
        }
        return {
          'result': {
            'proxy': {'server': 'other.example.com'},
          },
        };
      case 'delay.test':
        return {
          'result': {
            'name': params['proxy'],
            'url': params['url'],
            'value': 25,
          },
        };
      case 'provider.list':
        return {
          'result': {
            'providers': [
              {'name': 'sub', 'type': 'proxy', 'count': 2},
            ],
          },
        };
      case 'provider.get':
        return {
          'result': {'name': params['name'], 'type': 'proxy', 'count': 2},
        };
      case 'rule.list':
        return {
          'result': {
            'rules': [
              {'type': 'MATCH', 'payload': '', 'target': 'REJECT'},
            ],
          },
        };
      case 'convert.decodeLinks':
        return {
          'result': {
            'results': [
              [
                {'name': 'Decoded', 'type': 'trojan'},
              ],
              'non-list-entry',
            ],
          },
        };
      case 'convert.encodeLinks':
        return {
          'result': {
            'links': ['trojan://secret@example.com:443#Decoded'],
          },
        };
      default:
        return {
          'error': {'code': -32601, 'message': 'unknown method: $method'},
        };
    }
  }

  List<int> _hmac(List<int> key, int role, List<int> init, List<int> resp) {
    final data = BytesBuilder(copy: false)
      ..add(utf8.encode('concord-ipc/1'))
      ..addByte(role)
      ..add(init)
      ..add(resp);
    return Hmac(sha256, key).convert(data.takeBytes()).bytes;
  }

  Future<void> _writeFrame(Socket socket, List<int> body) {
    final header = ByteData(4)..setUint32(0, body.length, Endian.little);
    socket.add(header.buffer.asUint8List());
    socket.add(body);
    return socket.flush();
  }

  Future<Uint8List> _readFrame(ChunkedStreamReader<int> reader) async {
    final header = await reader.readBytes(4);
    if (header.length != 4) throw const FormatException('EOF');
    final len = ByteData.sublistView(header).getUint32(0, Endian.little);
    return reader.readBytes(len);
  }
}

void main() {
  const sampleProfile = '''
proxies:
  - {name: NodeNaive, type: naive, server: edge.example.com, port: 443, username: u, password: p}
  - {name: NodeHy2, type: hysteria2, server: edge.example.com, port: 443, password: p}
  - {name: NodeNoUdp, type: http, server: other.example.com, port: 8080}
proxy-providers:
  sub:
    type: file
    path: ./sub.yaml
  win-sub:
    type: file
    path: .\\nested\\win.yaml
  abs-sub:
    type: file
    path: /etc/hosts
  escape-sub:
    type: file
    path: ../outside.yaml
''';

  test(
    'exercises full ConcordPolicySession lifecycle and RPC methods',
    () async {
      final callerHome = await Directory.systemTemp.createTemp(
        'myntra-caller-',
      );
      final geoSrc = await Directory.systemTemp.createTemp('myntra-geo-');
      addTearDown(() async {
        if (await callerHome.exists()) await callerHome.delete(recursive: true);
        if (await geoSrc.exists()) await geoSrc.delete(recursive: true);
      });

      final callerConfig = File('${callerHome.path}/config.yaml');
      await callerConfig.writeAsString('# untouched\n');
      await File('${callerHome.path}/sub.yaml').writeAsString('proxies: []\n');
      await Directory('${callerHome.path}/nested').create();
      await File(
        '${callerHome.path}/nested/win.yaml',
      ).writeAsString('proxies: []\n');
      await File('${geoSrc.path}/cn_domain.mrs').writeAsBytes([1]);
      await File('${geoSrc.path}/cn_ip.mrs').writeAsBytes([2]);

      final peer = _MockConcordPeer();
      final session = await ConcordPolicySession.start(
        executable: 'unused',
        sourceYaml: sampleProfile,
        homeDir: callerHome,
        geodataSourceDir: geoSrc,
        processLauncher: peer.launch,
      );
      addTearDown(session.close);

      expect(session.routingMode, ConcordRoutingMode.global);
      expect(session.policy.content, isNotEmpty);
      expect(session.warnings, isNotEmpty);
      expect(session.activeUdpCarrier, 'NodeHy2');
      expect(session.selections[concordUdpCarrierGroup], 'NodeHy2');
      expect(await File('${session.home.path}/sub.yaml').exists(), isTrue);
      expect(
        await File('${session.home.path}/nested/win.yaml').exists(),
        isTrue,
      );

      expect((await session.capabilities())['version'], 'concord-test');
      expect((await session.lastWarnings()).single['code'], 'test_warning');

      final proxies = await session.getProxiesData();
      expect(proxies.all, contains(concordLockdownGroup));

      await expectLater(
        session.selectProxy(concordUdpCarrierGroup, 'NodeHy2'),
        throwsArgumentError,
      );

      await session.selectProxy(concordLockdownGroup, 'Nested');
      expect(session.activeUdpCarrier, 'NodeHy2');

      await session.selectProxy(concordLockdownGroup, 'NodeNoUdp');
      expect(session.activeUdpCarrier, isNull);
      expect(peer.selectedUdp, 'REJECT');

      final delay = await session.testDelay(
        'NodeNoUdp',
        url: 'https://example.com',
        expectedStatus: '204',
      );
      expect(delay.value, 25);

      expect((await session.listProviders()).single.name, 'sub');
      expect((await session.updateProvider('sub')).count, 2);
      expect((await session.sideLoadProvider('sub', 'proxies: []')).count, 2);
      await session.healthCheckProvider('sub');

      final rules = await session.listRules();
      expect(rules.single.target, 'REJECT');

      await session.setRoutingMode(ConcordRoutingMode.global);
      await session.setRoutingMode(ConcordRoutingMode.chinaDirect);
      expect(session.routingMode, ConcordRoutingMode.chinaDirect);

      final decoded = await session.decodeShareLinks(['trojan://a']);
      expect(decoded.first.single['name'], 'Decoded');
      expect(decoded.last, isEmpty);

      final encoded = await session.encodeShareLinks([
        {'name': 'Decoded', 'type': 'trojan'},
      ]);
      expect(encoded.single, startsWith('trojan://'));

      final sessionHome = session.home;
      await session.close();
      expect(sessionHome.existsSync(), isFalse);
      expect(callerConfig.readAsStringSync(), '# untouched\n');
    },
  );

  test('fails cleanly when config.validate reports issues', () async {
    final peer = _MockConcordPeer(
      handlers: {
        'config.validate': (_) => {
          'result': {
            'issues': [
              {'message': 'bad proxy entry'},
            ],
          },
        },
      },
    );

    await expectLater(
      ConcordPolicySession.start(
        executable: 'unused',
        sourceYaml: sampleProfile,
        processLauncher: peer.launch,
      ),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('bad proxy entry'),
        ),
      ),
    );
  });

  test(
    'fails cleanly when engine fails to start or RPC returns error',
    () async {
      final badEngine = _MockConcordPeer(
        handlers: {
          'core.hello': (_) => {
            'result': {
              'protocol': 1,
              'engine': {
                'state': 'stopped',
                'faults': ['bind failed'],
              },
            },
          },
        },
      );
      await expectLater(
        ConcordPolicySession.start(
          executable: 'unused',
          sourceYaml: sampleProfile,
          processLauncher: badEngine.launch,
        ),
        throwsStateError,
      );

      final rpcErr = _MockConcordPeer(
        handlers: {
          'engine.start': (_) => {
            'error': {'code': -32000, 'message': 'engine boom'},
          },
        },
      );
      await expectLater(
        ConcordPolicySession.start(
          executable: 'unused',
          sourceYaml: sampleProfile,
          processLauncher: rpcErr.launch,
        ),
        throwsStateError,
      );
    },
  );
}
