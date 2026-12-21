import 'dart:async';

import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/core/desktop/concord_diagnostics.dart';
import 'package:fl_clash/main_concord.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/views/connection/concord_connection.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rust_api/window.dart' show WindowEvent;

import 'helpers/fake_desktop_window.dart';

class _Profile implements ConcordProfile {
  @override
  final port = 23456;
  @override
  final nodes = ['A', 'B'];
  @override
  String selected = 'A';
  final exit = Completer<int>();
  int closes = 0;
  Completer<void>? closeGate;
  @override
  Future<int> get exitCode => exit.future;
  @override
  ConcordTelemetryBridge? get telemetry => null;

  @override
  Future<void> select(String name) async {
    selected = name;
  }

  @override
  Future<void> close() async {
    closes++;
    await closeGate?.future;
    if (!exit.isCompleted) exit.complete(0);
  }
}

void main() {
  test('Concord desktop builds allow Linux alongside Windows and macOS', () {
    expect(
      isConcordBuildSupported(
        isDesktop: true,
        debugMode: false,
        safeMode: false,
        releaseMode: true,
        concordRelease: true,
      ),
      isTrue,
    );
    expect(
      isConcordBuildSupported(
        isDesktop: true,
        debugMode: true,
        safeMode: true,
        releaseMode: false,
        concordRelease: false,
      ),
      isTrue,
    );
    expect(
      isConcordBuildSupported(
        isDesktop: true,
        debugMode: false,
        safeMode: false,
        releaseMode: true,
        concordRelease: false,
      ),
      isFalse,
    );
    expect(
      isConcordBuildSupported(
        isDesktop: false,
        debugMode: false,
        safeMode: false,
        releaseMode: true,
        concordRelease: true,
      ),
      isFalse,
    );
  });

  test('Concord uses its own desktop application data directory', () {
    expect(
      concordDataRoot({
        'APPDATA': r'C:\Users\test\AppData\Roaming',
      }, operatingSystem: 'windows'),
      r'C:\Users\test\AppData\Roaming\io.github.link2theworld.myntra.concord',
    );
    expect(
      concordDataRoot({'HOME': '/Users/test'}, operatingSystem: 'macos'),
      '/Users/test/Library/Application Support/io.github.link2theworld.myntra.concord',
    );
    expect(
      concordDataRoot({'HOME': '/home/test'}, operatingSystem: 'linux'),
      '/home/test/.local/share/io.github.link2theworld.myntra.concord',
    );
    expect(
      concordDataRoot({
        'HOME': '/home/test',
        'XDG_DATA_HOME': '/var/lib/xdg',
      }, operatingSystem: 'linux'),
      '/var/lib/xdg/io.github.link2theworld.myntra.concord',
    );
    expect(
      () =>
          concordDataRoot({'APPDATA': 'relative'}, operatingSystem: 'windows'),
      throwsStateError,
    );
    expect(
      () => concordDataRoot({'HOME': 'relative'}, operatingSystem: 'linux'),
      throwsStateError,
    );
  });

  testWidgets('paste a share link and connect to the imported node', (
    tester,
  ) async {
    final profile = _Profile();
    var imports = 0;
    await tester.pumpWidget(
      ConcordApp(
        pick: () async => null,
        addLinks: (text) async {
          imports++;
          if (text == 'invalid') throw const FormatException();
          expect(text, 'socks5://127.0.0.1:1080#A');
          return 'share-links.yaml';
        },
        load: (_) => throw StateError('Expected a share-link session'),
        loadLinks: () async => profile,
      ),
    );
    await tester.pumpAndSettle();
    Future<void> add(String text) async {
      await tester.tap(find.text('Import from link'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), text);
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
    }

    expect(
      find.text(
        'Only apps configured to use the proxy manually are supported. Import again after quitting.',
      ),
      findsOneWidget,
    );
    await add('invalid');
    expect(find.text('No proxy could be read from the links'), findsOneWidget);
    await add('socks5://127.0.0.1:1080#A');
    expect(imports, 2);
    expect(find.text('Profile · share-links.yaml'), findsOneWidget);
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    expect(find.text('Global · A'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      ConcordApp(pick: () async => null, load: (_) async => _Profile()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Profile · share-links.yaml'), findsNothing);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Connect'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('import, connect, select, disconnect and recover from bad YAML', (
    tester,
  ) async {
    final profile = _Profile();
    var valid = false;
    var cancelled = false;
    await tester.pumpWidget(
      ConcordApp(
        check: () async => 1,
        pick: () async =>
            cancelled ? null : const ConcordFile('test.yaml', 'proxies: []'),
        load: (content) async {
          expect(content, 'proxies: []');
          if (!valid) throw const FormatException();
          return profile;
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Disconnected'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Connect'))
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Import from file'));
    await tester.pumpAndSettle();
    expect(find.text('Profile · test.yaml'), findsOneWidget);
    expect(find.text('Disconnected'), findsOneWidget);
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    expect(
      find.text('This file is not a config that can be imported'),
      findsOneWidget,
    );
    valid = true;
    await tester.tap(find.text('Import from file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('Mixed port · 127.0.0.1:23456'), findsOneWidget);
    expect(find.text('Global · A'), findsOneWidget);
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(find.text('Global · B'), findsOneWidget);
    await tester.tap(find.text('Disconnect'));
    await tester.pumpAndSettle();
    cancelled = true;
    await tester.tap(find.text('Import from file'));
    await tester.pumpAndSettle();
    expect(find.text('Loading…'), findsNothing);
    expect(find.text('Disconnect'), findsNothing);
    expect(find.text('Disconnected'), findsOneWidget);
    expect(find.text('Profile · test.yaml'), findsOneWidget);
    expect(profile.exit.isCompleted, isTrue);
    expect(profile.closes, 1);
    expect(find.text('Import from file'), findsOneWidget);
  });

  testWidgets('connection stays pending until ready and recovers after exit', (
    tester,
  ) async {
    final started = Completer<ConcordProfile>();
    final profile = _Profile();
    final replacement = _Profile();
    var attempts = 0;
    await tester.pumpWidget(
      ConcordApp(
        pick: () async => const ConcordFile('test.yaml', 'proxies: []'),
        load: (_) =>
            ++attempts == 1 ? started.future : Future.value(replacement),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import from file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    expect(find.text('Connecting…'), findsOneWidget);
    final connect = find.widgetWithText(FilledButton, 'Connect');
    expect(tester.widget<FilledButton>(connect).onPressed, isNull);
    expect(find.text('Connected'), findsNothing);
    expect(attempts, 1);
    started.complete(profile);
    await tester.pumpAndSettle();
    expect(find.text('Connected'), findsOneWidget);
    profile.exit.complete(1);
    await tester.pumpAndSettle();
    expect(find.text('Disconnected'), findsOneWidget);
    expect(
      find.text('The Concord session ended unexpectedly.'),
      findsOneWidget,
    );
    expect(profile.closes, 1);
    await tester.tap(connect);
    await tester.pumpAndSettle();
    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('The Concord session ended unexpectedly.'), findsNothing);
    expect(attempts, 2);
  });

  testWidgets('development data is labeled, isolated and reset on reconnect', (
    tester,
  ) async {
    await tester.pumpWidget(const ConcordApp.development());
    await tester.pumpAndSettle();
    expect(
      find.text('Synthetic development data — no network traffic'),
      findsOneWidget,
    );
    expect(find.text('Import from file'), findsNothing);
    expect(find.text('Profile · concord-fixture.yaml'), findsOneWidget);
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    expect(find.text('Connected'), findsOneWidget);
    expect(find.textContaining('127.0.0.1'), findsNothing);
    await tester.tap(find.text('Fixture Beta'));
    await tester.pumpAndSettle();
    expect(find.text('Global · Fixture Beta'), findsOneWidget);
    await tester.tap(find.text('Disconnect'));
    await tester.pumpAndSettle();
    expect(find.text('Disconnected'), findsOneWidget);
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    expect(find.text('Global · Fixture Alpha'), findsOneWidget);
  });

  testWidgets('window reopens and quit waits for a pending Concord session', (
    tester,
  ) async {
    final window = FakeDesktopWindow();
    final started = Completer<ConcordProfile>();
    final closed = Completer<void>();
    final profile = _Profile()..closeGate = closed;
    var exits = 0;
    await tester.pumpWidget(
      ConcordApp(
        window: window,
        onExit: () => exits++,
        pick: () async => const ConcordFile('test.yaml', 'proxies: []'),
        load: (_) => started.future,
      ),
    );
    await tester.pumpAndSettle();
    window.emit(WindowEvent.close);
    window.emit(WindowEvent.activate);
    expect(window.methods, ['show']);
    expect(exits, 0);

    await tester.tap(find.text('Import from file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    window.emit(WindowEvent.shouldTerminate);
    window.emit(WindowEvent.shouldTerminate);
    await tester.pump();
    expect(exits, 0);

    started.complete(profile);
    await tester.pump();
    expect(profile.closes, 1);
    expect(exits, 0);
    closed.complete();
    await tester.pumpAndSettle();
    expect(profile.exit.isCompleted, isTrue);
    expect(exits, 1);

    await tester.pumpWidget(const ConcordApp.development());
    expect(window.hasListeners, isFalse);
  });

  testWidgets('a failed loopback check can be repeated without overlapping', (
    tester,
  ) async {
    final first = Completer<int>();
    var calls = 0;
    await tester.pumpWidget(
      ConcordApp(
        pick: () async => null,
        load: (_) => throw UnimplementedError(),
        check: () {
          calls++;
          return calls == 1 ? first.future : Future.value(12345);
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Not checked'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(find.text('Loading…'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(calls, 1);
    first.completeError(StateError('missing core'));
    await tester.pumpAndSettle();
    expect(find.text('Check failed'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('HTTP · 127.0.0.1:12345'), findsOneWidget);
    expect(find.text('Concord Start · Connected'), findsOneWidget);
    expect(find.text('Concord Stop · Blocked'), findsOneWidget);
  });
}
