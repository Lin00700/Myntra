import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/panel_overview.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/providers/panel_overview.dart';
import 'package:fl_clash/providers/panel_sign_in.dart';
import 'package:fl_clash/views/profiles/panel/apps.dart';
import 'package:fl_clash/views/profiles/panel/desktop/desktop.dart';
import 'package:fl_clash/views/profiles/panel/desktop/desktop_apps.dart';
import 'package:fl_clash/views/profiles/panel/desktop/desktop_icons.dart';
import 'package:fl_clash/views/profiles/panel/desktop/desktop_windows.dart';
import 'package:fl_clash/views/profiles/panel/desktop/dock.dart';
import 'package:fl_clash/views/profiles/panel/desktop/menu_bar.dart';
import 'package:fl_clash/views/profiles/panel/desktop/window_frame.dart';
import 'package:fl_clash/views/profiles/panel/desktop_tabs.dart';
import 'package:fl_clash/views/profiles/panel/destinations.dart';
import 'package:fl_clash/views/profiles/panel/logs.dart';
import 'package:fl_clash/views/profiles/panel/visitors_detail.dart';
import 'package:fl_clash/views/profiles/panel/visitors_form.dart';
import 'package:fl_clash/views/profiles/panel_server.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderBase;
import 'package:flutter_test/flutter_test.dart';
import 'package:xterm2/xterm.dart';

import '../../helpers/fake_panel.dart';
import 'ops_harness.dart';

const _osaka = PanelServer(
  id: 'osaka',
  name: 'Osaka',
  url: 'https://osaka.example.com/mintyx',
  fingerprint: fakePanelCertificate,
);
const _servers = [opsServer, _osaka];
const _desktop = Size(1280, 900);
const _phone = Size(430, 932);
const _overview = PanelFunctionApp(PanelFunction.overview);
const _activity = PanelFunctionApp(PanelFunction.activity);
const _lines = PanelFunctionApp(PanelFunction.lines);
const _visitors = PanelFunctionApp(PanelFunction.visitors);
const _logs = PanelFunctionApp(PanelFunction.logs);
const _nginx = PanelSoftwareApp('nginx');

/// Every panel provider the container makes that goes once unwatched.
final class _MadeProviders extends ProviderObserver {
  final made = <ProviderBase<Object?>>{};

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) {
    final provider = context.provider;
    if (provider.isAutoDispose && (provider.name ?? '').startsWith('panel')) {
      made.add(provider);
    }
  }
}

Future<void> _press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool settle = true,
}) async {
  final modifier = controlSingleActivator(key).meta
      ? LogicalKeyboardKey.metaLeft
      : LogicalKeyboardKey.controlLeft;
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(modifier);
  await (settle ? tester.pumpAndSettle() : tester.pump());
}

Finder _windowOf(PanelDesktopApp app) => find.byWidgetPredicate(
  (widget) => widget is PanelWindowView && widget.window.app == app,
  description: 'the window of $app',
);

Finder _inWindow(PanelDesktopApp app, Finder finder) =>
    find.descendant(of: _windowOf(app), matching: finder);

Finder _onDock(String label) =>
    find.descendant(of: find.byType(PanelDock), matching: findLabeled(label));

Finder _onDesktop(String label) => find.descendant(
  of: find.byType(PanelDesktopIcons),
  matching: findLabeled(label),
);

Finder _inMenuBar(Finder finder) =>
    find.descendant(of: find.byType(PanelMenuBar), matching: finder);

PanelWindows _windows(WidgetTester tester) =>
    tester.widget<PanelDesktop>(find.byType(PanelDesktop)).windows;

PanelWindow _window(WidgetTester tester, PanelDesktopApp app) =>
    _windows(tester).windowOf(app)!;

/// Presses [label], a window control of [app]'s window.
Future<void> _control(
  WidgetTester tester,
  PanelDesktopApp app,
  String label,
) async {
  await tester.tap(_inWindow(app, findLabeled(label)));
  await tester.pumpAndSettle();
}

Future<void> _doubleClick(WidgetTester tester, Offset at) async {
  await tester.tapAt(at, kind: PointerDeviceKind.mouse);
  await tester.pump(const Duration(milliseconds: 60));
  await tester.tapAt(at, kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
}

Future<void> _switchServer(
  WidgetTester tester,
  String from,
  String to, {
  bool settle = true,
}) async {
  await openPanelMenu(tester, from);
  await tester.tap(find.text(to).last);
  await (settle ? tester.pumpAndSettle() : tester.pump());
}

Future<void> _quickOpen(WidgetTester tester, String name) async {
  await _press(tester, LogicalKeyboardKey.keyK);
  await tester.enterText(find.byType(EditableText), name);
  await tester.pump();
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
}

void main() {
  late FakePanels panels;

  setUp(() {
    panels = FakePanels()
      ..lines = const [
        PanelLine(
          id: 1,
          name: 'Tokyo REALITY',
          protocol: 'vless-reality',
          port: 443,
        ),
      ]
      ..visitors = const [PanelVisitor(id: 3, name: 'Alice')]
      ..visitorLists['Osaka'] = const [PanelVisitor(id: 7, name: 'Carol')]
      ..apps = const PanelApps(
        supported: true,
        apps: [
          PanelApp(id: 'nginx', service: true, installed: true),
          PanelApp(id: 'caddy', service: true),
        ],
      );
  });

  int asked(String call) =>
      panels.requests.where((request) => request == 'Tokyo $call').length;

  group('on a wide window', () {
    Future<ProviderContainer> pumpDesktop(WidgetTester tester) => pumpOpsPage(
      tester,
      panels,
      PanelServerView(serverId: 'tokyo'),
      servers: _servers,
      size: _desktop,
    );

    testWidgets('software another account installed gets its icon too', (
      tester,
    ) async {
      panels.apps = panels.apps.copyWith(
        apps: [
          ...panels.apps.apps,
          const PanelApp(
            id: panelHermesId,
            category: 'ai',
            others: [PanelAppCopy(account: 'hermes', version: '0.21.5')],
          ),
          const PanelApp(id: 'codex', category: 'ai'),
        ],
      );
      await pumpDesktop(tester);

      expect(_onDesktop(panelAppName(panelHermesId)), findsOneWidget);
      expect(_onDesktop(panelAppName('codex')), findsNothing);
    });

    testWidgets('the desktop shows every function and the installed software '
        'as icons, keeps the everyday ones and the running ones in the dock, '
        'and opens one window an app, raised when opened again', (
      tester,
    ) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      final nginx = panelAppName('nginx');

      for (final function in PanelFunction.values) {
        final label = function.label(l);
        final docked =
            panelDockFunctions.contains(function) ||
            panelDockTrailingFunctions.contains(function);
        expect(_onDesktop(label), findsOneWidget, reason: function.name);
        expect(
          _onDock(label),
          docked ? findsOneWidget : findsNothing,
          reason: function.name,
        );
      }
      expect(_onDesktop(nginx), findsOneWidget);
      expect(_onDock(nginx), findsOneWidget);
      expect(_onDesktop(panelAppName('caddy')), findsNothing);
      expect(find.byType(PanelWindowView), findsNothing);
      expect(find.byType(NavigationDock), findsNothing);

      await tester.tap(_onDock(l.panelLines));
      await tester.pumpAndSettle();
      expect(_inWindow(_lines, find.text('Tokyo REALITY')), findsOneWidget);
      expect(_windows(tester).focused?.app, _lines);

      final logs = PanelFunction.logs.label(l);
      await tester.tap(_onDesktop(logs), kind: PointerDeviceKind.mouse);
      await tester.pump(kDoubleTapTimeout * 2);
      expect(
        tester.widget<Semantics>(_onDesktop(logs)).properties.selected,
        isTrue,
      );
      expect(_windowOf(_logs), findsNothing);
      await _doubleClick(tester, tester.getCenter(_onDesktop(logs)));
      expect(_windowOf(_logs), findsOneWidget);
      expect(_onDock(logs), findsOneWidget);

      await tester.tap(_onDesktop(l.panelVisitors));
      await tester.pumpAndSettle();
      expect(_inWindow(_visitors, find.text('Alice')), findsOneWidget);
      expect(tester.widget<PanelDock>(find.byType(PanelDock)).running, {
        _lines,
        _logs,
        _visitors,
      });

      await tester.tap(_onDock(l.panelLines));
      await tester.pumpAndSettle();
      expect(_windowOf(_lines), findsOneWidget);
      expect(_windows(tester).windows.last.app, _lines);

      await tester.tap(_onDock(logs));
      await tester.pumpAndSettle();
      await _control(tester, _logs, l.close);
      expect(_windowOf(_logs), findsNothing);
      expect(_onDock(logs), findsNothing);
      expect(_windows(tester).focused?.app, _lines);

      await tester.tap(_onDock(nginx));
      await tester.pumpAndSettle();
      expect(_inWindow(_nginx, find.byType(PanelAppView)), findsOneWidget);
    });

    testWidgets('⌘` cycles the desktop windows, with the shortcut in the '
        'window menu', (tester) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      for (final app in [l.panelLines, l.panelVisitors, l.overview]) {
        await tester.tap(_onDock(app));
        await tester.pumpAndSettle();
      }
      expect(_windows(tester).focused?.app, _overview);

      await _press(tester, LogicalKeyboardKey.backquote);
      expect(_windows(tester).focused?.app, _lines);
      await _press(tester, LogicalKeyboardKey.backquote);
      expect(_windows(tester).focused?.app, _visitors);
      await _press(tester, LogicalKeyboardKey.backquote);
      expect(_windows(tester).focused?.app, _overview);

      await openPanelMenu(tester, l.panelDesktopWindow);
      expect(find.text(l.panelDesktopNextWindow), findsOneWidget);
      expect(find.text(l.panelDesktopTileWindows), findsOneWidget);
    });

    testWidgets('dragging a window to the left edge previews and drops it '
        'on the desktop\'s left half above the dock', (tester) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      await tester.tap(_onDock(l.panelLines));
      await tester.pumpAndSettle();
      final window = _window(tester, _lines);
      final start =
          tester.getTopLeft(_windowOf(_lines)) + const Offset(260, 19);
      final gesture = await tester.startGesture(
        start,
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(const Offset(2, 200));
      await tester.pump();
      final menuBottom = tester.getBottomLeft(find.byType(PanelMenuBar)).dy;
      final expected = Rect.fromLTWH(
        0,
        0,
        _desktop.width / 2,
        _desktop.height - menuBottom - panelDockExtent - 6,
      );
      expect(_windows(tester).snapPreview, rectMoreOrLessEquals(expected));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_windows(tester).snapPreview, isNull);
      expect(window.frame.value, rectMoreOrLessEquals(expected));

      final leftHalfTitle =
          tester.getTopLeft(_windowOf(_lines)) + const Offset(260, 19);
      await tester.dragFrom(
        leftHalfTitle,
        Offset(
          0,
          tester.getBottomLeft(find.byType(PanelMenuBar)).dy -
              100 -
              leftHalfTitle.dy,
        ),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(window.isZoomed, isTrue);
      expect(
        window.frame.value,
        rectMoreOrLessEquals(
          Rect.fromLTWH(0, 0, _desktop.width, expected.height),
        ),
      );
    });

    testWidgets('showing all windows tiles them, and picking one raises it '
        'and brings every window back', (tester) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      for (final app in [l.panelLines, l.panelVisitors, l.overview]) {
        await tester.tap(_onDock(app));
        await tester.pumpAndSettle();
      }
      final before = {
        for (final app in [_lines, _visitors, _overview])
          app: _window(tester, app).frame.value,
      };
      await openPanelMenu(tester, l.panelDesktopWindow);
      await tester.tap(find.text(l.panelDesktopTileWindows));
      await tester.pumpAndSettle();

      expect(_windows(tester).isTiled, isTrue);
      for (final app in before.keys) {
        expect(
          _window(tester, app).frame.value,
          isNot(rectMoreOrLessEquals(before[app]!)),
        );
      }

      final visitorsTitle =
          tester.getTopLeft(_windowOf(_visitors)) + const Offset(260, 19);
      await tester.tapAt(visitorsTitle, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(_windows(tester).isTiled, isFalse);
      expect(_windows(tester).focused?.app, _visitors);
      for (final MapEntry(key: app, value: frame) in before.entries) {
        expect(_window(tester, app).frame.value, rectMoreOrLessEquals(frame));
      }
    });

    testWidgets('a window moves by its title, resizes by its edge, zooms to '
        'the desktop above the dock and back, and minimizes into the dock '
        'with its page kept still', (tester) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      await tester.tap(_onDock(l.panelLines));
      await tester.pumpAndSettle();
      final window = _window(tester, _lines);
      final placed = window.frame.value;

      Offset title() =>
          tester.getTopLeft(_windowOf(_lines)) + const Offset(260, 19);
      await tester.dragFrom(
        title(),
        const Offset(-60, 40),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      final moved = placed.shift(const Offset(-60, 40));
      expect(window.frame.value, rectMoreOrLessEquals(moved));

      await tester.dragFrom(
        tester.getTopRight(_windowOf(_lines)) + const Offset(-3, 200),
        const Offset(50, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      final resized = Rect.fromLTRB(
        moved.left,
        moved.top,
        moved.right + 50,
        moved.bottom,
      );
      expect(window.frame.value, rectMoreOrLessEquals(resized));

      await _control(tester, _lines, l.panelDesktopZoom);
      expect(window.isZoomed, isTrue);
      final zoomed = tester.getRect(_windowOf(_lines)).deflate(5);
      expect(zoomed.left, 0);
      expect(zoomed.width, _desktop.width);
      expect(zoomed.top, tester.getBottomLeft(find.byType(PanelMenuBar)).dy);
      expect(zoomed.bottom, _desktop.height - panelDockExtent - 6);

      await _doubleClick(tester, title());
      expect(window.isZoomed, isFalse);
      expect(window.frame.value, rectMoreOrLessEquals(resized));

      await openPanelMenu(tester, l.panelDesktopWindow);
      await tester.tap(find.text(l.panelDesktopZoom));
      await tester.pumpAndSettle();
      expect(window.isZoomed, isTrue);

      final page = tester.element(find.byType(PanelLinesTab));
      await _control(tester, _lines, l.minimize);
      expect(window.isMinimized, isTrue);
      expect(find.byType(PanelLinesTab), findsNothing);
      expect(PageActivityScope.isActiveOf(page), isFalse);
      expect(TickerMode.valuesOf(page).enabled, isFalse);
      expect(_windows(tester).focused, isNull);

      await tester.tap(_onDock(l.panelLines));
      await tester.pumpAndSettle();
      expect(window.isShown, isTrue);
      expect(window.isZoomed, isTrue);
      expect(tester.element(find.byType(PanelLinesTab)), same(page));
      expect(PageActivityScope.isActiveOf(page), isTrue);

      await openPanelMenu(tester, l.panelDesktopWindow);
      await tester.tap(find.text(l.close));
      await tester.pumpAndSettle();
      expect(_windowOf(_lines), findsNothing);
      expect(_windows(tester).windows, isEmpty);
      expect(_onDock(l.panelLines), findsOneWidget);
    });

    testWidgets('the menu bar reads the host load and memory, warning in '
        'color, and its menu lists disks and findings', (tester) async {
      panels.hostHealth = const PanelHostHealth(
        load: [2, 1, 1],
        cpus: 4,
        memTotal: 1000,
        memAvailable: 400,
        disks: [
          PanelHostDisk(mount: '/', total: 1000, free: 100),
          PanelHostDisk(mount: '/data', total: 2000, free: 1000),
        ],
        level: 'warn',
        issues: [PanelHostIssue(kind: 'disk', level: 'warn', target: '/')],
      );
      await pumpDesktop(tester);
      final l = currentAppLocalizations;

      expect(_inMenuBar(find.text('50%')), findsOneWidget);
      expect(_inMenuBar(find.text('60%')), findsOneWidget);
      final reading = tester.widget<Text>(_inMenuBar(find.text('50%')).first);
      expect(
        reading.style?.color,
        tester.element(find.byType(PanelMenuBar)).colorScheme.warning,
      );

      await tester.tap(_inMenuBar(find.text('50%')).first);
      await tester.pumpAndSettle();
      final menu = find.byType(PopupMenu);
      expect(
        find.descendant(of: menu, matching: find.text(l.panelActivityMonitor)),
        findsOneWidget,
      );
      expect(find.text('/'), findsOneWidget);
      expect(find.text('/data'), findsOneWidget);
      expect(find.text(l.panelHostDiskLow('/')), findsOneWidget);

      await tester.tap(
        find.descendant(of: menu, matching: find.text(l.panelActivityMonitor)),
      );
      await tester.pumpAndSettle();
      expect(_windowOf(_activity), findsOneWidget);
    });

    testWidgets('the activity monitor samples fast only while its window is '
        'active', (tester) async {
      panels.hostHealth = const PanelHostHealth(
        load: [1, 1, 1],
        cpus: 4,
        memTotal: 1000,
        memAvailable: 500,
        disks: [PanelHostDisk(mount: '/', total: 1000, free: 500)],
      );
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      await _doubleClick(
        tester,
        tester.getCenter(_onDesktop(l.panelActivityMonitor)),
      );
      expect(find.text('CPU'), findsOneWidget);
      final (status0, host0) = (asked('status'), asked('hostHealth'));

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(asked('status'), status0 + 1);
      expect(asked('hostHealth'), host0 + 1);

      await _control(tester, _activity, l.minimize);
      final (status1, host1) = (asked('status'), asked('hostHealth'));
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(asked('status'), status1);
      expect(asked('hostHealth'), host1);

      await tester.tap(_onDock(l.panelActivityMonitor));
      await tester.pumpAndSettle();
      final (status2, host2) = (asked('status'), asked('hostHealth'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(asked('status'), status2 + 1);
      expect(asked('hostHealth'), host2 + 1);

      await _control(tester, _activity, l.close);
      final (status3, host3) = (asked('status'), asked('hostHealth'));
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(asked('status'), status3);
      expect(asked('hostHealth'), host3);
    });

    testWidgets('a window asks the panel again only while it shows, and the '
        'menu bar keeps Xray\'s state and the host readings while no overview '
        'window does', (tester) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      final (status, host) = (asked('status'), asked('hostHealth'));
      expect(_inMenuBar(findLabeled('Xray ${l.running}')), findsOneWidget);

      panels.engines['Tokyo'] = const PanelEngine(
        binaryFound: true,
        version: '25.10.15',
      );
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(asked('status'), status + 1);
      expect(asked('hostHealth'), host + 1);
      expect(_inMenuBar(findLabeled('Xray ${l.notRunning}')), findsOneWidget);

      await tester.tap(_onDock(l.overview));
      await tester.pumpAndSettle();
      expect(asked('status'), status + 2);
      final (shown, hostShown) = (asked('status'), asked('hostHealth'));
      expect(hostShown, greaterThan(host));

      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(asked('status'), shown + 1);
      expect(asked('hostHealth'), hostShown + 1);

      await _control(tester, _overview, l.minimize);
      expect(asked('status'), shown + 1);
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(asked('status'), shown + 2);
      expect(asked('hostHealth'), hostShown + 2);

      await tester.tap(_onDock(l.panelLines));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 90));
      await tester.pumpAndSettle();
      expect(asked('visitors'), 0);

      await tester.tap(_onDock(l.panelVisitors));
      await tester.pumpAndSettle();
      expect(asked('visitors'), 1);
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(asked('visitors'), 2);

      await _control(tester, _visitors, l.minimize);
      await tester.pump(const Duration(seconds: 90));
      await tester.pumpAndSettle();
      expect(asked('visitors'), 2);
    });

    testWidgets('a panel that never answered says why, with no icons, dock or '
        'window menu until it answers', (tester) async {
      panels.failures['Tokyo'] = DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionTimeout,
      );
      await pumpDesktop(tester);
      final l = currentAppLocalizations;

      expect(find.text(l.panelUnreachable), findsOneWidget);
      expect(find.byType(PanelDock), findsNothing);
      expect(find.byType(PanelDesktopIcons), findsNothing);
      expect(_inMenuBar(find.text('Tokyo')), findsOneWidget);
      expect(_inMenuBar(find.text(l.panelDesktopWindow)), findsNothing);

      await _press(tester, LogicalKeyboardKey.digit2);
      expect(find.byType(PanelWindowView), findsNothing);

      panels.failures.clear();
      await tester.tap(find.text(l.retry));
      await tester.pumpAndSettle();

      expect(find.text(l.panelUnreachable), findsNothing);
      expect(_onDock(l.panelLines), findsOneWidget);
      expect(_onDesktop(l.panelLines), findsOneWidget);
      expect(_inMenuBar(find.text(l.panelDesktopWindow)), findsOneWidget);
    });

    testWidgets('a lost connection reconnects with backoff, refreshing the '
        'open windows when it returns', (tester) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      expect(_inMenuBar(find.text(l.panelConnectionConnected)), findsOneWidget);
      await tester.tap(_onDock(l.panelLines));
      await tester.pumpAndSettle();
      final lines = asked('lines');

      panels.failures['Tokyo status'] = DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionTimeout,
      );
      await _press(tester, LogicalKeyboardKey.keyR);
      expect(
        _inMenuBar(find.text(l.panelConnectionReconnecting)),
        findsOneWidget,
      );

      panels.failures.remove('Tokyo status');
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(_inMenuBar(find.text(l.panelConnectionConnected)), findsOneWidget);
      expect(asked('lines'), greaterThan(lines));
    });

    testWidgets('a changed host key is explained without automatic retries, '
        'and the menu reconnects by hand', (tester) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      panels.failures['Tokyo status'] = const PanelSshException(
        PanelSshIssue.hostKeyMismatch,
      );

      await _press(tester, LogicalKeyboardKey.keyR);
      expect(
        _inMenuBar(find.text(l.panelConnectionDisconnected)),
        findsOneWidget,
      );
      final status = asked('status');
      await tester.pump(const Duration(seconds: 60));
      await tester.pumpAndSettle();
      expect(asked('status'), status);

      await tester.tap(_inMenuBar(find.text(l.panelConnectionDisconnected)));
      await tester.pumpAndSettle();
      expect(find.text(l.panelConnectionLastError), findsOneWidget);
      expect(find.text(l.panelSshHostKeyChanged), findsOneWidget);

      panels.failures.remove('Tokyo status');
      await tester.tap(find.text(l.panelConnectionReconnect));
      await tester.pumpAndSettle();
      expect(_inMenuBar(find.text(l.panelConnectionConnected)), findsOneWidget);
    });

    testWidgets('reconnecting stops after repeated failures instead of '
        'asking forever', (tester) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      panels.failures['Tokyo status'] = DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionTimeout,
      );

      await _press(tester, LogicalKeyboardKey.keyR);
      expect(
        _inMenuBar(find.text(l.panelConnectionReconnecting)),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(
        _inMenuBar(find.text(l.panelConnectionDisconnected)),
        findsOneWidget,
      );

      final status = asked('status');
      await tester.pump(const Duration(seconds: 60));
      await tester.pumpAndSettle();
      expect(asked('status'), status);
    });

    testWidgets('a fix on the overview opens its page\'s window, leaving the '
        'overview showing and asking in its own', (tester) async {
      panels.engines['Tokyo'] = const PanelEngine(
        running: true,
        binaryFound: true,
        version: '25.10.15',
        recentRestarts: panelRestartsOften,
      );
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      await tester.tap(_onDock(l.overview));
      await tester.pumpAndSettle();

      final fix = _inWindow(
        _overview,
        find.widgetWithText(TonalButton, l.panelEngineLogs),
      );
      await tester.ensureVisible(fix);
      await tester.tap(fix);
      await tester.pumpAndSettle();
      expect(_windows(tester).focused?.app, _logs);
      expect(
        _inWindow(_overview, find.byType(PanelEngineLogsView)),
        findsNothing,
      );

      final status = asked('status');
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(asked('status'), status + 1);
    });

    testWidgets('with animations off a window closes at once, without '
        'disturbing the build that closes it', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpDesktop(tester);

      await _press(tester, LogicalKeyboardKey.digit2);
      expect(_windows(tester).focused?.app, _lines);
      await _press(tester, LogicalKeyboardKey.keyW);

      expect(tester.takeException(), isNull);
      expect(_windowOf(_lines), findsNothing);
    });

    testWidgets('the clock keeps its server time and format choices per '
        'server', (tester) async {
      panels.settings = const PanelSettings(timeZone: 'Pacific/Auckland');
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      String shownText() => tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(PanelMenuBarClock),
              matching: find.byType(Text),
            ),
          )
          .map((text) => text.data)
          .join();
      expect(shownText(), isNot(contains('·')));

      await tester.tap(find.byType(PanelMenuBarClock));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.panelClockBothTimes));
      await tester.pumpAndSettle();
      expect(shownText(), contains('·'));
      expect(await preferences.getPanelClockMode('tokyo'), PanelClockMode.both);

      await tester.tap(find.byType(PanelMenuBarClock));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.panelClock12Hour));
      await tester.pumpAndSettle();
      expect(shownText(), anyOf(contains('AM'), contains('PM')));
      expect(await preferences.getPanelClockHour12('tokyo'), isTrue);

      await _switchServer(tester, 'Tokyo', 'Osaka');
      expect(shownText(), isNot(contains('·')));
      expect(await preferences.getPanelClockMode('osaka'), isNull);

      await _switchServer(tester, 'Osaka', 'Tokyo');
      expect(shownText(), contains('·'));
    });

    testWidgets('the menu bar\'s Xray item opens the overview, whose tiles '
        'open the lines and visitors windows', (tester) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;

      await tester.tap(_inMenuBar(find.text('Xray')));
      await tester.pumpAndSettle();
      expect(_windows(tester).focused?.app, _overview);

      Finder tile(String title) => _inWindow(
        _overview,
        find.descendant(of: find.byType(Card), matching: find.text(title)),
      );
      await tester.ensureVisible(tile(l.panelLines));
      await tester.tap(tile(l.panelLines));
      await tester.pumpAndSettle();
      expect(_windows(tester).focused?.app, _lines);
      expect(_inWindow(_lines, find.text('Tokyo REALITY')), findsOneWidget);

      await tester.tap(_onDock(l.overview));
      await tester.pumpAndSettle();
      await tester.ensureVisible(tile(l.panelVisitors));
      await tester.tap(tile(l.panelVisitors));
      await tester.pumpAndSettle();
      expect(_windows(tester).focused?.app, _visitors);
      expect(_inWindow(_visitors, find.text('Alice')), findsOneWidget);
    });

    testWidgets('the keyboard opens the dock\'s apps, adds to the front '
        'window\'s list, closes the front window unless a sheet is up over '
        'it, minimizes it, and refreshes once at a time over the same '
        'connection', (tester) async {
      await pumpDesktop(tester);

      await _press(tester, LogicalKeyboardKey.digit2);
      expect(_windows(tester).focused?.app, _lines);
      await _press(tester, LogicalKeyboardKey.keyN);
      expect(_inWindow(_lines, find.text('NaiveProxy')), findsOneWidget);
      Navigator.of(tester.element(find.text('NaiveProxy'))).pop();
      await tester.pumpAndSettle();

      await _press(tester, LogicalKeyboardKey.digit3);
      await _press(tester, LogicalKeyboardKey.keyN);
      final form = _inWindow(_visitors, find.byType(PanelVisitorForm));
      expect(form, findsOneWidget);

      await _press(tester, LogicalKeyboardKey.keyW);
      expect(form, findsOneWidget);
      Navigator.of(tester.element(form)).pop();
      await tester.pumpAndSettle();
      await _press(tester, LogicalKeyboardKey.keyW);
      expect(_windowOf(_visitors), findsNothing);
      expect(_windows(tester).focused?.app, _lines);

      await _press(tester, LogicalKeyboardKey.keyM);
      expect(_window(tester, _lines).isMinimized, isTrue);
      expect(_windows(tester).focused, isNull);
      await _press(tester, LogicalKeyboardKey.keyN);
      expect(find.text('NaiveProxy'), findsNothing);

      const attacks = PanelFunctionApp(PanelFunction.attacks);
      await _press(tester, LogicalKeyboardKey.digit7);
      expect(_windows(tester).focused?.app, attacks);
      await _press(tester, LogicalKeyboardKey.digit8);
      expect(_windows(tester).focused?.app, attacks);
      expect(_windows(tester).openApps, [_lines, attacks]);

      final status = asked('status');
      final connection = panels.apis.last;
      final answer = panels.gates['Tokyo status'] = Completer<void>();
      await _press(tester, LogicalKeyboardKey.keyR, settle: false);
      expect(
        _inMenuBar(
          find.descendant(
            of: find.byTooltip(currentAppLocalizations.refresh),
            matching: find.byType(ActivityIndicator),
          ),
        ),
        findsOneWidget,
      );
      await _press(tester, LogicalKeyboardKey.keyR, settle: false);
      expect(asked('status'), status + 1);
      answer.complete();
      panels.gates.remove('Tokyo status');
      await tester.pumpAndSettle();
      expect(asked('status'), status + 1);
      // A refresh asks again over the same connection, which a shell in a
      // terminal window shares.
      expect(connection.closed, isFalse);
      expect(panels.apis.last, same(connection));
    });

    testWidgets('⌘K opens the window of the section, page, visitor or line it '
        'finds, and switches servers in place', (tester) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;

      await _quickOpen(tester, PanelDesktopTab.lines.label(l));
      expect(_windows(tester).focused?.app, _lines);

      await _quickOpen(tester, PanelManagePage.reach.label(l));
      const reach = PanelFunctionApp(PanelFunction.reach);
      expect(_windows(tester).focused?.app, reach);
      expect(
        _inWindow(
          reach,
          find.byType(PanelManagePage.reach.page(opsServer.id).runtimeType),
        ),
        findsOneWidget,
      );

      await _quickOpen(tester, 'Alice');
      expect(_windows(tester).focused?.app, _visitors);
      expect(_inWindow(_visitors, find.byType(PanelVisitorView)), findsOne);

      await _quickOpen(tester, 'Osaka');
      expect(_inMenuBar(find.text('Osaka')), findsOneWidget);
      expect(_windowOf(_visitors), findsNothing);
      await tester.tap(_onDock(l.panelVisitors));
      await tester.pumpAndSettle();
      expect(_inWindow(_visitors, find.text('Carol')), findsOneWidget);
      expect(find.byType(PanelVisitorView), findsNothing);

      await _quickOpen(tester, 'Tokyo REALITY');
      expect(_windows(tester).focused?.app, _lines);
      expect(_inWindow(_lines, find.text(l.panelLineEdit)), findsWidgets);
    });

    testWidgets('a terminal keeps its shell while the desktop shows another '
        'server, its dock icon brings it back from the dock, and the front '
        'window takes the keys', (tester) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      Terminal shell() =>
          tester.widget<TerminalView>(find.byType(TerminalView)).terminal;
      bool typesInto(PanelDesktopApp app) {
        final focused = FocusManager.instance.primaryFocus?.context;
        return focused != null &&
            find
                .descendant(
                  of: _windowOf(app),
                  matching: find.byWidget(focused.widget),
                )
                .evaluate()
                .isNotEmpty;
      }

      await tester.tap(_onDock(l.panelTerminal));
      await tester.pumpAndSettle();
      final terminal = _windows(tester).focused!.app;
      expect(terminal, isA<PanelTerminalApp>());
      final opened = shell();
      expect(typesInto(terminal), isTrue);

      await tester.tap(_onDock(l.panelLines));
      await tester.pumpAndSettle();
      expect(typesInto(_lines), isTrue);
      await tester.tapAt(
        tester.getBottomLeft(_inWindow(terminal, find.byType(TerminalView))) +
            const Offset(12, -40),
      );
      await tester.pumpAndSettle();
      expect(_windows(tester).focused?.app, terminal);
      expect(typesInto(terminal), isTrue);
      await tester.tap(_onDock(l.panelLines));
      await tester.pumpAndSettle();
      expect(_windows(tester).focused?.app, _lines);
      expect(typesInto(terminal), isFalse);
      await _press(tester, LogicalKeyboardKey.backquote);
      expect(_windows(tester).focused?.app, terminal);
      expect(typesInto(terminal), isTrue);

      await _switchServer(tester, 'Tokyo', 'Osaka');
      expect(find.byType(TerminalView), findsNothing);
      await _switchServer(tester, 'Osaka', 'Tokyo');
      expect(shell(), same(opened));

      await _control(tester, terminal, l.minimize);
      await tester.tap(_onDock(l.panelTerminal));
      await tester.pumpAndSettle();
      expect(_window(tester, terminal).isShown, isTrue);
      expect(_windows(tester).openApps.whereType<PanelTerminalApp>(), [
        terminal,
      ]);
      expect(shell(), same(opened));

      await tester.tap(_onDock(l.panelTerminal));
      await tester.pumpAndSettle();
      expect(
        _windows(tester).openApps.whereType<PanelTerminalApp>(),
        hasLength(2),
      );
    });

    testWidgets('the server menu switches to another server\'s own windows '
        'in place, keeping each server\'s layout apart', (tester) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      await tester.tap(_onDock(l.panelVisitors));
      await tester.pumpAndSettle();
      await tester.tap(_onDock(panelAppName('nginx')));
      await tester.pumpAndSettle();
      final navigator = Navigator.of(
        tester.element(find.byType(PanelServerView)),
      );
      expect(_inWindow(_visitors, find.text('Alice')), findsOneWidget);

      final osaka = panels.gates['Osaka'] = Completer<void>();
      await _switchServer(tester, 'Tokyo', 'Osaka', settle: false);
      for (var frame = 0; frame < 4; frame++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.text('Alice'), findsNothing);
      expect(find.byType(PanelDock), findsOneWidget);
      expect(find.byType(PanelWindowView), findsNothing);

      osaka.complete();
      panels.gates.remove('Osaka');
      await tester.pumpAndSettle();

      expect(_inMenuBar(find.text('Osaka')), findsOneWidget);
      expect(find.byType(PanelWindowView), findsNothing);
      await tester.tap(_onDock(l.panelVisitors));
      await tester.pumpAndSettle();
      expect(_inWindow(_visitors, find.text('Carol')), findsOneWidget);
      expect(_windows(tester).openApps, [_visitors]);
      expect(
        Navigator.of(tester.element(find.byType(PanelServerView))),
        same(navigator),
      );

      await _switchServer(tester, 'Osaka', 'Tokyo');
      expect(_inWindow(_visitors, find.text('Alice')), findsOneWidget);
      expect(_windows(tester).openApps, [_visitors, _nginx]);

      await _switchServer(tester, 'Tokyo', 'Osaka');
      expect(_inWindow(_visitors, find.text('Carol')), findsOneWidget);
      expect(_windows(tester).openApps, [_visitors]);
    });

    testWidgets('the window menu closes every window', (tester) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      await tester.tap(_onDock(l.panelLines));
      await tester.pumpAndSettle();
      await tester.tap(_onDock(l.panelVisitors));
      await tester.pumpAndSettle();
      expect(find.byType(PanelWindowView), findsNWidgets(2));

      await openPanelMenu(tester, l.panelDesktopWindow);
      await tester.tap(find.text(l.closeAllWindows));
      await tester.pumpAndSettle();

      expect(find.byType(PanelWindowView), findsNothing);
      expect(_windows(tester).windows, isEmpty);
    });

    testWidgets('every management page opens as a window of its own, the '
        'account\'s choosing how this device signs in where login keys are '
        'kept', (tester) async {
      panels.loginKeys = FakeLoginKeys();
      final container = await pumpDesktop(tester);
      final l = currentAppLocalizations;
      expect(container.exists(panelSignInProvider(opsServer.id)), isFalse);

      for (final page in PanelManagePage.values) {
        final app = PanelFunctionApp(PanelFunction.ofPage(page));
        await tester.tap(_onDesktop(app.label(l)));
        await tester.pumpAndSettle();
        final type = page.page(opsServer.id).runtimeType;
        expect(_inWindow(app, find.byType(type)), findsOneWidget);
        if (page == PanelManagePage.account) {
          expect(container.exists(panelSignInProvider(opsServer.id)), isTrue);
          expect(_inWindow(app, find.text(l.panelSignInMode)), findsOneWidget);
        }
        _windows(tester).close(_window(tester, app));
        await tester.pumpAndSettle();
      }
      expect(find.byType(PanelWindowView), findsNothing);
    });

    testWidgets('reopening the desktop restores the normal windows, not the '
        'show-all-windows tiles', (tester) async {
      await pumpDesktop(tester);
      final l = currentAppLocalizations;
      await tester.tap(_onDock(l.panelVisitors));
      await tester.pumpAndSettle();
      await tester.tap(_onDock(l.panelLines));
      await tester.pumpAndSettle();
      final visitors = _window(tester, _visitors).frame.value;
      final lines = _window(tester, _lines).frame.value;
      await _control(tester, _lines, l.panelDesktopZoom);

      await openPanelMenu(tester, l.panelDesktopWindow);
      await tester.tap(find.text(l.panelDesktopTileWindows));
      await tester.pumpAndSettle();
      expect(_windows(tester).isTiled, isTrue);
      expect(
        _window(tester, _visitors).frame.value,
        isNot(rectMoreOrLessEquals(visitors)),
      );

      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(pumpEventQueue);
      final layout = await preferences.getPanelWindowLayout('tokyo');
      await pumpOpsPage(
        tester,
        panels,
        PanelServerView(serverId: 'tokyo'),
        servers: _servers,
        size: _desktop,
        preferenceValues: {'$panelWindowLayoutKey.tokyo': json.encode(layout)},
      );

      expect(_windows(tester).isTiled, isFalse);
      expect(
        _window(tester, _visitors).frame.value,
        rectMoreOrLessEquals(visitors),
      );
      expect(_window(tester, _lines).isZoomed, isTrue);
      await _control(tester, _lines, l.panelDesktopZoom);
      expect(_window(tester, _lines).frame.value, rectMoreOrLessEquals(lines));
    });

    testWidgets('a desktop opened anew restores the server\'s saved windows '
        'and leaves out software since uninstalled', (tester) async {
      Future<void> pumpNew([Map<String, Object> values = const {}]) =>
          pumpOpsPage(
            tester,
            panels,
            PanelServerView(serverId: 'tokyo'),
            servers: _servers,
            size: _desktop,
            preferenceValues: values,
          );
      await pumpNew();
      final l = currentAppLocalizations;
      await tester.tap(_onDock(l.panelLines));
      await tester.pumpAndSettle();
      await tester.tap(_onDock(l.panelVisitors));
      await tester.pumpAndSettle();
      await tester.tap(_onDock(panelAppName('nginx')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(pumpEventQueue);

      final layout = await preferences.getPanelWindowLayout('tokyo');
      expect(layout, hasLength(3));
      final saved = {'$panelWindowLayoutKey.tokyo': json.encode(layout)};
      panels.apps = const PanelApps(
        supported: true,
        apps: [PanelApp(id: 'nginx', service: true)],
      );
      await tester.pumpWidget(const SizedBox());

      await pumpNew(saved);
      expect(_windows(tester).openApps, [_lines, _visitors]);
      expect(find.byType(PanelWindowView), findsNWidgets(2));
      expect(_windowOf(_nginx), findsNothing);

      panels.apps = const PanelApps(
        supported: true,
        apps: [PanelApp(id: 'nginx', service: true, installed: true)],
      );
      panels.failures['Tokyo apps'] = DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionTimeout,
      );
      await tester.pumpWidget(const SizedBox());
      await pumpNew(saved);
      expect(_windows(tester).openApps, [_lines, _visitors, _nginx]);
      panels.failures.remove('Tokyo apps');
    });

    testWidgets(
      'a desktop opened again from the same widget comes back on '
      'its server with its windows; one opened anew without a saved layout starts over',
      (tester) async {
        final page = PanelServerView(serverId: 'tokyo');
        Future<void> pump(PanelServerView page) => pumpOpsPage(
          tester,
          panels,
          page,
          servers: _servers,
          size: _desktop,
        );
        await pump(page);
        final l = currentAppLocalizations;
        await tester.tap(_onDock(l.panelVisitors));
        await tester.pumpAndSettle();
        await _switchServer(tester, 'Tokyo', 'Osaka');
        await tester.tap(_onDock(l.panelVisitors));
        await tester.pumpAndSettle();

        await tester.pumpWidget(const SizedBox());
        await pump(page);
        expect(_inMenuBar(find.text('Osaka')), findsOneWidget);
        expect(_inWindow(_visitors, find.text('Carol')), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await pump(PanelServerView(serverId: 'tokyo'));
        expect(_inMenuBar(find.text('Tokyo')), findsOneWidget);
        expect(find.byType(PanelWindowView), findsNothing);
      },
    );

    testWidgets('every panel provider the desktop watched goes once it '
        'closes', (tester) async {
      final observer = _MadeProviders();
      final container = await pumpOpsPage(
        tester,
        panels,
        const Text('Servers'),
        servers: _servers,
        size: _desktop,
        observers: [observer],
      );
      expect(observer.made, isEmpty);

      unawaited(
        BaseNavigator.push(
          tester.element(find.text('Servers')),
          PanelServerView(serverId: 'tokyo'),
        ),
      );
      await tester.pumpAndSettle();
      final l = currentAppLocalizations;
      for (final function in panelDockFunctions) {
        await tester.tap(_onDock(function.label(l)));
        await tester.pumpAndSettle();
      }
      await tester.tap(_onDock(panelAppName('nginx')));
      await tester.pumpAndSettle();
      await _switchServer(tester, 'Tokyo', 'Osaka');
      for (final function in panelDockFunctions) {
        await tester.tap(_onDock(function.label(l)));
        await tester.pumpAndSettle();
      }
      await tester.tap(_onDock(panelAppName('nginx')));
      await tester.pumpAndSettle();
      await _press(tester, LogicalKeyboardKey.keyK);
      expect(find.byType(SearchField), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(SearchField), findsNothing);

      expect(
        observer.made,
        containsAll(<ProviderBase<Object?>>[
          for (final id in [opsServer.id, _osaka.id]) ...[
            panelOverviewProvider(id),
            panelLinesProvider(id),
            panelVisitorsProvider(id),
            panelHostHealthProvider(id),
            panelAppsProvider(id),
          ],
        ]),
      );

      Navigator.of(tester.element(find.byType(PanelServerView))).pop();
      await tester.pumpAndSettle();

      expect(find.byType(PanelServerView), findsNothing);
      for (final provider in observer.made) {
        expect(container.exists(provider), isFalse, reason: '$provider');
      }
    });
  });

  group('on a phone', () {
    Future<ProviderContainer> pumpPhone(WidgetTester tester) => pumpOpsPage(
      tester,
      panels,
      PanelServerView(serverId: 'tokyo'),
      servers: _servers,
      size: _phone,
    );

    Finder inBar(Finder finder) =>
        find.descendant(of: find.byType(AppBar), matching: finder);

    Finder onSections(String label) => find.descendant(
      of: find.byType(NavigationDock),
      matching: find.text(label),
    );

    int selectedTab(WidgetTester tester) => tester
        .widget<NavigationDock>(find.byType(NavigationDock))
        .selectedIndex;

    Element tabOf<T extends Widget>(WidgetTester tester) =>
        tester.element(find.byType(T, skipOffstage: false));

    testWidgets('the dock switches between the four sections, building each '
        'on its first visit and keeping it, still and out of view, after', (
      tester,
    ) async {
      await pumpPhone(tester);
      final l = currentAppLocalizations;

      expect(find.byType(PanelDesktop), findsNothing);
      expect(selectedTab(tester), PanelDesktopTab.overview.index);
      for (final tab in PanelDesktopTab.values) {
        expect(onSections(tab.label(l)), findsOneWidget);
      }
      expect(find.text('Xray'), findsOneWidget);
      expect(find.byType(PanelLinesTab, skipOffstage: false), findsNothing);
      expect(find.byType(PanelVisitorsTab, skipOffstage: false), findsNothing);
      expect(find.byType(PanelManageGrid, skipOffstage: false), findsNothing);

      await tester.tap(onSections(l.panelLines));
      await tester.pump();
      double opacity() => tester
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.byType(PanelLinesTab),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value;
      expect(opacity(), 0);
      await tester.pump(const Duration(milliseconds: 150));
      expect(opacity(), 1);
      await tester.pumpAndSettle();

      expect(selectedTab(tester), PanelDesktopTab.lines.index);
      expect(find.text('Tokyo REALITY'), findsOneWidget);
      expect(find.text('Xray'), findsNothing);
      final page = tester.element(find.byType(PanelLinesTab));
      expect(MediaQuery.paddingOf(page).top, greaterThan(0));
      expect(
        page.bottomInset,
        NavigationDock.insetOf(tester.element(find.byType(NavigationDock))),
      );

      await openPanelTab(tester, PanelDesktopTab.visitors);
      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Tokyo REALITY'), findsNothing);
      final lines = tabOf<PanelLinesTab>(tester);
      expect(TickerMode.valuesOf(lines).enabled, isFalse);
      expect(PageActivityScope.isActiveOf(lines), isFalse);
      expect(
        TickerMode.valuesOf(tabOf<PanelVisitorsTab>(tester)).enabled,
        isTrue,
      );

      await openPanelTab(tester, PanelDesktopTab.lines);
      expect(tabOf<PanelLinesTab>(tester), same(lines));
      expect(TickerMode.valuesOf(lines).enabled, isTrue);

      await openPanelTab(tester, PanelDesktopTab.manage);
      for (final page in PanelManagePage.values) {
        expect(find.text(page.label(l)), findsOneWidget);
      }
      expect(find.byType(PanelServerView), findsOneWidget);
    });

    testWidgets('only the section in view asks the panel again, and the '
        'overview asks once more as it comes back', (tester) async {
      await pumpPhone(tester);
      final (status, host) = (asked('status'), asked('hostHealth'));
      expect(asked('visitors'), 0);

      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(asked('status'), status + 1);
      expect(asked('hostHealth'), host + 1);
      expect(asked('visitors'), 0);

      await openPanelTab(tester, PanelDesktopTab.lines);
      await tester.pump(const Duration(seconds: 90));
      await tester.pumpAndSettle();
      expect(asked('status'), status + 1);
      expect(asked('hostHealth'), host + 1);
      expect(asked('visitors'), 0);

      await openPanelTab(tester, PanelDesktopTab.visitors);
      expect(asked('visitors'), 1);
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(asked('visitors'), 2);
      expect(asked('status'), status + 1);

      await openPanelTab(tester, PanelDesktopTab.manage);
      await tester.pump(const Duration(seconds: 90));
      await tester.pumpAndSettle();
      expect(asked('visitors'), 2);
      expect(asked('status'), status + 1);

      await openPanelTab(tester, PanelDesktopTab.overview);
      expect(asked('status'), status + 2);
      expect(asked('hostHealth'), host + 2);
    });

    testWidgets('a panel that never answered shows no dock until it does', (
      tester,
    ) async {
      panels.failures['Tokyo'] = DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionTimeout,
      );
      await pumpPhone(tester);
      final l = currentAppLocalizations;

      expect(find.text(l.panelUnreachable), findsOneWidget);
      expect(find.byType(NavigationDock), findsNothing);

      await _press(tester, LogicalKeyboardKey.digit2);
      expect(find.byType(PanelLinesTab, skipOffstage: false), findsNothing);

      panels.failures.clear();
      await tester.tap(find.text(l.retry));
      await tester.pumpAndSettle();

      expect(find.text(l.panelUnreachable), findsNothing);
      expect(find.byType(NavigationDock), findsOneWidget);
      expect(find.text('Xray'), findsOneWidget);
    });

    testWidgets('the overview opens the lines and visitors from their tiles', (
      tester,
    ) async {
      await pumpPhone(tester);
      final l = currentAppLocalizations;

      Finder row(String title) =>
          find.descendant(of: find.byType(Card), matching: find.text(title));
      await tester.ensureVisible(row(l.panelLines));
      await tester.tap(row(l.panelLines));
      await tester.pumpAndSettle();
      expect(selectedTab(tester), PanelDesktopTab.lines.index);

      await openPanelTab(tester, PanelDesktopTab.overview);
      await tester.ensureVisible(row(l.panelVisitors));
      await tester.tap(row(l.panelVisitors));
      await tester.pumpAndSettle();
      expect(selectedTab(tester), PanelDesktopTab.visitors.index);
      expect(find.text('Alice'), findsOneWidget);
    });

    testWidgets('the keyboard switches sections, refreshes and adds to the '
        'section in view, only while the page is in front', (tester) async {
      await pumpPhone(tester);

      await _press(tester, LogicalKeyboardKey.digit3);
      expect(selectedTab(tester), PanelDesktopTab.visitors.index);
      await _press(tester, LogicalKeyboardKey.digit4);
      expect(selectedTab(tester), PanelDesktopTab.manage.index);
      await _press(tester, LogicalKeyboardKey.keyN);
      expect(find.byType(PanelVisitorForm), findsNothing);
      await _press(tester, LogicalKeyboardKey.digit1);
      expect(selectedTab(tester), PanelDesktopTab.overview.index);

      final status = asked('status');
      final answer = panels.gates['Tokyo status'] = Completer<void>();
      await _press(tester, LogicalKeyboardKey.keyR, settle: false);
      await _press(tester, LogicalKeyboardKey.keyR, settle: false);
      expect(asked('status'), status + 1);
      answer.complete();
      panels.gates.remove('Tokyo status');
      await tester.pumpAndSettle();
      expect(asked('status'), status + 1);

      await _press(tester, LogicalKeyboardKey.digit3);
      await _press(tester, LogicalKeyboardKey.keyN);
      expect(find.byType(PanelVisitorForm), findsOneWidget);

      await _press(tester, LogicalKeyboardKey.digit2);
      expect(selectedTab(tester), PanelDesktopTab.visitors.index);
      await _press(tester, LogicalKeyboardKey.keyR);
      expect(asked('status'), status + 1);

      Navigator.of(tester.element(find.byType(PanelVisitorForm))).pop();
      await tester.pumpAndSettle();
      await _press(tester, LogicalKeyboardKey.digit2);
      await _press(tester, LogicalKeyboardKey.keyN);
      expect(find.text('NaiveProxy'), findsOneWidget);
    });

    testWidgets('⌘K takes the page to the section, management page, visitor, '
        'server or line it finds by name, each where it lies', (tester) async {
      await pumpPhone(tester);
      final l = currentAppLocalizations;

      await _quickOpen(tester, PanelDesktopTab.manage.label(l));
      expect(selectedTab(tester), PanelDesktopTab.manage.index);

      await _quickOpen(tester, PanelManagePage.reach.label(l));
      final reach = find.byType(
        PanelManagePage.reach.page(opsServer.id).runtimeType,
      );
      expect(reach, findsOneWidget);
      Navigator.of(tester.element(reach)).pop();
      await tester.pumpAndSettle();

      await _quickOpen(tester, 'Alice');
      final visitor = find.byType(PanelVisitorView);
      expect(visitor, findsOneWidget);
      Navigator.of(tester.element(visitor)).pop();
      await tester.pumpAndSettle();
      expect(selectedTab(tester), PanelDesktopTab.visitors.index);

      await _quickOpen(tester, 'Osaka');
      expect(inBar(find.text('Osaka')), findsOneWidget);
      expect(find.text('Carol'), findsOneWidget);

      await _quickOpen(tester, 'Tokyo REALITY');
      expect(selectedTab(tester), PanelDesktopTab.lines.index);
      expect(find.text(l.panelLineEdit), findsWidgets);
    });

    testWidgets('the title menu switches to another server in place, keeping '
        'the section in view', (tester) async {
      await pumpPhone(tester);
      await openPanelTab(tester, PanelDesktopTab.visitors);
      final navigator = Navigator.of(
        tester.element(find.byType(PanelServerView)),
      );
      expect(find.text('Alice'), findsOneWidget);

      await tester.tap(inBar(find.text('Tokyo')));
      await tester.pumpAndSettle();
      expect(find.text('Tokyo'), findsOneWidget);
      final osaka = panels.gates['Osaka'] = Completer<void>();
      await tester.tap(find.text('Osaka'));
      for (var frame = 0; frame < 4; frame++) {
        await tester.pump(const Duration(milliseconds: 500));
      }

      expect(find.text('Alice'), findsNothing);
      expect(find.byType(NavigationDock), findsOneWidget);

      osaka.complete();
      panels.gates.remove('Osaka');
      await tester.pumpAndSettle();

      expect(inBar(find.text('Osaka')), findsOneWidget);
      expect(selectedTab(tester), PanelDesktopTab.visitors.index);
      expect(find.text('Carol'), findsOneWidget);
      expect(find.text('Alice'), findsNothing);
      expect(find.byType(PanelServerView), findsOneWidget);
      expect(
        Navigator.of(tester.element(find.byType(PanelServerView))),
        same(navigator),
      );
      expect(find.byType(PanelLinesTab, skipOffstage: false), findsNothing);

      await tester.tap(inBar(find.text('Osaka')));
      await tester.pumpAndSettle();
      expect(find.text('Osaka'), findsOneWidget);
      await tester.tap(find.text('Tokyo'));
      await tester.pumpAndSettle();
      expect(find.text('Alice'), findsOneWidget);
    });

    testWidgets('the manage grid opens each management page, with sign-in '
        'under the grid where login keys are kept', (tester) async {
      panels.loginKeys = FakeLoginKeys();
      final container = await pumpPhone(tester);
      final l = currentAppLocalizations;
      expect(container.exists(panelSignInProvider(opsServer.id)), isFalse);

      await openPanelTab(tester, PanelDesktopTab.manage);
      expect(container.exists(panelSignInProvider(opsServer.id)), isTrue);
      expect(
        tester.getTopLeft(find.text(l.panelSignInMode)).dy,
        greaterThan(tester.getTopLeft(find.text(l.panelAccount)).dy),
      );

      for (final page in PanelManagePage.values) {
        await tester.ensureVisible(find.text(page.label(l)));
        await tester.tap(find.text(page.label(l)));
        await tester.pumpAndSettle();
        final type = page.page(opsServer.id).runtimeType;
        expect(find.byType(type), findsOneWidget, reason: page.name);

        Navigator.of(tester.element(find.byType(type))).pop();
        await tester.pumpAndSettle();
        expect(selectedTab(tester), PanelDesktopTab.manage.index);
      }

      await tester.tap(find.text(l.panelReach));
      await tester.pumpAndSettle();
      await _press(tester, LogicalKeyboardKey.digit1);
      Navigator.of(
        tester.element(
          find.byType(PanelManagePage.reach.page(opsServer.id).runtimeType),
        ),
      ).pop();
      await tester.pumpAndSettle();
      expect(selectedTab(tester), PanelDesktopTab.manage.index);
    });

    testWidgets('an overview that answers while another section shows is '
        'asked again once the overview shows', (tester) async {
      await pumpPhone(tester);
      int askedOsaka() =>
          panels.requests.where((request) => request == 'Osaka status').length;
      await openPanelTab(tester, PanelDesktopTab.visitors);
      await tester.tap(inBar(find.text('Tokyo')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Osaka'));
      await tester.pumpAndSettle();

      expect(find.text('Carol'), findsOneWidget);
      expect(askedOsaka(), 1);

      await openPanelTab(tester, PanelDesktopTab.overview);

      expect(askedOsaka(), 2);
    });

    testWidgets(
      'the page opened again from the same widget comes back on the '
      'server and section it was left on; one opened anew without a saved layout starts over',
      (tester) async {
        final page = PanelServerView(serverId: 'tokyo');
        await pumpOpsPage(
          tester,
          panels,
          page,
          servers: _servers,
          size: _phone,
        );
        await openPanelTab(tester, PanelDesktopTab.visitors);
        await tester.tap(inBar(find.text('Tokyo')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Osaka'));
        await tester.pumpAndSettle();

        await tester.pumpWidget(const SizedBox());
        await pumpOpsPage(
          tester,
          panels,
          page,
          servers: _servers,
          size: _phone,
        );
        expect(inBar(find.text('Osaka')), findsOneWidget);
        expect(selectedTab(tester), PanelDesktopTab.visitors.index);
        expect(find.text('Carol'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await pumpOpsPage(
          tester,
          panels,
          PanelServerView(serverId: 'tokyo'),
          servers: _servers,
          size: _phone,
        );
        expect(inBar(find.text('Tokyo')), findsOneWidget);
        expect(selectedTab(tester), PanelDesktopTab.overview.index);
      },
    );

    testWidgets('every panel provider the sections watched goes once the page '
        'closes', (tester) async {
      final observer = _MadeProviders();
      final container = await pumpOpsPage(
        tester,
        panels,
        const Text('Servers'),
        servers: _servers,
        size: _phone,
        observers: [observer],
      );
      expect(observer.made, isEmpty);

      unawaited(
        BaseNavigator.push(
          tester.element(find.text('Servers')),
          PanelServerView(serverId: 'tokyo'),
        ),
      );
      await tester.pumpAndSettle();
      for (final tab in PanelDesktopTab.values.reversed) {
        await openPanelTab(tester, tab);
      }
      await tester.tap(inBar(find.text('Tokyo')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Osaka'));
      await tester.pumpAndSettle();
      await _press(tester, LogicalKeyboardKey.keyK);
      expect(find.byType(SearchField), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(SearchField), findsNothing);

      expect(
        observer.made,
        containsAll(<ProviderBase<Object?>>[
          for (final id in [opsServer.id, _osaka.id]) ...[
            panelOverviewProvider(id),
            panelLinesProvider(id),
            panelVisitorsProvider(id),
            panelHostHealthProvider(id),
          ],
        ]),
      );

      Navigator.of(tester.element(find.byType(PanelServerView))).pop();
      await tester.pumpAndSettle();

      expect(find.byType(PanelServerView), findsNothing);
      for (final provider in observer.made) {
        expect(container.exists(provider), isFalse, reason: '$provider');
      }
    });
  });
}
