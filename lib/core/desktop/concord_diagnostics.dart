import 'dart:async';
import 'dart:convert';
import 'dart:collection';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/event.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';

import 'concord_core_handler.dart';
import 'concord_mappers.dart';
import 'concord_rpc.dart';

/// One subscription, opened again whenever the Core asks for a resync.
final class _Feed {
  final ConcordStreamRpc _rpc;
  final String method;
  final Map<String, Object?> params;
  final void Function(Map<String, Object?> snapshot)? onSnapshot;
  final void Function(Map<String, Object?> item) onItem;
  final void Function(int count)? onDropped;

  ConcordSubscription? _sub;
  int _generation = 0;

  _Feed(
    this._rpc,
    this.method, {
    this.params = const {},
    this.onSnapshot,
    required this.onItem,
    this.onDropped,
  });

  Future<void> open() async {
    await close();
    final generation = _generation;
    final sub = await _rpc.subscribe(method, params: params);
    if (generation != _generation) {
      await sub.cancel();
      return;
    }
    _sub = sub;
    if (sub.snapshot case final Map snapshot) {
      onSnapshot?.call(Map.from(snapshot));
    }
    sub.batches.listen((batch) {
      if (generation != _generation) return;
      if (batch.dropped > 0) onDropped?.call(batch.dropped);
      if (batch.resync) {
        unawaited(_reopen());
        return;
      }
      for (final item in batch.items.whereType<Map>()) {
        onItem(Map.from(item));
      }
    });
  }

  Future<void> _reopen() async {
    try {
      await open();
    } catch (error) {
      commonPrint.log(
        '$method did not resume: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  Future<void> close() async {
    _generation++;
    final sub = _sub;
    _sub = null;
    await sub?.cancel();
  }
}

final class ConcordTelemetryBridge {
  final ConcordStreamRpc _rpc;
  final void Function(CoreEvent event) _emit;

  final LinkedHashMap<String, TrackerInfo> _activeConnections =
      LinkedHashMap<String, TrackerInfo>();
  Traffic _speedAll = const Traffic();
  Traffic _totalAll = const Traffic();
  Traffic _speedProxy = const Traffic();
  Traffic _totalProxy = const Traffic();
  RouteSnapshot _routeSnapshot = const RouteSnapshot();
  final _sinceUsage = Stopwatch();

  late final _feeds = [
    for (final onlyProxy in [false, true])
      _Feed(
        _rpc,
        'traffic.watch',
        params: {'onlyProxy': onlyProxy, 'intervalMs': 1000},
        onSnapshot: (sample) => _applyTraffic(sample, onlyProxy: onlyProxy),
        onItem: (sample) => _applyTraffic(sample, onlyProxy: onlyProxy),
      ),
    _Feed(
      _rpc,
      'connection.watch',
      params: const {'counters': true},
      onSnapshot: _replaceConnections,
      onItem: _applyConnectionDelta,
    ),
    _Feed(
      _rpc,
      'dns.watch',
      onItem: (entry) => _emit(
        CoreEvent(
          type: CoreEventType.dns,
          data: concordDnsEntryToQuery(entry).toJson(),
        ),
      ),
      onDropped: (count) => _droppedDns += count,
    ),
    _Feed(
      _rpc,
      'events.watch',
      params: const {'delays': true, 'state': false},
      onItem: (event) => concordCoreEventToEvents(event).forEach(_emit),
    ),
  ];
  late final _route = _Feed(
    _rpc,
    'route.watch',
    onSnapshot: (stamp) => _routeSnapshot = concordRouteStampToSnapshot(stamp),
    onItem: (stamp) {
      _routeSnapshot = concordRouteStampToSnapshot(stamp);
      _emit(
        CoreEvent(
          type: CoreEventType.routeChanged,
          data: _routeSnapshot.toJson(),
        ),
      );
    },
  );
  _Feed? _log;

  bool _started = false;
  bool _closed = false;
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
    await Future.wait([for (final feed in _feeds) feed.open()]);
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

  void _replaceConnections(Map<String, Object?> snapshot) {
    _activeConnections.clear();
    for (final item in (snapshot['connections'] as List? ?? const [])) {
      final info = concordConnectionToTrackerInfo(Map.from(item as Map));
      if (info.isActive) _activeConnections[info.id] = info;
    }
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

  Future<void> startLog({LogLevel? level}) async {
    await stopLog();
    if (_closed) return;
    final feed = _log = _Feed(
      _rpc,
      'log.watch',
      params: {'level': ?level?.name, 'ignoreLogLevel': false},
      onItem: (entry) {
        final log = concordLogEntryToLog(entry);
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
      },
      onDropped: (count) => _droppedLogs += count,
    );
    await feed.open();
  }

  Future<void> stopLog() async {
    final feed = _log;
    _log = null;
    await feed?.close();
  }

  Future<RouteSnapshot> watchRoute(bool watch) async {
    if (watch && !_closed) {
      await _route.open();
    } else {
      await _route.close();
    }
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

  /// What each node moved since the last call, and its mean rate since then.
  Future<Map<String, NodeTraffic>> getNodeTraffic() async {
    final batch = await _rpc.call('usage.take');
    final id = (batch['id'] as num?)?.toInt() ?? 0;
    if (id > 0) {
      await _rpc.call('usage.ack', {'id': id});
    }
    final elapsed = _sinceUsage.isRunning ? _sinceUsage.elapsed : null;
    _sinceUsage
      ..reset()
      ..start();
    return concordUsageBatchToNodeTraffic(batch, elapsed: elapsed);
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

  Future<void> updateGeoData(String type) async {
    await _rpc.call('geo.update', {'type': type});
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
    await Future.wait([
      for (final feed in [..._feeds, _route, ?_log]) feed.close(),
    ]);
  }
}
