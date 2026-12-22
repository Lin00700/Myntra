import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/exposure_probe.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers by host; a host it does not know cannot be reached, and one with an
/// empty answer never replies.
class _Hosts implements HttpClientAdapter {
  _Hosts(this.answers);

  final Map<String, String> answers;
  final asked = <Uri>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    asked.add(options.uri);
    final host = options.uri.host;
    final answer = answers.entries
        .where((entry) => host.endsWith(entry.key))
        .firstOrNull
        ?.value;
    if (answer == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'unreachable',
      );
    }
    if (answer.isEmpty) return Completer<ResponseBody>().future;
    return ResponseBody.fromString(answer, 200);
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_Hosts hosts) => Dio()..httpClientAdapter = hosts;

const _resolver = '{"dns":{"ip":"198.51.100.53","geo":"Example"}}';

void main() {
  test('puts both ways out side by side', () async {
    final direct = _Hosts({
      'api4.ipify.org': '198.51.100.4\n',
      'edns.ip-api.com': _resolver,
    });
    final proxied = _Hosts({
      'api4.ipify.org': '203.0.113.8',
      'ipwho.is': jsonEncode({
        'success': true,
        'country_code': 'KR',
        'timezone': {'id': 'Asia/Seoul'},
      }),
    });

    final exposure = await probeExposure(
      direct: _dio(direct),
      proxied: _dio(proxied),
      cancelToken: CancelToken(),
    );

    expect(exposure.v4, (direct: '198.51.100.4', proxied: '203.0.113.8'));
    expect(exposure.v6, (direct: null, proxied: null));
    expect(exposure.resolver, '198.51.100.53');
    expect(exposure.resolverCountry, 'KR');
    expect(
      direct.asked.where((uri) => uri.host == 'ipwho.is'),
      isEmpty,
      reason: 'where an address belongs is asked through the exit',
    );
  });

  test('a page in place of an address is no address', () async {
    final portal = _Hosts({'': '<html>Sign in</html>'});

    final exposure = await probeExposure(
      direct: _dio(portal),
      proxied: _dio(portal),
      cancelToken: CancelToken(),
    );

    expect(exposure.v4, (direct: null, proxied: null));
    expect(exposure.resolver, isNull);
    expect(exposure.resolverCountry, isNull);
  });

  test('a source that never answers does not hold the others up', () async {
    final exposure = await probeExposure(
      direct: _dio(_Hosts({'api4.ipify.org': ''})),
      proxied: _dio(_Hosts({'api4.ipify.org': '203.0.113.8'})),
      cancelToken: CancelToken(),
      timeout: const Duration(milliseconds: 50),
    );

    expect(exposure.v4, (direct: null, proxied: '203.0.113.8'));
  });

  test('the second source steps in for the first', () async {
    Future<IpLocation?> locate(Map<String, String> answers) => locateIp(
      _dio(_Hosts(answers)),
      '203.0.113.8',
      cancelToken: CancelToken(),
    );
    const query = '{"location":{"country_code":"JP","timezone":"Asia/Tokyo"}}';

    expect(
      await locate({'ipwho.is': '{"success":false}', 'ipquery.io': query}),
      (countryCode: 'JP', timeZone: 'Asia/Tokyo'),
    );
    expect(await locate({'ipquery.io': query}), isNotNull);
    expect(await locate({'ipwho.is': 'not json', 'ipquery.io': '[]'}), isNull);
    expect(await locate({'ipwho.is': '{"success":true,"country_code":"JP"}'}), (
      countryCode: 'JP',
      timeZone: null,
    ));
  });

  test('every probe asks for a name of its own', () {
    final names = {for (var i = 0; i < 20; i++) freshResolverProbe()};

    expect(names, hasLength(20));
    expect(
      names,
      everyElement(matches(r'^https://[0-9a-f]{32}\.edns\.ip-api\.com/json$')),
    );
  });
}
