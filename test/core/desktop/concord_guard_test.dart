import 'package:dio/dio.dart';
import 'package:fl_clash/core/desktop/concord_guard.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

const _off = {
  'state': 'off',
  'message': '',
  'paused': false,
  'wsl': null,
  'wsl_pinned_at': null,
  'strict': false,
  'installed': false,
  'foreign': false,
  'lan': [],
};

const _protected = {
  'state': 'protected',
  'message': '',
  'paused': false,
  'wsl': 'covered',
  'wsl_pinned_at': 123,
  'strict': true,
  'installed': true,
  'foreign': true,
  'lan': ['192.168.1.0/24'],
  'refused': ['10.0.0.0/8'],
};

ConcordGuardClient _client(
  void Function(RequestOptions, RequestInterceptorHandler) onRequest,
) {
  final dio = Dio()
    ..interceptors.add(InterceptorsWrapper(onRequest: onRequest));
  return ConcordGuardClient(
    helper: HelperClient(dio: dio, baseUrl: 'http://localhost:47890'),
  );
}

void main() {
  test(
    'maps all guard operations to their helper routes and JSON bodies',
    () async {
      final requests = <List<Object?>>[];
      final client = _client((options, handler) {
        requests.add([options.method, options.uri.path, options.data]);
        handler.resolve(
          Response<Object?>(
            requestOptions: options,
            statusCode: 200,
            data: _protected,
          ),
        );
      });

      final status = await client.status();
      expect(status.state, GuardState.protected);
      expect(status.wsl, 'covered');
      expect(status.wslPinnedAt, 123);
      expect(status.strict, isTrue);
      expect(status.installed, isTrue);
      expect(status.lan, ['192.168.1.0/24']);
      expect(status.refused, ['10.0.0.0/8']);
      expect(status.message, isEmpty);
      expect(status.paused, isFalse);
      await client.engage(
        tunInterface: 'Myntra',
        lan: status.lan,
        strict: true,
      );
      await client.pause();
      await client.hold(status.lan);
      expect((await client.checkLan(const [])).refused, ['10.0.0.0/8']);
      await client.strict(const []);
      await client.allowDirect();
      await client.repair();

      expect(requests, [
        ['GET', '/guard/status', null],
        [
          'POST',
          '/guard/engage',
          {
            'tun_interface': 'Myntra',
            'lan': ['192.168.1.0/24'],
            'strict': true,
          },
        ],
        ['POST', '/guard/pause', <String, Object?>{}],
        [
          'POST',
          '/guard/hold',
          {
            'lan': ['192.168.1.0/24'],
          },
        ],
        [
          'POST',
          '/guard/lan',
          {'lan': <String>[]},
        ],
        [
          'POST',
          '/guard/strict',
          {'lan': <String>[]},
        ],
        ['POST', '/guard/allow-direct', <String, Object?>{}],
        ['POST', '/guard/repair', <String, Object?>{}],
      ]);
    },
  );

  test('accepts off status with no WSL data or LAN prefixes', () {
    final status = ConcordGuardStatus.fromJson(_off);
    expect(status.state, GuardState.off);
    expect(status.wsl, isNull);
    expect(status.wslPinnedAt, isNull);
    expect(status.lan, isEmpty);
    expect(status.refused, isEmpty);
  });

  test('rejects unknown guard states and malformed status fields', () {
    for (final body in [
      {..._off, 'state': 'unknown'},
      {
        ..._off,
        'lan': [false],
      },
      {..._off, 'wsl_pinned_at': '123'},
      <String, Object?>{},
    ]) {
      expect(
        () => ConcordGuardStatus.fromJson(body),
        throwsA(
          isA<HelperException>().having(
            (error) => error.code,
            'code',
            'invalidResponse',
          ),
        ),
      );
    }
  });

  test(
    'keeps the helper refusal code when a strict guard refuses pause',
    () async {
      final client = _client((options, handler) {
        handler.reject(
          DioException.badResponse(
            statusCode: 403,
            requestOptions: options,
            response: Response<Object?>(
              requestOptions: options,
              statusCode: 403,
              data: {'code': 'guardRefused', 'message': 'strict'},
            ),
          ),
        );
      });
      await expectLater(
        client.pause(),
        throwsA(
          isA<HelperException>().having(
            (error) => error.code,
            'code',
            'guardRefused',
          ),
        ),
      );
    },
  );
}
