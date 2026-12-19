// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../panel_admin.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(panelSettings)
final panelSettingsProvider = PanelSettingsFamily._();

final class PanelSettingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelSettings>,
          PanelSettings,
          FutureOr<PanelSettings>
        >
    with $FutureModifier<PanelSettings>, $FutureProvider<PanelSettings> {
  PanelSettingsProvider._({
    required PanelSettingsFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelSettingsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelSettingsHash();

  @override
  String toString() {
    return r'panelSettingsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PanelSettings> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PanelSettings> create(Ref ref) {
    final argument = this.argument as String;
    return panelSettings(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelSettingsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelSettingsHash() => r'9b67b8923cbb4cc503069db4dc93ac221bdb1a8e';

final class PanelSettingsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelSettings>, String> {
  PanelSettingsFamily._()
    : super(
        retry: _noRetry,
        name: r'panelSettingsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelSettingsProvider call(String id) =>
      PanelSettingsProvider._(argument: id, from: this);

  @override
  String toString() => r'panelSettingsProvider';
}

@ProviderFor(panelTrafficPolicy)
final panelTrafficPolicyProvider = PanelTrafficPolicyFamily._();

final class PanelTrafficPolicyProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelTrafficPolicy>,
          PanelTrafficPolicy,
          FutureOr<PanelTrafficPolicy>
        >
    with
        $FutureModifier<PanelTrafficPolicy>,
        $FutureProvider<PanelTrafficPolicy> {
  PanelTrafficPolicyProvider._({
    required PanelTrafficPolicyFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelTrafficPolicyProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelTrafficPolicyHash();

  @override
  String toString() {
    return r'panelTrafficPolicyProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PanelTrafficPolicy> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PanelTrafficPolicy> create(Ref ref) {
    final argument = this.argument as String;
    return panelTrafficPolicy(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelTrafficPolicyProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelTrafficPolicyHash() =>
    r'008d75deea100cec795593ad4d1597b29732e4ff';

final class PanelTrafficPolicyFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelTrafficPolicy>, String> {
  PanelTrafficPolicyFamily._()
    : super(
        retry: _noRetry,
        name: r'panelTrafficPolicyProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelTrafficPolicyProvider call(String id) =>
      PanelTrafficPolicyProvider._(argument: id, from: this);

  @override
  String toString() => r'panelTrafficPolicyProvider';
}

@ProviderFor(panelConnectionPolicy)
final panelConnectionPolicyProvider = PanelConnectionPolicyFamily._();

final class PanelConnectionPolicyProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelConnectionPolicy>,
          PanelConnectionPolicy,
          FutureOr<PanelConnectionPolicy>
        >
    with
        $FutureModifier<PanelConnectionPolicy>,
        $FutureProvider<PanelConnectionPolicy> {
  PanelConnectionPolicyProvider._({
    required PanelConnectionPolicyFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelConnectionPolicyProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelConnectionPolicyHash();

  @override
  String toString() {
    return r'panelConnectionPolicyProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PanelConnectionPolicy> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PanelConnectionPolicy> create(Ref ref) {
    final argument = this.argument as String;
    return panelConnectionPolicy(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelConnectionPolicyProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelConnectionPolicyHash() =>
    r'aafcf612509c9300309cef8938b483c80e1435e4';

final class PanelConnectionPolicyFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelConnectionPolicy>, String> {
  PanelConnectionPolicyFamily._()
    : super(
        retry: _noRetry,
        name: r'panelConnectionPolicyProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelConnectionPolicyProvider call(String id) =>
      PanelConnectionPolicyProvider._(argument: id, from: this);

  @override
  String toString() => r'panelConnectionPolicyProvider';
}

@ProviderFor(panelEngineLogs)
final panelEngineLogsProvider = PanelEngineLogsFamily._();

final class PanelEngineLogsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  PanelEngineLogsProvider._({
    required PanelEngineLogsFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelEngineLogsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelEngineLogsHash();

  @override
  String toString() {
    return r'panelEngineLogsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    final argument = this.argument as String;
    return panelEngineLogs(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelEngineLogsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelEngineLogsHash() => r'9e2363a3d9c09cd85e40b3a55c9f9277a593c3cf';

final class PanelEngineLogsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<String>>, String> {
  PanelEngineLogsFamily._()
    : super(
        retry: _noRetry,
        name: r'panelEngineLogsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelEngineLogsProvider call(String id) =>
      PanelEngineLogsProvider._(argument: id, from: this);

  @override
  String toString() => r'panelEngineLogsProvider';
}

@ProviderFor(panelSshPasswordLogin)
final panelSshPasswordLoginProvider = PanelSshPasswordLoginFamily._();

final class PanelSshPasswordLoginProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  PanelSshPasswordLoginProvider._({
    required PanelSshPasswordLoginFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelSshPasswordLoginProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelSshPasswordLoginHash();

  @override
  String toString() {
    return r'panelSshPasswordLoginProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    final argument = this.argument as String;
    return panelSshPasswordLogin(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelSshPasswordLoginProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelSshPasswordLoginHash() =>
    r'a23ccd004347359079dd2027a324fc9bfa1e00c4';

final class PanelSshPasswordLoginFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<String>, String> {
  PanelSshPasswordLoginFamily._()
    : super(
        retry: _noRetry,
        name: r'panelSshPasswordLoginProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelSshPasswordLoginProvider call(String id) =>
      PanelSshPasswordLoginProvider._(argument: id, from: this);

  @override
  String toString() => r'panelSshPasswordLoginProvider';
}

@ProviderFor(panelShare)
final panelShareProvider = PanelShareFamily._();

final class PanelShareProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelShare>,
          PanelShare,
          FutureOr<PanelShare>
        >
    with $FutureModifier<PanelShare>, $FutureProvider<PanelShare> {
  PanelShareProvider._({
    required PanelShareFamily super.from,
    required (String, int) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelShareProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelShareHash();

  @override
  String toString() {
    return r'panelShareProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<PanelShare> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<PanelShare> create(Ref ref) {
    final argument = this.argument as (String, int);
    return panelShare(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelShareProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelShareHash() => r'bf5dba7c300e681f84bef4ad127ec87796c40172';

final class PanelShareFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelShare>, (String, int)> {
  PanelShareFamily._()
    : super(
        retry: _noRetry,
        name: r'panelShareProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelShareProvider call(String id, int visitorId) =>
      PanelShareProvider._(argument: (id, visitorId), from: this);

  @override
  String toString() => r'panelShareProvider';
}

@ProviderFor(panelRemoteLines)
final panelRemoteLinesProvider = PanelRemoteLinesFamily._();

final class PanelRemoteLinesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PanelRemoteLine>>,
          List<PanelRemoteLine>,
          FutureOr<List<PanelRemoteLine>>
        >
    with
        $FutureModifier<List<PanelRemoteLine>>,
        $FutureProvider<List<PanelRemoteLine>> {
  PanelRemoteLinesProvider._({
    required PanelRemoteLinesFamily super.from,
    required (String, int) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelRemoteLinesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelRemoteLinesHash();

  @override
  String toString() {
    return r'panelRemoteLinesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<PanelRemoteLine>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PanelRemoteLine>> create(Ref ref) {
    final argument = this.argument as (String, int);
    return panelRemoteLines(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelRemoteLinesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelRemoteLinesHash() => r'b8f5d14528f34a524cb8039f5f4a0798224f2c6d';

final class PanelRemoteLinesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<PanelRemoteLine>>,
          (String, int)
        > {
  PanelRemoteLinesFamily._()
    : super(
        retry: _noRetry,
        name: r'panelRemoteLinesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelRemoteLinesProvider call(String id, int visitorId) =>
      PanelRemoteLinesProvider._(argument: (id, visitorId), from: this);

  @override
  String toString() => r'panelRemoteLinesProvider';
}

@ProviderFor(panelExits)
final panelExitsProvider = PanelExitsFamily._();

final class PanelExitsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PanelExit>>,
          List<PanelExit>,
          FutureOr<List<PanelExit>>
        >
    with $FutureModifier<List<PanelExit>>, $FutureProvider<List<PanelExit>> {
  PanelExitsProvider._({
    required PanelExitsFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelExitsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelExitsHash();

  @override
  String toString() {
    return r'panelExitsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<PanelExit>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PanelExit>> create(Ref ref) {
    final argument = this.argument as String;
    return panelExits(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelExitsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelExitsHash() => r'7da1e7e809873cc23c2414fd6c969844fe646325';

final class PanelExitsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<PanelExit>>, String> {
  PanelExitsFamily._()
    : super(
        retry: _noRetry,
        name: r'panelExitsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelExitsProvider call(String id) =>
      PanelExitsProvider._(argument: id, from: this);

  @override
  String toString() => r'panelExitsProvider';
}

@ProviderFor(panelRouting)
final panelRoutingProvider = PanelRoutingFamily._();

final class PanelRoutingProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelRouting>,
          PanelRouting,
          FutureOr<PanelRouting>
        >
    with $FutureModifier<PanelRouting>, $FutureProvider<PanelRouting> {
  PanelRoutingProvider._({
    required PanelRoutingFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelRoutingProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelRoutingHash();

  @override
  String toString() {
    return r'panelRoutingProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PanelRouting> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PanelRouting> create(Ref ref) {
    final argument = this.argument as String;
    return panelRouting(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelRoutingProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelRoutingHash() => r'd39950de49988a0707988d9ed068366f905d8ec7';

final class PanelRoutingFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelRouting>, String> {
  PanelRoutingFamily._()
    : super(
        retry: _noRetry,
        name: r'panelRoutingProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelRoutingProvider call(String id) =>
      PanelRoutingProvider._(argument: id, from: this);

  @override
  String toString() => r'panelRoutingProvider';
}

/// The panel's cached timings; it measures again in the background once they
/// are a minute old.

@ProviderFor(panelExitLatencies)
final panelExitLatenciesProvider = PanelExitLatenciesFamily._();

/// The panel's cached timings; it measures again in the background once they
/// are a minute old.

final class PanelExitLatenciesProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelExitLatencies>,
          PanelExitLatencies,
          FutureOr<PanelExitLatencies>
        >
    with
        $FutureModifier<PanelExitLatencies>,
        $FutureProvider<PanelExitLatencies> {
  /// The panel's cached timings; it measures again in the background once they
  /// are a minute old.
  PanelExitLatenciesProvider._({
    required PanelExitLatenciesFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelExitLatenciesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelExitLatenciesHash();

  @override
  String toString() {
    return r'panelExitLatenciesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PanelExitLatencies> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PanelExitLatencies> create(Ref ref) {
    final argument = this.argument as String;
    return panelExitLatencies(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelExitLatenciesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelExitLatenciesHash() =>
    r'148531413d7cca5876c449d871f586a22dc9f8d4';

/// The panel's cached timings; it measures again in the background once they
/// are a minute old.

final class PanelExitLatenciesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelExitLatencies>, String> {
  PanelExitLatenciesFamily._()
    : super(
        retry: _noRetry,
        name: r'panelExitLatenciesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The panel's cached timings; it measures again in the background once they
  /// are a minute old.

  PanelExitLatenciesProvider call(String id) =>
      PanelExitLatenciesProvider._(argument: id, from: this);

  @override
  String toString() => r'panelExitLatenciesProvider';
}

@ProviderFor(panelRules)
final panelRulesProvider = PanelRulesFamily._();

final class PanelRulesProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelRules>,
          PanelRules,
          FutureOr<PanelRules>
        >
    with $FutureModifier<PanelRules>, $FutureProvider<PanelRules> {
  PanelRulesProvider._({
    required PanelRulesFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelRulesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelRulesHash();

  @override
  String toString() {
    return r'panelRulesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PanelRules> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<PanelRules> create(Ref ref) {
    final argument = this.argument as String;
    return panelRules(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelRulesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelRulesHash() => r'23a133abe4b980cc8887082fc4a208613f8ca365';

final class PanelRulesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelRules>, String> {
  PanelRulesFamily._()
    : super(
        retry: _noRetry,
        name: r'panelRulesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelRulesProvider call(String id) =>
      PanelRulesProvider._(argument: id, from: this);

  @override
  String toString() => r'panelRulesProvider';
}

@ProviderFor(panelReachConfig)
final panelReachConfigProvider = PanelReachConfigFamily._();

final class PanelReachConfigProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelReachConfig>,
          PanelReachConfig,
          FutureOr<PanelReachConfig>
        >
    with $FutureModifier<PanelReachConfig>, $FutureProvider<PanelReachConfig> {
  PanelReachConfigProvider._({
    required PanelReachConfigFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelReachConfigProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelReachConfigHash();

  @override
  String toString() {
    return r'panelReachConfigProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PanelReachConfig> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PanelReachConfig> create(Ref ref) {
    final argument = this.argument as String;
    return panelReachConfig(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelReachConfigProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelReachConfigHash() => r'33fef2ded2d7074fbc4470e404535aeab257dee9';

final class PanelReachConfigFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelReachConfig>, String> {
  PanelReachConfigFamily._()
    : super(
        retry: _noRetry,
        name: r'panelReachConfigProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelReachConfigProvider call(String id) =>
      PanelReachConfigProvider._(argument: id, from: this);

  @override
  String toString() => r'panelReachConfigProvider';
}

@ProviderFor(panelReachStatus)
final panelReachStatusProvider = PanelReachStatusFamily._();

final class PanelReachStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelReachStatus>,
          PanelReachStatus,
          FutureOr<PanelReachStatus>
        >
    with $FutureModifier<PanelReachStatus>, $FutureProvider<PanelReachStatus> {
  PanelReachStatusProvider._({
    required PanelReachStatusFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelReachStatusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelReachStatusHash();

  @override
  String toString() {
    return r'panelReachStatusProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PanelReachStatus> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PanelReachStatus> create(Ref ref) {
    final argument = this.argument as String;
    return panelReachStatus(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelReachStatusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelReachStatusHash() => r'3eb0c8e4c42553470c22b00f92fc1a5e7451e442';

final class PanelReachStatusFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelReachStatus>, String> {
  PanelReachStatusFamily._()
    : super(
        retry: _noRetry,
        name: r'panelReachStatusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelReachStatusProvider call(String id) =>
      PanelReachStatusProvider._(argument: id, from: this);

  @override
  String toString() => r'panelReachStatusProvider';
}

@ProviderFor(panelAttackSummary)
final panelAttackSummaryProvider = PanelAttackSummaryFamily._();

final class PanelAttackSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelAttackSummary>,
          PanelAttackSummary,
          FutureOr<PanelAttackSummary>
        >
    with
        $FutureModifier<PanelAttackSummary>,
        $FutureProvider<PanelAttackSummary> {
  PanelAttackSummaryProvider._({
    required PanelAttackSummaryFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelAttackSummaryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelAttackSummaryHash();

  @override
  String toString() {
    return r'panelAttackSummaryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PanelAttackSummary> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PanelAttackSummary> create(Ref ref) {
    final argument = this.argument as String;
    return panelAttackSummary(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelAttackSummaryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelAttackSummaryHash() =>
    r'4dc45d3b5f3fec0e1cd671e9d3a822e10331996f';

final class PanelAttackSummaryFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelAttackSummary>, String> {
  PanelAttackSummaryFamily._()
    : super(
        retry: _noRetry,
        name: r'panelAttackSummaryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelAttackSummaryProvider call(String id) =>
      PanelAttackSummaryProvider._(argument: id, from: this);

  @override
  String toString() => r'panelAttackSummaryProvider';
}

/// One page of attacking addresses, newest first; [kind] and [country] ""
/// for all of them.

@ProviderFor(panelAttackers)
final panelAttackersProvider = PanelAttackersFamily._();

/// One page of attacking addresses, newest first; [kind] and [country] ""
/// for all of them.

final class PanelAttackersProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelAttackers>,
          PanelAttackers,
          FutureOr<PanelAttackers>
        >
    with $FutureModifier<PanelAttackers>, $FutureProvider<PanelAttackers> {
  /// One page of attacking addresses, newest first; [kind] and [country] ""
  /// for all of them.
  PanelAttackersProvider._({
    required PanelAttackersFamily super.from,
    required (String, {String kind, String country, int limit, int offset})
    super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelAttackersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelAttackersHash();

  @override
  String toString() {
    return r'panelAttackersProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<PanelAttackers> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PanelAttackers> create(Ref ref) {
    final argument =
        this.argument
            as (String, {String kind, String country, int limit, int offset});
    return panelAttackers(
      ref,
      argument.$1,
      kind: argument.kind,
      country: argument.country,
      limit: argument.limit,
      offset: argument.offset,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PanelAttackersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelAttackersHash() => r'd56aced0006eeab91f1b3adebcf4f5a755bb1c35';

/// One page of attacking addresses, newest first; [kind] and [country] ""
/// for all of them.

final class PanelAttackersFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<PanelAttackers>,
          (String, {String kind, String country, int limit, int offset})
        > {
  PanelAttackersFamily._()
    : super(
        retry: _noRetry,
        name: r'panelAttackersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One page of attacking addresses, newest first; [kind] and [country] ""
  /// for all of them.

  PanelAttackersProvider call(
    String id, {
    String kind = '',
    String country = '',
    int limit = 50,
    int offset = 0,
  }) => PanelAttackersProvider._(
    argument: (id, kind: kind, country: country, limit: limit, offset: offset),
    from: this,
  );

  @override
  String toString() => r'panelAttackersProvider';
}

@ProviderFor(panelAttackReport)
final panelAttackReportProvider = PanelAttackReportFamily._();

final class PanelAttackReportProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelAttackReport>,
          PanelAttackReport,
          FutureOr<PanelAttackReport>
        >
    with
        $FutureModifier<PanelAttackReport>,
        $FutureProvider<PanelAttackReport> {
  PanelAttackReportProvider._({
    required PanelAttackReportFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelAttackReportProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelAttackReportHash();

  @override
  String toString() {
    return r'panelAttackReportProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<PanelAttackReport> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PanelAttackReport> create(Ref ref) {
    final argument = this.argument as (String, String);
    return panelAttackReport(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelAttackReportProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelAttackReportHash() => r'e8f2a757f0ed3c4f23c98119a4ea3492ec1f8d13';

final class PanelAttackReportFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<PanelAttackReport>,
          (String, String)
        > {
  PanelAttackReportFamily._()
    : super(
        retry: _noRetry,
        name: r'panelAttackReportProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelAttackReportProvider call(String id, String ip) =>
      PanelAttackReportProvider._(argument: (id, ip), from: this);

  @override
  String toString() => r'panelAttackReportProvider';
}

/// One page of the audit log, newest first, older than the entry [before].

@ProviderFor(panelAudit)
final panelAuditProvider = PanelAuditFamily._();

/// One page of the audit log, newest first, older than the entry [before].

final class PanelAuditProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PanelAuditEntry>>,
          List<PanelAuditEntry>,
          FutureOr<List<PanelAuditEntry>>
        >
    with
        $FutureModifier<List<PanelAuditEntry>>,
        $FutureProvider<List<PanelAuditEntry>> {
  /// One page of the audit log, newest first, older than the entry [before].
  PanelAuditProvider._({
    required PanelAuditFamily super.from,
    required (String, {int limit, int? before}) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelAuditProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelAuditHash();

  @override
  String toString() {
    return r'panelAuditProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<PanelAuditEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PanelAuditEntry>> create(Ref ref) {
    final argument = this.argument as (String, {int limit, int? before});
    return panelAudit(
      ref,
      argument.$1,
      limit: argument.limit,
      before: argument.before,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PanelAuditProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelAuditHash() => r'2fa3ea3c9a591b971a501adbdbe46f97fefe7eca';

/// One page of the audit log, newest first, older than the entry [before].

final class PanelAuditFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<PanelAuditEntry>>,
          (String, {int limit, int? before})
        > {
  PanelAuditFamily._()
    : super(
        retry: _noRetry,
        name: r'panelAuditProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One page of the audit log, newest first, older than the entry [before].

  PanelAuditProvider call(String id, {int limit = 50, int? before}) =>
      PanelAuditProvider._(
        argument: (id, limit: limit, before: before),
        from: this,
      );

  @override
  String toString() => r'panelAuditProvider';
}

@ProviderFor(panelApps)
final panelAppsProvider = PanelAppsFamily._();

final class PanelAppsProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelApps>,
          PanelApps,
          FutureOr<PanelApps>
        >
    with $FutureModifier<PanelApps>, $FutureProvider<PanelApps> {
  PanelAppsProvider._({
    required PanelAppsFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelAppsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelAppsHash();

  @override
  String toString() {
    return r'panelAppsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PanelApps> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<PanelApps> create(Ref ref) {
    final argument = this.argument as String;
    return panelApps(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelAppsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelAppsHash() => r'ca1567339778ca12a36596266847d84207168d98';

final class PanelAppsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelApps>, String> {
  PanelAppsFamily._()
    : super(
        retry: _noRetry,
        name: r'panelAppsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelAppsProvider call(String id) =>
      PanelAppsProvider._(argument: id, from: this);

  @override
  String toString() => r'panelAppsProvider';
}

@ProviderFor(panelHermes)
final panelHermesProvider = PanelHermesFamily._();

final class PanelHermesProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelHermes>,
          PanelHermes,
          FutureOr<PanelHermes>
        >
    with $FutureModifier<PanelHermes>, $FutureProvider<PanelHermes> {
  PanelHermesProvider._({
    required PanelHermesFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelHermesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelHermesHash();

  @override
  String toString() {
    return r'panelHermesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PanelHermes> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PanelHermes> create(Ref ref) {
    final argument = this.argument as String;
    return panelHermes(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelHermesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelHermesHash() => r'902d80df2977aacc5522f272e7225301d9f03907';

final class PanelHermesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PanelHermes>, String> {
  PanelHermesFamily._()
    : super(
        retry: _noRetry,
        name: r'panelHermesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelHermesProvider call(String id) =>
      PanelHermesProvider._(argument: id, from: this);

  @override
  String toString() => r'panelHermesProvider';
}

@ProviderFor(panelHermesSoul)
final panelHermesSoulProvider = PanelHermesSoulFamily._();

final class PanelHermesSoulProvider
    extends
        $FunctionalProvider<
          AsyncValue<PanelHermesSoul>,
          PanelHermesSoul,
          FutureOr<PanelHermesSoul>
        >
    with $FutureModifier<PanelHermesSoul>, $FutureProvider<PanelHermesSoul> {
  PanelHermesSoulProvider._({
    required PanelHermesSoulFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelHermesSoulProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelHermesSoulHash();

  @override
  String toString() {
    return r'panelHermesSoulProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<PanelHermesSoul> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PanelHermesSoul> create(Ref ref) {
    final argument = this.argument as (String, String);
    return panelHermesSoul(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelHermesSoulProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelHermesSoulHash() => r'915aa9c2de06297ff33d3305847736e5f53dd339';

final class PanelHermesSoulFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<PanelHermesSoul>, (String, String)> {
  PanelHermesSoulFamily._()
    : super(
        retry: _noRetry,
        name: r'panelHermesSoulProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelHermesSoulProvider call(String id, String account) =>
      PanelHermesSoulProvider._(argument: (id, account), from: this);

  @override
  String toString() => r'panelHermesSoulProvider';
}

@ProviderFor(panelGatewayLog)
final panelGatewayLogProvider = PanelGatewayLogFamily._();

final class PanelGatewayLogProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  PanelGatewayLogProvider._({
    required PanelGatewayLogFamily super.from,
    required (String, String, String) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'panelGatewayLogProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$panelGatewayLogHash();

  @override
  String toString() {
    return r'panelGatewayLogProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    final argument = this.argument as (String, String, String);
    return panelGatewayLog(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is PanelGatewayLogProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$panelGatewayLogHash() => r'4fcb39e7978c247e13387a730d5d3e851a0afb8c';

final class PanelGatewayLogFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<String>>,
          (String, String, String)
        > {
  PanelGatewayLogFamily._()
    : super(
        retry: _noRetry,
        name: r'panelGatewayLogProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PanelGatewayLogProvider call(String id, String account, String unit) =>
      PanelGatewayLogProvider._(argument: (id, account, unit), from: this);

  @override
  String toString() => r'panelGatewayLogProvider';
}

/// Every change a panel takes from Myntra, each followed by a reload of what
/// it touched, also when the panel saved it but Xray did not take it.

@ProviderFor(PanelAdmin)
final panelAdminProvider = PanelAdminProvider._();

/// Every change a panel takes from Myntra, each followed by a reload of what
/// it touched, also when the panel saved it but Xray did not take it.
final class PanelAdminProvider extends $NotifierProvider<PanelAdmin, void> {
  /// Every change a panel takes from Myntra, each followed by a reload of what
  /// it touched, also when the panel saved it but Xray did not take it.
  PanelAdminProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'panelAdminProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$panelAdminHash();

  @$internal
  @override
  PanelAdmin create() => PanelAdmin();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$panelAdminHash() => r'27f48f3c5edd77e58c5cf8c4b329a9c35c5ee7b6';

/// Every change a panel takes from Myntra, each followed by a reload of what
/// it touched, also when the panel saved it but Xray did not take it.

abstract class _$PanelAdmin extends $Notifier<void> {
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
