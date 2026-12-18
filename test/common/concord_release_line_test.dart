import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/app_update.dart';
import 'package:fl_clash/common/auto_update.dart';
import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/path.dart';
import 'package:fl_clash/common/release_asset.dart';
import 'package:fl_clash/common/release_version.dart';
import 'package:fl_clash/common/request.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

class _Releases implements HttpClientAdapter {
  _Releases(this.tags);

  final List<String> tags;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    expect(options.uri.path, '/repos/$repository/releases');
    return ResponseBody.fromString(
      jsonEncode([
        for (final tag in tags)
          {
            'tag_name': tag,
            'draft': false,
            'assets': [
              {'name': updateChecksumsName(tag)},
            ],
          },
      ]),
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
  late Directory home;
  setUpAll(() async {
    home = await Directory.systemTemp.createTemp('concord-line-');
    AppPath.configureConcord(home);
  });
  tearDownAll(() => home.delete(recursive: true));

  Request answering(List<String> tags) =>
      Request()..dio.httpClientAdapter = _Releases(tags);

  test('asks only for releases of the Concord edition', () async {
    const tags = [
      'v2.3.1',
      'v2.4.0-pre.1',
      'concord-v0.1.0',
      'concord-v0.2.0-pre.1',
    ];
    expect(appReleaseLine, ReleaseLine.concord);
    expect(
      (await answering(tags).newestRelease(UpdateChannel.stable))['tag_name'],
      'concord-v0.1.0',
    );
    expect(
      (await answering(tags).newestRelease(UpdateChannel.pre))['tag_name'],
      'concord-v0.2.0-pre.1',
    );
  });

  test('is current when the channel has no Concord release', () async {
    const tags = ['v2.3.1', 'concord-v0.2.0-pre.1'];
    expect(await answering(tags).checkForUpdate(UpdateChannel.stable), isNull);
  });

  test('a build without a Concord release tag never replaces itself', () {
    expect(builtReleaseTag, isNull);
    expect(selfUpdateAsset, isNull);
  });

  test('goes back to a Concord release below the standard floor', () {
    final kept = ReleaseVersion.tryParse('concord-v0.1.0');
    expect(kept! < rollbackFloor, isTrue);
    expect(
      rollbackTarget(
        installed: ReleaseVersion.tryParse('concord-v0.2.0')!,
        retained: kept,
      ),
      kept,
    );
  });
}
