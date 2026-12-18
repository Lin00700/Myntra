import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/profiles/panel/desktop/desktop_apps.dart';
import 'package:fl_clash/views/profiles/panel/desktop/dock.dart';
import 'package:fl_clash/views/profiles/panel/desktop/menu_bar.dart';
import 'package:fl_clash/views/profiles/panel/desktop/window_frame.dart';
import 'package:fl_clash/views/profiles/panel/destinations.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;

import '../../helpers/fake_panel.dart';
import '../../helpers/preferences.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';

const opsServer = PanelServer(
  id: 'tokyo',
  name: 'Tokyo',
  url: 'https://tokyo.example.com/mintyx',
  fingerprint: fakePanelCertificate,
);

/// Opens [page] on its own, as the panel's hub would push it.
Future<ProviderContainer> pumpOpsPage(
  WidgetTester tester,
  FakePanels panels,
  Widget page, {
  Size size = const Size(900, 800),
  bool settle = true,
  List<PanelServer> servers = const [opsServer],
  List<Override> overrides = const [],
  List<ProviderObserver>? observers,
  Map<String, Object> preferenceValues = const {},
}) async {
  final store = FakeSecretStore()
    ..secrets.addAll({for (final server in servers) server.id: fakePanelToken});
  await mockPreferences({
    'panel_servers': json.encode(servers),
    ...preferenceValues,
  });
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    observers: observers,
    overrides: [
      profilesProvider.overrideWith(() => TestProfiles(const [])),
      currentProfileIdProvider.overrideWithBuild((_, _) => null),
      ...panels.overrides(store),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;
  container.read(panelServersProvider);
  await tester.runAsync(pumpEventQueue);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: HostApp(
        navigatorKey: globalState.navigatorKey,
        locale: const Locale('en'),
        builder: (context, child) => wrapAppScopes(context, child!),
        home: page,
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
  return container;
}

/// Taps the confirmation of a message dialog, whose title may read the same.
Future<void> tapDialogButton(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(TextButton, label));
  await tester.pumpAndSettle();
}

/// Shows [tab] as the phone's dock does, or zooms its window on the desktop.
Future<void> openPanelTab(WidgetTester tester, PanelDesktopTab tab) async {
  final l = currentAppLocalizations;
  final sections = find.byType(NavigationDock);
  if (sections.evaluate().isEmpty) {
    await openPanelApp(tester, PanelFunction.ofTab(tab)!.label(l));
    return;
  }
  await tester.tap(
    find.descendant(of: sections, matching: find.text(tab.label(l))),
  );
  await tester.pumpAndSettle();
}

Finder findLabeled(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

Future<void> openPanelMenu(WidgetTester tester, String title) async {
  await tester.tap(
    find.descendant(of: find.byType(PanelMenuBar), matching: find.text(title)),
  );
  await tester.pumpAndSettle();
}

Finder get frontPanelWindow => find.byType(PanelWindowView).last;

Future<void> openPanelApp(
  WidgetTester tester,
  String label, {
  bool zoom = true,
}) async {
  await tester.tap(
    find.descendant(of: find.byType(PanelDock), matching: findLabeled(label)),
  );
  await tester.pumpAndSettle();
  final window = tester.widget<PanelWindowView>(frontPanelWindow).window;
  if (zoom && !window.isZoomed) {
    await tester.tap(
      find.descendant(
        of: frontPanelWindow,
        matching: findLabeled(currentAppLocalizations.panelDesktopZoom),
      ),
    );
    await tester.pumpAndSettle();
  }
}
