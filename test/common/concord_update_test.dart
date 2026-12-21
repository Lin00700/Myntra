import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/app_update.dart';
import 'package:fl_clash/common/concord_update.dart';
import 'package:fl_clash/common/exception.dart';
import 'package:fl_clash/common/release_asset.dart';
import 'package:fl_clash/common/release_signature.dart';
import 'package:fl_clash/common/release_version.dart';
import 'package:fl_clash/common/request.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

const SelfUpdateAsset _installer = (
  os: ReleaseOs.windows,
  arch: ReleaseArch.amd64,
  form: ReleaseForm.setup,
  extension: 'exe',
);

const SelfUpdateAsset _linuxRpm = (
  os: ReleaseOs.linux,
  arch: ReleaseArch.amd64,
  form: null,
  extension: 'rpm',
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

  test(
    'Linux Concord checks RPM releases without enabling in-place install',
    () async {
      final asset = concordReleaseAssetFor(Abi.linuxX64);
      expect(asset, _linuxRpm);
      expect(
        updateAssetName('concord-v3.2.0-pre.1', asset!),
        'Myntra-Concord-3.2.0-pre.1-linux-amd64.rpm',
      );
      expect(selfUpdateAssetFor(Abi.linuxX64, replaceable: true), isNull);
      expect(concordReleaseAssetFor(Abi.linuxArm64), isNull);

      final releases = [
        _release('concord-v3.3.0', asset: _installer),
        _release('concord-v3.2.0', asset: _linuxRpm),
        _release('concord-v3.2.1-pre.1', pre: true, asset: _linuxRpm),
      ];
      expect(
        newestConcordTag(
          releases,
          channel: UpdateChannel.stable,
          asset: _linuxRpm,
        ),
        'concord-v3.2.0',
      );
      expect(
        newestConcordTag(
          releases,
          channel: UpdateChannel.pre,
          asset: _linuxRpm,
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
}
