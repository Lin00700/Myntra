import 'helper_client.dart';

enum ConcordGuardState { off, protected, blocked, exposed }

final class ConcordGuardStatus {
  final ConcordGuardState state;
  final String message;
  final bool paused;
  final String? wsl;
  final int? wslPinnedAt;
  final bool strict;
  final bool installed;
  final List<String> lan;

  const ConcordGuardStatus._({
    required this.state,
    required this.message,
    required this.paused,
    required this.wsl,
    required this.wslPinnedAt,
    required this.strict,
    required this.installed,
    required this.lan,
  });

  factory ConcordGuardStatus.fromJson(Map<String, Object?> json) {
    final state = switch (json['state']) {
      'off' => ConcordGuardState.off,
      'protected' => ConcordGuardState.protected,
      'blocked' => ConcordGuardState.blocked,
      'exposed' => ConcordGuardState.exposed,
      _ => null,
    };
    final message = json['message'];
    final paused = json['paused'];
    final wsl = json['wsl'];
    final wslPinnedAt = json['wsl_pinned_at'];
    final strict = json['strict'];
    final installed = json['installed'];
    final lan = json['lan'];
    if (state == null ||
        message is! String ||
        paused is! bool ||
        (wsl != null && wsl != 'covered' && wsl != 'outdated') ||
        (wslPinnedAt != null && wslPinnedAt is! int) ||
        strict is! bool ||
        installed is! bool ||
        lan is! List ||
        !lan.every((prefix) => prefix is String)) {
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
      lan: List<String>.unmodifiable(lan),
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

  Future<ConcordGuardStatus> pause() => _request('pause', const {});

  Future<ConcordGuardStatus> release() => _request('release', const {});

  Future<ConcordGuardStatus> setStrict(bool enabled) =>
      _request('strict', {'enabled': enabled});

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
