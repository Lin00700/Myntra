import 'package:fl_clash/common/cidr.dart';
import 'package:fl_clash/common/function.dart';
import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';

import '../method.dart';
import 'concord_guard.dart';
import 'helper_client.dart';

const _tunRetry = Duration(milliseconds: 100);
const _statusLifetime = Duration(seconds: 5);

/// `core/guard.go` for Concord, whose block the Helper keeps. A run that fails
/// holds the block, and only a stop opens it.
final class ConcordRunGuard {
  final ConcordGuardClient _client;
  final void Function(GuardStatus status) _publish;
  final Duration _tunWait;
  final _commands = SerialTaskScheduler();
  List<String> _lan = const [];
  String? _interface;
  bool _paused = false;
  GuardStatus _status = const GuardStatus();
  final _sinceRead = Stopwatch();

  ConcordRunGuard(
    this._client, {
    required void Function(GuardStatus status) publish,
    Duration tunWait = const Duration(seconds: 2),
  }) : _publish = publish,
       _tunWait = tunWait;

  /// Whether the block stands for a run, which a failed run still is.
  bool get engaged => _interface != null;

  List<String> get lan => _lan;

  /// A new Core begins with no run; the old one's block stays until a stop.
  void forget() => _interface = null;

  Future<void> engage(String interface) => _commands.run(() async {
    _interface = interface;
    await _engage();
  });

  Future<void> hold() => _commands.run(() async {
    if (engaged) await _hold();
  });

  /// With no run of its own to stop, it leaves a block that guards another
  /// edition's run.
  Future<void> open() => _commands.run(() async {
    final ownRun = engaged;
    _interface = null;
    try {
      final current = await _client.status();
      if (!ownRun && current.state == GuardState.protected) {
        _show(current);
      } else if (current.strict) {
        await _hold();
      } else if (!current.installed) {
        _show(current);
      } else if (_paused) {
        _set(GuardStatus(state: GuardState.blocked, paused: _paused));
      } else {
        _show(await _client.pause());
      }
    } on HelperException catch (error) {
      if (ownRun) {
        _fail(GuardState.blocked, error);
      } else {
        _set(GuardStatus(paused: _paused));
      }
    }
  });

  Future<GuardStatus> status({bool cached = true}) => _commands.run(() async {
    if (cached &&
        _sinceRead.isRunning &&
        _sinceRead.elapsed < _statusLifetime) {
      return _status;
    }
    try {
      var current = await _client.status();
      if (engaged && current.state != GuardState.protected) {
        current = await _reengaged() ?? current;
      }
      _show(current);
    } on HelperException catch (error) {
      if (!engaged) {
        _set(GuardStatus(paused: _paused));
      } else if (_status.state == GuardState.off) {
        _fail(GuardState.exposed, error);
      }
    }
    return _status;
  });

  /// The app keeps the pause where the user can write, so a held block
  /// refuses it.
  Future<void> setPaused(bool paused) => _commands.run(() async {
    ConcordGuardStatus? current;
    try {
      current = await _client.status();
    } on HelperException catch (_) {}
    final strict = current?.strict ?? false;
    if (paused && strict) {
      throw const CoreMethodException(
        code: 'strict_pause_refused',
        message: 'strict mode cannot be paused',
      );
    }
    if (paused && (current?.installed ?? false)) {
      throw const CoreMethodException(
        code: 'guard_held',
        message:
            'the block is still in place: pausing takes the '
            "administrator's release first",
      );
    }
    _paused = paused;
    if (engaged) return;
    if (strict) {
      await _hold();
    } else if (paused) {
      _set(const GuardStatus(paused: true));
    }
  });

  Future<void> setStrict(bool on) => _commands.run(() async {
    if (!on) {
      if ((await _client.status()).strict) {
        throw const CoreMethodException(
          code: 'strict_needs_admin',
          message: 'turning strict mode off takes an administrator',
        );
      }
      return;
    }
    await _client.strict(_lan);
    _paused = false;
    await (engaged ? _engage() : _hold());
  });

  Future<void> allowDirect() => _commands.run(() async {
    if (!(await _client.status()).strict) {
      throw const CoreMethodException(
        code: 'strict_off',
        message: 'strict mode is off',
      );
    }
    if (engaged) {
      throw const CoreMethodException(
        code: 'strict_running',
        message: 'direct access waits for the run to stop',
      );
    }
    try {
      _show(await _client.allowDirect());
    } on HelperException catch (error) {
      if (error.code == 'guardRefused') {
        throw CoreMethodException(
          code: 'strict_no_allowance',
          message: error.message,
        );
      }
      _fail(GuardState.blocked, error);
      rethrow;
    }
  });

  /// The refused entries go back as the app wrote them, so it can drop them.
  Future<void> setLan(List<String> entries) => _commands.run(() async {
    _lan = List.unmodifiable(entries);
    final List<String> beyond;
    try {
      final current = await _client.status();
      if (!engaged && (!current.strict || current.paused)) return;
      beyond = await (engaged ? _engage() : _hold());
    } on HelperException catch (_) {
      return;
    }
    final refused = [
      for (final entry in entries)
        if (beyond.any((cidr) => isSameCidr(cidr, entry))) entry,
    ];
    if (refused.isEmpty) return;
    _lan = List.unmodifiable(entries.where((e) => !refused.contains(e)));
    throw CoreMethodException(
      code: 'strict_lan_refused',
      message: 'strict mode keeps to the local networks it was turned on with',
      details: refused,
    );
  });

  /// The TUN can come up a moment after its Core says so. Without one the
  /// block closes, so the gap blocks rather than leaks.
  Future<List<String>> _engage() async {
    final waited = Stopwatch()..start();
    while (true) {
      try {
        final status = await _client.engage(
          tunInterface: _interface!,
          lan: _lan,
          strict: false,
        );
        _show(status);
        return status.refused;
      } on HelperException catch (error) {
        if (error.code != 'invalidRequest') {
          _fail(GuardState.exposed, error);
          return const [];
        }
        if (waited.elapsed >= _tunWait) return _hold(message: error.message);
        await Future<void>.delayed(_tunRetry);
      }
    }
  }

  Future<ConcordGuardStatus?> _reengaged() async {
    try {
      return await _client.engage(
        tunInterface: _interface!,
        lan: _lan,
        strict: false,
      );
    } on HelperException catch (_) {
      return null;
    }
  }

  Future<List<String>> _hold({String message = ''}) async {
    try {
      final status = await _client.hold(_lan);
      _show(status, message: message);
      return status.refused;
    } on HelperException catch (error) {
      _fail(GuardState.exposed, error);
      return const [];
    }
  }

  void _show(ConcordGuardStatus status, {String message = ''}) {
    final state = status.paused ? GuardState.off : status.state;
    _set(
      GuardStatus(
        state: engaged && state == GuardState.off ? GuardState.exposed : state,
        message: message.isEmpty ? status.message : message,
        paused: _paused,
        wsl: status.wsl ?? '',
        wslPinnedAt: status.wslPinnedAt ?? 0,
        strict: status.strict,
      ),
    );
  }

  void _fail(GuardState state, HelperException error) {
    commonPrint.log(
      'Concord guard: ${error.code}: ${error.message}',
      logLevel: LogLevel.error,
    );
    _set(_status.copyWith(state: state, message: error.message));
  }

  void _set(GuardStatus status) {
    _sinceRead
      ..reset()
      ..start();
    if (status == _status) return;
    _status = status;
    _publish(status);
  }
}
