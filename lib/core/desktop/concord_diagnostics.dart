import 'dart:async';
import 'dart:convert';
import 'dart:collection';

import 'package:fl_clash/core/event.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';

import 'concord_core_handler.dart';
import 'concord_mappers.dart';
import 'concord_rpc.dart';

const int _defaultStreamCredit = 4;

final class ConcordTelemetryBridge {
  final ConcordRpcClient _rpc;
  final void Function(CoreEvent event) _emit;

  final LinkedHashMap<String, TrackerInfo> _activeConnections =
      LinkedHashMap<String, TrackerInfo>();
  Traffic _speedAll = const Traffic();
  Traffic _totalAll = const Traffic();
  Traffic _speedProxy = const Traffic();
  Traffic _totalProxy = const Traffic();
  RouteSnapshot _routeSnapshot = const RouteSnapshot();

  ConcordSubscription? _trafficAllSub;
  ConcordSubscription? _trafficProxySub;
  ConcordSubscription? _connectionSub;
  ConcordSubscription? _dnsSub;
  ConcordSubscription? _logSub;
  ConcordSubscription? _routeSub;
  ConcordSubscription? _eventsSub;

  StreamSubscription<ConcordStreamBatch>? _trafficAllListen;
  StreamSubscription<ConcordStreamBatch>? _trafficProxyListen;
  StreamSubscription<ConcordStreamBatch>? _connectionListen;
  StreamSubscription<ConcordStreamBatch>? _dnsListen;
  StreamSubscription<ConcordStreamBatch>? _logListen;
  StreamSubscription<ConcordStreamBatch>? _routeListen;
  StreamSubscription<ConcordStreamBatch>? _eventsListen;

  bool _started = false;
  bool _closed = false;
  bool _logWanted = false;
  LogLevel? _logLevel;
  bool _routeWanted = false;
  bool _resyncingConnections = false;
  bool _resyncingEvents = false;
  int _droppedLogs = 0;
  int _droppedDns = 0;

  ConcordTelemetryBridge(this._rpc, {void Function(CoreEvent event)? emit})
    : _emit = emit ?? coreEventManager.sendEvent;

  int get droppedLogs => _droppedLogs;
  int get droppedDns => _droppedDns;
  RouteSnapshot get latestRoute => _routeSnapshot;

  bool handlesMethod(CoreMethod method) =>
      concordTelemetryMethods.contains(method);

  Future<Object?> invokeMethod(CoreMethod method, [Object? arguments]) =>
      dispatchConcordTelemetryMethod(
        this,
        method: method,
        arguments: arguments,
      );

  Future<void> start() async {
    if (_started || _closed) {
      return;
    }
    _started = true;
    await Future.wait([
      _openTraffic(onlyProxy: false),
      _openTraffic(onlyProxy: true),
      _openConnections(),
      _openDns(),
      _openEvents(),
    ]);
  }

  Future<void> _openTraffic({required bool onlyProxy}) async {
    if (_closed) {
      return;
    }
    final sub = await _rpc.subscribe(
      'traffic.watch',
      params: {'onlyProxy': onlyProxy, 'intervalMs': 1000},
      credit: _defaultStreamCredit,
    );
    if (sub.snapshot is Map) {
      _applyTraffic(
        Map<String, Object?>.from(sub.snapshot! as Map),
        onlyProxy: onlyProxy,
      );
    }
    if (onlyProxy) {
      await _trafficProxyListen?.cancel();
      _trafficProxySub = sub;
      _trafficProxyListen = sub.batches.listen((batch) {
        if (batch.resync) {
          unawaited(_openTraffic(onlyProxy: true).catchError((Object _) {}));
          return;
        }
        for (final item in batch.items.whereType<Map>()) {
          _applyTraffic(Map<String, Object?>.from(item), onlyProxy: true);
        }
      });
    } else {
      await _trafficAllListen?.cancel();
      _trafficAllSub = sub;
      _trafficAllListen = sub.batches.listen((batch) {
        if (batch.resync) {
          unawaited(_openTraffic(onlyProxy: false).catchError((Object _) {}));
          return;
        }
        for (final item in batch.items.whereType<Map>()) {
          _applyTraffic(Map<String, Object?>.from(item), onlyProxy: false);
        }
      });
    }
  }

  void _applyTraffic(Map<String, Object?> sample, {required bool onlyProxy}) {
    final speed = concordTrafficToSpeed(sample);
    final total = concordTrafficToTotal(sample);
    if (onlyProxy) {
      _speedProxy = speed;
      _totalProxy = total;
    } else {
      _speedAll = speed;
      _totalAll = total;
    }
  }

  Future<void> _openConnections() async {
    if (_closed) {
      return;
    }
    final sub = await _rpc.subscribe(
      'connection.watch',
      params: const {'counters': true},
      credit: _defaultStreamCredit,
    );
    _activeConnections.clear();
    if (sub.snapshot is Map) {
      final rawList = (sub.snapshot! as Map)['connections'];
      if (rawList is List) {
        for (final item in rawList.whereType<Map>()) {
          final info = concordConnectionToTrackerInfo(
            Map<String, Object?>.from(item),
          );
          if (info.isActive) {
            _activeConnections[info.id] = info;
          }
        }
      }
    }
    await _connectionListen?.cancel();
    _connectionSub = sub;
    _connectionListen = sub.batches.listen((batch) {
      if (batch.resync) {
        if (!_resyncingConnections && !_closed) {
          _resyncingConnections = true;
          unawaited(
            _openConnections()
                .catchError((Object _) {})
                .whenComplete(() => _resyncingConnections = false),
          );
        }
        return;
      }
      for (final item in batch.items.whereType<Map>()) {
        _applyConnectionDelta(Map<String, Object?>.from(item));
      }
    });
  }

  void _applyConnectionDelta(Map<String, Object?> delta) {
    final endedById = <String, ConnectionEnd>{};
    final rawEnded = delta['ended'];
    if (rawEnded is List) {
      for (final item in rawEnded.whereType<Map>()) {
        final map = Map<String, Object?>.from(item);
        final id = '${map['id'] ?? ''}';
        if (id.isNotEmpty) {
          endedById[id] = concordConnectionEndToModel(map);
        }
      }
    }

    final closedIds = <String>{};
    final rawClosed = delta['closed'];
    if (rawClosed is List) {
      for (final item in rawClosed) {
        closedIds.add('$item');
      }
    }

    final rawOpened = delta['opened'];
    if (rawOpened is List) {
      for (final item in rawOpened.whereType<Map>()) {
        final map = Map<String, Object?>.from(item);
        final id = '${map['id'] ?? ''}';
        final end = endedById[id];
        final closedInSameDelta = closedIds.contains(id);
        final info = concordConnectionToTrackerInfo(
          map,
          end: end,
          closedAt: closedInSameDelta ? (end?.endedAt ?? DateTime.now()) : null,
        );
        if (info.isActive) {
          _activeConnections[info.id] = info;
        }
        _emit(
          CoreEvent(
            type: CoreEventType.request,
            data: jsonDecode(jsonEncode(info.toJson())),
          ),
        );
      }
    }

    final trafficItems = <Map<String, Object?>>[];
    final rawCounters = delta['counters'];
    final seenInCounters = <String>{};
    if (rawCounters is List) {
      for (final item in rawCounters.whereType<Map>()) {
        final id = '${item['id'] ?? ''}';
        if (id.isEmpty) {
          continue;
        }
        final upload = (item['upload'] as num?)?.toInt() ?? 0;
        final download = (item['download'] as num?)?.toInt() ?? 0;
        final isClosed = closedIds.contains(id);
        seenInCounters.add(id);
        final existing = _activeConnections[id];
        if (existing != null) {
          if (isClosed) {
            _activeConnections.remove(id);
          } else {
            _activeConnections[id] = existing.copyWith(
              upload: upload,
              download: download,
            );
          }
        }
        trafficItems.add({
          'id': id,
          'upload': upload,
          'download': download,
          'closed': isClosed,
        });
      }
    }

    for (final id in closedIds) {
      final removed = _activeConnections.remove(id);
      if (!seenInCounters.contains(id)) {
        trafficItems.add({
          'id': id,
          'upload': removed?.upload ?? 0,
          'download': removed?.download ?? 0,
          'closed': true,
        });
      }
    }

    if (trafficItems.isNotEmpty) {
      _emit(CoreEvent(type: CoreEventType.requestTraffic, data: trafficItems));
    }
  }

  Future<void> _openDns() async {
    if (_closed) {
      return;
    }
    final sub = await _rpc.subscribe('dns.watch', credit: _defaultStreamCredit);
    await _dnsListen?.cancel();
    _dnsSub = sub;
    _dnsListen = sub.batches.listen((batch) {
      _droppedDns += batch.dropped;
      if (batch.resync) {
        unawaited(_openDns().catchError((Object _) {}));
        return;
      }
      for (final item in batch.items.whereType<Map>()) {
        final query = concordDnsEntryToQuery(Map<String, Object?>.from(item));
        _emit(CoreEvent(type: CoreEventType.dns, data: query.toJson()));
      }
    });
  }

  Future<void> _openEvents() async {
    if (_closed) {
      return;
    }
    final sub = await _rpc.subscribe(
      'events.watch',
      params: const {'delays': true, 'state': false},
      credit: _defaultStreamCredit,
    );
    await _eventsListen?.cancel();
    _eventsSub = sub;
    _eventsListen = sub.batches.listen((batch) {
      if (batch.resync) {
        if (!_resyncingEvents && !_closed) {
          _resyncingEvents = true;
          unawaited(
            _openEvents()
                .catchError((Object _) {})
                .whenComplete(() => _resyncingEvents = false),
          );
        }
        return;
      }
      for (final item in batch.items.whereType<Map>()) {
        for (final event in concordCoreEventToEvents(
          Map<String, Object?>.from(item),
        )) {
          _emit(event);
        }
      }
    });
  }

  Future<void> startLog({LogLevel? level}) async {
    _logWanted = true;
    _logLevel = level;
    if (_closed) {
      return;
    }
    await _stopLogSub();
    final wireLevel = switch (level) {
      LogLevel.debug => 'debug',
      LogLevel.info => 'info',
      LogLevel.warning => 'warning',
      LogLevel.error => 'error',
      LogLevel.silent => 'silent',
      null => null,
    };
    final sub = await _rpc.subscribe(
      'log.watch',
      params: {'level': ?wireLevel, 'ignoreLogLevel': false},
      credit: _defaultStreamCredit,
    );
    if (!_logWanted || _closed) {
      await sub.cancel();
      return;
    }
    _logSub = sub;
    _logListen = sub.batches.listen((batch) {
      _droppedLogs += batch.dropped;
      if (batch.resync && _logWanted && !_closed) {
        unawaited(startLog(level: _logLevel).catchError((Object _) {}));
        return;
      }
      for (final item in batch.items.whereType<Map>()) {
        final log = concordLogEntryToLog(Map<String, Object?>.from(item));
        _emit(
          CoreEvent(
            type: CoreEventType.log,
            data: <String, Object?>{
              'LogLevel': log.logLevel.name,
              'Payload': log.payload,
              'dateTime': log.dateTime,
            },
          ),
        );
      }
    });
  }

  Future<void> stopLog() async {
    _logWanted = false;
    await _stopLogSub();
  }

  Future<void> _stopLogSub() async {
    final listen = _logListen;
    final sub = _logSub;
    _logListen = null;
    _logSub = null;
    await listen?.cancel();
    await sub?.cancel();
  }

  Future<RouteSnapshot> watchRoute(bool watch) async {
    _routeWanted = watch;
    if (!watch) {
      final listen = _routeListen;
      final sub = _routeSub;
      _routeListen = null;
      _routeSub = null;
      await listen?.cancel();
      await sub?.cancel();
      return _routeSnapshot;
    }
    if (_closed) {
      return _routeSnapshot;
    }
    final sub = await _rpc.subscribe(
      'route.watch',
      credit: _defaultStreamCredit,
    );
    if (sub.snapshot is Map) {
      _routeSnapshot = concordRouteStampToSnapshot(
        Map<String, Object?>.from(sub.snapshot! as Map),
      );
    }
    if (!_routeWanted || _closed) {
      await sub.cancel();
      return _routeSnapshot;
    }
    await _routeListen?.cancel();
    _routeSub = sub;
    _routeListen = sub.batches.listen((batch) {
      if (batch.resync && _routeWanted && !_closed) {
        unawaited(watchRoute(true).catchError((Object _) => _routeSnapshot));
        return;
      }
      for (final item in batch.items.whereType<Map>()) {
        _routeSnapshot = concordRouteStampToSnapshot(
          Map<String, Object?>.from(item),
        );
        _emit(
          CoreEvent(
            type: CoreEventType.routeChanged,
            data: _routeSnapshot.toJson(),
          ),
        );
      }
    });
    return _routeSnapshot;
  }

  Future<RouteCheck> checkRoutes(CheckRoutesParams params) async {
    final snapshot = _routeSnapshot;
    return RouteCheck(
      coreEpoch: snapshot.coreEpoch,
      routeVersion: snapshot.routeVersion,
      held: List<bool>.filled(params.routes.length, false),
    );
  }

  Traffic getTraffic(bool onlyProxy) => onlyProxy ? _speedProxy : _speedAll;

  Traffic getTotalTraffic(bool onlyProxy) =>
      onlyProxy ? _totalProxy : _totalAll;

  Future<void> resetTraffic() async {
    await _rpc.call('traffic.reset');
    _totalAll = const Traffic();
    _totalProxy = const Traffic();
  }

  Future<Map<String, NodeTraffic>> getNodeTraffic() async {
    final batch = await _rpc.call('usage.take');
    final id = (batch['id'] as num?)?.toInt() ?? 0;
    if (id > 0) {
      await _rpc.call('usage.ack', {'id': id});
    }
    return concordUsageBatchToNodeTraffic(batch);
  }

  Future<CoreMemoryStats> getMemoryStats() async {
    final stats = await _rpc.call('core.stats', const {'view': 'summary'});
    return concordCoreStatsToMemory(stats);
  }

  Future<Map<String, Object?>> getDetailedStats() =>
      _rpc.call('core.stats', const {'view': 'detail'});

  Future<void> forceGc() async {
    await _rpc.call('core.releaseMemory');
  }

  List<TrackerInfo> getConnections() =>
      List<TrackerInfo>.unmodifiable(_activeConnections.values);

  R getConnectionsWith<R>(R Function(List<TrackerInfo>) present) =>
      present(getConnections());

  int getConnectionCount() => _activeConnections.length;

  Future<void> closeConnection(String id) async {
    final numeric = int.tryParse(id);
    if (numeric == null) {
      return;
    }
    await _rpc.call('connection.close', {
      'ids': [numeric],
    });
  }

  Future<void> closeConnections() async {
    await _rpc.call('connection.close', const {'all': true});
  }

  Future<void> resetConnections() async {
    await _rpc.call('network.reset');
  }

  Future<void> clearDnsCache() async {
    await _rpc.call('dns.clearCache');
  }

  Future<void> flushFakeIp() async {
    await _rpc.call('dns.flushFakeIp');
  }

  Future<OutboundIpResult> outboundIp(OutboundIpParams params) async {
    final timeout = Duration(
      milliseconds: params.timeout > 0 ? params.timeout + 5000 : 15000,
    );
    final result = await _rpc.call('probe.outboundIp', {
      'proxy': params.proxyName,
      'urls': params.urls,
      if (params.timeout > 0) 'timeout': params.timeout,
    }, timeout);
    return concordOutboundIpToResult(result);
  }

  Future<List<ServiceCheckItem>> serviceCheck(ServiceCheckParams params) async {
    final timeout = Duration(
      milliseconds: params.timeout > 0 ? params.timeout + 5000 : 15000,
    );
    final result = await _rpc.call('probe.services', {
      'proxy': params.proxyName,
      'names': params.names,
      if (params.timeout > 0) 'timeout': params.timeout,
    }, timeout);
    return concordServiceListToItems(result);
  }

  Future<Map<String, Object?>> getRulesRaw() => _rpc.call('rule.list');

  Future<RuleTable> getRules() async {
    final result = await getRulesRaw();
    return concordRuleListToTable(result);
  }

  Future<String> dumpRuleSet(String path) async {
    final result = await _rpc.call('ruleSet.dump', {
      'profile': {'path': path},
      'output': {'inline': true},
    });
    return (result['text'] as String?) ?? '';
  }

  Future<({String behavior, String format})> compileRuleSet(
    String name, {
    String url = '',
  }) async {
    final result = await _rpc.call('ruleSet.compile', {
      'name': name,
      if (url.isNotEmpty) 'url': url,
    });
    return (
      behavior: (result['behavior'] as String?) ?? '',
      format: (result['format'] as String?) ?? '',
    );
  }

  Future<List<ExternalProvider>> getExternalProviders() async {
    final result = await _rpc.call('provider.list');
    return concordProviderListToExternal(result);
  }

  Future<ExternalProvider?> getExternalProvider(String name) async {
    try {
      final result = await _rpc.call('provider.get', {'name': name});
      return concordProviderInfoToExternal(result);
    } on ConcordRpcException catch (error) {
      if (error.kind == 'not_found') {
        return null;
      }
      rethrow;
    }
  }

  Future<void> updateExternalProvider(String name) async {
    await _rpc.call('provider.update', {'name': name});
  }

  Future<void> sideLoadExternalProvider(String name, String data) async {
    await _rpc.call('provider.sideLoad', {'name': name, 'data': data});
  }

  Future<void> updateGeoData(String type) async {
    await _rpc.call('geo.update', {'type': type});
  }

  Future<ProxiesData> getProxies() async {
    final result = await _rpc.call('proxy.groups');
    return concordGroupsToProxiesData(result);
  }

  Future<Map<String, Object?>> getCapabilities() =>
      _rpc.call('core.capabilities');

  Future<List<Map<String, Object?>>> getLastWarnings() async {
    final result = await _rpc.call('core.lastWarnings');
    final raw = result['warnings'];
    if (raw is! List) {
      return const [];
    }
    return [
      for (final item in raw.whereType<Map>()) Map<String, Object?>.from(item),
    ];
  }

  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    _activeConnections.clear();
    final listens = [
      _trafficAllListen,
      _trafficProxyListen,
      _connectionListen,
      _dnsListen,
      _logListen,
      _routeListen,
      _eventsListen,
    ];
    final subs = [
      _trafficAllSub,
      _trafficProxySub,
      _connectionSub,
      _dnsSub,
      _logSub,
      _routeSub,
      _eventsSub,
    ];
    _trafficAllListen = null;
    _trafficProxyListen = null;
    _connectionListen = null;
    _dnsListen = null;
    _logListen = null;
    _routeListen = null;
    _eventsListen = null;
    _trafficAllSub = null;
    _trafficProxySub = null;
    _connectionSub = null;
    _dnsSub = null;
    _logSub = null;
    _routeSub = null;
    _eventsSub = null;
    for (final listen in listens) {
      await listen?.cancel();
    }
    for (final sub in subs) {
      await sub?.cancel();
    }
  }
}
