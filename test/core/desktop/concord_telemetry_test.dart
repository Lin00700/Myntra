import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/core/desktop/concord_core_handler.dart';
import 'package:fl_clash/core/desktop/concord_diagnostics.dart';
import 'package:fl_clash/core/desktop/concord_mappers.dart';
import 'package:fl_clash/core/desktop/concord_rpc.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

final class _ScriptedTransport implements ConcordFrameTransport {
  final _incoming = StreamController<Uint8List>();
  late final StreamIterator<Uint8List> _reader = StreamIterator<Uint8List>(
    _incoming.stream,
  );
  final List<Map<String, Object?>> sent = [];
  final Map<String, int> subsByMethod = {};
  int _nextSub = 1;
  bool closed = false;

  void push(Map<String, Object?> msg) {
    if (!_incoming.isClosed) {
      _incoming.add(Uint8List.fromList(utf8.encode(jsonEncode(msg))));
    }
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
    final msg = Map<String, Object?>.from(jsonDecode(utf8.decode(body)) as Map);
    sent.add(msg);
    final id = msg['id'];
    final method = msg['method'] as String?;
    if (id == null || method == null) {
      return;
    }
    switch (method) {
      case 'traffic.watch':
        final sub = _nextSub++;
        final onlyProxy = (msg['params'] as Map?)?['onlyProxy'] == true;
        subsByMethod[onlyProxy ? 'traffic.proxy' : 'traffic.all'] = sub;
        push({
          'jsonrpc': '2.0',
          'id': id,
          'result': {
            'sub': sub,
            'snapshot': onlyProxy
                ? {'up': 10, 'down': 20, 'totalUp': 100, 'totalDown': 200}
                : {'up': 30, 'down': 40, 'totalUp': 300, 'totalDown': 400},
          },
        });
      case 'connection.watch':
        final sub = _nextSub++;
        subsByMethod['connection.watch'] = sub;
        push({
          'jsonrpc': '2.0',
          'id': id,
          'result': {
            'sub': sub,
            'snapshot': {
              'connections': [
                {
                  'id': 1,
                  'start': 1700000000000,
                  'network': 'tcp',
                  'sourceIp': '127.0.0.1',
                  'sourcePort': 50000,
                  'destinationIp': '1.1.1.1',
                  'destinationPort': 443,
                  'host': 'example.com',
                  'inboundType': 'mixed',
                  'chains': ['NodeA', 'Proxy'],
                  'rule': 'DOMAIN',
                  'rulePayload': 'example.com',
                  'ruleIndex': 0,
                  'upload': 128,
                  'download': 256,
                  'dnsQueries': [42],
                },
              ],
            },
          },
        });
      case 'dns.watch':
      case 'events.watch':
      case 'log.watch':
        final sub = _nextSub++;
        subsByMethod[method] = sub;
        push({
          'jsonrpc': '2.0',
          'id': id,
          'result': {'sub': sub},
        });
      case 'route.watch':
        final sub = _nextSub++;
        subsByMethod[method] = sub;
        push({
          'jsonrpc': '2.0',
          'id': id,
          'result': {
            'sub': sub,
            'snapshot': {'epoch': 3, 'version': 7, 'running': true},
          },
        });
      case 'core.stats':
        push({
          'jsonrpc': '2.0',
          'id': id,
          'result': {'rss': 42000000},
        });
      case 'usage.take':
        push({
          'jsonrpc': '2.0',
          'id': id,
          'result': {
            'id': 9,
            'entries': [
              {
                'slot': 1700000100000,
                'app': 'curl',
                'domain': 'example.com',
                'host': 'example.com',
                'node': 'NodeA',
                'direct': false,
                'up': 1000,
                'down': 2000,
              },
            ],
          },
        });
      case 'usage.ack':
      case 'traffic.reset':
      case 'connection.close':
      case 'dns.clearCache':
      case 'core.releaseMemory':
      case 'geo.update':
      case 'provider.update':
        push({'jsonrpc': '2.0', 'id': id, 'result': <String, Object?>{}});
      case 'rule.list':
        push({
          'jsonrpc': '2.0',
          'id': id,
          'result': {
            'rules': [
              {'type': 'DOMAIN', 'payload': 'example.com', 'proxy': 'Proxy'},
              {'type': 'MATCH', 'payload': '', 'proxy': 'REJECT'},
            ],
          },
        });
      case 'provider.list':
        push({
          'jsonrpc': '2.0',
          'id': id,
          'result': {
            'providers': [
              {
                'name': 'corp',
                'type': 'Proxy',
                'vehicleType': 'HTTP',
                'count': 5,
                'path': 'providers/corp.yaml',
                'updatedAt': 1700000000000,
                'subscriptionInfo': {
                  'upload': 10,
                  'download': 20,
                  'total': 100,
                  'expire': 1800000000,
                },
              },
            ],
          },
        });
      case 'probe.outboundIp':
        push({
          'jsonrpc': '2.0',
          'id': id,
          'result': {
            'url': 'https://www.cloudflare.com/cdn-cgi/trace',
            'body': 'ip=203.0.113.5\nloc=US\n',
            'delay': 55,
            'chains': ['NodeA'],
            'epoch': 3,
            'version': 7,
          },
        });
      case 'probe.services':
        push({
          'jsonrpc': '2.0',
          'id': id,
          'result': {
            'items': [
              {
                'name': 'google',
                'status': 'available',
                'region': 'US',
                'ip': '203.0.113.5',
                'delay': 40,
                'chains': ['NodeA'],
                'checkedAt': 1700000000000,
                'epoch': 3,
                'version': 7,
              },
            ],
          },
        });
      default:
        push({'jsonrpc': '2.0', 'id': id, 'result': <String, Object?>{}});
    }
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
  test('scrubs panel tokens and private keys in concordLogEntryToLog', () {
    final log = concordLogEntryToLog({
      'level': 'warn',
      'time': 1700000000000,
      'text':
          'auth failed token=mtx_secretToken123 -----BEGIN PRIVATE KEY-----\nabc\n-----END PRIVATE KEY-----',
    });
    expect(log.logLevel, LogLevel.warning);
    expect(log.payload, isNot(contains('mtx_secretToken123')));
    expect(log.payload, contains('mtx_…'));
    expect(log.payload, contains('<private-key>'));
  });

  test(
    'streams Unit G+H telemetry, connections, DNS, logs, events, probes and dispatches CoreMethods',
    () async {
      final transport = _ScriptedTransport();
      final rpc = ConcordRpcClient(transport);
      final events = <CoreEvent>[];
      final bridge = ConcordTelemetryBridge(rpc, emit: events.add);
      addTearDown(() async {
        await bridge.close();
        await rpc.close();
      });

      await bridge.start();
      expect(bridge.getTraffic(false), const Traffic(up: 30, down: 40));
      expect(bridge.getTotalTraffic(true), const Traffic(up: 100, down: 200));
      expect(bridge.getConnectionCount(), 1);
      expect(bridge.getConnections().single.metadata.host, 'example.com');

      final memory = await bridge.getMemoryStats();
      expect(memory.rss, 42000000);

      final nodes = await bridge.getNodeTraffic();
      expect(nodes['NodeA']?.upload, 1000);
      expect(nodes['NodeA']?.download, 2000);
      expect(nodes['NodeA']?.quarterHours[1700000100], 3000);
      expect(
        transport.sent.any(
          (m) => m['method'] == 'usage.ack' && (m['params'] as Map)['id'] == 9,
        ),
        isTrue,
      );

      final rules = await bridge.getRules();
      expect(rules.length, 2);
      expect(rules.holds(0, type: 'DOMAIN', payload: 'example.com'), isTrue);

      final providers = await bridge.getExternalProviders();
      expect(providers.single.name, 'corp');
      expect(providers.single.subscriptionInfo?.total, 100);

      final route = await bridge.watchRoute(true);
      expect(route.coreEpoch, 3);
      expect(route.routeVersion, 7);
      expect(route.running, isTrue);

      final outbound = await bridge.outboundIp(
        const OutboundIpParams(
          proxyName: 'NodeA',
          urls: ['https://www.cloudflare.com/cdn-cgi/trace'],
          timeout: 5000,
        ),
      );
      expect(outbound.chains, ['NodeA']);
      expect(outbound.coreEpoch, 3);

      final services = await bridge.serviceCheck(
        const ServiceCheckParams(
          proxyName: 'NodeA',
          names: ['google'],
          timeout: 5000,
        ),
      );
      expect(services.single.status, 'available');

      // Push connection delta with opened + counters + closed in same batch
      transport.push({
        'jsonrpc': '2.0',
        'method': r'$/event',
        'params': {
          'sub': transport.subsByMethod['connection.watch'],
          'seq': 1,
          'data': [
            {
              'opened': [
                {
                  'id': 2,
                  'start': 1700000001000,
                  'network': 'tcp',
                  'sourceIp': '127.0.0.1',
                  'sourcePort': 50001,
                  'destinationPort': 443,
                  'host': 'failed.example',
                  'inboundType': 'mixed',
                  'chains': ['NodeA'],
                  'rule': 'MATCH',
                  'rulePayload': '',
                  'upload': 0,
                  'download': 0,
                  'failure': {'kind': 'timeout', 'message': 'dial timeout'},
                },
              ],
              'counters': [
                {'id': 1, 'upload': 512, 'download': 1024},
              ],
              'closed': [1, 2],
              'ended': [
                {
                  'id': 1,
                  'reason': 'finished',
                  'endedAt': 1700000002000,
                  'message': '',
                },
              ],
            },
          ],
        },
      });

      // Push DNS, log, and events.watch notifications
      await bridge.startLog(level: LogLevel.info);
      transport.push({
        'jsonrpc': '2.0',
        'method': r'$/event',
        'params': {
          'sub': transport.subsByMethod['dns.watch'],
          'seq': 1,
          'data': [
            {
              'id': 42,
              'domain': 'example.com',
              'type': 'A',
              'initiator': 'app',
              'upstream': '1.1.1.1',
              'cached': false,
              'answers': ['93.184.216.34'],
              'rcode': 'NOERROR',
              'delay': 12,
              'time': 1700000000500,
            },
          ],
        },
      });
      transport.push({
        'jsonrpc': '2.0',
        'method': r'$/event',
        'params': {
          'sub': transport.subsByMethod['log.watch'],
          'seq': 1,
          'data': [
            {
              'level': 'info',
              'time': 1700000000600,
              'text': 'hello mtx_secret1',
            },
          ],
        },
      });
      transport.push({
        'jsonrpc': '2.0',
        'method': r'$/event',
        'params': {
          'sub': transport.subsByMethod['events.watch'],
          'seq': 1,
          'data': [
            {
              'type': 'resourceUpdate',
              'kind': 'geo',
              'name': 'MMDB',
              'phase': 'updated',
            },
            {
              'type': 'resourceUpdate',
              'kind': 'proxyProvider',
              'name': 'corp',
              'phase': 'updated',
            },
            {'type': 'dialerLoop', 'name': 'LoopNode'},
          ],
        },
      });

      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bridge.getConnectionCount(), 0);
      final requestEvent = events.firstWhere(
        (e) => e.type == CoreEventType.request,
      );
      final decodedRequest = TrackerInfo.fromJson(
        Map<String, dynamic>.from(requestEvent.data as Map),
      );
      expect(decodedRequest.metadata.host, 'failed.example');
      expect(decodedRequest.failure?.kind, ConnectionFailureKind.timeout);
      expect(events.any((e) => e.type == CoreEventType.requestTraffic), isTrue);
      final dnsEvent = events.firstWhere((e) => e.type == CoreEventType.dns);
      final decodedDns = DnsQuery.fromJson(
        Map<String, dynamic>.from(dnsEvent.data as Map),
      );
      expect(decodedDns.domain, 'example.com');
      expect(events.any((e) => e.type == CoreEventType.geoUpdate), isTrue);
      expect(
        events.any((e) => e.type == CoreEventType.loaded && e.data == 'corp'),
        isTrue,
      );
      expect(
        events.any(
          (e) => e.type == CoreEventType.dialerLoop && e.data == 'LoopNode',
        ),
        isTrue,
      );
      final logEvent = events.firstWhere((e) => e.type == CoreEventType.log);
      expect((logEvent.data as Map)['Payload'], 'hello mtx_…');

      // Verify CoreMethod dispatch adapter
      final memMap = await dispatchConcordTelemetryMethod(
        bridge,
        method: CoreMethod.coreMemory,
      );
      expect((memMap as Map)['rss'], 42000000);
      final speedMap = await dispatchConcordTelemetryMethod(
        bridge,
        method: CoreMethod.trafficCurrent,
        arguments: false,
      );
      expect((speedMap as Map)['up'], 30);
      final providerList =
          await dispatchConcordTelemetryMethod(
                bridge,
                method: CoreMethod.providerList,
              )
              as List;
      final decodedProvider = ExternalProvider.fromJson(
        Map<String, Object?>.from(providerList.single as Map),
      );
      expect(decodedProvider.subscriptionInfo?.upload, 10);
      expect(decodedProvider.subscriptionInfo?.download, 20);
      expect(decodedProvider.subscriptionInfo?.total, 100);
      expect(decodedProvider.subscriptionInfo?.expire, 1800000000);
    },
  );

  test(
    'covers all ConcordTelemetryBridge methods, mappers, resyncs and CoreMethod dispatch',
    () async {
      final transport = _ScriptedTransport();
      final rpc = ConcordRpcClient(transport);
      final events = <CoreEvent>[];
      final bridge = ConcordTelemetryBridge(rpc, emit: events.add);
      addTearDown(() async {
        await bridge.close();
        await rpc.close();
      });

      await bridge.start();
      expect(bridge.handlesMethod(CoreMethod.coreMemory), isTrue);
      expect(bridge.handlesMethod(CoreMethod.coreInit), isFalse);

      await bridge.invokeMethod(CoreMethod.coreGc);
      await bridge.invokeMethod(CoreMethod.proxyList);
      await bridge.invokeMethod(CoreMethod.providerGet, {'name': 'corp'});
      await bridge.invokeMethod(CoreMethod.providerUpdate, 'corp');
      await bridge.invokeMethod(CoreMethod.providerSideLoad, {
        'name': 'corp',
        'data': 'proxies: []',
      });
      await bridge.invokeMethod(CoreMethod.trafficTotal, true);
      await bridge.invokeMethod(CoreMethod.trafficReset);
      await bridge.invokeMethod(CoreMethod.trafficNodes);
      await bridge.invokeMethod(CoreMethod.connectionList);
      expect(await bridge.invokeMethod(CoreMethod.connectionCount), 1);
      await bridge.invokeMethod(CoreMethod.connectionClose, '1');
      await bridge.invokeMethod(CoreMethod.connectionCloseAll);
      await bridge.invokeMethod(CoreMethod.connectionReset);
      await bridge.invokeMethod(CoreMethod.dnsClearCache);
      await bridge.invokeMethod(CoreMethod.logStart);
      await bridge.invokeMethod(CoreMethod.logStop);
      await bridge.invokeMethod(CoreMethod.ruleList);
      await bridge.invokeMethod(CoreMethod.ruleSetDump, 'rules.yaml');
      await bridge.invokeMethod(CoreMethod.ruleSetCompile, {
        'name': 'ads',
        'url': 'https://example.com/ads.mrs',
      });
      await bridge.invokeMethod(CoreMethod.geoUpdate, 'MMDB');
      await bridge.invokeMethod(CoreMethod.routeWatch, true);
      await bridge.invokeMethod(CoreMethod.routeCheck, {
        'routes': [
          {'host': 'example.com', 'port': 443},
        ],
      });
      await bridge.invokeMethod(CoreMethod.probeOutboundIp, {
        'proxyName': 'NodeA',
        'urls': ['https://example.com'],
        'timeout': 3000,
      });
      await bridge.invokeMethod(CoreMethod.probeServices, {
        'proxyName': 'NodeA',
        'names': ['google'],
        'timeout': 3000,
      });
      await expectLater(
        bridge.invokeMethod(CoreMethod.coreInit),
        throwsUnsupportedError,
      );

      await bridge.flushFakeIp();
      await bridge.getDetailedStats();
      await bridge.getCapabilities();
      await bridge.getLastWarnings();
      expect(bridge.getConnectionsWith((items) => items.length), 1);

      // Trigger resync & dropped counters across streams
      await bridge.startLog(level: LogLevel.debug);
      transport.push({
        'jsonrpc': '2.0',
        'method': r'$/event',
        'params': {
          'sub': transport.subsByMethod['dns.watch'],
          'seq': 1,
          'dropped': 2,
          'data': [],
        },
      });
      transport.push({
        'jsonrpc': '2.0',
        'method': r'$/event',
        'params': {
          'sub': transport.subsByMethod['log.watch'],
          'seq': 1,
          'dropped': 4,
          'data': [],
        },
      });
      for (final key in [
        'traffic.all',
        'traffic.proxy',
        'connection.watch',
        'events.watch',
        'route.watch',
      ]) {
        final sub = transport.subsByMethod[key];
        if (sub != null) {
          transport.push({
            'jsonrpc': '2.0',
            'method': r'$/event',
            'params': {'sub': sub, 'seq': 99, 'resync': true},
          });
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bridge.droppedDns, 2);
      expect(bridge.droppedLogs, 4);

      // Mapper edge cases
      final groups = concordGroupsToProxiesData({
        'groups': [
          {
            'name': 'Proxy',
            'type': 'Selector',
            'now': 'NodeA',
            'all': ['NodeA', 'NodeB'],
            'hidden': false,
          },
        ],
      });
      expect(groups.proxies['Proxy']?['now'], 'NodeA');

      final conn = concordConnectionToTrackerInfo(
        {
          'id': 7,
          'start': 1700000000000,
          'network': 'udp',
          'dnsMode': 'fake-ip',
          'sourceIp': '127.0.0.1',
          'sourcePort': 1234,
          'destinationIp': '8.8.8.8',
          'destinationPort': 53,
          'sniffHost': 'dns.google',
          'chains': ['NodeA'],
          'timing': {
            'accepted': 1700000000000,
            'dnsStart': 1,
            'dnsEnd': 2,
            'routed': 3,
            'dialStart': 4,
            'connected': 5,
            'tls': 6,
            'dialEnd': 7,
          },
        },
        end: concordConnectionEndToModel({
          'reason': 'finished',
          'endedAt': 1700000001000,
          'message': 'ok',
        }),
      );
      expect(conn.metadata.dnsMode, DnsMode.fakeIp);
      expect(conn.timing?.connected, 5);
      expect(conn.end?.reason, ConnectionEndReason.finished);

      expect(
        concordLogEntryToLog({'level': 'trace', 'text': 'a'}).logLevel,
        LogLevel.debug,
      );
      expect(
        concordLogEntryToLog({'level': 'error', 'text': 'b'}).logLevel,
        LogLevel.error,
      );
      expect(
        concordLogEntryToLog({'level': 'silent', 'text': 'c'}).logLevel,
        LogLevel.silent,
      );
      expect(
        concordCoreEventToEvents({
          'type': 'delay',
          'name': 'NodeA',
          'url': 'https://example.com',
          'delay': 42,
        }).single.type,
        CoreEventType.delay,
      );
      expect(
        concordCoreEventToEvents({
          'type': 'resourceUpdate',
          'kind': 'geo',
          'name': 'MMDB',
          'phase': 'failed',
          'error': 'timeout',
        }).single.type,
        CoreEventType.geoUpdate,
      );
    },
  );

  test('live Concord binary telemetry smoke test when binary exists', () async {
    final binary = File('concord/target/debug/concord');
    if (!binary.existsSync()) {
      return;
    }
    final temp = await Directory.systemTemp.createTemp('myntra-concord-live-');
    final profileFile = File('${temp.path}/profile.yaml');
    await profileFile.writeAsString(
      'proxies:\n'
      '  - name: NodeA\n'
      '    type: socks5\n'
      '    server: 127.0.0.1\n'
      '    port: 1080\n',
    );
    final concord = ConcordDesktop(binary.absolute.path);
    final profile = await concord.load(profileFile.path);
    try {
      final telemetry = profile.telemetry!;
      final memory = await telemetry.getMemoryStats();
      expect(memory.rss, greaterThan(0));
      final rules = await telemetry.getRules();
      expect(rules.length, greaterThan(0));
      final route = await telemetry.watchRoute(true);
      expect(route.running, isTrue);
      await telemetry.startLog(level: LogLevel.info);
      await telemetry.clearDnsCache();
      await telemetry.resetTraffic();
      await telemetry.stopLog();
      await telemetry.watchRoute(false);
    } finally {
      await profile.close();
      await temp.delete(recursive: true);
    }
  });
}
