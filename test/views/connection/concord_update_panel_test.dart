import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/common/app_update.dart';
import 'package:fl_clash/common/concord_update.dart';
import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/release_asset.dart';
import 'package:fl_clash/common/release_signature.dart';
import 'package:fl_clash/common/request.dart';
import 'package:fl_clash/views/connection/concord_update_panel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

class _FeedAdapter implements HttpClientAdapter {
  _FeedAdapter(this.releases);

  final List<Map<String, dynamic>> releases;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode(releases),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory support;
  late Future<bool> Function(Uri uri) previousLauncher;

  setUp(() async {
    support = await Directory.systemTemp.createTemp('concord-panel-test-');
    previousLauncher = launchReleasePage;
  });

  tearDown(() async {
    launchReleasePage = previousLauncher;
    if (await support.exists()) {
      await support.delete(recursive: true);
    }
  });

  ConcordUpdates linuxUpdates(String tag) {
    const rpm = (
      os: ReleaseOs.linux,
      arch: ReleaseArch.amd64,
      form: null,
      extension: 'rpm',
    );
    final client = Request()
      ..dio.httpClientAdapter = _FeedAdapter([
        {
          'tag_name': tag,
          'draft': false,
          'prerelease': false,
          'assets': [
            {'name': updateAssetName(tag, rpm)},
            {'name': updateChecksumsName(tag)},
            {'name': updateSignatureName(tag)},
          ],
        },
      ]);
    return ConcordUpdates(
      'concord-v0.1.0',
      client: client,
      abi: Abi.linuxX64,
      supportDirectory: () async => support,
    );
  }

  Future<void> pumpPanel(
    WidgetTester tester,
    ConcordUpdates updates, {
    required Future<void> Function() restart,
  }) async {
    await tester.pumpWidget(
      TestApp(
        locale: const Locale('en'),
        child: ConcordUpdatePanel(
          updates: updates,
          idle: true,
          restart: restart,
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      if (find.textContaining('concord-v0.2.0').evaluate().isNotEmpty) break;
    }
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Linux Concord update panel notifies and opens the release page',
    (tester) async {
      final launched = <Uri>[];
      launchReleasePage = (uri) async {
        launched.add(uri);
        return true;
      };
      var restarts = 0;

      await pumpPanel(
        tester,
        linuxUpdates('concord-v0.2.0'),
        restart: () async => restarts++,
      );

      final l = currentAppLocalizations;
      final button = find.text('${l.goDownload} · concord-v0.2.0');
      expect(button, findsOneWidget);
      expect(find.textContaining(l.installUpdate), findsNothing);
      expect(find.text(l.updateDownloadFailed), findsNothing);

      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(launched, [
        Uri.https('github.com', '/$repository/releases/tag/concord-v0.2.0'),
      ]);
      expect(restarts, 0);
      expect(find.text(l.updateDownloadFailed), findsNothing);
    },
  );

  testWidgets(
    'Linux Concord update panel reports when the browser cannot open',
    (tester) async {
      launchReleasePage = (_) async => false;

      await pumpPanel(
        tester,
        linuxUpdates('concord-v0.2.0'),
        restart: () async {},
      );

      final l = currentAppLocalizations;
      await tester.tap(find.text('${l.goDownload} · concord-v0.2.0'));
      await tester.pumpAndSettle();

      expect(find.text(l.updateDownloadFailed), findsOneWidget);
    },
  );
}
