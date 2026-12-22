// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../node_exits.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Where each node was last seen leaving from, kept across launches.

@ProviderFor(NodeExits)
final nodeExitsProvider = NodeExitsProvider._();

/// Where each node was last seen leaving from, kept across launches.
final class NodeExitsProvider
    extends $NotifierProvider<NodeExits, Map<String, NodeExit>> {
  /// Where each node was last seen leaving from, kept across launches.
  NodeExitsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nodeExitsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nodeExitsHash();

  @$internal
  @override
  NodeExits create() => NodeExits();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, NodeExit> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, NodeExit>>(value),
    );
  }
}

String _$nodeExitsHash() => r'1f38c89117573d42679f1b6c83f4adffe972f539';

/// Where each node was last seen leaving from, kept across launches.

abstract class _$NodeExits extends $Notifier<Map<String, NodeExit>> {
  Map<String, NodeExit> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Map<String, NodeExit>, Map<String, NodeExit>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<String, NodeExit>, Map<String, NodeExit>>,
              Map<String, NodeExit>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
