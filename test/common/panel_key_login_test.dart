import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/common/login_key.dart';
import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_panel.dart';
import '../helpers/preferences.dart';

const _url = 'https://panel.example.com/mintyx';

class _Signer implements PanelKeyLogin {
  final signed = <String>[];

  @override
  String publicKey({required bool write}) => write ? 'hardware' : 'everyday';

  @override
  Future<String> sign(String message, {required bool write}) async {
    signed.add(publicKey(write: write));
    return 'signed(${publicKey(write: write)}:$message)';
  }
}

/// Signs as [_Signer] does for the key whose private half is
/// `<public>-private`.
class _DeviceKeys implements LoginKeys {
  @override
  Future<bool> hardwareAvailable() async => false;

  @override
  Future<LoginKeyPair> create({required bool hardware}) =>
      throw UnimplementedError();

  @override
  Future<String> sign({
    required bool hardware,
    required String privateKey,
    required String message,
    required String reason,
  }) async => 'signed(${privateKey.replaceFirst('-private', '')}:$message)';
}

/// A Touch ID key restored from another Mac: the everyday key signs, the
/// hardware key cannot.
class _ForeignHardwareKeys extends _DeviceKeys {
  Exception hardwareFailure = const LoginKeyException(
    'failed',
    'CryptoKit.CryptoKitError',
  );

  @override
  Future<String> sign({
    required bool hardware,
    required String privateKey,
    required String message,
    required String reason,
  }) => hardware
      ? throw hardwareFailure
      : super.sign(
          hardware: hardware,
          privateKey: privateKey,
          message: message,
          reason: reason,
        );
}

typedef _Seen = ({String method, String path, Map<String, dynamic> headers});

Object? _header(Map<String, dynamic> headers, String name) => headers.entries
    .where((entry) => entry.key.toLowerCase() == name)
    .map((entry) => entry.value)
    .firstOrNull;

/// A panel that signs keys in as Mintyx does: a challenge, then a session
/// cookie for the key whose signature covers it.
class _KeyPanel implements HttpClientAdapter {
  final seen = <_Seen>[];
  final sessions = <String, String>{};
  var _next = 0;
  var challengeDelay = Duration.zero;

  /// Public keys the panel does not know.
  final unknown = <String>{};

  /// How many sign-ins to answer as if their challenge ran out.
  var expiredChallenges = 0;

  /// Answers every session check as signed out.
  var sessionsEnd = false;

  /// Tokens the panel took back, as when they were traded for keys.
  final revokedTokens = <String>{};

  /// How many key sign-ins to fail before they reach the panel.
  var unreachableSignIns = 0;

  String? cookieOf(Map<String, dynamic> headers) =>
      (_header(headers, 'cookie') as String?)?.split('=').last;

  ResponseBody _json(Object body, {int status = 200, String? cookie}) =>
      ResponseBody.fromString(
        json.encode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
          HttpHeaders.dateHeader: [HttpDate.format(DateTime.now())],
          if (cookie != null)
            'set-cookie': ['mintyx_session=$cookie; Path=/; HttpOnly'],
        },
      );

  ResponseBody _unauthorized({String field = ''}) => _json({
    'error': {'code': 'unauthorized', 'message': '', 'field': field},
  }, status: 401);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = requestStream == null
        ? null
        : await requestStream.expand((chunk) => chunk).toList();
    final body = bytes == null ? null : json.decode(utf8.decode(bytes));
    final path = options.uri.path.replaceFirst('/mintyx/', '');
    seen.add((method: options.method, path: path, headers: options.headers));
    if (_header(options.headers, 'authorization') case final String bearer) {
      return revokedTokens.contains(bearer.replaceFirst('Bearer ', ''))
          ? _unauthorized()
          : _json(path == 'api/status' ? _status : <String, Object>{});
    }
    switch ('${options.method} $path') {
      case 'POST api/login/key/challenge':
        if (unreachableSignIns > 0) {
          unreachableSignIns--;
          throw const SocketException('connection refused');
        }
        await Future<void>.delayed(challengeDelay);
        return _json({'challenge': 'c${_next++}'});
      case 'POST api/login/key':
        final request = body as Map;
        final publicKey = request['publicKey'] as String;
        if (expiredChallenges > 0) {
          expiredChallenges--;
          return _unauthorized(field: 'challenge');
        }
        if (unknown.contains(publicKey) ||
            request['signature'] !=
                'signed($publicKey:mintyx login key\n${request['challenge']})') {
          return _unauthorized();
        }
        final cookie = '$publicKey-${_next++}';
        sessions[cookie] = publicKey;
        return _json({
          'scope': publicKey == 'hardware' ? 'write' : 'read',
          'expiresAt': DateTime.now()
              .toUtc()
              .add(const Duration(minutes: 5))
              .toIso8601String(),
        }, cookie: cookie);
      case 'GET api/session':
        final known =
            !sessionsEnd && sessions.containsKey(cookieOf(options.headers));
        return _json({'needsSetup': false, 'username': known ? 'admin' : null});
    }
    final key = sessions[cookieOf(options.headers)];
    if (key == null) {
      return _unauthorized();
    }
    if (options.method != 'GET' && key != 'hardware') {
      return _json({
        'error': {'code': 'forbidden', 'message': '', 'field': 'scope'},
      }, status: 403);
    }
    return _json(switch (path) {
      'api/status' => _status,
      _ when path.endsWith('/log') => {'lines': <String>[]},
      _ => <String, Object>{},
    });
  }

  static const _status = {
    'lineCount': 1,
    'clientCount': 1,
    'activeClientCount': 1,
    'totalUp': 0,
    'totalDown': 0,
  };

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _KeyPanel panel;
  late _Signer signer;
  late PanelApi api;

  PanelApi client() => PanelApi(
    url: _url,
    token: '',
    keyLogin: signer,
    findProxy: (_) => 'DIRECT',
    adapter: panel,
  );

  setUp(() {
    PanelApi.resetKeySessions();
    panel = _KeyPanel();
    signer = _Signer();
    api = client();
  });

  test('reads sign in with the everyday key, changes with the other', () async {
    await api.status();
    await api.status();
    expect(signer.signed, ['everyday']);

    await api.restartEngine();
    await api.restartEngine();
    expect(signer.signed, ['everyday', 'hardware']);

    final calls = [
      for (final call in panel.seen)
        if (!call.path.startsWith('api/login')) call,
    ];
    for (final call in calls) {
      expect(_header(call.headers, 'authorization'), isNull);
    }
    final change = calls.lastWhere((call) => call.method == 'POST');
    expect(change.headers['X-Mintyx'], '1');
  });

  test('a gateway log, holding what people sent, is read with the key that '
      'may change things', () async {
    await api.status();
    await api.gatewayLog('hermes', 'hermes-gateway.service');

    expect(signer.signed, ['everyday', 'hardware']);
    final read = panel.seen.lastWhere((call) => call.path.endsWith('/log'));
    expect(read.method, 'GET');
    expect(panel.sessions[panel.cookieOf(read.headers)], 'hardware');
  });

  test('a Touch ID key restored from another Mac still reads, and a change '
      'says this Mac cannot sign', () async {
    final keys = _ForeignHardwareKeys();
    final restored = PanelApi(
      url: _url,
      token: '',
      keyLogin: DevicePanelKeyLogin(
        keys: keys,
        loginKey: const PanelDeviceKey(
          id: 1,
          publicKey: 'everyday',
          privateKey: 'everyday-private',
        ),
        hardwareKey: const PanelDeviceKey(
          id: 2,
          publicKey: 'hardware',
          privateKey: 'hardware-private',
        ),
        reason: () => 'Tokyo',
      ),
      findProxy: (_) => 'DIRECT',
      adapter: panel,
    );

    expect((await restored.status()).lineCount, 1);
    await expectLater(
      restored.restartEngine(),
      throwsA(isA<PanelKeyCannotSignException>()),
    );
    final l = lookupAppLocalizations(const Locale('en'));
    expect(
      userFacingErrorMessage(const PanelKeyCannotSignException(), l),
      l.panelKeyCannotSign,
    );

    for (final failure in [
      const LoginKeyException('denied'),
      const LoginKeyCancelledException(),
    ]) {
      keys.hardwareFailure = failure;
      await expectLater(restored.restartEngine(), throwsA(same(failure)));
    }
  });

  test('reads that start together sign in once', () async {
    panel.challengeDelay = const Duration(milliseconds: 20);
    await Future.wait([api.status(), api.status(), api.engine()]);
    expect(signer.signed, ['everyday']);
  });

  test('a session the panel ended signs in again, once', () async {
    await api.status();
    panel.sessions.clear();
    await api.status();
    expect(signer.signed, ['everyday', 'everyday']);
  });

  test('a new client keeps the sessions of the last', () async {
    await api.status();
    await client().status();
    expect(signer.signed, ['everyday']);
  });

  test(
    'a client closed mid sign-in leaves the next to sign in again',
    () async {
      panel.challengeDelay = const Duration(milliseconds: 20);
      final old = api;
      final first = old.status().then<Object?>(
        (_) => null,
        onError: (Object e) => e,
      );
      final fresh = client();
      final second = fresh.status();
      old.close();

      expect(await first, isA<DioException>());
      expect((await second).lineCount, 1);
      expect(signer.signed, ['everyday', 'everyday']);
    },
  );

  test('a key the panel refuses fails at once from then on', () async {
    panel.unknown.add('everyday');
    await expectLater(api.status(), throwsA(isA<PanelKeyRejectedException>()));
    final asked = panel.seen.length;

    await expectLater(
      client().status(),
      throwsA(isA<PanelKeyRejectedException>()),
    );
    expect(panel.seen, hasLength(asked));
    expect(signer.signed, ['everyday']);
  });

  test(
    'a challenge that ran out during the prompt is asked for again once',
    () async {
      panel.expiredChallenges = 1;
      await api.status();
      expect(signer.signed, ['everyday', 'everyday']);

      panel.expiredChallenges = 2;
      await expectLater(
        api.restartEngine(),
        throwsA(
          isA<PanelException>()
              .having((e) => e.status, 'status', 401)
              .having((e) => e.field, 'field', 'challenge'),
        ),
      );
      await api.restartEngine();
      expect(signer.signed, [
        'everyday',
        'everyday',
        'hardware',
        'hardware',
        'hardware',
      ]);
    },
  );

  test('a session the panel ended is not handed to the admin pages', () async {
    final first = await api.keySession();
    panel.sessions.clear();

    final second = await api.keySession();
    expect(second.cookie, isNot(first.cookie));
    expect(signer.signed, ['hardware', 'hardware']);

    panel.sessionsEnd = true;
    await expectLater(
      api.keySession(),
      throwsA(isA<PanelSessionEndedException>()),
    );
    expect(signer.signed, ['hardware', 'hardware', 'hardware']);
  });

  test(
    'the admin pages get the session of the key that may change things',
    () async {
      final session = await api.keySession();
      expect(session.username, 'admin');
      expect(panel.sessions[session.cookie], 'hardware');
      await api.restartEngine();
      expect(signer.signed, ['hardware'], reason: 'the session is shared');
    },
  );

  test('a token the panel took back for keys gives way to the keys', () async {
    const server = PanelServer(
      id: 'tokyo',
      name: 'Tokyo',
      url: _url,
      fingerprint: fakePanelCertificate,
    );
    await mockPreferences({
      'panel_servers': json.encode([server]),
    });
    const pending = PanelSecrets(
      token: fakePanelToken,
      loginKey: PanelDeviceKey(
        id: 0,
        publicKey: 'everyday',
        privateKey: 'everyday-private',
      ),
    );
    final store = FakeSecretStore()..secrets[server.id] = pending.encode();
    final keys = _DeviceKeys();
    var made = 0;
    final container = ProviderContainer(
      overrides: [
        secretStoreProvider.overrideWithValue(store),
        loginKeysProvider.overrideWithValue(keys),
        panelApiFactoryProvider.overrideWithValue((target, secrets) {
          made++;
          return panelApiOf(target, secrets, keys, adapter: panel);
        }),
      ],
    );
    addTearDown(container.dispose);
    await container.read(panelServersProvider.notifier).ensureLoaded();
    panel
      ..revokedTokens.add(fakePanelToken)
      ..unreachableSignIns = 1;

    final hybrid = await container.read(panelApiProvider(server.id).future);
    expect(store.secrets[server.id], pending.encode());

    expect((await hybrid.status()).lineCount, 1);
    await hybrid.status();
    final asked = [
      for (final call in panel.seen)
        if (!call.path.startsWith('api/login'))
          _header(call.headers, 'authorization') == null ? 'key' : 'token',
    ];
    expect(asked, ['token', 'key', 'key']);
    expect(made, 2);
    expect(store.secrets[server.id], pending.encode());
  });

  test('a token is traded for keys with the token itself', () async {
    final adapter = _TokenPanel();
    final tokenApi = PanelApi(
      url: _url,
      token: fakePanelToken,
      findProxy: (_) => 'DIRECT',
      adapter: adapter,
    );
    final keys = await tokenApi.exchangeToken([
      (name: 'Myntra · mac', hardware: false, scope: 'read', publicKey: 'AAAA'),
      (name: 'Myntra · mac', hardware: true, scope: 'write', publicKey: 'BBBB'),
    ]);
    expect(keys.map((key) => key.id), [7, 8]);
    expect(keys.last.hardware, isTrue);
    expect(adapter.authorization, 'Bearer $fakePanelToken');
    expect(adapter.body, {
      'keys': [
        {
          'name': 'Myntra · mac',
          'algorithm': 'ed25519',
          'hardware': false,
          'scope': 'read',
          'publicKey': 'AAAA',
        },
        {
          'name': 'Myntra · mac',
          'algorithm': 'p256',
          'hardware': true,
          'scope': 'write',
          'publicKey': 'BBBB',
        },
      ],
    });
  });
}

class _TokenPanel implements HttpClientAdapter {
  Object? authorization;
  Object? body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    authorization = options.headers[HttpHeaders.authorizationHeader];
    final bytes = await requestStream!.expand((chunk) => chunk).toList();
    body = json.decode(utf8.decode(bytes));
    final keys = (body! as Map)['keys'] as List;
    return ResponseBody.fromString(
      json.encode([
        for (final (i, key) in keys.indexed)
          {
            'id': 7 + i,
            'name': (key as Map)['name'],
            'algorithm': key['algorithm'],
            'hardware': key['hardware'],
            'scope': key['scope'],
            'createdAt': '2026-12-08T00:00:00Z',
            'lastUsedAt': null,
          },
      ]),
      201,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
