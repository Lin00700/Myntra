// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../panel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(secretStore)
final secretStoreProvider = SecretStoreProvider._();

final class SecretStoreProvider
    extends $FunctionalProvider<SecretStore?, SecretStore?, SecretStore?>
    with $Provider<SecretStore?> {
  SecretStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'secretStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$secretStoreHash();

  @$internal
  @override
  $ProviderElement<SecretStore?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SecretStore? create(Ref ref) {
    return secretStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SecretStore? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SecretStore?>(value),
    );
  }
}

String _$secretStoreHash() => r'b280f809d05583ecb9e20c366360af88c510cb35';

@ProviderFor(pairingInboxDir)
final pairingInboxDirProvider = PairingInboxDirProvider._();

final class PairingInboxDirProvider
    extends $FunctionalProvider<Directory?, Directory?, Directory?>
    with $Provider<Directory?> {
  PairingInboxDirProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pairingInboxDirProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pairingInboxDirHash();

  @$internal
  @override
  $ProviderElement<Directory?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Directory? create(Ref ref) {
    return pairingInboxDir(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Directory? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Directory?>(value),
    );
  }
}

String _$pairingInboxDirHash() => r'6c4942186757ece312ee11c05874f24a9ee68561';

@ProviderFor(loginKeys)
final loginKeysProvider = LoginKeysProvider._();

final class LoginKeysProvider
    extends $FunctionalProvider<LoginKeys?, LoginKeys?, LoginKeys?>
    with $Provider<LoginKeys?> {
  LoginKeysProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'loginKeysProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$loginKeysHash();

  @$internal
  @override
  $ProviderElement<LoginKeys?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LoginKeys? create(Ref ref) {
    return loginKeys(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LoginKeys? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LoginKeys?>(value),
    );
  }
}

String _$loginKeysHash() => r'588f0a2ff603e0e39d232236825268cc9f183961';

@ProviderFor(panelApiFactory)
final panelApiFactoryProvider = PanelApiFactoryProvider._();

final class PanelApiFactoryProvider
    extends
        $FunctionalProvider<PanelApiFactory, PanelApiFactory, PanelApiFactory>
    with $Provider<PanelApiFactory> {
  PanelApiFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'panelApiFactoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$panelApiFactoryHash();

  @$internal
  @override
  $ProviderElement<PanelApiFactory> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PanelApiFactory create(Ref ref) {
    return panelApiFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PanelApiFactory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PanelApiFactory>(value),
    );
  }
}

String _$panelApiFactoryHash() => r'fb4b2a201475b4a06f3c79d04241df6b7380bc32';

@ProviderFor(PanelServers)
final panelServersProvider = PanelServersProvider._();

final class PanelServersProvider
    extends $NotifierProvider<PanelServers, List<PanelServer>> {
  PanelServersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'panelServersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$panelServersHash();

  @$internal
  @override
  PanelServers create() => PanelServers();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<PanelServer> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<PanelServer>>(value),
    );
  }
}

String _$panelServersHash() => r'56c7248c7297bdb940fed7881e36477c7947e2a0';

abstract class _$PanelServers extends $Notifier<List<PanelServer>> {
  List<PanelServer> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<PanelServer>, List<PanelServer>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<PanelServer>, List<PanelServer>>,
              List<PanelServer>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(panelServer)
final panelServerProvider = PanelServerFamily._();

final class PanelServerProvider
    extends $FunctionalProvider<PanelServer?, PanelServer?, PanelServer?>
    with $Provider<PanelServer?> {
  PanelServerProvider._({
    required PanelServerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'panelServerProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelServerHash();

  @override
  String toString() {
    return r'panelServerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<PanelServer?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PanelServer? create(Ref ref) {
    final argument = this.argument as String;
    return panelServer(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PanelServer? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PanelServer?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PanelServerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelServerHash() => r'7f54976d3eb839158389249c03b24edf75efc59d';

final class PanelServerFamily extends $Family
    with $FunctionalFamilyOverride<PanelServer?, String> {
  PanelServerFamily._()
    : super(
        retry: null,
        name: r'panelServerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  PanelServerProvider call(String id) =>
      PanelServerProvider._(argument: id, from: this);

  @override
  String toString() => r'panelServerProvider';
}

@ProviderFor(panelApi)
final panelApiProvider = PanelApiFamily._();

final class PanelApiProvider
    extends
        $FunctionalProvider<AsyncValue<PanelApi>, PanelApi, FutureOr<PanelApi>>
    with $FutureModifier<PanelApi>, $FutureProvider<PanelApi> {
  PanelApiProvider._({
    required PanelApiFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelApiProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelApiHash();

  @override
  String toString() {
    return r'panelApiProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PanelApi> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<PanelApi> create(Ref ref) {
    final argument = this.argument as String;
    return panelApi(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelApiProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelApiHash() => r'709ee725badbca27ff5e8e6cdf7e5de3e9ef25d9';

final class PanelApiFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelApi>, String> {
  PanelApiFamily._()
    : super(
        retry: _noRetry,
        name: r'panelApiProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  PanelApiProvider call(String id) =>
      PanelApiProvider._(argument: id, from: this);

  @override
  String toString() => r'panelApiProvider';
}

@ProviderFor(panelOverview)
final panelOverviewProvider = PanelOverviewFamily._();

final class PanelOverviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelOverview>,
          PanelOverview,
          FutureOr<PanelOverview>
        >
    with $FutureModifier<PanelOverview>, $FutureProvider<PanelOverview> {
  PanelOverviewProvider._({
    required PanelOverviewFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelOverviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelOverviewHash();

  @override
  String toString() {
    return r'panelOverviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PanelOverview> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PanelOverview> create(Ref ref) {
    final argument = this.argument as String;
    return panelOverview(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelOverviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelOverviewHash() => r'a9491d1e1064cd1a7dac7255ec885e792576304f';

final class PanelOverviewFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelOverview>, String> {
  PanelOverviewFamily._()
    : super(
        retry: _noRetry,
        name: r'panelOverviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelOverviewProvider call(String id) =>
      PanelOverviewProvider._(argument: id, from: this);

  @override
  String toString() => r'panelOverviewProvider';
}

@ProviderFor(panelLineList)
final panelLineListProvider = PanelLineListFamily._();

final class PanelLineListProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelLineList>,
          PanelLineList,
          FutureOr<PanelLineList>
        >
    with $FutureModifier<PanelLineList>, $FutureProvider<PanelLineList> {
  PanelLineListProvider._({
    required PanelLineListFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelLineListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelLineListHash();

  @override
  String toString() {
    return r'panelLineListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PanelLineList> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PanelLineList> create(Ref ref) {
    final argument = this.argument as String;
    return panelLineList(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelLineListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelLineListHash() => r'a199e6265595613268163ecceec5137b2b7d16a3';

final class PanelLineListFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelLineList>, String> {
  PanelLineListFamily._()
    : super(
        retry: _noRetry,
        name: r'panelLineListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelLineListProvider call(String id) =>
      PanelLineListProvider._(argument: id, from: this);

  @override
  String toString() => r'panelLineListProvider';
}

/// Reloads with [panelLineListProvider], the one to invalidate.

@ProviderFor(panelLines)
final panelLinesProvider = PanelLinesFamily._();

/// Reloads with [panelLineListProvider], the one to invalidate.

final class PanelLinesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PanelLine>>,
          List<PanelLine>,
          FutureOr<List<PanelLine>>
        >
    with $FutureModifier<List<PanelLine>>, $FutureProvider<List<PanelLine>> {
  /// Reloads with [panelLineListProvider], the one to invalidate.
  PanelLinesProvider._({
    required PanelLinesFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelLinesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelLinesHash();

  @override
  String toString() {
    return r'panelLinesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<PanelLine>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PanelLine>> create(Ref ref) {
    final argument = this.argument as String;
    return panelLines(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelLinesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelLinesHash() => r'1ce65e22739b4aee6c9ecec9b049e6fe01e83f91';

/// Reloads with [panelLineListProvider], the one to invalidate.

final class PanelLinesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<PanelLine>>, String> {
  PanelLinesFamily._()
    : super(
        retry: _noRetry,
        name: r'panelLinesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Reloads with [panelLineListProvider], the one to invalidate.

  PanelLinesProvider call(String id) =>
      PanelLinesProvider._(argument: id, from: this);

  @override
  String toString() => r'panelLinesProvider';
}

@ProviderFor(panelVisitors)
final panelVisitorsProvider = PanelVisitorsFamily._();

final class PanelVisitorsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PanelVisitor>>,
          List<PanelVisitor>,
          FutureOr<List<PanelVisitor>>
        >
    with
        $FutureModifier<List<PanelVisitor>>,
        $FutureProvider<List<PanelVisitor>> {
  PanelVisitorsProvider._({
    required PanelVisitorsFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelVisitorsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelVisitorsHash();

  @override
  String toString() {
    return r'panelVisitorsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<PanelVisitor>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PanelVisitor>> create(Ref ref) {
    final argument = this.argument as String;
    return panelVisitors(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelVisitorsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelVisitorsHash() => r'27fbb195523bdbabef768abb168c65288f90b091';

final class PanelVisitorsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<PanelVisitor>>, String> {
  PanelVisitorsFamily._()
    : super(
        retry: _noRetry,
        name: r'panelVisitorsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelVisitorsProvider call(String id) =>
      PanelVisitorsProvider._(argument: id, from: this);

  @override
  String toString() => r'panelVisitorsProvider';
}

@ProviderFor(PanelActions)
final panelActionsProvider = PanelActionsProvider._();

final class PanelActionsProvider extends $NotifierProvider<PanelActions, void> {
  PanelActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'panelActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$panelActionsHash();

  @$internal
  @override
  PanelActions create() => PanelActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$panelActionsHash() => r'1291af9de24550b558be4f81bf881000001654e0';

abstract class _$PanelActions extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
