import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

const _token = 'mtx_Q2hhbmdlTWVJbkNsZWFyVGV4dE5ldmVyX0V2ZXI';
const _url = 'https://panel.example.com/mintyx';

typedef _Reply = ({int status, Object? body, String contentType});

_Reply _ok(Object? body) =>
    (status: 200, body: body, contentType: Headers.jsonContentType);

_Reply _error(int status, String code, String message) => (
  status: status,
  body: {
    'error': {'code': code, 'message': message, 'field': ''},
  },
  contentType: Headers.jsonContentType,
);

class _Request {
  _Request(this.method, this.uri, this.headers, this.body);

  final String method;
  final Uri uri;
  final Map<String, dynamic> headers;
  final Object? body;
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this.replies);

  final Map<String, _Reply> replies;
  final requests = <_Request>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = requestStream == null
        ? null
        : await requestStream.expand((chunk) => chunk).toList();
    requests.add(
      _Request(
        options.method,
        options.uri,
        options.headers,
        bytes == null ? null : json.decode(utf8.decode(bytes)),
      ),
    );
    final reply =
        replies['${options.method} ${options.uri.path}'] ??
        _error(404, 'not_found', 'no such endpoint');
    final body = reply.body;
    return ResponseBody.fromString(
      body is String ? body : json.encode(body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: [reply.contentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

PanelApi _api(_Adapter adapter) => PanelApi(
  url: _url,
  token: _token,
  findProxy: (_) => 'DIRECT',
  adapter: adapter,
);

/// A live panel, since the terminal upgrade bypasses Dio. [upgrades] records,
/// per request for the terminal, whether it asked for a WebSocket.
/// A panel at [prefix] refusing the `/api/terminal` upgrade with [terminal],
/// and the plain GET after it the same way unless [plainGet] says otherwise.
Future<PanelApi> _terminalPanel(
  _Reply terminal,
  List<bool> upgrades, {
  _Reply? plainGet,
  String prefix = '',
  List<String>? paths,
}) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  server.listen((request) {
    paths?.add(request.uri.path);
    var reply = _ok({'lineCount': 0});
    if (request.uri.path == '$prefix/api/terminal') {
      final upgrade = WebSocketTransformer.isUpgradeRequest(request);
      upgrades.add(upgrade);
      reply = upgrade ? terminal : plainGet ?? terminal;
    }
    request.response
      ..statusCode = reply.status
      ..headers.set(HttpHeaders.contentTypeHeader, reply.contentType)
      ..write(reply.body is String ? reply.body : json.encode(reply.body));
    unawaited(request.response.close());
  });
  final api = PanelApi(
    url: 'http://127.0.0.1:${server.port}$prefix',
    token: _token,
    findProxy: (_) => 'DIRECT',
  );
  addTearDown(api.close);
  return api;
}

void main() {
  // A widget test that ran earlier in the same isolate leaves the binding's
  // mock HttpClient behind, which answers every socket 400.
  setUp(() {
    final bindingOverrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = bindingOverrides);
  });

  test('asks under the panel path with the token as a bearer', () async {
    final adapter = _Adapter({
      'GET /mintyx/api/status': _ok({
        'lineCount': 2,
        'clientCount': 5,
        'activeClientCount': 4,
        'totalUp': 0,
        'totalDown': 0,
      }),
    });
    final status = await _api(adapter).status();
    expect(status.lineCount, 2);
    final request = adapter.requests.single;
    expect(request.uri.toString(), '$_url/api/status');
    expect(request.headers['authorization'], 'Bearer $_token');
    expect(
      request.headers.keys.map((key) => key.toLowerCase()),
      isNot(contains('x-mintyx')),
    );
  });

  test('reads the panel error body', () async {
    final adapter = _Adapter({
      'POST /mintyx/api/engine/restart': _error(
        502,
        'engine',
        'xray: failed to start',
      ),
      'POST /mintyx/api/clients/3/disable': _error(
        403,
        'forbidden',
        'read-only token',
      ),
    });
    final api = _api(adapter);
    await expectLater(
      api.restartEngine(),
      throwsA(
        isA<PanelException>()
            .having((e) => e.status, 'status', 502)
            .having((e) => e.code, 'code', 'engine')
            .having((e) => e.message, 'message', 'xray: failed to start'),
      ),
    );
    await expectLater(
      api.setVisitorEnabled(3, false),
      throwsA(isA<PanelException>().having((e) => e.status, 'status', 403)),
    );
  });

  test('tells a page that is not a Mintyx panel', () async {
    final adapter = _Adapter({
      'GET /mintyx/api/status': (
        status: 200,
        body: '<html>router login</html>',
        contentType: 'text/html',
      ),
      'GET /mintyx/api/engine': _ok({'running': 'yes'}),
    });
    final api = _api(adapter);
    await expectLater(
      api.status(),
      throwsA(
        isA<PanelException>().having((e) => e.isNotPanel, 'notPanel', true),
      ),
    );
    await expectLater(
      api.engine(),
      throwsA(
        isA<PanelException>().having((e) => e.isNotPanel, 'notPanel', true),
      ),
    );
  });

  test('pairing takes only a status with the Mintyx fields', () async {
    final adapter = _Adapter({
      'GET /mintyx/api/status': _ok({'status': 'ok', 'lineCount': 1}),
    });
    await expectLater(
      _api(adapter).status(),
      throwsA(
        isA<PanelException>().having((e) => e.isNotPanel, 'notPanel', true),
      ),
    );

    final empty = _Adapter({
      'GET /mintyx/api/status': _ok({
        'lineCount': 0,
        'clientCount': 0,
        'activeClientCount': 0,
        'totalUp': 0,
        'totalDown': 0,
      }),
    });
    expect((await _api(empty).status()).lineCount, 0);
  });

  test(
    'reads other accounts\' copies and the Hermes Agents they run',
    () async {
      const done = (status: 204, body: '', contentType: 'text/plain');
      const accepted = (status: 202, body: '', contentType: 'text/plain');
      final agent = {'account': 'hermes', 'model': 'grok-4', 'paused': true};
      final adapter = _Adapter({
        'GET /mintyx/api/apps': _ok({
          'supported': true,
          'apps': [
            {
              'id': 'hermes-agent',
              'installed': false,
              'others': [
                {'account': 'hermes', 'version': '0.21.5'},
              ],
            },
          ],
          'job': {
            'app': 'hermes-agent',
            'action': 'restart',
            'target': 'hermes-gateway.service',
            'state': 'running',
          },
        }),
        'GET /mintyx/api/hermes': _ok({
          'supported': true,
          'agents': [
            {
              'account': 'hermes',
              'model': 'grok-4.7',
              'provider': 'xai-oauth',
              'gateways': [
                {
                  'unit': 'hermes-gateway.service',
                  'status': 'running',
                  'enabled': true,
                  'since': '2026-12-14T14:21:37Z',
                },
              ],
            },
          ],
          'job': null,
        }),
        'POST /mintyx/api/hermes/hermes/pause': _ok(agent),
        'POST /mintyx/api/hermes/hermes/resume': _ok(agent),
        'PUT /mintyx/api/hermes/hermes/model': _ok(agent),
        'GET /mintyx/api/hermes/hermes/soul': _ok({
          'text': 'You are calm.',
          'exists': true,
        }),
        'PUT /mintyx/api/hermes/hermes/soul': done,
        'POST /mintyx/api/hermes/hermes/gateways/hermes-gateway.service/stop':
            accepted,
        'GET /mintyx/api/hermes/hermes/gateways/hermes-gateway.service/log':
            _ok({
              'lines': ['started', 'ready'],
            }),
      });
      final api = _api(adapter);

      final apps = await api.apps();
      expect(apps.apps.single.onServer, isTrue);
      expect(apps.apps.single.others.single.account, 'hermes');
      expect(apps.job?.target, 'hermes-gateway.service');

      final hermes = await api.hermes();
      final gateway = hermes.agents.single.gateways.single;
      expect(hermes.agents.single.provider, 'xai-oauth');
      expect(gateway.since, DateTime.utc(2026, 12, 14, 14, 21, 37));
      expect(gateway.enabled, isTrue);

      expect((await api.pauseHermes('hermes', 'rotating keys')).paused, isTrue);
      await api.resumeHermes('hermes');
      expect((await api.setHermesModel('hermes', 'grok-4')).model, 'grok-4');
      expect((await api.hermesSoul('hermes')).text, 'You are calm.');
      await api.setHermesSoul('hermes', 'You are brisk.');
      await api.runGatewayAction('hermes', 'hermes-gateway.service', 'stop');
      expect(await api.gatewayLog('hermes', 'hermes-gateway.service'), [
        'started',
        'ready',
      ]);

      final bodies = {
        for (final request in adapter.requests)
          '${request.method} ${request.uri.path}': request.body,
      };
      expect(bodies['POST /mintyx/api/hermes/hermes/pause'], {
        'reason': 'rotating keys',
      });
      expect(bodies['PUT /mintyx/api/hermes/hermes/model'], {
        'model': 'grok-4',
      });
      expect(bodies['PUT /mintyx/api/hermes/hermes/soul'], {
        'text': 'You are brisk.',
      });
    },
  );

  test('a Hermes command that failed says what it printed', () async {
    final adapter = _Adapter({
      'PUT /mintyx/api/hermes/hermes/model': _error(
        502,
        'agent',
        'config is locked',
      ),
    });

    await expectLater(
      _api(adapter).setHermesModel('hermes', 'grok-4'),
      throwsA(
        isA<PanelException>()
            .having((error) => error.code, 'code', 'agent')
            .having((error) => error.message, 'message', 'config is locked'),
      ),
    );
  });

  test('switches a line on its own route, without reading it first', () async {
    const done = (status: 204, body: '', contentType: 'text/plain');
    final adapter = _Adapter({
      'POST /mintyx/api/lines/2/disable': done,
      'POST /mintyx/api/lines/2/enable': done,
    });
    final api = _api(adapter);

    await api.setLineEnabled(2, false);
    await api.setLineEnabled(2, true);

    expect(
      [for (final request in adapter.requests) request.uri.path],
      ['/mintyx/api/lines/2/disable', '/mintyx/api/lines/2/enable'],
    );
    expect(adapter.requests.map((request) => request.method), ['POST', 'POST']);
  });

  test('a line the panel cannot switch says why', () async {
    final adapter = _Adapter({
      'POST /mintyx/api/lines/2/enable': _error(404, 'not_found', 'not found'),
      'POST /mintyx/api/lines/3/disable': _error(
        409,
        'conflict',
        'an enabled REALITY line points to this line',
      ),
      'POST /mintyx/api/lines/4/enable': _error(
        400,
        'invalid',
        'the target Naive line is disabled',
      ),
      'POST /mintyx/api/lines/5/enable': _error(
        502,
        'engine',
        'xray: failed to start',
      ),
      'POST /mintyx/api/lines/6/enable': _error(403, 'forbidden', 'read-only'),
    });
    final api = _api(adapter);
    Matcher line(PanelLineIssue issue, [String message = '']) => throwsA(
      isA<PanelLineException>()
          .having((e) => e.issue, 'issue', issue)
          .having((e) => e.message, 'message', message),
    );

    await expectLater(
      api.setLineEnabled(1, true),
      line(PanelLineIssue.outdated),
    );
    await expectLater(
      api.setLineEnabled(2, true),
      line(PanelLineIssue.missing),
    );
    await expectLater(
      api.setLineEnabled(3, false),
      line(
        PanelLineIssue.refused,
        'an enabled REALITY line points to this line',
      ),
    );
    await expectLater(
      api.setLineEnabled(4, true),
      line(PanelLineIssue.refused, 'the target Naive line is disabled'),
    );
    await expectLater(
      api.setLineEnabled(5, true),
      throwsA(
        isA<PanelException>()
            .having((e) => e.isNotApplied, 'isNotApplied', isTrue)
            .having((e) => e.message, 'message', 'xray: failed to start'),
      ),
    );
    await expectLater(
      api.setLineEnabled(6, true),
      throwsA(isA<PanelException>().having((e) => e.status, 'status', 403)),
    );
    expect(
      adapter.requests.map((request) => request.method),
      everyElement('POST'),
    );
  });

  test('enables and disables a visitor', () async {
    final adapter = _Adapter({
      'POST /mintyx/api/clients/3/disable': (
        status: 204,
        body: '',
        contentType: 'text/plain',
      ),
      'POST /mintyx/api/clients/3/enable': (
        status: 204,
        body: '',
        contentType: 'text/plain',
      ),
    });
    final api = _api(adapter);
    await api.setVisitorEnabled(3, false);
    await api.setVisitorEnabled(3, true);
    expect(adapter.requests.map((request) => request.uri.path), [
      '/mintyx/api/clients/3/disable',
      '/mintyx/api/clients/3/enable',
    ]);
  });

  test('takes the Myntra subscription from the share links', () async {
    final adapter = _Adapter({
      'GET /mintyx/api/clients/3/share': _ok({
        'subscriptions': [
          {'format': 'links', 'url': 'https://panel.example.com/sub/t0k'},
          {
            'format': 'myntra',
            'url': 'https://panel.example.com/sub/t0k?format=myntra',
          },
        ],
        'links': [],
      }),
      'GET /mintyx/api/clients/4/share': _ok({
        'subscriptions': [
          {'format': 'links', 'url': 'https://sub.example.com/sub/t1k'},
        ],
      }),
    });
    final api = _api(adapter);
    expect(
      await api.subscriptionUrl(3),
      'https://panel.example.com/mintyx/sub/t0k?format=myntra',
    );
    expect(
      await api.subscriptionUrl(4),
      'https://sub.example.com/sub/t1k?format=myntra',
    );
  });

  test(
    'reads settings and fetches subscriptions without management auth',
    () async {
      final adapter = _Adapter({
        'GET /mintyx/api/settings': _ok({
          'subscriptionBaseUrl': 'https://sub.example.com',
        }),
        'GET /mintyx/sub/t0k': (
          status: 200,
          body: 'proxies:\n  - name: Tokyo\n',
          contentType: 'text/plain',
        ),
      });
      final api = _api(adapter);
      expect(
        (await api.settings()).subscriptionBaseUrl,
        'https://sub.example.com',
      );
      final payload = await api.fetchSubscription('sub/t0k?format=myntra');
      expect(utf8.decode(payload.bytes), contains('Tokyo'));
      expect(adapter.requests.last.headers['authorization'], isNull);
    },
  );

  test('reads how the host is doing; an older panel has no such '
      'endpoint', () async {
    final adapter = _Adapter({
      'GET /mintyx/api/host/health': _ok({
        'uptimeSec': 60,
        'load': [0.1, 0.2, 0.3],
        'cpus': 2,
        'memTotal': 100,
        'memAvailable': 50,
        'disks': [
          {'mount': '/', 'total': 10, 'free': 1},
        ],
        'level': 'warn',
        'issues': [
          {'kind': 'disk', 'level': 'warn', 'target': '/'},
        ],
      }),
    });

    final health = await _api(adapter).hostHealth();

    expect(health.level, 'warn');
    expect(health.disks.single.free, 1);
    expect(health.issues.single.target, '/');
    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.uri.path, '/mintyx/api/host/health');
    await expectLater(
      _api(_Adapter({})).hostHealth(),
      throwsA(
        isA<PanelException>().having(
          (error) => error.isOutdated,
          'isOutdated',
          isTrue,
        ),
      ),
    );
  });

  test('a panel older than the terminal says so', () async {
    final upgrades = <bool>[];
    final api = await _terminalPanel(
      _error(404, 'not_found', 'no such endpoint'),
      upgrades,
    );

    await expectLater(
      api.terminal(),
      throwsA(
        isA<PanelException>().having(
          (error) => error.isOutdated,
          'isOutdated',
          isTrue,
        ),
      ),
    );
    expect(upgrades, [true, false]);
  });

  test('a terminal the panel refuses says why', () async {
    final upgrades = <bool>[];
    final api = await _terminalPanel(
      _error(403, 'forbidden', 'this sign-in may only read'),
      upgrades,
    );

    await expectLater(
      api.terminal(),
      throwsA(
        isA<PanelException>()
            .having((error) => error.status, 'status', 403)
            .having((error) => error.code, 'code', 'forbidden'),
      ),
    );
    expect(upgrades, [true, false]);
  });

  test(
    'a terminal Mintyx v0.9.0 refuses with 501 asks for a newer one',
    () async {
      final upgrades = <bool>[];
      final api = await _terminalPanel(
        (status: 501, body: 'Not Implemented', contentType: 'text/plain'),
        upgrades,
        plainGet: (
          status: 426,
          body: 'WebSocket protocol violation',
          contentType: 'text/plain',
        ),
      );

      await expectLater(
        api.terminal(),
        throwsA(
          isA<PanelException>().having(
            (error) => error.isOutdated,
            'isOutdated',
            isTrue,
          ),
        ),
      );
    },
  );

  test(
    'a refusal the panel does not explain keeps the upgrade error',
    () async {
      final upgrades = <bool>[];
      final api = await _terminalPanel((
        status: 502,
        body: 'Bad Gateway',
        contentType: 'text/plain',
      ), upgrades);

      await expectLater(api.terminal(), throwsA(isA<WebSocketException>()));
    },
  );

  test('the terminal of a panel under a path asks under it', () async {
    final paths = <String>[];
    final api = await _terminalPanel(
      _error(403, 'forbidden', 'no'),
      [],
      prefix: '/mintyx',
      paths: paths,
    );

    await expectLater(api.terminal(), throwsA(isA<PanelException>()));
    expect(paths, [
      '/mintyx/api/status',
      '/mintyx/api/terminal',
      '/mintyx/api/terminal',
    ]);
  });

  test('errors never carry the token or private key', () {
    const errors = [
      PanelException(status: 401, code: 'unauthorized', message: 'bad token'),
      PanelCertificateException(presented: 'ab', pinned: 'cd'),
      PanelTokenMissingException(),
      PanelSshException(PanelSshIssue.hostKeyMismatch),
      PanelSshException(PanelSshIssue.authFailed),
    ];
    for (final error in errors) {
      expect('$error', isNot(contains('mtx_')));
      expect('$error', isNot(contains('PRIVATE KEY')));
    }
  });
}
