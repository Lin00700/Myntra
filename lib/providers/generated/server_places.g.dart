// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../server_places.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(serverPlaces)
final serverPlacesProvider = ServerPlacesProvider._();

final class ServerPlacesProvider
    extends
        $FunctionalProvider<
          List<ServerPlace>,
          List<ServerPlace>,
          List<ServerPlace>
        >
    with $Provider<List<ServerPlace>> {
  ServerPlacesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serverPlacesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serverPlacesHash();

  @$internal
  @override
  $ProviderElement<List<ServerPlace>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<ServerPlace> create(Ref ref) {
    return serverPlaces(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ServerPlace> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ServerPlace>>(value),
    );
  }
}

String _$serverPlacesHash() => r'95dff0545321590558b3d7ee75ea849370654456';

/// The place in use and its node, or null where the list shows neither.

@ProviderFor(selectedPlace)
final selectedPlaceProvider = SelectedPlaceProvider._();

/// The place in use and its node, or null where the list shows neither.

final class SelectedPlaceProvider
    extends
        $FunctionalProvider<
          ({Proxy node, ServerPlace place})?,
          ({Proxy node, ServerPlace place})?,
          ({Proxy node, ServerPlace place})?
        >
    with $Provider<({Proxy node, ServerPlace place})?> {
  /// The place in use and its node, or null where the list shows neither.
  SelectedPlaceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedPlaceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedPlaceHash();

  @$internal
  @override
  $ProviderElement<({Proxy node, ServerPlace place})?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ({Proxy node, ServerPlace place})? create(Ref ref) {
    return selectedPlace(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({Proxy node, ServerPlace place})? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<({Proxy node, ServerPlace place})?>(
        value,
      ),
    );
  }
}

String _$selectedPlaceHash() => r'69d4249dc321d953a66aa3e2061f31f48f71856c';
