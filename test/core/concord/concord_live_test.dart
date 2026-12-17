import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/core/concord/concord.dart';
import 'package:flutter_test/flutter_test.dart';

String? _findConcordExecutable() {
  final binary = Platform.isWindows ? 'concord.exe' : 'concord';
  final candidates = [
    'concord/target/debug/$binary',
    'concord/target/release/$binary',
  ];
  for (final path in candidates) {
    if (File(path).existsSync()) {
      return File(path).absolute.path;
    }
  }
  return null;
}

final class _MockHttpProxy {
  final ServerSocket _server;
  int connectCount = 0;
  final List<String> targets = [];

  _MockHttpProxy._(this._server);

  int get port => _server.port;

  static Future<_MockHttpProxy> start() async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final proxy = _MockHttpProxy._(server);
    unawaited(proxy._serve());
    return proxy;
  }

  Future<void> _serve() async {
    await for (final client in _server) {
      unawaited(_handle(client));
    }
  }

  Future<void> _handle(Socket client) async {
    Socket? upstream;
    try {
      final buffer = BytesBuilder();
      final completer = Completer<Uint8List>();
      late StreamSubscription<Uint8List> sub;
      sub = client.listen(
        (chunk) {
          buffer.add(chunk);
          final bytes = buffer.toBytes();
          final text = ascii.decode(bytes, allowInvalid: true);
          final headerEnd = text.indexOf('\r\n\r\n');
          if (headerEnd >= 0 && !completer.isCompleted) {
            sub.pause();
            completer.complete(bytes);
          }
        },
        onError: (_) {
          if (!completer.isCompleted) completer.complete(Uint8List(0));
        },
        onDone: () {
          if (!completer.isCompleted) completer.complete(Uint8List(0));
        },
      );
      final reqBytes = await completer.future.timeout(
        const Duration(seconds: 5),
      );
      if (reqBytes.isEmpty) {
        await sub.cancel();
        client.destroy();
        return;
      }
      final reqText = ascii.decode(reqBytes, allowInvalid: true);
      final firstLine = reqText.split('\r\n').first;
      final parts = firstLine.split(' ');
      if (parts.length < 2) {
        await sub.cancel();
        client.destroy();
        return;
      }
      final method = parts[0];
      final target = parts[1];
      connectCount++;
      targets.add(target);

      if (method == 'CONNECT') {
        final colon = target.lastIndexOf(':');
        final host = target.substring(0, colon);
        final port = int.parse(target.substring(colon + 1));
        upstream = await Socket.connect(host, port);
        client.add(ascii.encode('HTTP/1.1 200 Connection Established\r\n\r\n'));
        await client.flush();
        final headerEnd = reqText.indexOf('\r\n\r\n') + 4;
        if (reqBytes.length > headerEnd) {
          upstream.add(reqBytes.sublist(headerEnd));
        }
        sub.onData((data) => upstream?.add(data));
        sub.onDone(() => upstream?.close());
        sub.resume();
        await upstream
            .listen(
              client.add,
              onDone: () => client.close(),
              onError: (_) => client.destroy(),
            )
            .asFuture<void>();
        await sub.cancel();
      } else {
        await sub.cancel();
        final uri = Uri.parse(target);
        upstream = await Socket.connect(
          uri.host,
          uri.port == 0 ? 80 : uri.port,
        );
        final path = uri.path.isEmpty ? '/' : uri.path;
        final rewritten = reqText.replaceFirst(
          firstLine,
          '$method $path HTTP/1.1',
        );
        upstream.add(ascii.encode(rewritten));
        await upstream.flush();
        await upstream
            .listen(
              client.add,
              onDone: () => client.close(),
              onError: (_) => client.destroy(),
            )
            .asFuture<void>();
      }
    } catch (_) {
      client.destroy();
      upstream?.destroy();
    }
  }

  Future<void> close() => _server.close();
}

final class _MockSocks5UdpProxy {
  final ServerSocket _tcpServer;
  final RawDatagramSocket _udpRelay;
  int udpPacketCount = 0;

  _MockSocks5UdpProxy._(this._tcpServer, this._udpRelay);

  int get port => _tcpServer.port;

  static Future<_MockSocks5UdpProxy> start() async {
    final tcp = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final udp = await RawDatagramSocket.bind(InternetAddress.loopbackIPv4, 0);
    final proxy = _MockSocks5UdpProxy._(tcp, udp);
    unawaited(proxy._serveTcp());
    proxy._serveUdp();
    return proxy;
  }

  Future<void> _serveTcp() async {
    await for (final client in _tcpServer) {
      unawaited(_handleTcp(client));
    }
  }

  Future<void> _handleTcp(Socket client) async {
    try {
      final stream = client.asBroadcastStream();
      final greeting = await stream.first.timeout(const Duration(seconds: 5));
      if (greeting.isEmpty || greeting[0] != 5) {
        client.destroy();
        return;
      }
      client.add([5, 0]);
      await client.flush();
      final req = await stream.first.timeout(const Duration(seconds: 5));
      if (req.length < 4 || req[0] != 5) {
        client.destroy();
        return;
      }
      final cmd = req[1];
      if (cmd == 3) {
        final relayPort = _udpRelay.port;
        client.add([
          5,
          0,
          0,
          1,
          127,
          0,
          0,
          1,
          (relayPort >> 8) & 0xff,
          relayPort & 0xff,
        ]);
        await client.flush();
        await stream.drain<void>();
      } else {
        client.add([5, 7, 0, 1, 0, 0, 0, 0, 0, 0]);
        await client.close();
      }
    } catch (_) {
      client.destroy();
    }
  }

  void _serveUdp() {
    _udpRelay.listen((event) async {
      if (event != RawSocketEvent.read) return;
      final dg = _udpRelay.receive();
      if (dg == null || dg.data.length < 10) return;
      if (dg.data[3] != 1) return;
      final dstIp = InternetAddress.fromRawAddress(dg.data.sublist(4, 8));
      final dstPort = (dg.data[8] << 8) | dg.data[9];
      final payload = dg.data.sublist(10);
      udpPacketCount++;
      final clientAddr = dg.address;
      final clientPort = dg.port;
      final upstream = await RawDatagramSocket.bind(
        InternetAddress.loopbackIPv4,
        0,
      );
      upstream.send(payload, dstIp, dstPort);
      final replyCompleter = Completer<Uint8List?>();
      late StreamSubscription<RawSocketEvent> sub;
      sub = upstream.listen((ev) {
        if (ev == RawSocketEvent.read) {
          final resp = upstream.receive();
          if (resp != null && !replyCompleter.isCompleted) {
            replyCompleter.complete(resp.data);
          }
        }
      });
      final reply = await replyCompleter.future.timeout(
        const Duration(seconds: 2),
        onTimeout: () => null,
      );
      await sub.cancel();
      upstream.close();
      if (reply != null) {
        final header = Uint8List.fromList([
          0,
          0,
          0,
          1,
          ...dstIp.rawAddress,
          (dstPort >> 8) & 0xff,
          dstPort & 0xff,
          ...reply,
        ]);
        _udpRelay.send(header, clientAddr, clientPort);
      }
    });
  }

  Future<void> close() async {
    _udpRelay.close();
    await _tcpServer.close();
  }
}

Future<String> _httpGetViaProxy(int proxyPort, String url) async {
  final client = HttpClient()..findProxy = (_) => 'PROXY 127.0.0.1:$proxyPort';
  try {
    final req = await client.getUrl(Uri.parse(url));
    final resp = await req.close().timeout(const Duration(seconds: 5));
    return await resp.transform(utf8.decoder).join();
  } finally {
    client.close(force: true);
  }
}

Future<String?> _udpRoundTripViaSocks5({
  required int socksPort,
  required String targetIp,
  required int targetPort,
  required String message,
}) async {
  final tcp = await Socket.connect(InternetAddress.loopbackIPv4, socksPort);
  final udp = await RawDatagramSocket.bind(InternetAddress.loopbackIPv4, 0);
  try {
    final stream = tcp.asBroadcastStream();
    tcp.add([5, 1, 0]);
    await tcp.flush();
    final authReply = await stream.first.timeout(const Duration(seconds: 3));
    if (authReply.length < 2 || authReply[1] != 0) return null;

    tcp.add([5, 3, 0, 1, 0, 0, 0, 0, 0, 0]);
    await tcp.flush();
    final assocReply = await stream.first.timeout(const Duration(seconds: 3));
    if (assocReply.length < 10 || assocReply[1] != 0) return null;
    final relayIp = InternetAddress.fromRawAddress(assocReply.sublist(4, 8));
    final relayPort = (assocReply[8] << 8) | assocReply[9];

    final dst = InternetAddress(targetIp);
    final packet = Uint8List.fromList([
      0,
      0,
      0,
      1,
      ...dst.rawAddress,
      (targetPort >> 8) & 0xff,
      targetPort & 0xff,
      ...utf8.encode(message),
    ]);
    udp.send(packet, relayIp, relayPort);

    final completer = Completer<String?>();
    late StreamSubscription<RawSocketEvent> sub;
    sub = udp.listen((ev) {
      if (ev == RawSocketEvent.read) {
        final dg = udp.receive();
        if (dg != null && dg.data.length > 10 && !completer.isCompleted) {
          completer.complete(utf8.decode(dg.data.sublist(10)));
        }
      }
    });
    final result = await completer.future.timeout(
      const Duration(milliseconds: 800),
      onTimeout: () => null,
    );
    await sub.cancel();
    return result;
  } finally {
    udp.close();
    tcp.destroy();
  }
}

void main() {
  final concordExe = _findConcordExecutable();
  final skipReason = concordExe == null
      ? 'concord binary not built (run make concord-core)'
      : null;

  group('Concord live Unit C+D verification', () {
    test('routes TCP through selected outbound and switches live', () async {
      final origin = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      origin.listen((req) {
        req.response.write('origin-ok');
        req.response.close();
      });
      final proxyA = await _MockHttpProxy.start();
      final proxyB = await _MockHttpProxy.start();

      final yaml =
          '''
proxies:
  - {name: NodeA, type: http, server: 127.0.0.1, port: ${proxyA.port}}
  - {name: NodeB, type: http, server: 127.0.0.1, port: ${proxyB.port}}
''';
      final session = await ConcordPolicySession.start(
        executable: concordExe!,
        sourceYaml: yaml,
        includeLanRules: false,
      );
      try {
        final url = 'http://127.0.0.1:${origin.port}/ping';
        expect(await _httpGetViaProxy(session.mixedPort, url), 'origin-ok');
        expect(proxyA.connectCount, greaterThanOrEqualTo(1));
        expect(proxyB.connectCount, 0);

        await session.selectProxy(concordLockdownGroup, 'NodeB');
        final prevA = proxyA.connectCount;
        expect(await _httpGetViaProxy(session.mixedPort, url), 'origin-ok');
        expect(proxyB.connectCount, greaterThanOrEqualTo(1));
        expect(proxyA.connectCount, prevA);
      } finally {
        await session.close();
        await proxyA.close();
        await proxyB.close();
        await origin.close(force: true);
      }
    }, skip: skipReason);

    test(
      'pairs same-host UDP carrier and rejects UDP when unavailable',
      () async {
        final echoServer = await RawDatagramSocket.bind(
          InternetAddress.loopbackIPv4,
          0,
        );
        var echoHits = 0;
        echoServer.listen((ev) {
          if (ev == RawSocketEvent.read) {
            final dg = echoServer.receive();
            if (dg != null) {
              echoHits++;
              echoServer.send(dg.data, dg.address, dg.port);
            }
          }
        });

        final httpSameHost = await _MockHttpProxy.start();
        final socksUdpSameHost = await _MockSocks5UdpProxy.start();
        final httpLonelyHost = await _MockHttpProxy.start();

        final yaml =
            '''
proxies:
  - {name: Edge HTTP, type: http, server: 127.0.0.1, port: ${httpSameHost.port}}
  - {name: Edge UDP, type: socks5, server: 127.0.0.1, port: ${socksUdpSameHost.port}, udp: true}
  - {name: Lonely HTTP, type: http, server: 127.0.0.2, port: ${httpLonelyHost.port}}
''';
        final session = await ConcordPolicySession.start(
          executable: concordExe!,
          sourceYaml: yaml,
          includeLanRules: false,
        );
        try {
          expect(session.activeUdpCarrier, 'Edge UDP');
          final echoed = await _udpRoundTripViaSocks5(
            socksPort: session.mixedPort,
            targetIp: '127.0.0.1',
            targetPort: echoServer.port,
            message: 'hello-udp',
          );
          expect(echoed, 'hello-udp');
          expect(socksUdpSameHost.udpPacketCount, greaterThanOrEqualTo(1));

          await session.selectProxy(concordLockdownGroup, 'Lonely HTTP');
          expect(session.activeUdpCarrier, isNull);
          final hitsBefore = echoHits;
          final blocked = await _udpRoundTripViaSocks5(
            socksPort: session.mixedPort,
            targetIp: '127.0.0.1',
            targetPort: echoServer.port,
            message: 'must-reject',
          );
          expect(blocked, isNull);
          expect(echoHits, hitsBefore);
        } finally {
          await session.close();
          echoServer.close();
          await httpSameHost.close();
          await socksUdpSameHost.close();
          await httpLonelyHost.close();
        }
      },
      skip: skipReason,
    );

    test(
      'applies Safeguard, pinned rules, China-direct MRS + AS132203, delays, providers, and share links',
      () async {
        final origin = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        origin.listen((req) {
          req.response.statusCode = 204;
          req.response.close();
        });
        final proxyA = await _MockHttpProxy.start();
        final proxyB = await _MockHttpProxy.start();

        final homeDir = await Directory.systemTemp.createTemp(
          'myntra-profile-home-',
        );
        final originalConfig = File('${homeDir.path}/config.yaml');
        await originalConfig.writeAsString('# user original config\n');
        await File('${homeDir.path}/sub.yaml').writeAsString('''
proxies:
  - {name: ProvNode1, type: http, server: 127.0.0.1, port: ${proxyB.port}}
''');

        final yaml =
            '''
proxies:
  - {name: NodeA, type: http, server: 127.0.0.1, port: ${proxyA.port}}
  - {name: NodeB, type: http, server: 127.0.0.1, port: ${proxyB.port}}
proxy-providers:
  local-sub:
    type: file
    path: ./sub.yaml
proxy-groups:
  - {name: StreamGroup, type: select, proxies: [NodeB]}
rules:
  - DOMAIN-SUFFIX,pinned.test,StreamGroup
  - MATCH,NodeA
''';

        final geodataDir = Directory('core/geodata');
        final session = await ConcordPolicySession.start(
          executable: concordExe!,
          sourceYaml: yaml,
          homeDir: homeDir,
          includeLanRules: false,
          geodataSourceDir: geodataDir.existsSync() ? geodataDir : null,
        );
        try {
          final rules = await session.listRules();
          expect(
            rules.any(
              (r) =>
                  r.payload == 'anthropic.com' &&
                  r.target == concordSafeguardGroup,
            ),
            isTrue,
          );
          expect(
            rules.any(
              (r) => r.payload == 'pinned.test' && r.target == 'StreamGroup',
            ),
            isTrue,
          );
          expect(rules.last.type.toUpperCase(), 'MATCH');
          expect(rules.last.target, 'REJECT');

          final delay = await session.testDelay(
            'NodeA',
            url: 'http://127.0.0.1:${origin.port}/generate_204',
          );
          expect(delay.value, greaterThan(0));

          final providers = await session.listProviders();
          expect(
            providers.any((p) => p.name == 'local-sub' && p.count == 1),
            isTrue,
          );

          final updated = await session.sideLoadProvider(
            'local-sub',
            'proxies:\n'
                '  - {name: ProvNode1, type: http, server: 127.0.0.1, port: ${proxyA.port}}\n'
                '  - {name: ProvNode2, type: http, server: 127.0.0.1, port: ${proxyB.port}}\n',
          );
          expect(updated.count, 2);

          final decoded = await session.decodeShareLinks([
            'naive+https://user:pass@edge.example.com:443#NaiveH2',
            'naive+quic://user:pass@edge.example.com:443#NaiveH3',
            'hysteria2://secret@edge.example.com:443?sni=edge.example.com#Hy2',
            'trojan://secret@edge.example.com:443#Trojan',
            'vless://11111111-1111-1111-1111-111111111111@edge.example.com:443?type=tcp#Vless',
          ]);
          expect(decoded, hasLength(5));
          for (final entry in decoded) {
            expect(entry, isNotEmpty);
          }

          await session.setRoutingMode(ConcordRoutingMode.chinaDirect);
          final chinaRules = await session.listRules();
          expect(
            chinaRules.any(
              (r) =>
                  r.payload == concordAs132203Provider && r.target == 'DIRECT',
            ),
            isTrue,
          );
          if (geodataDir.existsSync()) {
            expect(
              chinaRules.any(
                (r) =>
                    r.payload == concordCnDomainProvider &&
                    r.target == 'DIRECT',
              ),
              isTrue,
            );
            expect(
              chinaRules.any(
                (r) => r.payload == concordCnIpProvider && r.target == 'DIRECT',
              ),
              isTrue,
            );
          }
          expect(
            chinaRules.any(
              (r) => r.type.toUpperCase() == 'MATCH' && r.target == 'DIRECT',
            ),
            isFalse,
          );
        } finally {
          await session.close();
          expect(homeDir.existsSync(), isTrue);
          expect(originalConfig.readAsStringSync(), '# user original config\n');
          await homeDir.delete(recursive: true);
          await proxyA.close();
          await proxyB.close();
          await origin.close(force: true);
        }
      },
      skip: skipReason,
    );
  });
}
