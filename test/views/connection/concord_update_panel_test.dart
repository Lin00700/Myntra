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
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/views/connection/concord_update_panel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

class _FeedAdapter implements HttpClientAdapter {
  _FeedAdapter(this.releases, {this.downloads = const {}});

  final List<Map<String, dynamic>> releases;
  final Map<String, List<int>> downloads;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final file = options.uri.pathSegments.isEmpty
        ? ''
        : options.uri.pathSegments.last;
    if (downloads[file] case final bytes?) {
      return ResponseBody.fromBytes(bytes, HttpStatus.ok);
    }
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

class _PanelHelperAdapter implements HttpClientAdapter {
  _PanelHelperAdapter({required this.status});

  static const helperPath = '/usr/libexec/myntra-concord/MyntraConcordHelper';

  Map<String, Object?>? status;
  int postStatus = HttpStatus.ok;
  Map<String, Object?> postBody = const {
    'version': '0.0.9',
    'kind': 'rollback',
  };
  final posts = <Map<String, Object?>>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path.endsWith('/ping')) {
      return ResponseBody.fromString(
        helperPath,
        HttpStatus.ok,
        headers: {
          helperProtocolVersionHeader: [helperProtocolVersion],
        },
      );
    }
    if (options.path.endsWith('/update') && options.method == 'GET') {
      final current = status;
      if (current == null) {
        return ResponseBody.fromString('', HttpStatus.notFound);
      }
      return ResponseBody.fromString(
        jsonEncode(current),
        HttpStatus.ok,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (options.path.endsWith('/update') && options.method == 'POST') {
      posts.add(Map<String, Object?>.from(options.data as Map));
      return ResponseBody.fromString(
        jsonEncode(postBody),
        postStatus,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString('', HttpStatus.notFound);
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

  ConcordUpdates linuxUpdates(
    String tag, {
    HelperClient? helper,
    Map<String, List<int>> downloads = const {},
    String? publicKey,
  }) {
    const rpm = (
      os: ReleaseOs.linux,
      arch: ReleaseArch.amd64,
      form: null,
      extension: 'rpm',
    );
    final adapter = _FeedAdapter([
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
    ], downloads: downloads);
    final client = Request(updatePublicKey: publicKey ?? updateSigningPublicKey)
      ..dio.httpClientAdapter = adapter
      ..releaseDio.httpClientAdapter = adapter;
    return ConcordUpdates(
      'concord-v0.1.0',
      client: client,
      abi: Abi.linuxX64,
      supportDirectory: () async => support,
      helper: helper,
      linuxPackage: LinuxPackage.rpm,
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

  Future<void> waitUntilIdle(WidgetTester tester) async {
    final loading = currentAppLocalizations.loading;
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(Duration.zero);
      if (find.text(loading).evaluate().isEmpty) break;
    }
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Linux Concord update panel offers Helper rollback and triggers restart',
    (tester) async {
      final helperAdapter = _PanelHelperAdapter(
        status: {
          'installed': '0.1.0',
          'previous': '0.0.9',
          'installedRetained': true,
        },
      );
      final helper = HelperClient(
        dio: Dio()..httpClientAdapter = helperAdapter,
        baseUrl: 'http://MyntraConcordHelper',
        expectedHelperPath: () => _PanelHelperAdapter.helperPath,
        readCoreSha256: () async => '0' * 64,
      );
      final updates = linuxUpdates('concord-v0.1.0', helper: helper);
      await tester.runAsync(
        () => updates.saveSettings(UpdateChannel.stable, false),
      );
      var restarts = 0;

      await tester.pumpWidget(
        TestApp(
          locale: const Locale('en'),
          child: ConcordUpdatePanel(
            updates: updates,
            idle: true,
            restart: () async => restarts++,
          ),
        ),
      );
      await waitUntilIdle(tester);

      final l = currentAppLocalizations;
      final rollbackButton = find.text(l.rollbackTo('concord-v0.0.9'));
      expect(rollbackButton, findsOneWidget);

      await tester.tap(rollbackButton);
      await tester.pump(Duration.zero);
      for (var i = 0; i < 40; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(Duration.zero);
        if (restarts > 0) break;
      }

      expect(restarts, 1);
      expect(helperAdapter.posts, [
        {'version': '0.0.9', 'pid': pid, 'relaunch': true},
      ]);
    },
  );

  testWidgets(
    'Linux Concord update panel falls back to release page when Helper update is unavailable',
    (tester) async {
      const tag = 'concord-v0.2.0';
      const rpm = (
        os: ReleaseOs.linux,
        arch: ReleaseArch.amd64,
        form: null,
        extension: 'rpm',
      );
      final rpmName = updateAssetName(tag, rpm);
      final rpmBytes = utf8.encode('signed-rpm');
      final fixture = await tester.runAsync(
        () => File('${support.path}/fixture.rpm').writeAsBytes(rpmBytes),
      );
      final hash = await tester.runAsync(() => fileSha256(fixture!.path));
      final sumsBytes = utf8.encode('$hash  $rpmName\n');
      final key = await tester.runAsync(newReleaseSigningKey);
      final signature = await tester.runAsync(
        () => signReleaseChecksums(sumsBytes, key!.privateKeySeed),
      );

      final launched = <Uri>[];
      launchReleasePage = (uri) async {
        launched.add(uri);
        return true;
      };
      final helperAdapter =
          _PanelHelperAdapter(
              status: {
                'installed': '0.1.0',
                'previous': null,
                'installedRetained': true,
              },
            )
            ..postStatus = HttpStatus.conflict
            ..postBody = const {
              'code': 'updateUnavailable',
              'message': 'dnf missing',
            };
      final helper = HelperClient(
        dio: Dio()..httpClientAdapter = helperAdapter,
        baseUrl: 'http://MyntraConcordHelper',
        expectedHelperPath: () => _PanelHelperAdapter.helperPath,
        readCoreSha256: () async => '0' * 64,
      );
      final updates = linuxUpdates(
        tag,
        helper: helper,
        publicKey: key!.publicKey,
        downloads: {
          rpmName: rpmBytes,
          updateChecksumsName(tag): sumsBytes,
          updateSignatureName(tag): utf8.encode(signature!),
        },
      );
      await tester.runAsync(
        () => updates.saveSettings(UpdateChannel.stable, false),
      );
      var restarts = 0;

      await tester.pumpWidget(
        TestApp(
          locale: const Locale('en'),
          child: ConcordUpdatePanel(
            updates: updates,
            idle: true,
            restart: () async => restarts++,
          ),
        ),
      );
      await waitUntilIdle(tester);

      final l = currentAppLocalizations;
      await tester.tap(find.text(l.checkUpdate));
      await tester.pump(Duration.zero);
      await waitUntilIdle(tester);

      final installButton = find.text('${l.installUpdate} · $tag');
      expect(installButton, findsOneWidget);

      await tester.tap(installButton);
      await tester.pump(Duration.zero);
      await waitUntilIdle(tester);

      expect(restarts, 0);
      expect(updates.canInstall, isFalse);
      expect(launched, [
        Uri.https('github.com', '/$repository/releases/tag/$tag'),
      ]);
      expect(find.text('${l.goDownload} · $tag'), findsOneWidget);
    },
  );
}
