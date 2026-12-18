import 'dart:async';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:dio/dio.dart' show HttpClientAdapter;
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/login_key.dart';
import 'package:fl_clash/common/pairing_inbox.dart';
import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/common/secret_store.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/providers/panel_sign_in.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generated/panel.g.dart';

Duration? _noRetry(int retryCount, Object error) => null;

typedef PanelApiFactory =
    PanelApi Function(PanelServer server, PanelSecrets secrets);

typedef PanelInboxResult = ({PanelServer server, int importedLinks});

String? _subscriptionToken(String url) {
  final segments = Uri.tryParse(url.trim())?.pathSegments ?? const <String>[];
  final at = segments.lastIndexOf('sub');
  return at < 0 || at + 1 >= segments.length || segments[at + 1].isEmpty
      ? null
      : segments[at + 1];
}

@Riverpod(keepAlive: true)
SecretStore? secretStore(Ref ref) => platformSecretStore();

@Riverpod(keepAlive: true)
Directory? pairingInboxDir(Ref ref) => defaultPairingInboxDir();

@Riverpod(keepAlive: true)
LoginKeys? loginKeys(Ref ref) => platformLoginKeys();

PanelKeyLogin? _keyLoginFor(
  LoginKeys? keys,
  PanelServer server,
  PanelSecrets secrets,
) {
  final loginKey = secrets.loginKey;
  if (keys == null || loginKey == null) {
    return null;
  }
  return DevicePanelKeyLogin(
    keys: keys,
    loginKey: loginKey,
    hardwareKey: secrets.hardwareKey,
    reason: () => currentAppLocalizations.panelSignInTouchIdReason(server.name),
  );
}

/// [adapter] stands in for the network in tests.
PanelApi panelApiOf(
  PanelServer server,
  PanelSecrets secrets,
  LoginKeys? keys, {
  HttpClientAdapter? adapter,
}) {
  final keyLogin = _keyLoginFor(keys, server, secrets);
  return server.isSsh
      ? PanelApi.ssh(
          host: server.sshHost,
          port: server.sshPort,
          user: server.sshUser,
          hostKey: server.sshHostKey,
          privateKey: secrets.privateKey,
          panelAddress: server.panelAddress,
          token: secrets.token,
          keyLogin: keyLogin,
          findProxy: request.proxyFor,
          adapter: adapter,
        )
      : PanelApi(
          url: server.url,
          token: secrets.token,
          keyLogin: keyLogin,
          fingerprint: server.fingerprint,
          findProxy: request.proxyFor,
          adapter: adapter,
        );
}

@Riverpod(keepAlive: true)
PanelApiFactory panelApiFactory(Ref ref) =>
    (server, secrets) =>
        panelApiOf(server, secrets, ref.read(loginKeysProvider));

@Riverpod(keepAlive: true)
class PanelServers extends _$PanelServers with AutoDisposeNotifierMixin {
  Future<void> _last = Future.value();

  @override
  List<PanelServer> build() {
    _last = _restore();
    return const [];
  }

  Future<void> _restore() async {
    final saved = await preferences.getPanelServers();
    if (ref.mounted) value = saved;
  }

  Future<List<PanelServer>> ensureLoaded() async {
    await _last;
    return state;
  }

  /// Changes the list only once it is saved, and throws when it is not.
  Future<void> put(PanelServer server) => _change((servers) {
    final index = servers.indexWhere((item) => item.id == server.id);
    return index == -1
        ? [...servers, server]
        : (List.of(servers)..[index] = server);
  });

  /// Lists [paired] in place of the record with its id, or adds it. What only
  /// this device keeps about a server, its group and its visitors' profiles,
  /// comes from the record listed when the change is saved: a pairing waits on
  /// the panel, and a change made meanwhile must stand.
  Future<void> putPaired(PanelServer paired) => _change((servers) {
    final index = servers.indexWhere((item) => item.id == paired.id);
    if (index == -1) {
      return [...servers, paired];
    }
    final listed = servers[index];
    return List.of(servers)
      ..[index] = paired.copyWith(
        group: listed.group,
        visitorProfiles: listed.visitorProfiles,
      );
  });

  /// Changes the record listed with [id] when the change is saved, so nothing
  /// changed while the caller waited is lost. A server since removed stays so.
  Future<void> updateServer(
    String id,
    PanelServer Function(PanelServer server) change,
  ) => _change(
    (servers) => [
      for (final server in servers) server.id == id ? change(server) : server,
    ],
  );

  Future<void> addAll(List<PanelServer> added) =>
      _change((servers) => [...servers, ...added]);

  Future<void> remove(String id) => _change(
    (servers) => [
      for (final server in servers)
        if (server.id != id) server,
    ],
  );

  /// [group] "" takes the server out of its group.
  Future<void> setGroup(String id, String group) =>
      updateServer(id, (server) => server.copyWith(group: group));

  Future<void> _change(
    List<PanelServer> Function(List<PanelServer> servers) change,
  ) {
    final done = _last.then((_) async {
      final servers = change(state);
      if (!await preferences.savePanelServers(servers)) {
        throw const PanelListSaveException();
      }
      if (ref.mounted) value = servers;
    });
    _last = done.catchError((Object _) {});
    return done;
  }
}

@Riverpod(keepAlive: true)
PanelServer? panelServer(Ref ref, String id) => ref.watch(
  panelServersProvider.select(
    (servers) => servers.firstWhereOrNull((server) => server.id == id),
  ),
);

@Riverpod(keepAlive: true, retry: _noRetry)
Future<PanelApi> panelApi(Ref ref, String id) async {
  final endpoint = ref.watch(
    panelServerProvider(id).select(
      (server) => server == null
          ? null
          : (
              transport: server.transport,
              url: server.url,
              fingerprint: server.fingerprint,
              sshHost: server.sshHost,
              sshPort: server.sshPort,
              sshUser: server.sshUser,
              sshHostKey: server.sshHostKey,
              panelAddress: server.panelAddress,
            ),
    ),
  );
  final store = ref.watch(secretStoreProvider);
  final server = endpoint == null ? null : ref.read(panelServerProvider(id));
  if (server == null || store == null) {
    throw const PanelTokenMissingException();
  }
  final create = ref.watch(panelApiFactoryProvider);
  var secrets = PanelSecrets.decode(await store.read(id));
  if (secrets != null && secrets.exchangePending) {
    final settled = await settlePanelExchange(store, create, server);
    secrets = settled.secrets;
    if (settled.saved) {
      ref.invalidate(panelSignInProvider(id));
    }
  }
  if (secrets == null ||
      (server.isSsh && secrets.privateKey.isEmpty) ||
      (secrets.token.isEmpty && ref.read(loginKeysProvider) == null)) {
    throw const PanelTokenMissingException();
  }
  final api = create(server, secrets);
  ref.onDispose(api.close);
  return api;
}

@Riverpod(retry: _noRetry)
Future<PanelOverview> panelOverview(Ref ref, String id) async {
  final api = await ref.watch(panelApiProvider(id).future);
  final [status, engine] = await Future.wait<Object>([
    api.status(),
    api.engine(),
  ]);
  return (
    status: status as PanelStatus,
    engine: engine as PanelEngine,
    answeredAt: DateTime.now(),
  );
}

@Riverpod(retry: _noRetry)
Future<PanelLineList> panelLineList(Ref ref, String id) async {
  final api = await ref.watch(panelApiProvider(id).future);
  return api.lineList();
}

/// Reloads with [panelLineListProvider], the one to invalidate.
@Riverpod(retry: _noRetry)
Future<List<PanelLine>> panelLines(Ref ref, String id) async =>
    (await ref.watch(panelLineListProvider(id).future)).lines;

@Riverpod(retry: _noRetry)
Future<List<PanelVisitor>> panelVisitors(Ref ref, String id) async {
  final api = await ref.watch(panelApiProvider(id).future);
  return api.visitors();
}

/// Asked whether to trust a certificate the system does not, by its SHA-256.
typedef PanelCertificatePrompt = Future<bool> Function(String fingerprint);

/// Asked whether pairing may pin [fingerprint] in place of the certificate an
/// added [server] is trusted by, before the token goes to it.
typedef PanelCertificateReplacePrompt =
    Future<bool> Function(PanelServer server, String fingerprint);

Future<bool> _keepCertificate(PanelServer _, String _) async => false;

const panelDeployerVisitorName = 'Myntra';

@Riverpod(keepAlive: true)
class PanelActions extends _$PanelActions {
  @override
  void build() {}

  SecretStore get _store =>
      ref.read(secretStoreProvider) ??
      (throw const SecretStoreException('unavailable', 0));

  /// Null when the user declined the panel's certificate, or declined to
  /// replace the one a server already added at this address is trusted by,
  /// since a link can name any certificate. Typed in, a pairing names none
  /// and keeps that server's pin. The token goes only to a certificate the
  /// user agreed to, and is stored only once the panel has answered with it.
  Future<PanelServer?> pair(
    PanelPairing pairing, {
    required PanelCertificatePrompt trustCertificate,
    PanelCertificateReplacePrompt replaceCertificate = _keepCertificate,
  }) async {
    final store = _store;
    final servers = await ref
        .read(panelServersProvider.notifier)
        .ensureLoaded();
    final existing = servers.firstWhereOrNull(
      (server) => !server.isSsh && server.url == pairing.url,
    );
    final named = pairing.fingerprint.isNotEmpty;
    var server = PanelServer(
      id: existing?.id ?? uniqueId,
      name: pairing.name,
      url: pairing.url,
      fingerprint: named ? pairing.fingerprint : existing?.fingerprint ?? '',
    );
    if (existing != null &&
        existing.fingerprint != server.fingerprint &&
        !await replaceCertificate(existing, server.fingerprint)) {
      return null;
    }
    final secrets = PanelSecrets(token: pairing.token);
    try {
      await _probe(server, secrets);
    } on PanelCertificateException catch (e) {
      if (e.presented.isEmpty || (e.changed && named)) rethrow;
      final trusted = existing == null
          ? await trustCertificate(e.presented)
          : await replaceCertificate(existing, e.presented);
      if (!trusted) return null;
      server = server.copyWith(fingerprint: e.presented);
      await _probe(server, secrets);
    }
    final previous = existing == null ? null : await store.read(server.id);
    await store.write(server.id, secrets.encode());
    try {
      await ref.read(panelServersProvider.notifier).putPaired(server);
    } catch (_) {
      await _restoreSecret(store, server.id, previous);
      rethrow;
    }
    ref
      ..invalidate(panelApiProvider(server.id))
      ..invalidate(panelSignInProvider(server.id));
    return _listed(server);
  }

  PanelServer _listed(PanelServer server) =>
      ref.read(panelServerProvider(server.id)) ?? server;

  /// Pairs or updates an SSH-tunneled server from a validated inbox request,
  /// rolling back stored credentials and server metadata if node import fails.
  Future<PanelInboxResult> pairFromInbox(PairingRequest request) async {
    final store = _store;
    final servers = await ref
        .read(panelServersProvider.notifier)
        .ensureLoaded();
    final hostLower = request.sshHost.toLowerCase();
    final existing = servers.firstWhereOrNull(
      (server) =>
          server.isSsh &&
          server.sshHost.toLowerCase() == hostLower &&
          server.sshPort == request.sshPort,
    );
    final server = PanelServer(
      id: existing?.id ?? uniqueId,
      name: existing != null && request.namedAfterHost
          ? existing.name
          : request.name,
      transport: PanelTransport.ssh,
      sshHost: request.sshHost,
      sshPort: request.sshPort,
      sshUser: request.sshUser,
      sshHostKey: request.sshHostKey,
      panelAddress: request.panelAddress,
    );
    final secrets = PanelSecrets(
      token: request.panelToken,
      privateKey: request.sshPrivateKey,
    );
    await _probe(server, secrets);
    final previousSecret = existing == null
        ? null
        : await store.read(server.id);
    try {
      await store.write(server.id, secrets.encode());
    } on Exception {
      throw const PairingInboxException(
        PairingErrorCode.store,
        'Could not save credentials to system secret store',
      );
    }
    try {
      await ref.read(panelServersProvider.notifier).putPaired(server);
    } catch (_) {
      await _restoreSecret(store, server.id, previousSecret);
      throw const PairingInboxException(
        PairingErrorCode.store,
        'Could not save server list',
      );
    }
    var importedLinks = 0;
    if (request.links.isNotEmpty) {
      try {
        importedLinks = await ref
            .read(profilesActionProvider.notifier)
            .importShareLinks(request.links);
      } catch (error) {
        await _rollbackServer(store, server.id, existing, previousSecret);
        throw const PairingInboxException(
          PairingErrorCode.import,
          'Could not import server links',
        );
      }
    }
    ref
      ..invalidate(panelApiProvider(server.id))
      ..invalidate(panelSignInProvider(server.id))
      ..invalidate(panelOverviewProvider(server.id))
      ..invalidate(panelLineListProvider(server.id))
      ..invalidate(panelVisitorsProvider(server.id));
    return (server: _listed(server), importedLinks: importedLinks);
  }

  Future<void> _rollbackServer(
    SecretStore store,
    String id,
    PanelServer? existing,
    String? previousSecret,
  ) async {
    await _restoreSecret(store, id, previousSecret);
    try {
      if (existing == null) {
        await ref.read(panelServersProvider.notifier).remove(id);
      } else {
        await ref.read(panelServersProvider.notifier).putPaired(existing);
      }
    } catch (e) {
      commonPrint.log(
        'panel list rollback failed: $e',
        logLevel: LogLevel.warning,
      );
    }
  }

  Future<void> _restoreSecret(
    SecretStore store,
    String id,
    String? previous,
  ) async {
    try {
      if (previous == null) {
        await store.delete(id);
      } else {
        await store.write(id, previous);
      }
    } on Exception catch (e) {
      commonPrint.log(
        'panel secret rollback failed: $e',
        logLevel: LogLevel.warning,
      );
    }
    ref.invalidate(panelSignInProvider(id));
  }

  Future<void> _probe(PanelServer server, PanelSecrets secrets) async {
    final api = ref.read(panelApiFactoryProvider)(server, secrets);
    try {
      await api.status();
    } finally {
      api.close();
    }
  }

  Future<void> remove(PanelServer server) async {
    await _store.delete(server.id);
    await ref.read(panelServersProvider.notifier).remove(server.id);
    ref.invalidate(panelApiProvider(server.id));
    try {
      await preferences.clearPanelLineRegion(server.id);
      await preferences.clearPanelClock(server.id);
      await preferences.clearPanelWindowLayout(server.id);
    } catch (e) {
      commonPrint.log(
        'panel preference cleanup failed: $e',
        logLevel: LogLevel.warning,
      );
    }
  }

  Future<PanelApi> _api(String id) => ref.read(panelApiProvider(id).future);

  Future<Uri> openInBrowser(PanelServer server) async {
    if (!server.isSsh) {
      return Uri.parse(server.url);
    }
    return (await _api(server.id)).openBrowserUrl();
  }

  Future<void> restartEngine(String id) async {
    try {
      await (await _api(id)).restartEngine();
    } finally {
      ref
        ..invalidate(panelOverviewProvider(id))
        ..invalidate(panelEngineLogsProvider(id));
    }
  }

  Future<void> setVisitorEnabled(String id, int visitorId, bool enabled) async {
    try {
      await (await _api(id)).setVisitorEnabled(visitorId, enabled);
    } finally {
      ref.invalidate(panelVisitorsProvider(id));
      ref.invalidate(panelOverviewProvider(id));
    }
  }

  /// False when this device already has the visitor's subscription.
  Future<bool> importVisitor(PanelServer server, PanelVisitor visitor) async {
    final api = await _api(server.id);
    if (!server.isSsh) {
      final url = await api.subscriptionUrl(visitor.id);
      if (ref.read(profilesProvider).any((profile) => profile.url == url)) {
        return false;
      }
      await ref
          .read(profilesActionProvider.notifier)
          .addProfileFromLink(
            url,
            label: '${server.name} · ${visitor.name}',
            navigate: false,
          );
      return true;
    }
    var baseUrl = '';
    try {
      baseUrl = (await api.settings()).subscriptionBaseUrl;
    } on PanelException {
      baseUrl = '';
    }
    final rawShare = await api.rawShareSubscriptionUrl(visitor.id);
    if (isPublicBaseUrl(baseUrl)) {
      final publicUrl = panelPublicSubscriptionUrl(baseUrl, rawShare);
      if (publicUrl != null) {
        if (ref
            .read(profilesProvider)
            .any((profile) => profile.url == publicUrl)) {
          return false;
        }
        await ref
            .read(profilesActionProvider.notifier)
            .addProfileFromLink(
              publicUrl,
              label: '${server.name} · ${visitor.name}',
              navigate: false,
            );
        return true;
      }
    }
    final latest = ref.read(panelServerProvider(server.id)) ?? server;
    final existingId = latest.visitorProfiles[visitor.id];
    if (existingId != null &&
        ref.read(profilesProvider).getProfile(existingId) != null) {
      return false;
    }
    final saved = await _fetchAndSaveLocalSubscription(
      api,
      server: latest,
      visitorId: visitor.id,
      visitorName: visitor.name,
      rawShare: rawShare,
    );
    await ref
        .read(panelServersProvider.notifier)
        .updateServer(
          server.id,
          (listed) => listed.copyWith(
            visitorProfiles: {...listed.visitorProfiles, visitor.id: saved.id},
          ),
        );
    return true;
  }

  /// False when Home already has [line].
  Future<bool> useLineHere(PanelServer server, PanelLine line) async {
    final appLocalizations = currentAppLocalizations;
    if (line.isForward) {
      throw MessageException(appLocalizations.panelLineHereNoLink(line.name));
    }
    final api = await _api(server.id);
    final visitor = (await api.visitors()).firstWhereOrNull(
      (visitor) => visitor.name == panelDeployerVisitorName,
    );
    if (visitor == null) {
      throw MessageException(appLocalizations.panelLineHereNoVisitor);
    }
    if (visitor.lineIds case final lineIds? when !lineIds.contains(line.id)) {
      throw MessageException(
        appLocalizations.panelLineHereNotAllowed(line.name),
      );
    }
    final link = (await api.share(visitor.id)).links.firstWhereOrNull(
      (link) => link.lineId == line.id && link.uri.isShareLink,
    );
    if (link == null) {
      throw MessageException(appLocalizations.panelLineHereNoLink(line.name));
    }
    return await ref.read(profilesActionProvider.notifier).importShareLinks([
          link.uri,
        ]) >
        0;
  }

  Future<void> refreshVisitorSubscription(
    PanelServer server,
    PanelVisitor visitor,
  ) async {
    final api = await _api(server.id);
    final rawShare = await api.rawShareSubscriptionUrl(visitor.id);
    final latest = ref.read(panelServerProvider(server.id)) ?? server;
    final existingId = latest.visitorProfiles[visitor.id];
    final saved = await _fetchAndSaveLocalSubscription(
      api,
      server: latest,
      visitorId: visitor.id,
      visitorName: visitor.name,
      rawShare: rawShare,
      existingId: existingId,
    );
    if (existingId != saved.id) {
      await ref
          .read(panelServersProvider.notifier)
          .updateServer(
            server.id,
            (listed) => listed.copyWith(
              visitorProfiles: {
                ...listed.visitorProfiles,
                visitor.id: saved.id,
              },
            ),
          );
    }
  }

  /// Skips, and forgets, the profiles of visitors the panel no longer has.
  Future<int> refreshLocalSubscriptions(PanelServer server) async {
    final latest = ref.read(panelServerProvider(server.id)) ?? server;
    final profiles = ref.read(profilesProvider);
    final entries = [
      for (final MapEntry(key: visitorId, value: profileId)
          in latest.visitorProfiles.entries)
        if (profiles.getProfile(profileId) case final profile?)
          (visitorId: visitorId, profile: profile),
    ];
    if (entries.isEmpty) {
      return 0;
    }
    final api = await _api(latest.id);
    var refreshed = 0;
    for (final entry in entries) {
      final String rawShare;
      try {
        rawShare = await api.rawShareSubscriptionUrl(entry.visitorId);
      } on PanelException catch (error) {
        if (error.status != 404 || error.isOutdated) {
          rethrow;
        }
        await forgetVisitor(latest.id, entry.visitorId);
        continue;
      }
      await _fetchAndSaveLocalSubscription(
        api,
        server: latest,
        visitorId: entry.visitorId,
        visitorName: entry.profile.realLabel,
        rawShare: rawShare,
        existingId: entry.profile.id,
      );
      refreshed++;
    }
    return refreshed;
  }

  Future<String> visitorShareUrl(String id, int visitorId) async =>
      (await _api(id)).rawShareSubscriptionUrl(visitorId);

  /// Includes URL profiles of [shareUrl]'s subscription in any format.
  List<Profile> visitorProfilesOnDevice(
    String id,
    int visitorId, {
    String? shareUrl,
  }) {
    final localId = ref
        .read(panelServerProvider(id))
        ?.visitorProfiles[visitorId];
    final token = shareUrl == null ? null : _subscriptionToken(shareUrl);
    return [
      for (final profile in ref.read(profilesProvider))
        if (profile.id == localId ||
            (token != null &&
                profile.type == ProfileType.url &&
                _subscriptionToken(profile.url) == token))
          profile,
    ];
  }

  Future<void> forgetVisitor(String id, int visitorId) async {
    final server = ref.read(panelServerProvider(id));
    if (server == null || !server.visitorProfiles.containsKey(visitorId)) {
      return;
    }
    await ref
        .read(panelServersProvider.notifier)
        .updateServer(
          id,
          (listed) => listed.copyWith(
            visitorProfiles: {...listed.visitorProfiles}..remove(visitorId),
          ),
        );
  }

  Future<int> _refreshLocalCopy(
    PanelServer server,
    PanelVisitor visitor,
  ) async {
    final latest = ref.read(panelServerProvider(server.id)) ?? server;
    final localId = latest.isSsh ? latest.visitorProfiles[visitor.id] : null;
    if (localId == null ||
        ref.read(profilesProvider).getProfile(localId) == null) {
      return 0;
    }
    await refreshVisitorSubscription(latest, visitor);
    return 1;
  }

  /// Fetches again every profile this device has of [visitor] under its
  /// current subscription. How many it fetched.
  Future<int> refreshVisitorOnDevice(
    PanelServer server,
    PanelVisitor visitor,
  ) async {
    final refreshed = await _refreshLocalCopy(server, visitor);
    final subscribed = [
      for (final profile in ref.read(profilesProvider))
        if (profile.type == ProfileType.url &&
            _subscriptionToken(profile.url) != null)
          profile,
    ];
    if (subscribed.isEmpty) {
      return refreshed;
    }
    final token = _subscriptionToken(
      await visitorShareUrl(server.id, visitor.id),
    );
    final followers = [
      for (final profile in subscribed)
        if (_subscriptionToken(profile.url) == token) profile,
    ];
    for (final profile in followers) {
      await ref.read(profilesActionProvider.notifier).updateProfile(profile);
    }
    return refreshed + followers.length;
  }

  /// URL profiles of [previousShareUrl] take the new token; an SSH panel's
  /// local profile is fetched again. How many it moved.
  Future<int> followVisitorKeys(
    PanelServer server,
    PanelVisitor visitor, {
    String? previousShareUrl,
  }) async {
    final moved = await _refreshLocalCopy(server, visitor);
    final from = previousShareUrl == null
        ? null
        : _subscriptionToken(previousShareUrl);
    if (from == null) {
      return moved;
    }
    final to = _subscriptionToken(await visitorShareUrl(server.id, visitor.id));
    if (to == null || to == from) {
      return moved;
    }
    final followers = [
      for (final profile in ref.read(profilesProvider))
        if (profile.type == ProfileType.url &&
            _subscriptionToken(profile.url) == from)
          profile.copyWith(
            url: profile.url.replaceFirst('/sub/$from', '/sub/$to'),
          ),
    ];
    for (final profile in followers) {
      ref.read(profilesProvider.notifier).put(profile);
    }
    for (final profile in followers) {
      await ref.read(profilesActionProvider.notifier).updateProfile(profile);
    }
    return moved + followers.length;
  }

  Future<Profile> _fetchAndSaveLocalSubscription(
    PanelApi api, {
    required PanelServer server,
    required int visitorId,
    required String visitorName,
    required String rawShare,
    int? existingId,
  }) async {
    final path = panelSubscriptionPath(rawShare);
    if (path == null) {
      throw const PanelException.notPanel();
    }
    final payload = await api.fetchSubscription(path);
    return ref
        .read(profilesActionProvider.notifier)
        .saveLocalProfileBytes(
          payload.bytes,
          label: '${server.name} · $visitorName',
          existingId: existingId,
          subscriptionInfo: payload.subscriptionUserInfo == null
              ? null
              : SubscriptionInfo.formHString(payload.subscriptionUserInfo),
        );
  }
}
