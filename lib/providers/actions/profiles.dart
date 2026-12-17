part of '../action.dart';

@Riverpod(keepAlive: true)
class ProfilesAction extends _$ProfilesAction {
  CoreController get _core => ref.read(coreHandlerProvider);

  @override
  void build() {}

  void updateCurrentSelectedMap(String groupName, String proxyName) {
    final currentProfile = ref.read(currentProfileProvider);
    if (currentProfile != null &&
        currentProfile.selectedMap[groupName] != proxyName) {
      final selectedMap = Map<String, String>.from(currentProfile.selectedMap)
        ..[groupName] = proxyName;
      ref
          .read(profilesProvider.notifier)
          .put(currentProfile.copyWith(selectedMap: selectedMap));
    }
  }

  /// An empty [proxyName] forgets the group's pick.
  void setSelection(int profileId, String groupName, String proxyName) {
    final profile = ref.read(profilesProvider).getProfile(profileId);
    if (profile == null ||
        (profile.selectedMap[groupName] ?? '') == proxyName) {
      return;
    }
    final selectedMap = Map<String, String>.from(profile.selectedMap);
    if (proxyName.isEmpty) {
      selectedMap.remove(groupName);
    } else {
      selectedMap[groupName] = proxyName;
    }
    ref
        .read(profilesProvider.notifier)
        .put(profile.copyWith(selectedMap: selectedMap));
  }

  Future<void> deleteProfile(int id) async {
    await ref.read(profilesProvider.notifier).del(id);
    await clearEffect(id);
    final currentProfileId = ref.read(currentProfileIdProvider);
    if (currentProfileId == id) {
      final profiles = ref.read(profilesProvider);
      if (profiles.isNotEmpty) {
        final updateId = profiles.first.id;
        ref.read(currentProfileIdProvider.notifier).value = updateId;
      } else {
        ref.read(currentProfileIdProvider.notifier).value = null;
        unawaited(ref.read(setupActionProvider.notifier).setRunning(false));
      }
    }
  }

  Future<String?> validateConfigWithData(List<int> data) async {
    return _core.validateConfigWithData(data);
  }

  Future<void> autoUpdateProfiles() async {
    for (final id in [
      for (final profile in ref.read(profilesProvider)) profile.id,
    ]) {
      final profile = ref.read(profilesProvider).getProfile(id);
      if (profile == null || !profile.autoUpdate) continue;
      final isNotNeedUpdate = profile.lastUpdateDate
          ?.add(profile.autoUpdateDuration)
          .isBeforeNow;
      if (isNotNeedUpdate == false || profile.type != ProfileType.url) {
        continue;
      }
      try {
        await updateProfile(profile);
      } catch (e) {
        commonPrint.log(compactError(e), logLevel: LogLevel.warning);
      }
    }
  }

  void putProfile(Profile profile) {
    ref.read(profilesProvider.notifier).put(profile);
    if (ref.read(currentProfileIdProvider) != null) return;
    ref.read(currentProfileIdProvider.notifier).value = profile.id;
  }

  Future<List<Profile>> providerUsers(Profile profile) async {
    if (profile.type == ProfileType.custom) {
      return const [];
    }
    final users = await ref
        .read(clashProvidersActionProvider.notifier)
        .profilesReferencing(ProviderKind.proxy, profile.realLabel);
    return [
      for (final user in users)
        if (user.id != profile.id) user,
    ];
  }

  /// Where a profile's own group takes a name, the name stands for that group.
  Future<List<Profile>> proxyUsers(Set<String> names) async {
    final (ruleTargets, dialerTargets) = await (
      database.rulesDao.targetsNaming(names),
      database.proxyDialersDao.targetsNaming(names),
    ).wait;
    final users = <Profile>[];
    for (final profile in ref.read(profilesProvider)) {
      if (profile.type != ProfileType.custom) {
        continue;
      }
      final groups = await database.proxyGroupsDao.query(profile.id).get();
      final inUse = proxyNamesInUse(
        names.difference({for (final group in groups) group.name}),
        groups: groups,
        ruleTargets: ruleTargets[profile.id] ?? const {},
        dialerTargets: dialerTargets[profile.id] ?? const {},
        overrides: profile.overrides,
      );
      if (inUse.isNotEmpty) {
        users.add(profile);
      }
    }
    return users;
  }

  Future<Set<String>> groupsInUse(int profileId, Set<int> groupIds) async {
    final groups = await database.proxyGroupsDao.query(profileId).get();
    final names = {
      for (final group in groups)
        if (groupIds.contains(group.id)) group.name,
    };
    final (ruleTargets, dialerTargets) = await (
      database.rulesDao.targetsNaming(names),
      database.proxyDialersDao.targetsNaming(names),
    ).wait;
    return proxyNamesInUse(
      names,
      groups: groups.where((group) => !groupIds.contains(group.id)),
      ruleTargets: ruleTargets[profileId] ?? const {},
      dialerTargets: dialerTargets[profileId] ?? const {},
      overrides:
          ref.read(profilesProvider).getProfile(profileId)?.overrides ??
          const ProfileOverrides(),
    );
  }

  Future<void> updateProfiles() async {
    for (final id in [
      for (final profile in ref.read(profilesProvider)) profile.id,
    ]) {
      final profile = ref.read(profilesProvider).getProfile(id);
      if (profile == null || profile.type != ProfileType.url) continue;
      await updateProfile(profile, showLoading: true);
    }
  }

  Future<void> updateProfile(
    Profile profile, {
    bool showLoading = false,
  }) async {
    final operation = showLoading
        ? ref.read(updatingKeysProvider.notifier).start(profile.updatingKey)
        : null;
    try {
      ref.read(profilesProvider.notifier).put(profile);
      final updated = await profile.update(
        validate: (path, key) => _core.validateProfile(path, key),
      );
      // The download can take minutes; edits and deletes made meanwhile win.
      final latest = ref.read(profilesProvider).getProfile(profile.id);
      if (latest == null) {
        await clearEffect(profile.id);
        return;
      }
      final newProfile = latest.copyWith(
        label: latest.label.takeFirstValid([updated.label]),
        subscriptionInfo: updated.subscriptionInfo,
        lastUpdateDate: updated.lastUpdateDate,
      );
      ref.read(profilesProvider.notifier).put(newProfile);
      if (profile.id == ref.read(currentProfileIdProvider)) {
        ref
            .read(setupActionProvider.notifier)
            .applyProfileDebounce(silence: true);
      } else {
        final label = ref
            .read(profilesProvider.notifier)
            .labeled(newProfile)
            .realLabel;
        unawaited(
          ref.read(clashProvidersActionProvider.notifier).applyIfReferenced(
            ProviderKind.proxy,
            {label},
            force: true,
          ),
        );
      }
    } finally {
      if (operation != null) {
        ref
            .read(updatingKeysProvider.notifier)
            .stop(profile.updatingKey, operation);
      }
    }
  }

  Future<void> addProfileFormFile() async {
    final platformFile = await globalState.safeRun(picker.pickerFile);
    if (platformFile == null) return;
    final bytes = await globalState.safeRun(() async {
      if (_core.isConcord) {
        final path = platformFile.path;
        if (path != null &&
            await FileSystemEntity.identical(
              path,
              await appPath.lockFilePath,
            )) {
          throw MessageException(currentAppLocalizations.importConfigInvalid);
        }
      }
      return platformFile.readBytes();
    });
    if (bytes == null) return;
    globalState.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    ref.read(currentPageLabelProvider.notifier).toProfiles();
    final profile = await globalState.loadingRun(
      tag: LoadingTag.profiles,
      () => _withAgeSecretKey(
        Profile.normal(label: platformFile.name),
        (profile) => profile.saveFile(
          bytes,
          validate: (path, key) => _core.validateProfile(path, key),
        ),
      ),
      title: currentAppLocalizations.addProfile,
    );
    if (profile != null) {
      putProfile(profile);
    }
  }

  int addCustomProfile(String label) {
    if (_core.isConcord) {
      throw MessageException(currentAppLocalizations.editorUnavailable);
    }
    final profile = Profile.custom(label: label);
    putProfile(profile);
    return profile.id;
  }

  void touchProfile(int id) {
    final profile = ref.read(profilesProvider).getProfile(id);
    if (profile == null) return;
    ref
        .read(profilesProvider.notifier)
        .put(profile.copyWith(lastUpdateDate: DateTime.now()));
  }

  Future<CustomProfileImport> readCustomImport(
    int profileId,
    Uint8List bytes,
  ) async {
    final profiles = ref.read(profilesProvider);
    final (ruleProviders, proxies, groupNames) = await (
      database.clashProvidersDao.query().get(),
      database.customProxiesDao.query().get(),
      database.proxyGroupsDao.names(except: profileId).get(),
    ).wait;
    final CustomImportApp app = (
      profileLabels: {
        for (final profile in profiles) ...[profile.label, profile.realLabel],
      },
      profileSources: {
        for (final profile in profiles)
          if (profile.type == ProfileType.url)
            (url: profile.url, ageSecretKey: profile.ageSecretKey):
                profile.realLabel,
      },
      ruleProviderLabels: {
        for (final provider in ruleProviders) provider.label,
      },
      ruleProviderSources: {
        for (final provider in ruleProviders)
          if (provider.isRemote)
            (url: provider.url, ageSecretKey: ''): provider.label,
      },
      proxies: [for (final proxy in proxies) proxy.definition],
      groupNames: groupNames.toSet(),
    );
    try {
      return await compute(readCustomProfileImport, (bytes: bytes, app: app));
    } on CustomImportException catch (error) {
      final appLocalizations = currentAppLocalizations;
      throw MessageException(switch (error.issue) {
        CustomImportIssue.unreadable => appLocalizations.importConfigInvalid,
        CustomImportIssue.ruleType => appLocalizations.failedItem(
          error.item,
          appLocalizations.ruleTextInvalid,
        ),
        CustomImportIssue.entry => appLocalizations.failedItem(
          error.item,
          error.detail,
        ),
      });
    }
  }

  /// [config] replaces what [profileId] holds. The providers it adds are saved
  /// before the groups and rules naming them, and loaded afterwards; the
  /// future completes once they have loaded.
  Future<void> importCustomProfile(int profileId, CustomProfileImport config) {
    final profiles = ref.read(profilesProvider.notifier);
    final clashProviders = ref.read(clashProvidersProvider.notifier);
    final loads = <({String label, Future<void> Function() load})>[];
    for (final (:label, :url, :ageSecretKey, :content)
        in config.proxyProviders) {
      final profile = Profile.normal(
        label: label,
        url: url,
      ).copyWith(ageSecretKey: ageSecretKey);
      profiles.put(profile);
      loads.add((
        label: label,
        load: url.isNotEmpty
            ? () => updateProfile(profile, showLoading: true)
            : () async => profiles.put(
                await profile.saveFile(
                  utf8.encode(content),
                  validate: (path, key) => _core.validateProfile(path, key),
                ),
              ),
      ));
    }
    for (final (:label, :url, ageSecretKey: _, :content)
        in config.ruleProviders) {
      final provider = ClashProvider.create(label: label, url: url);
      clashProviders.put(provider);
      loads.add((
        label: label,
        load: url.isNotEmpty
            ? () => ref
                  .read(resourcesActionProvider.notifier)
                  .updateRuleProvider(provider)
            : () => ref
                  .read(clashProvidersActionProvider.notifier)
                  .putProvider(provider, content: utf8.encode(content)),
      ));
    }
    final customProxies = ref.read(customProxiesProvider.notifier);
    customProxies.putAll([
      for (final definition in config.proxies)
        CustomProxy.fromDefinition(definition),
    ]);
    final proxyIds = {
      for (final proxy in customProxies.value) proxy.name: proxy.id,
    };
    ref.read(proxyGroupsProvider(profileId).notifier).setAll([
      for (final group in config.proxyGroups) group.copyWith(id: snowflake.id),
    ]);
    ref.read(profileRulesProvider(profileId).notifier).setAll([
      for (final rule in config.rules) rule.copyWith(id: snowflake.id),
    ]);
    ref.read(proxyDialersProvider(profileId).notifier).setAll({
      for (final MapEntry(:key, :value) in config.dialers.entries)
        ?proxyIds[key]: value,
    });
    profiles.updateProfile(
      profileId,
      (profile) => profile.copyWith(overrides: config.overrides),
    );
    return globalState.batchRun(
      loads,
      (item) => item.load(),
      label: (item) => item.label,
      concurrency: maxConcurrentImports,
      tag: null,
    );
  }

  void _showProfiles() {
    if (globalState.navigatorKey.currentState?.canPop() ?? false) {
      globalState.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    ref.read(currentPageLabelProvider.notifier).value = PageLabel.profiles;
  }

  Future<void> addServerSubmission(
    List<String> shareLinks,
    List<String> subscriptions,
  ) async {
    final directOnboarding = _canDownloadForOnboarding;
    if (shareLinks.isNotEmpty) await addShareLinks(shareLinks);
    switch (subscriptions) {
      case []:
        break;
      case [final single]:
        await addProfileFromLink(
          single,
          navigate: false,
          directOnboarding: directOnboarding,
        );
      default:
        await addProfilesFromLinks(
          subscriptions,
          navigate: false,
          directOnboarding: directOnboarding,
        );
    }
  }

  Future<void> addProfileFromLink(
    String link, {
    String? label,
    String ageSecretKey = '',
    bool navigate = true,
    bool? directOnboarding,
  }) async {
    if (navigate) _showProfiles();
    final profile = await globalState.loadingRun(
      tag: LoadingTag.profiles,
      () => link.isShareLink
          ? _fromShareLinks(Profile.normal(label: label), [link])
          : _withAgeSecretKey(
              Profile.normal(
                label: label,
                url: link,
              ).copyWith(ageSecretKey: ageSecretKey),
              (profile) => _download(
                profile,
                directOnboarding: directOnboarding ?? _canDownloadForOnboarding,
              ),
            ),
      title: currentAppLocalizations.addProfile,
    );
    if (profile != null) {
      putProfile(profile);
    }
  }

  /// Ids are taken up front so the list keeps the order of [links]; the share
  /// links among them make up one profile, in the place of the first.
  Future<void> addProfilesFromLinks(
    List<String> links, {
    bool navigate = true,
    bool? directOnboarding,
  }) async {
    if (navigate) _showProfiles();
    final downloadDirect = directOnboarding ?? _canDownloadForOnboarding;
    final shareLinks = [
      for (final link in links)
        if (link.isShareLink) link,
    ];
    await globalState.batchRun(
      [
        for (final link in links)
          if (!link.isShareLink)
            (profile: Profile.normal(url: link), shareLinks: const <String>[])
          else if (link == shareLinks.first)
            (profile: Profile.normal(), shareLinks: shareLinks),
      ],
      (item) async => putProfile(
        await (item.shareLinks.isEmpty
            ? _download(item.profile, directOnboarding: downloadDirect)
            : _fromShareLinks(item.profile, item.shareLinks)),
      ),
      label: (item) => item.shareLinks.firstOrNull ?? item.profile.url,
      concurrency: maxConcurrentImports,
      tag: LoadingTag.profiles,
    );
  }

  /// The links join the current profile made of links, so a server's naive
  /// and hy2 nodes end up together and its UDP can pair.
  Future<void> addShareLinks(
    List<String> links, {
    bool navigate = false,
  }) async {
    if (navigate) _showProfiles();
    final current = ref.read(currentProfileProvider);
    var appending = false;
    final profile = await globalState.loadingRun(
      tag: LoadingTag.profiles,
      () async {
        if (current != null) {
          if (await _shareLinkAppendBase(current) case final base?) {
            appending = true;
            return _fromShareLinks(current, links, base: base);
          }
        }
        return _fromShareLinks(Profile.normal(), links);
      },
      title: currentAppLocalizations.addProfile,
    );
    if (profile == null) return;
    putProfile(profile);
    if (appending) {
      ref
          .read(setupActionProvider.notifier)
          .applyProfileDebounce(silence: true);
    }
  }

  /// Imports share links (and any mixed subscription URLs) in order, skipping
  /// proxies and subscriptions already present, and throws on failure.
  Future<int> importShareLinks(List<String> links) async {
    final unique = <String>{};
    for (final raw in links) {
      final line = raw.trim();
      if (line.isNotEmpty) {
        unique.add(line);
      }
    }
    if (unique.isEmpty) {
      return 0;
    }
    final shareLinks = <String>[];
    final subscriptions = <String>[];
    for (final line in unique) {
      if (line.isShareLink) {
        shareLinks.add(line);
      } else if (line.isUrl) {
        subscriptions.add(line);
      } else {
        throw MessageException(currentAppLocalizations.shareLinksInvalid);
      }
    }
    var imported = 0;
    if (shareLinks.isNotEmpty) {
      final current = ref.read(currentProfileProvider);
      final base = current == null ? null : await _shareLinkAppendBase(current);
      final target = base == null ? null : current;
      final extraExisting = await _existingLinkProxies(exceptId: target?.id);
      final result = await _fromShareLinksDeduped(
        target ?? Profile.normal(),
        shareLinks,
        base: base ?? const {},
        extraExisting: extraExisting,
      );
      if (result.profile case final saved?) {
        putProfile(saved);
        if (target != null) {
          ref
              .read(setupActionProvider.notifier)
              .applyProfileDebounce(silence: true);
        }
      }
      imported += result.imported;
    }
    if (subscriptions.isNotEmpty) {
      final existingUrls = {
        for (final profile in ref.read(profilesProvider))
          if (profile.url.isNotEmpty) profile.url,
      };
      for (final url in subscriptions) {
        if (existingUrls.contains(url)) {
          continue;
        }
        final saved = await _download(Profile.normal(url: url));
        putProfile(saved);
        existingUrls.add(url);
        imported++;
      }
    }
    return imported;
  }

  Future<Profile> saveLocalProfileBytes(
    Uint8List bytes, {
    required String label,
    int? existingId,
    SubscriptionInfo? subscriptionInfo,
  }) async {
    final existing = existingId == null
        ? null
        : ref.read(profilesProvider).getProfile(existingId);
    final base = existing != null
        ? existing.copyWith(
            subscriptionInfo: subscriptionInfo ?? existing.subscriptionInfo,
          )
        : Profile.normal(
            label: label,
          ).copyWith(subscriptionInfo: subscriptionInfo);
    final saved = await base.saveFile(
      decompressUnlabeled(bytes),
      validate: (path, key) => _core.validateProfile(path, key),
    );
    putProfile(saved);
    if (existing != null && existing.id == ref.read(currentProfileIdProvider)) {
      ref
          .read(setupActionProvider.notifier)
          .applyProfileDebounce(silence: true);
    }
    return saved;
  }

  bool _takesShareLinks(Profile profile) =>
      profile.type == ProfileType.file &&
      profile.url.isEmpty &&
      profile.ageSecretKey.isEmpty;

  Future<Map<String, Object?>> _readYamlMap(Profile profile) async {
    final content = await readTextFileTask((await profile.file).path);
    return switch (content == null ? null : loadPlainYaml(content)) {
      final Map<String, Object?> config => config,
      _ => const <String, Object?>{},
    };
  }

  Future<List<Map<String, dynamic>>> _existingLinkProxies({
    int? exceptId,
  }) async {
    final proxies = <Map<String, dynamic>>[];
    for (final profile in ref.read(profilesProvider)) {
      if (profile.id == exceptId || !_takesShareLinks(profile)) {
        continue;
      }
      final map = await _readYamlMap(profile);
      for (final proxy in map['proxies'] as List? ?? const []) {
        if (proxy is Map) {
          proxies.add(Map<String, dynamic>.from(proxy));
        }
      }
    }
    return proxies;
  }

  Future<Map<String, Object?>?> _shareLinkAppendBase(Profile profile) async {
    if (!_takesShareLinks(profile)) return null;
    final base = await _readYamlMap(profile);
    return !_core.isConcord || isConcordLinkProfile(base) ? base : null;
  }

  Future<Profile> _download(Profile profile, {bool directOnboarding = false}) {
    return profile.update(
      validate: (path, key) => _core.validateProfile(path, key),
      directOnboarding: directOnboarding,
    );
  }

  bool get _canDownloadForOnboarding =>
      _core.isConcord &&
      (!ref.read(isStartProvider) || ref.read(currentProfileProvider) == null);

  Future<Profile> _withAgeSecretKey(
    Profile profile,
    Future<Profile> Function(Profile profile) save,
  ) async {
    try {
      return await save(profile);
    } on AgeSecretKeyRequiredException {
      final key = (await dialogs.showAgeSecretKeyInput())?.trim();
      if (key == null || key.isEmpty) {
        rethrow;
      }
      return save(profile.copyWith(ageSecretKey: key));
    }
  }

  Future<Profile> _fromShareLinks(
    Profile profile,
    List<String> links, {
    Map<String, Object?> base = const {},
  }) async {
    final result = await _fromShareLinksInternal(
      profile,
      links,
      base: base,
      dedupe: false,
    );
    return result.profile!;
  }

  Future<({Profile? profile, int imported})> _fromShareLinksDeduped(
    Profile profile,
    List<String> links, {
    Map<String, Object?> base = const {},
    List<Map<String, dynamic>> extraExisting = const [],
  }) => _fromShareLinksInternal(
    profile,
    links,
    base: base,
    extraExisting: extraExisting,
    dedupe: true,
  );

  Future<({Profile? profile, int imported})> _fromShareLinksInternal(
    Profile profile,
    List<String> links, {
    Map<String, Object?> base = const {},
    List<Map<String, dynamic>> extraExisting = const [],
    required bool dedupe,
  }) async {
    final appLocalizations = currentAppLocalizations;
    final decoded = await _core.decodeShareLinks(links);
    final existing = [
      for (final proxy in base['proxies'] as List? ?? const [])
        if (proxy is Map) Map<String, dynamic>.from(proxy),
    ];
    final known = dedupe
        ? [...existing, ...extraExisting]
        : const <Map<String, dynamic>>[];
    final taken = {
      ...reservedCustomProxyNames,
      if (_core.isConcord && base.isEmpty) concordLinkGroup,
      if (_core.isConcord)
        if (base['proxy-groups'] case final List groups)
          for (final group in groups)
            if (group case {'name': final String name}) name,
      for (final proxy in existing) ?(proxy['name'] as String?),
    };
    final proxies = <Map<String, dynamic>>[];
    var importedLinks = 0;
    for (final (index, definitions) in decoded.indexed) {
      if (definitions.isEmpty) {
        throw MessageException(
          links.length == 1
              ? appLocalizations.shareLinksInvalid
              : appLocalizations.shareLinkUnreadable(links[index]),
        );
      }
      var addedForLink = false;
      for (final definition in definitions) {
        if (dedupe && _containsProxyDefinition(known, definition)) {
          continue;
        }
        final name = freeProxyName(linkProxyName(definition), taken);
        final entry = {...definition, 'name': name};
        proxies.add(entry);
        if (dedupe) {
          known.add(entry);
        }
        addedForLink = true;
      }
      if (addedForLink) {
        importedLinks++;
      }
    }
    if (proxies.isEmpty) {
      return (profile: null, imported: 0);
    }
    final first = proxies.first['name'] as String;
    final label = proxies.length == 1
        ? first
        : appLocalizations.proxiesProfileLabel(first, proxies.length);
    final combined = [...existing, ...proxies];
    final config = await encodeYamlTask(
      _core.isConcord
          ? concordLinkProfile(combined, base)
          : {...base, 'proxies': combined},
    );
    final saved = await profile
        .copyWith(label: profile.label.takeFirstValid([label]))
        .saveFile(
          utf8.encode(config),
          validate: (path, _) => _core.validateConfig(path),
        );
    return (profile: saved, imported: importedLinks);
  }

  static const _proxyEquality = DeepCollectionEquality();

  static bool _containsProxyDefinition(
    List<Map<String, dynamic>> existing,
    Map<String, dynamic> candidate,
  ) {
    final normalizedCandidate = Map<String, dynamic>.of(candidate)
      ..remove('name');
    for (final proxy in existing) {
      final normalized = Map<String, dynamic>.of(proxy)..remove('name');
      if (_proxyEquality.equals(normalized, normalizedCandidate)) {
        return true;
      }
    }
    return false;
  }

  Future<void> addProfileFormQrCode() async {
    if (_core.isConcord && (system.isWindows || system.isLinux)) {
      dialogs.showBanner(currentAppLocalizations.serviceUnavailable);
      return;
    }
    final url = await globalState.safeRun(picker.pickerConfigQRCode);
    if (url == null) return;
    unawaited(addProfileFromLink(url));
  }

  Future<void> clearEffect(int profileId) async {
    final profilePath = await appPath.getProfilePath(profileId.toString());
    final profileFile = File(profilePath);
    final isExists = await profileFile.exists();
    if (isExists) {
      await profileFile.safeDelete(recursive: true);
    }
    try {
      await _core.clearEffect(profileId);
    } catch (error) {
      commonPrint.log(
        'clearEffect($profileId) failed: $error',
        logLevel: coreFailureLogLevel(error),
      );
    }
  }
}
