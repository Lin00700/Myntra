import 'dart:math' as math;

import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';

double? panelHostCpuPercent(PanelHostHealth health) {
  final load = health.load?.firstOrNull;
  final cpus = health.cpus;
  if (load == null || cpus == null || cpus <= 0) {
    return null;
  }
  return load / cpus * 100;
}

double? panelHostMemoryPercent(PanelHostHealth health) {
  final total = health.memTotal;
  final available = health.memAvailable;
  if (total == null || available == null || total <= 0) {
    return null;
  }
  return (total - available) / total * 100;
}

double panelHostDiskPercent(PanelHostHealth health) {
  var worst = 0.0;
  for (final disk in health.disks) {
    if (disk.total > 0) {
      worst = math.max(worst, (disk.total - disk.free) / disk.total * 100);
    }
  }
  return worst;
}

String panelHostIssueTitle(AppLocalizations l, PanelHostIssue issue) {
  return switch ((issue.kind, issue.level)) {
    ('disk', 'danger') => l.panelHostDiskFull(issue.target),
    ('disk', _) => l.panelHostDiskLow(issue.target),
    ('memory', 'danger') => l.panelHostMemoryOut,
    ('memory', _) => l.panelHostMemoryLow,
    ('load', _) => l.panelHostLoadHigh,
    _ => issue.kind,
  };
}
