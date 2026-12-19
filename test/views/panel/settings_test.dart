import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/panel/attacks.dart';
import 'package:fl_clash/views/profiles/panel/common.dart';
import 'package:fl_clash/views/profiles/panel/destinations.dart';
import 'package:fl_clash/views/profiles/panel/settings.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_panel.dart';
import '../../helpers/glyph_finders.dart';
import 'ops_harness.dart';

const _settings = PanelSettings(
  publicHost: 'vpn.example.com',
  timeZone: 'Asia/Seoul',
  serverRegion: 'kr',
);
const _defaultDns = ['https+local://1.1.1.1/dns-query', '8.8.8.8'];

void main() {
  late FakePanels panels;

  setUp(() {
    panels = FakePanels()
      ..settings = _settings
      ..trafficPolicy = const PanelTrafficPolicy(
        blockBitTorrent: false,
        dnsServers: ['1.1.1.1'],
        defaultDnsServers: _defaultDns,
      )
      ..connectionPolicy = const PanelConnectionPolicy(connIdle: 300);
  });

  Future<void> pumpSettings(WidgetTester tester) =>
      pumpOpsPage(tester, panels, const PanelSettingsView(serverId: 'tokyo'));

  Finder inForm(Finder finder) =>
      find.descendant(of: find.byType(FormPage), matching: finder);

  Finder formField(String title) => inForm(
    find.descendant(
      of: find.widgetWithText(FormRow, title),
      matching: find.byType(TextFormField),
    ),
  );

  Future<void> openForm(WidgetTester tester, String row) async {
    final target = find.text(row);
    await tester.scrollUntilVisible(
      target,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(
      find.widgetWithText(TextButton, currentAppLocalizations.save),
    );
    await tester.pumpAndSettle();
  }

  Finder banner(String text) =>
      find.descendant(of: find.byType(ErrorBanner), matching: find.text(text));

  testWidgets('the three sections show what the panel holds', (tester) async {
    await pumpSettings(tester);
    final l = currentAppLocalizations;

    expect(find.text('vpn.example.com'), findsOneWidget);
    expect(find.text(l.panelSettingsNotSet), findsOneWidget);
    expect(find.text(l.panelRegionKr), findsOneWidget);
    expect(find.text('Asia/Seoul'), findsOneWidget);
    expect(find.text(l.enabled), findsNWidgets(3));
    expect(find.text(l.disabled), findsOneWidget);
    expect(find.text(l.panelSettingsDnsCount(1)), findsOneWidget);
    expect(find.text(l.secondsCount(300)), findsOneWidget);
    expect(
      find.text(l.panelSettingsDefaultValue(l.secondsCount(4))),
      findsOneWidget,
    );
  });

  testWidgets('the rest of the web panel settings open from here', (
    tester,
  ) async {
    await pumpSettings(tester);
    final l = currentAppLocalizations;

    await tester.scrollUntilVisible(
      find.text(l.panelSettingsMoreTip),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    for (final page in [
      PanelManagePage.account,
      PanelManagePage.reach,
      PanelManagePage.attacks,
    ]) {
      expect(find.text(page.label(l)), findsOneWidget);
    }

    await openForm(tester, PanelManagePage.attacks.label(l));

    expect(find.byType(PanelAttacksView), findsOneWidget);
    expect(panels.calls, contains('attackSummary'));
  });

  testWidgets('general settings are checked before they are sent whole', (
    tester,
  ) async {
    await pumpSettings(tester);
    final l = currentAppLocalizations;
    await openForm(tester, l.panelSettingsPublicHost);

    await tester.enterText(formField(l.panelSettingsPublicHost), 'https://x');
    await save(tester);
    expect(banner(l.panelSettingsPublicHostInvalid), findsOneWidget);
    expect(
      tester
          .widget<FormRow>(
            inForm(find.widgetWithText(FormRow, l.panelSettingsPublicHost)),
          )
          .invalid,
      isTrue,
    );
    expect(panels.bodies, isNot(contains('updateSettings')));

    await tester.enterText(
      formField(l.panelSettingsPublicHost),
      ' edge.example.com ',
    );
    await tester.enterText(
      formField(l.panelSettingsSubscriptionBaseUrl),
      'https://edge.example.com:8443/',
    );
    await save(tester);

    expect(panels.bodies['updateSettings'], {
      'publicHost': 'edge.example.com',
      'subscriptionBaseUrl': 'https://edge.example.com:8443',
      'timeZone': 'Asia/Seoul',
      'serverRegion': 'kr',
    });
    expect(find.byType(FormPage), findsNothing);
    expect(find.text('edge.example.com'), findsOneWidget);
  });

  Future<void> pickTimeZone(WidgetTester tester, String zone) async {
    final row = inForm(
      find.widgetWithText(
        FormRow,
        currentAppLocalizations.panelSettingsTimeZone,
      ),
    );
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: inForm(find.byType(Scrollable)).first,
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    final sheet = find.byType(SelectionSheet<String>);
    expect(
      find.descendant(
        of: sheet,
        matching: find.widgetWithText(DecorationListItem, 'Asia/Seoul'),
      ),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: sheet, matching: find.byGlyph(AppGlyphs.search)),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: sheet, matching: find.byType(TextField)),
      zone,
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: sheet,
        matching: find.widgetWithText(DecorationListItem, zone),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'a save finishing after the form is dismissed keeps settings open',
    (tester) async {
      final l = currentAppLocalizations;
      await pumpOpsPage(
        tester,
        panels,
        Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => BaseNavigator.push(
                context,
                const PanelSettingsView(serverId: 'tokyo'),
              ),
              child: Text(l.panelSettingsTitle),
            ),
          ),
        ),
      );
      await tester.tap(find.text(l.panelSettingsTitle));
      await tester.pumpAndSettle();
      await openForm(tester, l.panelSettingsPublicHost);
      await tester.enterText(
        formField(l.panelSettingsPublicHost),
        'new.example.com',
      );

      final response = Completer<void>();
      panels.gates['${opsServer.name} updateSettings'] = response;
      await tester.tap(find.widgetWithText(TextButton, l.save));
      await tester.pump();
      expect(panels.requests, contains('${opsServer.name} updateSettings'));
      expect(panels.settings, _settings);

      await tester.tapAt(const Offset(10, 400));
      await tester.pump();
      response.complete();
      await tester.pumpAndSettle();

      expect(find.byType(FormPage), findsNothing);
      expect(panels.settings.publicHost, 'new.example.com');
      expect(find.byType(PanelSettingsView), findsOneWidget);
      expect(find.text('new.example.com'), findsOneWidget);
    },
  );

  testWidgets('the time zone is picked from the IANA list', (tester) async {
    final container = await pumpOpsPage(
      tester,
      panels,
      const PanelSettingsView(serverId: 'tokyo'),
    );
    container.listen(panelVisitorsProvider(opsServer.id), (_, _) {});
    await tester.pumpAndSettle();
    final l = currentAppLocalizations;
    await openForm(tester, l.panelSettingsTimeZone);

    await pickTimeZone(tester, 'America/Argentina/Buenos_Aires');
    expect(inForm(find.text('America/Argentina/Buenos_Aires')), findsOneWidget);
    await save(tester);

    expect(
      panels.bodies['updateSettings'],
      containsPair('timeZone', 'America/Argentina/Buenos_Aires'),
    );
    expect(panels.calls.where((call) => call == 'visitors'), hasLength(2));
    expect(find.text('America/Argentina/Buenos_Aires'), findsOneWidget);
  });

  testWidgets('a field the panel refuses is marked in the form', (
    tester,
  ) async {
    await pumpSettings(tester);
    final l = currentAppLocalizations;
    panels.nextChangeFailure = const PanelException(
      status: 400,
      code: 'invalid',
      message: 'time zone must be an IANA name such as Asia/Seoul',
      field: 'timeZone',
    );
    await openForm(tester, l.panelSettingsTimeZone);

    await pickTimeZone(tester, 'America/Coyhaique');
    await save(tester);

    expect(banner(l.panelSettingsTimeZoneInvalid), findsOneWidget);
    final row = inForm(find.widgetWithText(FormRow, l.panelSettingsTimeZone));
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: inForm(find.byType(Scrollable)).first,
    );
    expect(tester.widget<FormRow>(row).invalid, isTrue);
    expect(find.byType(FormPage), findsOneWidget);
  });

  testWidgets('traffic rules keep the DNS servers apart from the defaults', (
    tester,
  ) async {
    await pumpSettings(tester);
    final l = currentAppLocalizations;
    await openForm(tester, l.panelSettingsBlockBitTorrent);

    await tester.tap(inForm(find.text(l.panelSettingsBlockBitTorrent)));
    await tester.pump();
    final dns = inForm(find.byType(TextField));
    await tester.enterText(dns, '1.1.1.1\nnot a server');
    await save(tester);
    expect(banner(l.panelSettingsDnsInvalid('not a server')), findsOneWidget);

    await tester.enterText(dns, ' tcp://8.8.8.8:53 \n\n1.1.1.1\n');
    await save(tester);

    expect(panels.bodies['updateTrafficPolicy'], {
      'blockChina': true,
      'blockBitTorrent': true,
      'blockIPv6': true,
      'ipv4Only': true,
      'dnsServers': ['tcp://8.8.8.8:53', '1.1.1.1'],
    });
    expect(find.text(l.panelSettingsDnsCount(2)), findsOneWidget);
  });

  testWidgets('connection timeouts take empty for the default', (tester) async {
    await pumpSettings(tester);
    final l = currentAppLocalizations;
    await openForm(tester, l.panelSettingsConnIdle);

    await tester.enterText(formField(l.panelSettingsConnIdle), '5');
    await save(tester);
    expect(banner(l.panelSettingsConnIdleRange), findsOneWidget);

    await tester.enterText(formField(l.panelSettingsConnIdle), '');
    await tester.enterText(formField(l.panelSettingsHandshake), '12');
    await save(tester);

    expect(panels.bodies['updateConnectionPolicy'], {
      'connIdle': 0,
      'handshake': 12,
    });
    expect(
      find.text(l.panelSettingsDefaultValue(l.secondsCount(180))),
      findsOneWidget,
    );
  });

  testWidgets('a section an older panel lacks says so', (tester) async {
    await pumpOpsPage(
      tester,
      panels,
      const PanelSettingsView(serverId: 'tokyo'),
      overrides: [
        panelTrafficPolicyProvider(opsServer.id).overrideWith(
          (ref) => Future.error(
            const PanelException(
              status: 404,
              code: 'not_found',
              message: 'no such endpoint',
            ),
          ),
        ),
      ],
    );
    final l = currentAppLocalizations;

    expect(find.text(l.panelFeatureOutdated), findsOneWidget);
    expect(find.text('vpn.example.com'), findsOneWidget);
    expect(find.text(l.secondsCount(300)), findsOneWidget);
  });

  test('a region reads by its code, "" as automatic', () {
    final l = lookupAppLocalizations(const Locale('zh'));

    expect(panelRegionLabel(l, 'jp'), l.panelRegionJp);
    expect(panelRegionLabel(l, 'other'), l.panelRegionOther);
    expect(panelRegionLabel(l, ''), l.panelRegionAuto);
    expect(panelRegionLabel(l, 'mars'), 'mars');
  });

  testWidgets('a server region the panel leaves out reads as automatic', (
    tester,
  ) async {
    panels.settings = const PanelSettings(publicHost: 'vpn.example.com');
    await pumpSettings(tester);

    expect(find.text(currentAppLocalizations.panelRegionAuto), findsOneWidget);
  });
}
