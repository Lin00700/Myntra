import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/app_update.dart';
import 'package:fl_clash/common/concord_update.dart';
import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/exception.dart';
import 'package:fl_clash/common/release_asset.dart';
import 'package:fl_clash/common/release_signature.dart';
import 'package:fl_clash/common/release_version.dart';
import 'package:fl_clash/common/request.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const SelfUpdateAsset _installer = (
  os: ReleaseOs.windows,
  arch: ReleaseArch.amd64,
  form: ReleaseForm.setup,
  extension: 'exe',
);

SelfUpdateAsset _linux(LinuxPackage package) => (
  os: ReleaseOs.linux,
  arch: ReleaseArch.amd64,
  form: null,
  extension: package.name,
);

Map<String, dynamic> _release(
  String tag, {
  bool pre = false,
  bool draft = false,
  bool signed = true,
  SelfUpdateAsset asset = _installer,
}) => {
  'tag_name': tag,
  'draft': draft,
  'prerelease': pre,
  'assets': [
    for (final name in [
      updateAssetName(tag, asset),
      updateChecksumsName(tag),
      if (signed) updateSignatureName(tag),
    ])
      {'name': name},
  ],
};

class _ReleaseFeedAdapter implements HttpClientAdapter {
  _ReleaseFeedAdapter(this.releases);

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

class _LinuxHelperAdapter implements HttpClientAdapter {
  _LinuxHelperAdapter({required this.status});

  static const helperPath = '/usr/libexec/myntra-concord/MyntraConcordHelper';

  Map<String, Object?>? status;
  int postStatus = HttpStatus.ok;
  Map<String, Object?> postBody = const {'version': '3.2.0', 'kind': 'upgrade'};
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
  test(
    'Windows retains rollback version unless elevated setup starts',
    () async {
      var previous = 'concord-v2.4.0';
      const installed = 'concord-v2.4.1';
      final events = <String>[];
      Future<bool> install(bool starts) => startConcordWindowsUpdate(
        launch: () {
          events.add('launch');
          return starts;
        },
        recordPrevious: () async {
          events.add('record');
          previous = installed;
        },
      );

      expect(await install(false), isFalse);
      expect(previous, 'concord-v2.4.0');
      expect(events, ['launch']);
      events.clear();
      expect(await install(true), isTrue);
      expect(previous, installed);
      expect(events, ['launch', 'record']);
    },
  );

  test('stable and pre only select complete releases in the Concord lane', () {
    final releases = [
      _release('v99.0.0'),
      _release('concord-v5.0.0-pre.3', pre: true, draft: true),
      _release('concord-v4.0.0-pre.1', pre: true, signed: false),
      _release('concord-v3.2.0-pre.2+1', pre: true),
      _release('concord-v3.2.0-pre.2', pre: true),
      _release('concord-v3.1.0'),
    ];
    expect(
      newestConcordTag(
        releases,
        channel: UpdateChannel.stable,
        asset: _installer,
      ),
      'concord-v3.1.0',
    );
    expect(
      newestConcordTag(releases, channel: UpdateChannel.pre, asset: _installer),
      'concord-v3.2.0-pre.2+1',
    );
  });

  test('release files and version order do not share the regular lane', () {
    const tag = 'concord-v2.4.0-pre.1+2';
    expect(ReleaseVersion.tryParse(tag).toString(), tag);
    expect(
      updateAssetName(tag, _installer),
      'Myntra-Concord-2.4.0-pre.1.2-windows-amd64-setup.exe',
    );
    expect(
      updateSignatureName(tag),
      'Myntra-Concord-2.4.0-pre.1.2-SHA256SUMS.sig',
    );
    expect(releaseTagsNewestFirst([tag, 'v2.4.0'], ReleaseLine.dev), [
      'v2.4.0',
    ]);
    expect(releaseTagsNewestFirst([tag, 'v2.4.0'], ReleaseLine.concord), [tag]);
  });

  test('test feeds must use a local loopback HTTP origin', () {
    expect(isConcordTestFeed(Uri.parse('http://127.0.0.1:8765')), isTrue);
    expect(
      isConcordTestFeed(Uri.parse('http://127.0.0.1:8765/global')),
      isFalse,
    );
    expect(
      isConcordTestFeed(Uri.parse('http://localhost.example:8765')),
      isFalse,
    );
    expect(isConcordTestFeed(Uri.parse('https://github.com')), isFalse);
  });

  test('accepts a signed Concord download and rejects changed bytes', () async {
    final bindingOverrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = bindingOverrides);
    const tag = 'concord-v3.1.0';
    final name = updateAssetName(tag, _installer);
    final directory = await Directory.systemTemp.createTemp('concord-update');
    addTearDown(() => directory.delete(recursive: true));
    final payload = await File(
      '${directory.path}/fixture',
    ).writeAsString('setup');
    final bytes = utf8.encode('${await fileSha256(payload.path)}  $name\n');
    final key = await newReleaseSigningKey();
    final signature = await signReleaseChecksums(bytes, key.privateKeySeed);
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    var tamper = false;
    server.listen((request) async {
      final file = request.uri.pathSegments.last;
      if (file == name) {
        request.response.write(tamper ? 'changed' : 'setup');
      } else if (file == updateChecksumsName(tag)) {
        request.response.add(bytes);
      } else if (file == updateSignatureName(tag)) {
        request.response.write(signature);
      } else {
        request.response.statusCode = HttpStatus.notFound;
      }
      await request.response.close();
    });
    final client = Request(updatePublicKey: key.publicKey);
    Future<String> download() => client.downloadVerifiedRelease(
      tag: tag,
      name: name,
      directory: directory.path,
      assetUri: (tag, file) =>
          Uri.http('127.0.0.1:${server.port}', '/releases/download/$tag/$file'),
      timeout: const Duration(seconds: 10),
    );
    expect(await File(await download()).readAsString(), 'setup');
    tamper = true;
    await expectLater(download(), throwsA(isA<ReleaseNotVerifiedException>()));
  });

  for (final package in LinuxPackage.values) {
    final linuxAsset = _linux(package);
    final otherAsset = _linux(
      LinuxPackage.values.firstWhere((other) => other != package),
    );

    test(
      'Linux Concord checks ${package.name} releases without enabling in-place install',
      () async {
        final asset = concordReleaseAssetFor(
          Abi.linuxX64,
          linuxPackage: package,
        );
        expect(asset, linuxAsset);
        expect(
          updateAssetName('concord-v3.2.0-pre.1', asset!),
          'Myntra-Concord-3.2.0-pre.1-linux-amd64.${package.name}',
        );
        expect(selfUpdateAssetFor(Abi.linuxX64, replaceable: true), isNull);
        expect(
          concordReleaseAssetFor(Abi.linuxArm64, linuxPackage: package),
          isNull,
        );

        final releases = [
          _release('concord-v3.3.0', asset: _installer),
          _release('concord-v3.2.2', asset: otherAsset),
          _release('concord-v3.2.0', asset: linuxAsset),
          _release('concord-v3.2.1-pre.1', pre: true, asset: linuxAsset),
        ];
        expect(
          newestConcordTag(
            releases,
            channel: UpdateChannel.stable,
            asset: linuxAsset,
          ),
          'concord-v3.2.0',
        );
        expect(
          newestConcordTag(
            releases,
            channel: UpdateChannel.pre,
            asset: linuxAsset,
          ),
          'concord-v3.2.1-pre.1',
        );

        final support = await Directory.systemTemp.createTemp(
          'concord-linux-upd-',
        );
        addTearDown(() => support.delete(recursive: true));
        final client = Request()
          ..dio.httpClientAdapter = _ReleaseFeedAdapter(releases);
        final updates = ConcordUpdates(
          'concord-v3.1.0',
          client: client,
          abi: Abi.linuxX64,
          supportDirectory: () async => support,
          linuxPackage: package,
        );

        expect(updates.canInstall, isFalse);
        expect(updates.canInstallUnattended, isFalse);
        expect(
          await updates.check(UpdateChannel.stable, automatic: false),
          'concord-v3.2.0',
        );
        expect(
          await updates.check(UpdateChannel.pre, automatic: true),
          'concord-v3.2.1-pre.1',
        );
        expect(await updates.rollbackTag(), isNull);
        await expectLater(
          updates.download('concord-v3.2.0'),
          throwsFormatException,
        );
      },
    );

    test(
      'Linux Concord downloads signed ${package.name} packages and installs or rolls back through Helper',
      () async {
        final bindingOverrides = HttpOverrides.current;
        HttpOverrides.global = null;
        addTearDown(() => HttpOverrides.global = bindingOverrides);

        const tag = 'concord-v3.2.0';
        final packageName = updateAssetName(tag, linuxAsset);
        final otherName = updateAssetName(tag, otherAsset);
        final contents = 'signed-${package.name}';
        final support = await Directory.systemTemp.createTemp(
          'concord-linux-helper-',
        );
        addTearDown(() => support.delete(recursive: true));
        final payload = await File(
          p.join(support.path, 'package-fixture'),
        ).writeAsString(contents);
        final digest = await fileSha256(payload.path);
        final sumsBytes = utf8.encode(
          '$digest  $packageName\n$digest  $otherName\n',
        );
        final key = await newReleaseSigningKey();
        final signature = await signReleaseChecksums(
          sumsBytes,
          key.privateKeySeed,
        );
        final served = <String>[];
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        server.listen((request) async {
          final file = request.uri.pathSegments.last;
          served.add(file);
          if (file == packageName || file == otherName) {
            request.response.write(contents);
          } else if (file == updateChecksumsName(tag)) {
            request.response.add(sumsBytes);
          } else if (file == updateSignatureName(tag)) {
            request.response.write(signature);
          } else {
            request.response.statusCode = HttpStatus.notFound;
          }
          await request.response.close();
        });

        final helperAdapter = _LinuxHelperAdapter(
          status: {
            'installed': '3.1.0',
            'previous': '3.0.0',
            'installedRetained': true,
          },
        );
        final helper = HelperClient(
          dio: Dio()..httpClientAdapter = helperAdapter,
          baseUrl: 'http://MyntraConcordHelper',
          expectedHelperPath: () => _LinuxHelperAdapter.helperPath,
          readCoreSha256: () async => '0' * 64,
        );
        final updates = ConcordUpdates(
          'concord-v3.1.0',
          client: Request(updatePublicKey: key.publicKey),
          testFeed: Uri.http('127.0.0.1:${server.port}'),
          abi: Abi.linuxX64,
          supportDirectory: () async => support,
          helper: helper,
          linuxPackage: package,
        );

        expect(await updates.rollbackTag(), 'concord-v3.0.0');
        expect(updates.canInstall, isTrue);
        expect(updates.canInstallUnattended, isTrue);

        final ready = await updates.download(tag);
        final stageDir = p.dirname(ready.path);
        expect(p.basename(ready.path), packageName);
        expect(File(p.join(stageDir, packageName)).existsSync(), isTrue);
        expect(File(p.join(stageDir, otherName)).existsSync(), isFalse);
        expect(served, isNot(contains(otherName)));
        expect(
          File(p.join(stageDir, updateChecksumsName(tag))).existsSync(),
          isTrue,
        );
        expect(
          File(p.join(stageDir, updateSignatureName(tag))).existsSync(),
          isTrue,
        );

        expect(await updates.install(ready), isTrue);
        expect(helperAdapter.posts.last, {
          'version': '3.2.0',
          'pid': pid,
          'source': stageDir,
          'relaunch': true,
        });

        helperAdapter.postBody = const {'version': '3.0.0', 'kind': 'rollback'};
        final rollbackReady = await updates.rollback('concord-v3.0.0');
        expect(rollbackReady.path, isEmpty);
        expect(await updates.install(rollbackReady), isTrue);
        expect(helperAdapter.posts.last, {
          'version': '3.0.0',
          'pid': pid,
          'relaunch': true,
        });

        helperAdapter
          ..postStatus = HttpStatus.conflict
          ..postBody = const {
            'code': 'updateUnavailable',
            'message': 'no package manager',
          };
        expect(await updates.install(ready), isFalse);
        expect(updates.canInstall, isFalse);
      },
    );
  }
}
