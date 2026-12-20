import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/views/profiles/panel/terminal.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xterm2/xterm.dart';

import '../../helpers/test_app.dart';

class _Socket extends Fake implements WebSocket {
  final events = StreamController<Object?>();
  final sent = <Object?>[];

  @override
  StreamSubscription<dynamic> listen(
    void Function(dynamic)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => events.stream.listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  void add(dynamic data) => sent.add(data);

  @override
  Future<void> close([int? code, String? reason]) async {
    await events.close();
  }
}

class _Api extends Fake implements PanelApi {
  var unavailable = false;
  final commands = <String>[];
  final sockets = <_Socket>[];

  @override
  Future<WebSocket> terminal({
    String command = '',
    int cols = 80,
    int rows = 24,
  }) async {
    commands.add(command);
    if (unavailable) throw const SocketException('offline');
    final socket = _Socket();
    sockets.add(socket);
    return socket;
  }
}

void main() {
  testWidgets('a failed reconnect stays available until the panel returns', (
    tester,
  ) async {
    final api = _Api()..unavailable = true;
    await tester.pumpWidget(
      TestApp(
        overrides: [
          panelApiProvider('server').overrideWith((ref) async => api),
        ],
        child: const PanelTerminalView(serverId: 'server'),
      ),
    );
    await tester.pump();
    await tester.pump();
    final retry = find.text(currentAppLocalizations.panelConnectionReconnect);
    expect(retry, findsOneWidget);
    await tester.tap(retry);
    await tester.pump();
    await tester.pump();
    expect(retry, findsOneWidget);
    expect(api.commands, hasLength(2));
    api.unavailable = false;
    await tester.tap(retry);
    await tester.pump();
    await tester.pump();
    expect(retry, findsNothing);
    expect(api.commands, hasLength(3));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'reconnect keeps the window without replaying the command or input',
    (tester) async {
      final api = _Api();
      await tester.pumpWidget(
        TestApp(
          overrides: [
            panelApiProvider('server').overrideWith((ref) async => api),
          ],
          child: const PanelTerminalView(
            serverId: 'server',
            command: 'example',
          ),
        ),
      );
      await tester.pump();
      final retry = find.text(currentAppLocalizations.panelConnectionReconnect);
      Terminal terminal() =>
          tester.widget<TerminalView>(find.byType(TerminalView)).terminal;
      final first = terminal();
      expect(api.commands, ['example']);
      expect(retry, findsNothing);
      unawaited(api.sockets.first.close());
      await tester.pump();
      await tester.pump();
      expect(retry, findsOneWidget);
      first.onOutput?.call('discard this');
      await tester.tap(retry);
      await tester.pump();
      await tester.pump();
      expect(terminal(), same(first));
      expect(api.commands, ['example', '']);
      expect(retry, findsNothing);
      final second = api.sockets.last;
      expect(second.sent.whereType<List<int>>(), isEmpty);
      first.onOutput?.call('x');
      expect(second.sent.last, [120]);
      second.events.add('{"type":"exit","code":0}');
      unawaited(second.close());
      await tester.pump();
      await tester.pump();
      expect(retry, findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
