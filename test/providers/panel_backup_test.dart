import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/panel_backup.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/common/panel_pairing_issue.dart';
import 'package:fl_clash/common/secret_store.dart';
import 'package:fl_clash/database/database.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/panel_backup.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/app_paths.dart';
import '../helpers/fake_panel.dart';
import '../helpers/preferences.dart';

const _cheap = PanelPairingsKdf(memoryKiB: 64, iterations: 1, parallelism: 1);
const _password = 'correct horse battery';
const _otherToken = 'mtx_U2Vjb25kVG9rZW5Gb3JUaGVTYW1lUGFuZWxfX18';

/// 24 characters as the group dialog counts them, 264 UTF-16 units.
final _families = '\u{1F468}\u200D\u{1F469}\u200D\u{1F467}\u200D\u{1F466}' * 24;

final _ssh = PanelServer(
  id: '1700000000000000abcdefgh',
  name: 'Tokyo',
  transport: PanelTransport.ssh,
  sshHost: '203.0.113.7',
  sshUser: 'mintyx-link',
  sshHostKey: fakeSshHostKey,
  panelAddress: '127.0.0.1:8088',
  group: _families,
);

const _direct = PanelServer(
  id: '1700000000000001abcdefgh',
  name: 'Home',
  url: 'https://panel.example.com',
  fingerprint: fakePanelCertificate,
);

PanelServer _sshAt(String id, String host) =>
    _ssh.copyWith(id: id, name: host, sshHost: host);

final _sshSecret = PanelSecrets(
  token: fakePanelToken,
  privateKey: fakeSshPrivateKey,
).encode();

final _directSecret = const PanelSecrets(token: fakePanelToken).encode();

Profile _profile(int id, String label) =>
    Profile(id: id, label: label, autoUpdateDuration: Duration.zero);

/// Refuses to delete [account], or any account when it is null.
class _StuckStore extends FakeSecretStore {
  _StuckStore([this.account]);

  final String? account;

  @override
  Future<void> delete(String account) async {
    if (this.account == null || this.account == account) {
      throw const SecretStoreException('delete', 1);
    }
    await super.delete(account);
  }
}

class _Gate {
  var active = 0;
  var peak = 0;
}

class _CountingApi extends Fake implements PanelApi {
  _CountingApi(this._gate);

  final _Gate _gate;

  @override
  Future<PanelStatus> status() async {
    _gate.peak = max(_gate.peak, ++_gate.active);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    _gate.active--;
    return const PanelStatus(
      lineCount: 0,
      clientCount: 0,
      activeClientCount: 0,
      totalUp: 0,
      totalDown: 0,
    );
  }

  @override
  void close() {}
}

class _FailingApi extends Fake implements PanelApi {
  _FailingApi(this._failure);

  final Exception _failure;

  @override
  Future<PanelStatus> status() async => throw _failure;

  @override
  void close() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory home;
  late Directory kept;
  late Database testDatabase;
  late FakeSecretStore store;
  late FakePanels panels;

  setUpAll(() async {
    loadAppLocalizations(const Locale('en'));
    home = Directory.systemTemp.createTempSync('myntra-panel-backup-');
    await useAppPaths(home);
  });

  tearDownAll(() {
    if (home.existsSync()) home.deleteSync(recursive: true);
  });

  setUp(() async {
    await mockPreferences({'version': 1});
    testDatabase = Database(NativeDatabase.memory());
    database = testDatabase;
    store = FakeSecretStore();
    panels = FakePanels();
    kept = Directory.systemTemp.createTempSync('myntra-panel-backup-kept-');
  });

  tearDown(() async {
    await testDatabase.close();
    kept.deleteSync(recursive: true);
  });

  ProviderContainer buildContainer({
    List<Override>? overrides,
    Duration retryDelay = Duration.zero,
  }) {
    final container = ProviderContainer(
      overrides: [
        panelPairingsKdfProvider.overrideWithValue(_cheap),
        panelRestoreRetryDelayProvider.overrideWithValue(retryDelay),
        ...(overrides ?? panels.overrides(store)),
      ],
    )..listen(configProvider, (_, _) {});
    addTearDown(container.dispose);
    return container;
  }

  Future<void> pair(
    ProviderContainer container,
    Map<PanelServer, String?> servers,
  ) async {
    await container
        .read(panelServersProvider.notifier)
        .addAll(servers.keys.toList());
    for (final MapEntry(key: server, value: secret) in servers.entries) {
      if (secret != null) store.secrets[server.id] = secret;
    }
  }

  Future<String> backup({
    String? password,
    Map<PanelServer, String?>? servers,
  }) async {
    final source = buildContainer();
    await pair(source, servers ?? {_ssh: _sshSecret, _direct: _directSecret});
    final path = join(kept.path, 'kept.zip');
    final delivered = await source.read(backupActionProvider.notifier).backup((
      archivePath,
    ) async {
      File(archivePath).copySync(path);
      return true;
    }, pairingsPassword: password == null ? null : BackupPassword(password));
    expect(delivered, isTrue);
    return path;
  }

  Future<void> wipe() async {
    await mockPreferences({'version': 1});
    store.secrets.clear();
  }

  Future<List<PanelBackupEntry>?> withPassword(PanelPairingsOpener open) =>
      open(BackupPassword(_password));

  Future<List<PanelBackupEntry>?> neverAsked(PanelPairingsOpener open) =>
      fail('asked for a password');

  Future<List<PanelServer>> serversOf(ProviderContainer container) =>
      container.read(panelServersProvider.notifier).ensureLoaded();

  Matcher failsWith(BackupFailure failure) => throwsA(
    isA<BackupException>().having((e) => e.failure, 'failure', failure),
  );

  group('an encrypted backup', () {
    test('brings every server back working, pins and groups and all', () async {
      final archive = await backup(password: _password);
      await wipe();
      final target = buildContainer();

      final report = await target
          .read(backupActionProvider.notifier)
          .restore(
            RestoreOption.all,
            (_) async => archive,
            unlockPairings: withPassword,
          );

      expect(report!.added, 2);
      expect(report.working, [_ssh, _direct]);
      expect(report.needsPairing, isEmpty);
      expect(report.unreachable, isEmpty);
      expect(await serversOf(target), [_ssh, _direct]);
      expect((await serversOf(target)).first.group, _families);
      expect(store.secrets, {_ssh.id: _sshSecret, _direct.id: _directSecret});
      expect(panels.calls, ['status', 'status']);
    });

    test('a wrong password changes nothing and can be tried again', () async {
      await testDatabase.profilesDao.putAll([
        _profile(1, 'Backed up').toCompanion(0),
      ]);
      final archive = await backup(password: _password);
      await wipe();
      await testDatabase.delete(testDatabase.profiles).go();
      final target = buildContainer();
      final mine = _sshAt('local1', '198.51.100.9');
      await pair(target, {mine: _sshSecret});
      store.secrets[_direct.id] = 'stale';
      final before = Map.of(store.secrets);
      final action = target.read(backupActionProvider.notifier);

      final cancelled = await action.restore(
        RestoreOption.all,
        (_) async => archive,
        unlockPairings: (open) async {
          await expectLater(
            open(BackupPassword('wrong horse battery')),
            failsWith(BackupFailure.wrongPassword),
          );
          return null;
        },
      );

      expect(cancelled, isNull);
      expect(store.secrets, before);
      expect(await serversOf(target), [mine]);
      expect(await preferences.getPanelServers(), [mine]);
      expect(await testDatabase.profilesDao.query().get(), isEmpty);

      var tries = 0;
      final report = await action.restore(
        RestoreOption.all,
        (_) async => archive,
        unlockPairings: (open) async {
          for (final password in ['wrong horse battery', _password]) {
            tries++;
            try {
              return await open(BackupPassword(password));
            } on BackupException catch (e) {
              expect(e.failure, BackupFailure.wrongPassword);
            }
          }
          return null;
        },
      );

      expect(tries, 2);
      expect(report!.working, [_ssh, _direct]);
      expect(await serversOf(target), [mine, _ssh, _direct]);
      expect(store.secrets, {
        mine.id: _sshSecret,
        _ssh.id: _sshSecret,
        _direct.id: _directSecret,
      });
      expect(await testDatabase.profilesDao.query().get(), hasLength(1));
    });

    test('refills the servers here that lost their secrets', () async {
      final archive = await backup(password: _password);
      store.secrets.clear();
      final target = buildContainer();

      final report = await target
          .read(backupActionProvider.notifier)
          .restore(
            RestoreOption.all,
            (_) async => archive,
            unlockPairings: withPassword,
          );

      expect(report!.refilled, 2);
      expect(report.added, 0);
      expect(report.kept, 0);
      expect(report.working, [_ssh, _direct]);
      expect(await serversOf(target), [_ssh, _direct]);
      expect(store.secrets, {_ssh.id: _sshSecret, _direct.id: _directSecret});
    });

    test('skipped, restores the servers without secrets', () async {
      final archive = await backup(password: _password);
      await wipe();
      final target = buildContainer();

      final report = await target
          .read(backupActionProvider.notifier)
          .restore(
            RestoreOption.all,
            (_) async => archive,
            unlockPairings: (_) async => const [],
          );

      expect(await serversOf(target), [_ssh, _direct]);
      expect(store.secrets, isEmpty);
      expect(report!.working, isEmpty);
      expect(report.needsPairing, [
        (server: _ssh, issue: PanelPairingIssue.missing),
        (server: _direct, issue: PanelPairingIssue.missing),
      ]);
    });

    test('holds no secret in the clear', () async {
      final archive = await backup(password: _password);
      final bytes = File(archive).readAsBytesSync();
      final contents = [
        latin1.decode(bytes),
        for (final file in ZipDecoder().decodeBytes(bytes).files)
          if (file.isFile) latin1.decode(file.content),
      ];
      final names = ZipDecoder().decodeBytes(bytes).files.map((f) => f.name);

      expect(
        names,
        containsAll([panelServersEntryName, panelPairingsEntryName]),
      );
      for (final content in contents) {
        for (final secret in [
          'mtx_',
          'PRIVATE KEY',
          'privateKey',
          '"token"',
          'loginKey',
        ]) {
          expect(content, isNot(contains(secret)));
        }
      }
    });

    test('goes through WebDAV the same way', () async {
      final source = buildContainer();
      await pair(source, {_ssh: _sshSecret, _direct: _directSecret});
      List<int>? remote;
      await source.read(backupActionProvider.notifier).backup((
        archivePath,
      ) async {
        remote = File(archivePath).readAsBytesSync();
        return true;
      }, pairingsPassword: BackupPassword(_password));
      await wipe();
      final target = buildContainer();

      final report = await target.read(backupActionProvider.notifier).restore(
        RestoreOption.all,
        (downloadPath) async {
          File(downloadPath).writeAsBytesSync(remote!);
          return downloadPath;
        },
        unlockPairings: withPassword,
      );

      expect(report!.working, [_ssh, _direct]);
      expect(store.secrets, {_ssh.id: _sshSecret, _direct.id: _directSecret});
      expect(
        home.listSync().map((entity) => basename(entity.path)),
        isNot(contains(startsWith('backup'))),
      );
    });

    test('restoring profiles only leaves the servers alone', () async {
      final archive = await backup(password: _password);
      await wipe();
      final target = buildContainer();

      final report = await target
          .read(backupActionProvider.notifier)
          .restore(
            RestoreOption.onlyProfiles,
            (_) async => archive,
            unlockPairings: neverAsked,
          );

      expect(report!.added, 0);
      expect(await serversOf(target), isEmpty);
      expect(store.secrets, isEmpty);
    });

    test('restoring servers only leaves profiles and settings alone', () async {
      await testDatabase.profilesDao.putAll([
        _profile(1, 'Backed up').toCompanion(0),
      ]);
      final archive = await backup(password: _password);
      await wipe();
      await testDatabase.delete(testDatabase.profiles).go();
      await testDatabase.profilesDao.putAll([
        _profile(2, 'Mine').toCompanion(0),
      ]);
      final target = buildContainer();
      target
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(openLogs: true));

      final report = await target
          .read(backupActionProvider.notifier)
          .restore(
            RestoreOption.onlyServers,
            (_) async => archive,
            unlockPairings: withPassword,
          );

      expect(report!.added, 2);
      expect(report.working, [_ssh, _direct]);
      expect(await serversOf(target), [_ssh, _direct]);
      expect(store.secrets, {_ssh.id: _sshSecret, _direct.id: _directSecret});
      expect(
        (await testDatabase.profilesDao.query().get()).map((p) => p.label),
        ['Mine'],
      );
      expect(target.read(appSettingProvider).openLogs, isTrue);
    });

    test('restoring servers only from a backup without any says so', () async {
      final archive = await backup(password: _password, servers: {});
      await wipe();
      final target = buildContainer();

      await expectLater(
        target
            .read(backupActionProvider.notifier)
            .restore(
              RestoreOption.onlyServers,
              (_) async => archive,
              unlockPairings: neverAsked,
            ),
        throwsA(
          isA<MessageException>().having(
            (e) => e.message,
            'message',
            currentAppLocalizations.restoreNoServers,
          ),
        ),
      );
      expect(await serversOf(target), isEmpty);
    });

    test('a computer without a secret store skips the servers', () async {
      final archive = await backup(password: _password);
      await wipe();
      final target = buildContainer(
        overrides: [secretStoreProvider.overrideWithValue(null)],
      );

      final report = await target
          .read(backupActionProvider.notifier)
          .restore(
            RestoreOption.all,
            (_) async => archive,
            unlockPairings: neverAsked,
          );

      expect(report!.added, 0);
      expect(await serversOf(target), isEmpty);
    });
  });

  group('an unencrypted backup', () {
    test('restores servers in their groups that then need pairing '
        'again', () async {
      final archive = await backup();
      await wipe();
      final target = buildContainer();

      final report = await target
          .read(backupActionProvider.notifier)
          .restore(
            RestoreOption.all,
            (_) async => archive,
            unlockPairings: neverAsked,
          );

      expect(await serversOf(target), [_ssh, _direct]);
      expect((await serversOf(target)).first.group, _families);
      expect(store.secrets, isEmpty);
      expect(report!.needsPairing.map((item) => item.issue), [
        PanelPairingIssue.missing,
        PanelPairingIssue.missing,
      ]);
    });

    test('clears what an earlier pairing left under the ids it adds', () async {
      final archive = await backup();
      await mockPreferences({'version': 1});
      final target = buildContainer();

      final report = await target
          .read(backupActionProvider.notifier)
          .restore(
            RestoreOption.all,
            (_) async => archive,
            unlockPairings: neverAsked,
          );

      expect(await serversOf(target), [_ssh, _direct]);
      expect(store.secrets, isEmpty);
      expect(report!.needsPairing.map((item) => item.issue), [
        PanelPairingIssue.missing,
        PanelPairingIssue.missing,
      ]);
      expect(panels.apis, isEmpty);
    });

    test('is left without server documents when nothing is paired', () async {
      final archive = await backup(servers: const {});
      final names = ZipDecoder()
          .decodeBytes(File(archive).readAsBytesSync())
          .files
          .map((file) => file.name);

      expect(names, isNot(contains(panelServersEntryName)));
      expect(names, isNot(contains(panelPairingsEntryName)));
    });
  });

  group('merging into this computer', () {
    PanelBackupContents contentsOf(List<PanelServer> servers) =>
        PanelBackupContents(servers: servers);

    List<Override> answering(
      Exception? Function(PanelServer server, PanelSecrets secrets) failure,
    ) => [
      secretStoreProvider.overrideWithValue(store),
      panelApiFactoryProvider.overrideWithValue(
        (server, secrets) => switch (failure(server, secrets)) {
          final failure? => _FailingApi(failure),
          null => panels.create(server, secrets),
        },
      ),
    ];

    List<PanelBackupEntry> entriesOf(Map<PanelServer, String> secrets) => [
      for (final MapEntry(key: server, value: secret) in secrets.entries)
        PanelBackupEntry(server: server, secret: secret),
    ];

    test('leaves the servers it already has as they are', () async {
      final container = buildContainer();
      final mine = _ssh.copyWith(id: 'local1', name: 'Mine', group: 'Home');
      final localSecret = PanelSecrets(
        token: _otherToken,
        privateKey: fakeSshPrivateKey,
      ).encode();
      await pair(container, {mine: localSecret, _direct: localSecret});
      final third = _sshAt('1700000000000002abcdefgh', '198.51.100.9');

      final report = await container
          .read(panelBackupProvider.notifier)
          .restore(
            contentsOf([_ssh, _direct, third]),
            entriesOf({
              _ssh: _sshSecret,
              _direct: _directSecret,
              third: _sshSecret,
            }),
          );

      expect(report.kept, 2);
      expect(report.replaced, 0);
      expect(report.working, [third]);
      expect(report.needsPairing, isEmpty);
      expect(await serversOf(container), [mine, _direct, third]);
      expect(store.secrets, {
        'local1': localSecret,
        _direct.id: localSecret,
        third.id: _sshSecret,
      });
    });

    test('swaps a turned-away pairing only for one the panel takes', () async {
      final container = buildContainer(
        overrides: answering(
          (_, secrets) => secrets.token == _otherToken
              ? const PanelException(status: 401)
              : null,
        ),
      );
      final mine = _ssh.copyWith(id: 'local1', name: 'Mine');
      final repinned = _sshAt(
        'local2',
        '198.51.100.9',
      ).copyWith(sshHostKey: fakeEd25519Key().publicKeyAuthorized);
      final revoked = PanelSecrets(
        token: _otherToken,
        privateKey: fakeSshPrivateKey,
      ).encode();
      final revokedDirect = const PanelSecrets(token: _otherToken).encode();
      final unpinned = PanelSecrets(
        token: fakePanelToken,
        privateKey: fakeSshOtherPrivateKey,
      ).encode();
      await pair(container, {
        mine: revoked,
        _direct: revokedDirect,
        repinned: unpinned,
      });
      panels.failures[_direct.name] = const PanelException(status: 401);
      final sealedPin = repinned.copyWith(sshHostKey: fakeSshHostKey);

      final report = await container
          .read(panelBackupProvider.notifier)
          .restore(
            contentsOf([_ssh, _direct, sealedPin]),
            entriesOf({
              _ssh: _sshSecret,
              _direct: _directSecret,
              sealedPin: _sshSecret,
            }),
          );

      expect(report.replaced, 1);
      expect(report.kept, 2);
      expect(report.working, [mine]);
      expect(report.needsPairing, [
        (server: _direct, issue: PanelPairingIssue.rejected),
        (server: repinned, issue: PanelPairingIssue.hostKeyChanged),
      ]);
      expect(await serversOf(container), [mine, _direct, repinned]);
      expect(store.secrets, {
        mine.id: _sshSecret,
        _direct.id: revokedDirect,
        repinned.id: unpinned,
      });
      expect(panels.apis.where((api) => api.server == repinned), hasLength(1));
    });

    test('fills in the secrets the servers here have lost', () async {
      final container = buildContainer();
      final mine = _ssh.copyWith(id: 'local1', name: 'Mine');
      await pair(container, {mine: null, _direct: '{broken'});

      final report = await container
          .read(panelBackupProvider.notifier)
          .restore(
            contentsOf([_ssh, _direct]),
            entriesOf({_ssh: _sshSecret, _direct: _directSecret}),
          );

      expect(report.refilled, 2);
      expect(report.kept, 0);
      expect(report.working, [mine, _direct]);
      expect(await serversOf(container), [mine, _direct]);
      expect(store.secrets, {'local1': _sshSecret, _direct.id: _directSecret});
    });

    test('keeps a server here that the backup puts elsewhere', () async {
      final container = buildContainer();
      await pair(container, {_ssh: null});
      final moved = _sshAt(_ssh.id, '198.51.100.9');

      final report = await container
          .read(panelBackupProvider.notifier)
          .restore(contentsOf([moved]), entriesOf({moved: _sshSecret}));

      expect(report.kept, 1);
      expect(report.refilled, 0);
      expect(report.working, isEmpty);
      expect(await serversOf(container), [_ssh]);
      expect(store.secrets, isEmpty);
    });

    test('never pairs an added server with a leftover secret', () async {
      final container = buildContainer();
      store.secrets[_direct.id] = _directSecret;
      final listed = _direct.copyWith(url: 'https://elsewhere.example.net');

      final report = await container
          .read(panelBackupProvider.notifier)
          .restore(contentsOf([listed]), const []);

      expect(await serversOf(container), [listed]);
      expect(store.secrets, isEmpty);
      expect(report.needsPairing, [
        (server: listed, issue: PanelPairingIssue.missing),
      ]);
      expect(panels.apis, isEmpty);
    });

    test('moves a server to a fresh id when its leftover stays', () async {
      final stuck = _StuckStore()..secrets[_direct.id] = _directSecret;
      final container = buildContainer(overrides: panels.overrides(stuck));

      final report = await container
          .read(panelBackupProvider.notifier)
          .restore(contentsOf([_direct]), const []);

      final added = (await serversOf(container)).single;
      expect(added.id, isNot(_direct.id));
      expect(added.copyWith(id: _direct.id), _direct);
      expect(stuck.secrets, {_direct.id: _directSecret});
      expect(report.needsPairing, [
        (server: added, issue: PanelPairingIssue.missing),
      ]);
      expect(panels.apis, isEmpty);
    });

    test('replaces a stale secret under a new server id', () async {
      final container = buildContainer();
      store.secrets[_ssh.id] = 'stale';

      await container
          .read(panelBackupProvider.notifier)
          .restore(contentsOf([_ssh]), entriesOf({_ssh: _sshSecret}));

      expect(store.secrets, {_ssh.id: _sshSecret});
    });

    test('gives a taken or unusable id a fresh one', () async {
      final container = buildContainer();
      final twin = _sshAt(_ssh.id, '198.51.100.9');
      final odd = _sshAt('../odd', '198.51.100.10');

      final report = await container
          .read(panelBackupProvider.notifier)
          .restore(
            contentsOf([_ssh, twin, odd]),
            entriesOf({_ssh: _sshSecret, odd: _sshSecret}),
          );

      final servers = await serversOf(container);
      expect(servers.map((server) => server.sshHost), [
        '203.0.113.7',
        '198.51.100.9',
        '198.51.100.10',
      ]);
      expect(servers.map((server) => server.id).toSet(), hasLength(3));
      expect(servers.first.id, _ssh.id);
      expect(servers[2].id, matches(RegExp(r'^\d+[a-z]{8}$')));
      expect(store.secrets.keys, unorderedEquals([_ssh.id, servers[2].id]));
      expect(report.working, [servers.first, servers[2]]);
      expect(report.needsPairing.single.server, servers[1]);
    });

    test('leaves a record this version cannot read, and its secret, to '
        'the id it holds', () async {
      final hidden = {..._ssh.toJson(), 'transport': 'quic'};
      await mockPreferences({
        'version': 1,
        panelServersKey: json.encode([hidden]),
      });
      store.secrets[_ssh.id] = _otherToken;
      final container = buildContainer();

      await container
          .read(panelBackupProvider.notifier)
          .restore(contentsOf([_ssh, _direct]), entriesOf({_ssh: _sshSecret}));

      final servers = await serversOf(container);
      expect(servers.map((server) => server.name), ['Tokyo', 'Home']);
      expect(servers.first.id, isNot(_ssh.id));
      expect(servers.last.id, _direct.id);
      expect(store.secrets[_ssh.id], _otherToken);
      expect(store.secrets[servers.first.id], _sshSecret);
      final saved =
          json.decode(
                (await SharedPreferences.getInstance()).getString(
                  panelServersKey,
                )!,
              )
              as List<Object?>;
      expect(saved, hasLength(3));
      expect(saved.last, hidden);
      expect(
        saved.map((record) => (record! as Map)['id']).toSet(),
        hasLength(3),
      );
    });

    test('adds a server listed twice once', () async {
      final container = buildContainer();

      await container
          .read(panelBackupProvider.notifier)
          .restore(contentsOf([_ssh, _ssh.copyWith(id: 'again')]), const []);

      expect(await serversOf(container), [_ssh]);
    });

    test('takes the written secrets back when the list is not saved', () async {
      final refusing = await mockRefusingPreferences();
      final container = buildContainer();
      final mine = _sshAt('local1', '198.51.100.9');
      await pair(container, {mine: null});
      store.secrets
        ..[_ssh.id] = 'stale'
        ..[_direct.id] = _directSecret;
      refusing.refuse = true;

      final report = await container
          .read(panelBackupProvider.notifier)
          .restore(
            contentsOf([_ssh, _direct, mine]),
            entriesOf({_ssh: _sshSecret, mine: _sshSecret}),
          );

      expect(report.notices, {PanelRestoreNotice.saveFailed});
      expect(report.added, 0);
      expect(report.refilled, 0);
      expect(report.kept, 1);
      expect(store.secrets, {_ssh.id: 'stale', _direct.id: _directSecret});
      expect(await serversOf(container), [mine]);
    });

    test('sorts what fails into pairing problems and the rest', () async {
      final container = buildContainer();
      final bare = _sshAt('1700000000000002abcdefgh', '198.51.100.9');
      final down = _sshAt('1700000000000003abcdefgh', '198.51.100.10');
      final repinned = _direct.copyWith(
        id: '1700000000000004abcdefgh',
        name: 'Office',
        url: 'https://other.example.com',
        fingerprint: 'ab' * 32,
      );
      panels.failures
        ..[_ssh.name] = const PanelSshException(PanelSshIssue.authFailed)
        ..[_direct.name] = const PanelException(status: 401)
        ..[down.name] = const SocketException('refused');

      final report = await container
          .read(panelBackupProvider.notifier)
          .restore(
            contentsOf([_ssh, _direct, bare, down, repinned]),
            entriesOf({
              _ssh: _sshSecret,
              _direct: _directSecret,
              down: _sshSecret,
              repinned: _directSecret,
            }),
          );

      expect(report.needsPairing, [
        (server: _ssh, issue: PanelPairingIssue.rejected),
        (server: _direct, issue: PanelPairingIssue.rejected),
        (server: bare, issue: PanelPairingIssue.missing),
        (server: repinned, issue: PanelPairingIssue.hostKeyChanged),
      ]);
      expect(report.unreachable, [down]);
      expect(report.working, isEmpty);
    });

    test('checks once more a server it could not reach', () async {
      var refusals = 1;
      const delay = Duration(milliseconds: 200);
      final container = buildContainer(
        retryDelay: delay,
        overrides: answering(
          (server, _) => server.name == _ssh.name && refusals-- > 0
              ? const SocketException('refused')
              : null,
        ),
      );
      final down = _sshAt('1700000000000003abcdefgh', '198.51.100.10');
      panels.failures[down.name] = const SocketException('refused');
      final clock = Stopwatch()..start();

      final report = await container
          .read(panelBackupProvider.notifier)
          .restore(
            contentsOf([_ssh, down]),
            entriesOf({_ssh: _sshSecret, down: _sshSecret}),
          );

      expect(clock.elapsed, greaterThanOrEqualTo(delay));
      expect(report.working, [_ssh]);
      expect(report.unreachable, [down]);
      expect(panels.apis.where((api) => api.server == down), hasLength(2));
    });

    test('a store that takes no secret leaves servers to pair', () async {
      final container = buildContainer();
      final mine = _sshAt('local1', '198.51.100.9');
      await pair(container, {mine: null});
      store.failWrites = true;

      final report = await container
          .read(panelBackupProvider.notifier)
          .restore(
            contentsOf([mine, _direct]),
            entriesOf({mine: _sshSecret, _direct: _directSecret}),
          );

      expect(report.added, 1);
      expect(report.refilled, 0);
      expect(report.kept, 1);
      expect(report.working, isEmpty);
      expect(report.needsPairing, [
        (server: _direct, issue: PanelPairingIssue.missing),
        (server: mine, issue: PanelPairingIssue.missing),
      ]);
      expect(await serversOf(container), [mine, _direct]);
      expect(store.secrets, isEmpty);
    });

    test('puts back the rest when one secret cannot be put back', () async {
      final refusing = await mockRefusingPreferences();
      final stuck = _StuckStore('local1');
      final container = buildContainer(overrides: panels.overrides(stuck));
      final mine = _sshAt('local1', '198.51.100.9');
      await container.read(panelServersProvider.notifier).addAll([mine]);
      stuck.secrets[_ssh.id] = 'stale';
      refusing.refuse = true;

      final report = await container
          .read(panelBackupProvider.notifier)
          .restore(
            contentsOf([mine, _ssh, _direct]),
            entriesOf({
              mine: _sshSecret,
              _ssh: _sshSecret,
              _direct: _directSecret,
            }),
          );

      expect(report.notices, {PanelRestoreNotice.saveFailed});
      expect(stuck.secrets, {mine.id: _sshSecret, _ssh.id: 'stale'});
      expect(await serversOf(container), [mine]);
    });

    test('checks at most four servers at a time', () async {
      final gate = _Gate();
      final container = buildContainer(
        overrides: [
          secretStoreProvider.overrideWithValue(store),
          panelApiFactoryProvider.overrideWithValue(
            (server, secrets) => _CountingApi(gate),
          ),
        ],
      );
      final servers = [
        for (var i = 0; i < 9; i++)
          _sshAt('17000000000000${10 + i}abcdefgh', '198.51.100.${10 + i}'),
      ];

      final report = await container
          .read(panelBackupProvider.notifier)
          .restore(
            contentsOf(servers),
            entriesOf({for (final server in servers) server: _sshSecret}),
          );

      expect(report.working, servers);
      expect(gate.peak, 4);
    });
  });
}
