import 'package:fl_clash/enum/enum.dart' show GuardState;

import 'helper_client.dart';

final class ConcordGuardStatus {
  final GuardState state;
  final String message;
  final bool paused;
  final String? wsl;
  final int? wslPinnedAt;
  final bool strict;
  final bool installed;

  /// The standard edition set this block, and is still there to lift it.
  final bool foreign;
  final List<String> lan;

  /// What strict mode left out of the LAN list this request gave.
  final List<String> refused;

  const ConcordGuardStatus._({
    required this.state,
    required this.message,
    required this.paused,
    required this.wsl,
    required this.wslPinnedAt,
    required this.strict,
    required this.installed,
    required this.foreign,
    required this.lan,
    required this.refused,
  });

  factory ConcordGuardStatus.fromJson(Map<String, Object?> json) {
    final state = GuardState.values.asNameMap()[json['state']];
    final message = json['message'];
    final paused = json['paused'];
    final wsl = json['wsl'];
    final wslPinnedAt = json['wsl_pinned_at'];
    final strict = json['strict'];
    final installed = json['installed'];
    final foreign = json['foreign'];
    final lan = json['lan'];
    final refused = json['refused'] ?? const [];
    if (state == null ||
        message is! String ||
        paused is! bool ||
        (wsl != null && wsl != 'covered' && wsl != 'outdated') ||
        (wslPinnedAt != null && wslPinnedAt is! int) ||
        strict is! bool ||
        installed is! bool ||
        foreign is! bool ||
        lan is! List ||
        !lan.every((prefix) => prefix is String) ||
        refused is! List ||
        !refused.every((prefix) => prefix is String)) {
      throw const HelperException(
        code: 'invalidResponse',
        message: 'Helper returned an invalid Concord guard status',
      );
    }
    return ConcordGuardStatus._(
      state: state,
      message: message,
      paused: paused,
      wsl: wsl as String?,
      wslPinnedAt: wslPinnedAt as int?,
      strict: strict,
      installed: installed,
      foreign: foreign,
      lan: List<String>.unmodifiable(lan),
      refused: List<String>.unmodifiable(refused),
    );
  }
}

final class ConcordGuardClient {
  final HelperClient _helper;

  ConcordGuardClient({HelperClient? helper}) : _helper = helper ?? helperClient;

  Future<ConcordGuardStatus> status() => _request('status');

  Future<ConcordGuardStatus> engage({
    required String tunInterface,
    required List<String> lan,
    required bool strict,
  }) => _request('engage', {
    'tun_interface': tunInterface,
    'lan': lan,
    'strict': strict,
  });

  Future<ConcordGuardStatus> hold(List<String> lan) =>
      _request('hold', {'lan': lan});

  /// Only asks what strict mode refuses of [lan].
  Future<ConcordGuardStatus> checkLan(List<String> lan) =>
      _request('lan', {'lan': lan});

  Future<ConcordGuardStatus> pause() => _request('pause', const {});

  Future<ConcordGuardStatus> allowDirect() =>
      _request('allow-direct', const {});

  Future<ConcordGuardStatus> strict(List<String> lan) =>
      _request('strict', {'lan': lan});

  Future<ConcordGuardStatus> repair() => _request('repair', const {});

  Future<ConcordGuardStatus> _request(
    String action, [
    Map<String, Object?>? body,
  ]) async {
    return ConcordGuardStatus.fromJson(
      await _helper.guardRequest(action, body: body),
    );
  }
}
