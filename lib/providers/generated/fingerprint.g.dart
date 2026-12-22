// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../fingerprint.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(systemIdentityHost)
final systemIdentityHostProvider = SystemIdentityHostProvider._();

final class SystemIdentityHostProvider
    extends
        $FunctionalProvider<
          SystemIdentityHost?,
          SystemIdentityHost?,
          SystemIdentityHost?
        >
    with $Provider<SystemIdentityHost?> {
  SystemIdentityHostProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'systemIdentityHostProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$systemIdentityHostHash();

  @$internal
  @override
  $ProviderElement<SystemIdentityHost?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SystemIdentityHost? create(Ref ref) {
    return systemIdentityHost(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SystemIdentityHost? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SystemIdentityHost?>(value),
    );
  }
}

String _$systemIdentityHostHash() =>
    r'46c078fc5e7c99874a6783a9e97134cfa5bd2314';

@ProviderFor(icu)
final icuProvider = IcuProvider._();

final class IcuProvider extends $FunctionalProvider<Icu?, Icu?, Icu?>
    with $Provider<Icu?> {
  IcuProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'icuProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$icuHash();

  @$internal
  @override
  $ProviderElement<Icu?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Icu? create(Ref ref) {
    return icu(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Icu? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Icu?>(value),
    );
  }
}

String _$icuHash() => r'c8f7f21d9dac83192a6caa9daacad2c24c4aeb66';

@ProviderFor(browserLauncher)
final browserLauncherProvider = BrowserLauncherProvider._();

final class BrowserLauncherProvider
    extends
        $FunctionalProvider<
          Future<bool> Function(Uri uri),
          Future<bool> Function(Uri uri),
          Future<bool> Function(Uri uri)
        >
    with $Provider<Future<bool> Function(Uri uri)> {
  BrowserLauncherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'browserLauncherProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$browserLauncherHash();

  @$internal
  @override
  $ProviderElement<Future<bool> Function(Uri uri)> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<bool> Function(Uri uri) create(Ref ref) {
    return browserLauncher(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<bool> Function(Uri uri) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<bool> Function(Uri uri)>(
        value,
      ),
    );
  }
}

String _$browserLauncherHash() => r'd1714b976671c2b0e094577da5a2452f928bca4a';

@ProviderFor(exposureDirectDio)
final exposureDirectDioProvider = ExposureDirectDioProvider._();

final class ExposureDirectDioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  ExposureDirectDioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exposureDirectDioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exposureDirectDioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return exposureDirectDio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$exposureDirectDioHash() => r'7869c6619cc7e2c9ad1650a433f5c1bd00eee7dc';

@ProviderFor(exposureProxiedDio)
final exposureProxiedDioProvider = ExposureProxiedDioProvider._();

final class ExposureProxiedDioProvider
    extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  ExposureProxiedDioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exposureProxiedDioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exposureProxiedDioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return exposureProxiedDio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$exposureProxiedDioHash() =>
    r'492d769458fed39269a8f7f09ec888d641d8252a';

@ProviderFor(SystemIdentityState)
final systemIdentityStateProvider = SystemIdentityStateProvider._();

final class SystemIdentityStateProvider
    extends $AsyncNotifierProvider<SystemIdentityState, SystemIdentity> {
  SystemIdentityStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'systemIdentityStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$systemIdentityStateHash();

  @$internal
  @override
  SystemIdentityState create() => SystemIdentityState();
}

String _$systemIdentityStateHash() =>
    r'96d55d6de15b316786e29366733eeebfdbea8c0d';

abstract class _$SystemIdentityState extends $AsyncNotifier<SystemIdentity> {
  FutureOr<SystemIdentity> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<SystemIdentity>, SystemIdentity>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<SystemIdentity>, SystemIdentity>,
              AsyncValue<SystemIdentity>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Null while disconnected or before the first answer.

@ProviderFor(fingerprintExitInfo)
final fingerprintExitInfoProvider = FingerprintExitInfoProvider._();

/// Null while disconnected or before the first answer.

final class FingerprintExitInfoProvider
    extends $FunctionalProvider<IpInfo?, IpInfo?, IpInfo?>
    with $Provider<IpInfo?> {
  /// Null while disconnected or before the first answer.
  FingerprintExitInfoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fingerprintExitInfoProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fingerprintExitInfoHash();

  @$internal
  @override
  $ProviderElement<IpInfo?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IpInfo? create(Ref ref) {
    return fingerprintExitInfo(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IpInfo? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IpInfo?>(value),
    );
  }
}

String _$fingerprintExitInfoHash() =>
    r'4203146ae5e81fe99e14762ac60d0d6128b2caa6';

@ProviderFor(ipLocation)
final ipLocationProvider = IpLocationFamily._();

final class IpLocationProvider
    extends
        $FunctionalProvider<
          AsyncValue<IpLocation?>,
          IpLocation?,
          FutureOr<IpLocation?>
        >
    with $FutureModifier<IpLocation?>, $FutureProvider<IpLocation?> {
  IpLocationProvider._({
    required IpLocationFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'ipLocationProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$ipLocationHash();

  @override
  String toString() {
    return r'ipLocationProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<IpLocation?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<IpLocation?> create(Ref ref) {
    final argument = this.argument as String;
    return ipLocation(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is IpLocationProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$ipLocationHash() => r'7a365b06e16eb9b413570c17987be3a7df0004b9';

final class IpLocationFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<IpLocation?>, String> {
  IpLocationFamily._()
    : super(
        retry: null,
        name: r'ipLocationProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  IpLocationProvider call(String ip) =>
      IpLocationProvider._(argument: ip, from: this);

  @override
  String toString() => r'ipLocationProvider';
}

@ProviderFor(fingerprintExit)
final fingerprintExitProvider = FingerprintExitProvider._();

final class FingerprintExitProvider
    extends
        $FunctionalProvider<
          FingerprintExit?,
          FingerprintExit?,
          FingerprintExit?
        >
    with $Provider<FingerprintExit?> {
  FingerprintExitProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fingerprintExitProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fingerprintExitHash();

  @$internal
  @override
  $ProviderElement<FingerprintExit?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FingerprintExit? create(Ref ref) {
    return fingerprintExit(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FingerprintExit? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FingerprintExit?>(value),
    );
  }
}

String _$fingerprintExitHash() => r'48d2ff4ae31d26b89e2f4b01133a8b0017f20f43';

/// The persona the person picked, else what goes with the exit.

@ProviderFor(fingerprintExpectation)
final fingerprintExpectationProvider = FingerprintExpectationProvider._();

/// The persona the person picked, else what goes with the exit.

final class FingerprintExpectationProvider
    extends
        $FunctionalProvider<
          FingerprintExpectation?,
          FingerprintExpectation?,
          FingerprintExpectation?
        >
    with $Provider<FingerprintExpectation?> {
  /// The persona the person picked, else what goes with the exit.
  FingerprintExpectationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fingerprintExpectationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fingerprintExpectationHash();

  @$internal
  @override
  $ProviderElement<FingerprintExpectation?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FingerprintExpectation? create(Ref ref) {
    return fingerprintExpectation(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FingerprintExpectation? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FingerprintExpectation?>(value),
    );
  }
}

String _$fingerprintExpectationHash() =>
    r'40c0ee5c04b32f2ae706512ee5c9067bca8d7c62';

/// Empty until asked, and again once the traffic leaves elsewhere.

@ProviderFor(ExposureCheck)
final exposureCheckProvider = ExposureCheckProvider._();

/// Empty until asked, and again once the traffic leaves elsewhere.
final class ExposureCheckProvider
    extends $NotifierProvider<ExposureCheck, AsyncValue<Exposure?>> {
  /// Empty until asked, and again once the traffic leaves elsewhere.
  ExposureCheckProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exposureCheckProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exposureCheckHash();

  @$internal
  @override
  ExposureCheck create() => ExposureCheck();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Exposure?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Exposure?>>(value),
    );
  }
}

String _$exposureCheckHash() => r'a4267b99841f80699f4fc25e36f27f8107297699';

/// Empty until asked, and again once the traffic leaves elsewhere.

abstract class _$ExposureCheck extends $Notifier<AsyncValue<Exposure?>> {
  AsyncValue<Exposure?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Exposure?>, AsyncValue<Exposure?>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Exposure?>, AsyncValue<Exposure?>>,
              AsyncValue<Exposure?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(BrowserFingerprintCheck)
final browserFingerprintCheckProvider = BrowserFingerprintCheckProvider._();

final class BrowserFingerprintCheckProvider
    extends
        $NotifierProvider<
          BrowserFingerprintCheck,
          AsyncValue<BrowserFingerprint?>
        > {
  BrowserFingerprintCheckProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'browserFingerprintCheckProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$browserFingerprintCheckHash();

  @$internal
  @override
  BrowserFingerprintCheck create() => BrowserFingerprintCheck();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<BrowserFingerprint?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<BrowserFingerprint?>>(
        value,
      ),
    );
  }
}

String _$browserFingerprintCheckHash() =>
    r'ba75bcff16ebbb5924fd67fc3df12b4c8cbace33';

abstract class _$BrowserFingerprintCheck
    extends $Notifier<AsyncValue<BrowserFingerprint?>> {
  AsyncValue<BrowserFingerprint?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<BrowserFingerprint?>,
              AsyncValue<BrowserFingerprint?>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<BrowserFingerprint?>,
                AsyncValue<BrowserFingerprint?>
              >,
              AsyncValue<BrowserFingerprint?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(systemVersion)
final systemVersionProvider = SystemVersionProvider._();

final class SystemVersionProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  SystemVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'systemVersionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$systemVersionHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return systemVersion(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$systemVersionHash() => r'691a0736c77041db89fba618f228b4e30f55a7fe';

@ProviderFor(fingerprintReport)
final fingerprintReportProvider = FingerprintReportProvider._();

final class FingerprintReportProvider
    extends
        $FunctionalProvider<
          FingerprintReport,
          FingerprintReport,
          FingerprintReport
        >
    with $Provider<FingerprintReport> {
  FingerprintReportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fingerprintReportProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fingerprintReportHash();

  @$internal
  @override
  $ProviderElement<FingerprintReport> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FingerprintReport create(Ref ref) {
    return fingerprintReport(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FingerprintReport value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FingerprintReport>(value),
    );
  }
}

String _$fingerprintReportHash() => r'69b297fbb06caff66da2ec1bb9718714f926f7f5';
