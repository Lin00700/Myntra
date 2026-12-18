import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/mintyx.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/add_server.dart';
import 'package:fl_clash/views/profiles/deploy_panel_server.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_panel.dart';
import '../helpers/test_app.dart';

const _naive = 'naive+https://user:pass@a.test:443#Tokyo';
const _quic = 'naive+quic://user:pass@a.test:443#Tokyo';
const _hy2 = 'hysteria2://pass@a.test:443#Tokyo';
const _subscription = 'https://example.com/sub';
const _other = 'https://example.com/other';

class _RecordingProfilesAction extends ProfilesAction {
  Completer<void>? shareCompletion;
  Profile? currentProfile;
  final single = <String>[];
  final batches = <List<String>>[];
  final shared = <List<String>>[];
  final navigated = <bool>[];
  final directDownloads = <bool?>[];

  @override
  Future<void> addProfileFromLink(
    String link, {
    String? label,
    String ageSecretKey = '',
    bool navigate = true,
    bool? directOnboarding,
  }) async {
    single.add(link);
    navigated.add(navigate);
    directDownloads.add(directOnboarding);
  }

  @override
  Future<void> addProfilesFromLinks(
    List<String> links, {
    bool navigate = true,
    bool? directOnboarding,
  }) async {
    batches.add(links);
    navigated.add(navigate);
    directDownloads.add(directOnboarding);
  }

  @override
  Future<void> addShareLinks(
    List<String> links, {
    bool navigate = false,
  }) async {
    shared.add(links);
    navigated.add(navigate);
    await shareCompletion?.future;
    currentProfile ??= Profile.normal();
    ref.invalidate(currentProfileProvider);
  }
}

Widget _app(
  _RecordingProfilesAction action, {
  List<Profile> profiles = const [],
  bool panels = false,
  bool concord = false,
}) {
  return TestApp(
    locale: const Locale('en'),
    overrides: [
      profilesActionProvider.overrideWith(() => action),
      profilesProvider.overrideWithValue(profiles),
      secretStoreProvider.overrideWithValue(panels ? FakeSecretStore() : null),
      if (concord) ...[
        coreHandlerProvider.overrideWithValue(
          CoreController.concord('concord'),
        ),
        isStartProvider.overrideWithValue(true),
        currentProfileProvider.overrideWith((ref) => action.currentProfile),
      ],
    ],
    child: Builder(
      builder: (context) => Center(
        child: SkyButton(
          label: 'open',
          onPressed: () => showAddServerSheet(context),
        ),
      ),
    ),
  );
}

Future<void> _add(
  WidgetTester tester,
  _RecordingProfilesAction action,
  String text, {
  List<Profile> profiles = const [],
  bool concord = false,
}) async {
  await tester.pumpWidget(_app(action, profiles: profiles, concord: concord));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
  await tester.tap(find.text(currentAppLocalizations.add));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AddServerLines.parse', () {
    test('tells share links from subscriptions, one a line', () {
      final lines = AddServerLines.parse(
        '$_naive\n  $_hy2  \n\n$_subscription\n',
      );
      expect(lines.shareLinks, [_naive, _hy2]);
      expect(lines.subscriptions, [_subscription]);
      expect(lines.unreadable, 0);
      expect(lines.canAdd, isTrue);
    });

    test('reads naive over QUIC as a server link', () {
      expect(AddServerLines.parse(_quic).shareLinks, [_quic]);
    });

    test('counts what is not a link and refuses to add it', () {
      final lines = AddServerLines.parse('$_naive\nnot a link');
      expect(lines.unreadable, 1);
      expect(lines.canAdd, isFalse);
    });

    test('drops a repeated line', () {
      expect(AddServerLines.parse('$_naive\n$_naive').shareLinks, [_naive]);
    });

    test('blank text is empty, not unreadable', () {
      final lines = AddServerLines.parse(' \n ');
      expect(lines.isEmpty, isTrue);
      expect(lines.canAdd, isFalse);
    });
  });

  testWidgets('server links join the local servers and stay on Home', (
    tester,
  ) async {
    final action = _RecordingProfilesAction();
    await _add(tester, action, '$_naive\n$_hy2');

    expect(action.shared, [
      [_naive, _hy2],
    ]);
    expect(action.navigated, [false]);
    expect(action.single, isEmpty);
    expect(action.batches, isEmpty);
    expect(find.byType(AddServerForm), findsNothing);
  });

  testWidgets('one subscription is added on its own, without navigating', (
    tester,
  ) async {
    final action = _RecordingProfilesAction();
    await _add(tester, action, _subscription);

    expect(action.single, [_subscription]);
    expect(action.navigated, [false]);
    expect(action.shared, isEmpty);
  });

  testWidgets('servers and subscriptions pasted together each go their way', (
    tester,
  ) async {
    final action = _RecordingProfilesAction();
    await _add(tester, action, '$_naive\n$_subscription\n$_other');

    expect(action.shared, [
      [_naive],
    ]);
    expect(action.batches, [
      [_subscription, _other],
    ]);
    expect(action.navigated, [false, false]);
  });

  testWidgets('subscription import waits for server link import', (
    tester,
  ) async {
    final shareCompletion = Completer<void>();
    final action = _RecordingProfilesAction()
      ..shareCompletion = shareCompletion;
    await _add(tester, action, '$_naive\n$_subscription');

    expect(action.shared, [
      [_naive],
    ]);
    expect(action.single, isEmpty);

    shareCompletion.complete();
    await tester.pumpAndSettle();
    expect(action.single, [_subscription]);
  });

  for (final urls in [_subscription, '$_subscription\n$_other']) {
    testWidgets(
      'Concord keeps first-import routing across mixed input: $urls',
      (tester) async {
        final action = _RecordingProfilesAction();
        await _add(tester, action, '$_naive\n$urls', concord: true);

        expect(action.currentProfile, isNotNull);
        expect(action.directDownloads, [true]);
      },
    );
  }

  testWidgets('Concord mixed input with an active profile remains routed', (
    tester,
  ) async {
    final action = _RecordingProfilesAction()
      ..currentProfile = Profile.normal();
    await _add(tester, action, '$_naive\n$_subscription', concord: true);

    expect(action.directDownloads, [false]);
  });

  testWidgets('a subscription already in the list is not added twice', (
    tester,
  ) async {
    final action = _RecordingProfilesAction();
    await _add(
      tester,
      action,
      '$_subscription\n$_other',
      profiles: const [
        Profile(id: 1, url: _subscription, autoUpdateDuration: Duration.zero),
      ],
    );

    expect(action.single, [_other]);
    expect(action.batches, isEmpty);
  });

  testWidgets('the summary counts what was pasted', (tester) async {
    await tester.pumpWidget(_app(_RecordingProfilesAction()));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '$_naive\n$_hy2');
    await tester.pump();

    expect(
      find.text(currentAppLocalizations.serverLinksCount(2)),
      findsOneWidget,
    );
  });

  testWidgets('where panels pair, the sheet opens in-app Mintyx deployment '
      'and keeps the standalone guide link', (tester) async {
    final opened = <Uri>[];
    final launch = launchMintyxGuide;
    launchMintyxGuide = (uri) async {
      opened.add(uri);
      return true;
    };
    addTearDown(() => launchMintyxGuide = launch);
    final l = currentAppLocalizations;

    await tester.pumpWidget(_app(_RecordingProfilesAction(), panels: true));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text(l.mintyxDeployHint), findsOneWidget);

    await tester.ensureVisible(find.text(l.mintyxDeployGuide));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.mintyxDeployGuide));
    expect(opened, [mintyxQuickStart('en')]);

    await tester.ensureVisible(find.text(l.mintyxDeploy));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.mintyxDeploy));
    await tester.pumpAndSettle();
    expect(find.byType(DeployPanelServerSheet), findsOneWidget);
  });

  testWidgets('where no panel pairs, the sheet offers no Mintyx', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_RecordingProfilesAction()));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text(currentAppLocalizations.mintyxDeploy), findsNothing);
  });

  testWidgets('an unreadable line keeps the sheet open', (tester) async {
    final action = _RecordingProfilesAction();
    await _add(tester, action, 'nope');

    expect(
      find.text(currentAppLocalizations.unreadableLinesCount(1)),
      findsOneWidget,
    );
    expect(action.single, isEmpty);
    expect(action.batches, isEmpty);
    expect(action.shared, isEmpty);
    expect(find.byType(AddServerForm), findsOneWidget);
  });
}
