import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/views/profiles/panel/audit.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/context_menu.dart';
import '../../helpers/fake_panel.dart';
import 'ops_harness.dart';

final _at = DateTime.utc(2026, 12, 7, 8, 30);

PanelAuditEntry _entry(int id, {String action = 'line.update'}) =>
    PanelAuditEntry(
      id: id,
      at: _at.subtract(Duration(minutes: 200 - id)),
      action: action,
      target: 'line $id',
      remoteIp: '198.51.100.4',
    );

void main() {
  late FakePanels panels;

  setUp(() => panels = FakePanels());

  Future<void> pumpAudit(WidgetTester tester) =>
      pumpOpsPage(tester, panels, const PanelAuditView(serverId: 'tokyo'));

  testWidgets('each entry names its action, item, details, caller and IP', (
    tester,
  ) async {
    panels.audit = [
      PanelAuditEntry(
        id: 9,
        at: _at,
        action: 'app.install.fail',
        target: 'caddy',
        detail: 'apt-get exited with status 100',
        remoteIp: '198.51.100.4',
        actor: 'token:deploy',
      ),
      PanelAuditEntry(
        id: 8,
        at: _at,
        action: 'login.ok',
        target: 'admin',
        remoteIp: '198.51.100.7',
      ),
      PanelAuditEntry(id: 7, at: _at, action: 'token.create', actor: 'cli'),
      PanelAuditEntry(
        id: 6,
        at: _at,
        action: 'client.cycle-reset',
        target: 'alice',
      ),
      PanelAuditEntry(id: 5, at: _at, action: 'mystery.thing'),
    ];
    await pumpAudit(tester);
    final l = currentAppLocalizations;

    expect(panels.calls, contains('audit 50'));
    expect(find.text(l.panelAuditActionAppInstallFail), findsOneWidget);
    expect(find.text('caddy'), findsOneWidget);
    expect(find.text('apt-get exited with status 100'), findsOneWidget);
    expect(find.text(l.panelAuditByToken('deploy')), findsOneWidget);
    expect(find.text('198.51.100.4'), findsOneWidget);
    expect(find.text(l.panelAuditActionLoginOk), findsOneWidget);
    expect(find.text(l.panelAuditActionTokenCreate), findsOneWidget);
    expect(find.text(l.panelAuditByCli), findsOneWidget);
    expect(find.text(l.panelAuditActionClientCycleReset), findsOneWidget);
    expect(find.text(l.panelAuditByServer), findsNWidgets(2));
    expect(find.text('mystery.thing'), findsOneWidget);
    expect(find.byType(RecordLabel), findsNWidgets(4));
    expect(find.text(_at.toLocal().showFull), findsNWidgets(5));
    expect(find.text(l.panelAuditNoMore), findsOneWidget);
  });

  testWidgets('a failed sign-in names no caller and copies its action id', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    panels.audit = [
      PanelAuditEntry(
        id: 3,
        at: _at,
        action: 'login.fail',
        target: 'root',
        remoteIp: '203.0.113.9',
      ),
    ];
    await pumpAudit(tester);
    final l = currentAppLocalizations;

    expect(find.text(l.panelAuditActionLoginFail), findsOneWidget);
    expect(find.text('203.0.113.9'), findsOneWidget);
    expect(find.byType(RecordLabel), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is HoverTooltip && widget.message == 'login.fail',
      ),
      findsOneWidget,
    );

    await rightClick(tester, find.text('root'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.copy));
    await tester.pumpAndSettle();

    expect(
      copied,
      [
        _at.toLocal().showFull,
        '${l.panelAuditActionLoginFail} (login.fail)',
        'root',
        '203.0.113.9',
      ].join('\n'),
    );
  });

  testWidgets('an entry the panel kept as one says how often and until '
      'when, and a login key\'s session names the key', (tester) async {
    final last = _at.add(const Duration(minutes: 40));
    panels.audit = [
      PanelAuditEntry(
        id: 4,
        at: _at,
        action: 'terminal.open',
        remoteIp: '198.51.100.4',
        actor: 'key:laptop',
        count: 3,
        lastAt: last,
      ),
      PanelAuditEntry(id: 3, at: _at, action: 'loginkey.add', target: 'phone'),
    ];
    await pumpAudit(tester);
    final l = currentAppLocalizations;

    expect(find.text(l.panelAuditActionTerminalOpen), findsOneWidget);
    expect(find.text(l.panelAuditByKey('laptop')), findsOneWidget);
    expect(
      find.text(l.panelAuditRepeated(3, last.toLocal().showFull)),
      findsOneWidget,
    );
    expect(find.text(l.panelAuditActionLoginKeyAdd), findsOneWidget);
    expect(find.textContaining('key:laptop'), findsNothing);
  });

  testWidgets('earlier entries load a page at a time', (tester) async {
    panels.audit = [for (var id = 160; id > 100; id--) _entry(id)];
    await pumpAudit(tester);
    final l = currentAppLocalizations;

    final more = find.text(l.panelAuditLoadMore);
    await tester.scrollUntilVisible(
      more,
      600,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(more);
    await tester.pumpAndSettle();
    await tester.tap(more);
    await tester.pumpAndSettle();

    expect(panels.calls, contains('audit 50 111'));
    await tester.scrollUntilVisible(
      find.text(l.panelAuditNoMore),
      600,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('line 101'), findsOneWidget);
    expect(more, findsNothing);
  });

  testWidgets('an empty log says so', (tester) async {
    await pumpAudit(tester);

    expect(find.text(currentAppLocalizations.panelAuditEmpty), findsOneWidget);
  });

  testWidgets('a failed load says why and retries', (tester) async {
    panels.failures[opsServer.name] = const PanelException(
      status: 403,
      code: 'forbidden',
    );
    await pumpAudit(tester);
    final l = currentAppLocalizations;

    expect(find.text(l.panelLoadFailed), findsOneWidget);
    expect(find.text(l.panelReadOnly), findsOneWidget);

    panels
      ..failures.clear()
      ..audit = [_entry(150)];
    await tester.tap(find.text(l.retry));
    await tester.pumpAndSettle();

    expect(find.text('line 150'), findsOneWidget);
  });
}
