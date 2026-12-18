import 'dart:async';
import 'dart:math' as math;
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/panel/common.dart';
import 'package:fl_clash/views/profiles/panel/host_readings.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _pollInterval = Duration(seconds: 2);
const _capacity = 90;

const _trafficTick = Duration(seconds: 30);

const _trafficStale = Duration(seconds: 75);

typedef _Sample = ({
  double cpu,
  double memory,
  double disk,
  double up,
  double down,
  PanelHostHealth? host,
});

/// The panel adds to its totals once a tick, so a rate holds until the next.
class PanelTrafficRate {
  int? _lastUp;
  int? _lastDown;
  DateTime? _changedAt;
  var _up = 0.0;
  var _down = 0.0;

  double get up => _up;

  double get down => _down;

  void add(PanelStatus status, DateTime now) {
    final lastUp = _lastUp;
    final lastDown = _lastDown;
    _lastUp = status.totalUp;
    _lastDown = status.totalDown;
    if (lastUp == null || lastDown == null) {
      return;
    }
    final changedAt = _changedAt;
    if (status.totalUp == lastUp && status.totalDown == lastDown) {
      if (changedAt != null && now.difference(changedAt) > _trafficStale) {
        _up = 0;
        _down = 0;
      }
      return;
    }
    final elapsed =
        (changedAt == null ? _trafficTick : now.difference(changedAt))
            .inMilliseconds /
        1000;
    _changedAt = now;
    if (elapsed <= 0) {
      return;
    }
    _up = math.max(0, status.totalUp - lastUp) / elapsed;
    _down = math.max(0, status.totalDown - lastDown) / elapsed;
  }
}

/// The server's activity over the last few minutes. The view itself polls so
/// closing the window stops the fast rhythm; while minimized its TickerMode
/// and page activity keep a tick from reaching the server.
class PanelActivityMonitorView extends ConsumerStatefulWidget {
  const PanelActivityMonitorView({super.key, required this.serverId});

  final String serverId;

  @override
  ConsumerState<PanelActivityMonitorView> createState() =>
      _PanelActivityMonitorViewState();
}

class _PanelActivityMonitorViewState
    extends ConsumerState<PanelActivityMonitorView>
    with WidgetsBindingObserver, ActivePollingMixin {
  final _samples = <_Sample>[];
  var _revision = 0;
  Object? _error;
  final _traffic = PanelTrafficRate();

  @override
  Duration get pollInterval => _pollInterval;

  @override
  Future<void> poll(PollGuard isCurrent) async {
    try {
      final api = await ref.read(panelApiProvider(widget.serverId).future);
      final results = await Future.wait<Object>([
        api.hostHealth(),
        api.status(),
      ]);
      if (!mounted || !isCurrent()) {
        return;
      }
      final host = results[0] as PanelHostHealth;
      _traffic.add(results[1] as PanelStatus, DateTime.now());
      setState(() {
        _error = null;
        _samples.add((
          cpu: panelHostCpuPercent(host) ?? 0,
          memory: panelHostMemoryPercent(host) ?? 0,
          disk: panelHostDiskPercent(host),
          up: _traffic.up,
          down: _traffic.down,
          host: host,
        ));
        if (_samples.length > _capacity) {
          _samples.removeAt(0);
        }
        _revision++;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _error = error);
      }
    }
  }

  List<double> _values(double Function(_Sample sample) of) => [
    for (final sample in _samples) of(sample),
  ];

  String _trafficRate(double value) => '${value.round().traffic.show}/s';

  Widget _chart({
    required String title,
    required String value,
    required List<double> values,
    required Color color,
    double minScale = 100,
  }) {
    final colorScheme = context.colorScheme;
    return Container(
      height: 150,
      padding: const EdgeInsets.all(16),
      decoration: ShapeDecoration(
        color: SurfaceLevel.card.colorOf(colorScheme),
        shape: AppShape.all(AppCorner.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTextStyle.emphasis)),
              Text(value, style: AppTextStyle.emphasis),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ClipRSuperellipse(
              borderRadius: AppRadius.all(AppCorner.sm),
              child: LineChart(
                values: values,
                revision: _revision,
                capacity: _capacity,
                minScale: minScale,
                baselineRatio: 1,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final latest = _samples.lastOrNull;
    final host = latest?.host;
    return PanelBackdrop(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                userFacingErrorMessage(_error!, l),
                style: TextStyle(color: colorScheme.error),
              ),
            ),
          _chart(
            title: 'CPU',
            value: '${(latest?.cpu ?? 0).round()}%',
            values: _values((sample) => sample.cpu),
            color: colorScheme.primary,
          ),
          const SizedBox(height: 12),
          _chart(
            title: l.panelHostMemory,
            value: '${(latest?.memory ?? 0).round()}%',
            values: _values((sample) => sample.memory),
            color: colorScheme.warning,
          ),
          const SizedBox(height: 12),
          _chart(
            title: l.panelHostDisks,
            value: '${(latest?.disk ?? 0).round()}%',
            values: _values((sample) => sample.disk),
            color: colorScheme.error,
          ),
          const SizedBox(height: 12),
          _chart(
            title: l.network,
            value:
                '↑ ${_trafficRate(latest?.up ?? 0)}  ↓ ${_trafficRate(latest?.down ?? 0)}',
            values: _values((sample) => sample.up + sample.down),
            color: colorScheme.success,
            minScale: 1024,
          ),
          if (host != null && host.issues.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(l.panelHost, style: AppTextStyle.emphasis),
            const SizedBox(height: 8),
            for (final issue in host.issues)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  spacing: 8,
                  children: [
                    GlyphIcon(
                      issue.level == 'danger'
                          ? AppGlyphs.error
                          : AppGlyphs.warning,
                      size: 16,
                      color: issue.level == 'danger'
                          ? colorScheme.error
                          : colorScheme.warning,
                    ),
                    Expanded(child: Text(panelHostIssueTitle(l, issue))),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
