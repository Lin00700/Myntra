import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/common/panel_overview.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

const _running = PanelEngine(running: true, binaryFound: true);

List<PanelServerIssueKind> _kinds(List<PanelServerIssue> issues) => [
  for (final issue in issues) issue.kind,
];

List<PanelServerIssue> _issues({
  PanelEngine? engine,
  PanelReachStatus? reach,
  PanelHostHealth? host,
}) => panelServerFindings(engine: engine, reach: reach, host: host).issues;

PanelReachStatus _reach(
  List<PanelReachTarget> targets, {
  bool enabled = true,
  bool configured = true,
}) => PanelReachStatus(
  enabled: enabled,
  configured: configured,
  targets: targets,
);

PanelReachTarget _line(int id, String name, String verdict) =>
    PanelReachTarget(lineId: id, lineName: name, verdict: verdict);

PanelHostHealth _host(List<PanelHostIssue> issues) =>
    PanelHostHealth(issues: issues);

const _diskFull = PanelHostIssue(kind: 'disk', level: 'danger', target: '/');
const _memoryLow = PanelHostIssue(kind: 'memory', level: 'warn');

PanelServerVisitor _visitor(
  int id,
  String name, {
  DateTime? lastActiveAt,
  bool reportsLastActive = true,
  int used = 0,
}) => (
  server: const PanelServer(id: 's', name: 'Tokyo', url: 'https://h'),
  visitor: PanelVisitor(
    id: id,
    name: name,
    lastActiveAt: lastActiveAt,
    reportsLastActive: reportsLastActive,
    usedDown: used,
  ),
);

void main() {
  group('a server needs attention', () {
    test('not while Xray runs, its lines get through and its host is fine', () {
      final findings = panelServerFindings(
        engine: _running,
        reach: _reach([_line(1, 'Tokyo REALITY', 'ok')]),
        host: _host(const [_memoryLow]),
      );

      expect(findings.issues, isEmpty);
      expect(findings.warnings, [_memoryLow]);
    });

    test('when its panel does not answer, and for nothing else then', () {
      final error = Exception('offline');
      final findings = panelServerFindings(
        error: error,
        engine: const PanelEngine(),
        host: _host(const [_diskFull, _memoryLow]),
      );

      expect(_kinds(findings.issues), [PanelServerIssueKind.unreachable]);
      expect(findings.issues.single.error, error);
      expect(findings.warnings, isEmpty);
    });

    test('when its pairing is missing, turned away or no longer matches, as '
        'needing pairing again in place of unreachable', () {
      for (final error in <Object>[
        const PanelTokenMissingException(),
        const PanelException(status: 401),
        const PanelKeyRejectedException(),
        const PanelKeyCannotSignException(),
        const PanelSshException(PanelSshIssue.authFailed),
        const PanelSshException(PanelSshIssue.hostKeyMismatch),
        const PanelCertificateException(presented: 'new', pinned: 'old'),
      ]) {
        final findings = panelServerFindings(
          error: error,
          engine: const PanelEngine(),
          host: _host(const [_diskFull, _memoryLow]),
        );

        expect(_kinds(findings.issues), [
          PanelServerIssueKind.needsPairing,
        ], reason: '$error');
        expect(findings.issues.single.error, error);
        expect(findings.warnings, isEmpty);
      }
      expect(
        _kinds(
          panelServerFindings(
            error: const PanelSshException(PanelSshIssue.connection),
          ).issues,
        ),
        [PanelServerIssueKind.unreachable],
      );
    });

    test('when Xray is stopped, missing or keeps restarting', () {
      expect(
        _kinds(
          _issues(
            engine: const PanelEngine(binaryFound: true, recentRestarts: 2),
          ),
        ),
        [PanelServerIssueKind.xrayStopped],
      );
      expect(_kinds(_issues(engine: const PanelEngine())), [
        PanelServerIssueKind.xrayMissing,
      ]);
      expect(
        _kinds(
          _issues(
            engine: _running.copyWith(recentRestarts: panelRestartsOften),
          ),
        ),
        [PanelServerIssueKind.xrayRestarting],
      );
    });

    test('naming the lines of each confirmed verdict, worst first, at most '
        'two reasons', () {
      final issues = _issues(
        engine: _running,
        reach: _reach([
          _line(1, 'Tokyo REALITY', 'down'),
          _line(2, '', 'port_blocked'),
          _line(3, 'Tokyo XHTTP', 'port_blocked'),
          _line(4, 'Tokyo Hysteria2', 'ip_blocked'),
          const PanelReachTarget(
            lineId: 5,
            lineName: 'Spare',
            lastResult: 'ip_blocked',
          ),
        ]),
        host: _host(const [_diskFull]),
      );

      expect(_kinds(issues), [
        PanelServerIssueKind.ipBlocked,
        PanelServerIssueKind.portBlocked,
      ]);
      expect(issues[0].lines, ['Tokyo Hysteria2']);
      expect(issues[1].lines, ['#2', 'Tokyo XHTTP']);
    });

    test('by reachability only while its check is on and set up', () {
      final blocked = [_line(1, 'Tokyo REALITY', 'port_blocked')];

      expect(
        _issues(engine: _running, reach: _reach(blocked, enabled: false)),
        isEmpty,
      );
      expect(
        _issues(engine: _running, reach: _reach(blocked, configured: false)),
        isEmpty,
      );
    });

    test('when a host reading passes the danger line; a warning alone and '
        'kinds this app does not know are no reason', () {
      final findings = panelServerFindings(
        engine: _running.copyWith(recentRestarts: 5),
        host: _host(const [
          _memoryLow,
          _diskFull,
          PanelHostIssue(kind: 'inodes', level: 'danger'),
          PanelHostIssue(kind: 'inodes', level: 'warn'),
        ]),
      );

      expect(_kinds(findings.issues), [
        PanelServerIssueKind.xrayRestarting,
        PanelServerIssueKind.hostDanger,
      ]);
      expect(findings.issues[1].host, [_diskFull]);
      expect(findings.warnings, [_memoryLow]);
      expect(panelServerFindings(engine: _running).warnings, isEmpty);
    });

    test('with a host warning only when no reason is left out, lest a lesser '
        'note show while a worse reason does not', () {
      final cut = panelServerFindings(
        engine: const PanelEngine(binaryFound: true),
        reach: _reach([_line(1, 'Tokyo REALITY', 'port_blocked')]),
        host: _host(const [_diskFull, _memoryLow]),
      );
      final whole = panelServerFindings(
        engine: const PanelEngine(binaryFound: true),
        host: _host(const [_diskFull, _memoryLow]),
      );

      expect(_kinds(cut.issues), [
        PanelServerIssueKind.xrayStopped,
        PanelServerIssueKind.portBlocked,
      ]);
      expect(cut.warnings, isEmpty);
      expect(_kinds(whole.issues), [
        PanelServerIssueKind.xrayStopped,
        PanelServerIssueKind.hostDanger,
      ]);
      expect(whole.warnings, [_memoryLow]);
    });
  });

  test('servers group by name, case and numbers read as people read them, '
      'with those in no group last and each group in the list order', () {
    const tokyo = PanelServer(id: '1', name: 'Tokyo', url: 'h', group: 'asia');
    const frankfurt = PanelServer(id: '2', name: 'Frankfurt', url: 'h');
    const paris = PanelServer(id: '3', name: 'Paris', url: 'h', group: 'EU 10');
    const seoul = PanelServer(id: '4', name: 'Seoul', url: 'h', group: 'asia');
    const london = PanelServer(
      id: '5',
      name: 'London',
      url: 'h',
      group: 'EU 9',
    );

    String groups(List<PanelServer> servers) => [
      for (final (:name, :servers) in groupPanelServers(servers))
        '$name: ${servers.map((server) => server.name).join(', ')}',
    ].join(' | ');

    expect(
      groups(const [tokyo, frankfurt, paris, seoul, london]),
      'asia: Tokyo, Seoul | EU 9: London | EU 10: Paris | : Frankfurt',
    );
    expect(panelServerGroupNames(const [tokyo, frankfurt, paris, seoul]), [
      'asia',
      'EU 10',
    ]);
    expect(groups(const [frankfurt]), ': Frankfurt');
    expect(panelServerGroupNames(const [frankfurt]), isEmpty);
  });

  group('visitors of every server sort', () {
    final now = DateTime.utc(2026, 12, 8, 12);
    final recent = _visitor(
      1,
      'recent',
      lastActiveAt: now.subtract(const Duration(minutes: 5)),
      used: 10,
    );
    final earlier = _visitor(
      2,
      'earlier',
      lastActiveAt: now.subtract(const Duration(days: 3)),
      used: 300,
    );
    final never = _visitor(3, 'never', used: 20);
    final untold = _visitor(4, 'untold', reportsLastActive: false, used: 300);

    String names(List<PanelServerVisitor> sorted) =>
        [for (final entry in sorted) entry.visitor.name].join(' ');

    test('by last activity, the never seen and the untold last', () {
      expect(
        names(
          sortPanelVisitors([
            untold,
            never,
            earlier,
            recent,
          ], PanelVisitorSort.lastActive),
        ),
        'recent earlier never untold',
      );
    });

    test('by the data they used, ties in their order', () {
      expect(
        names(
          sortPanelVisitors([
            recent,
            earlier,
            never,
            untold,
          ], PanelVisitorSort.usage),
        ),
        'earlier untold never recent',
      );
    });
  });
}
