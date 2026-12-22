// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../node_countries.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The country each node was last seen leaving from, kept across launches.

@ProviderFor(NodeCountries)
final nodeCountriesProvider = NodeCountriesProvider._();

/// The country each node was last seen leaving from, kept across launches.
final class NodeCountriesProvider
    extends $NotifierProvider<NodeCountries, Map<String, String>> {
  /// The country each node was last seen leaving from, kept across launches.
  NodeCountriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nodeCountriesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nodeCountriesHash();

  @$internal
  @override
  NodeCountries create() => NodeCountries();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, String>>(value),
    );
  }
}

String _$nodeCountriesHash() => r'1841588fc46d54b332b2f94806bd8c4f811d0f74';

/// The country each node was last seen leaving from, kept across launches.

abstract class _$NodeCountries extends $Notifier<Map<String, String>> {
  Map<String, String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Map<String, String>, Map<String, String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<String, String>, Map<String, String>>,
              Map<String, String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
