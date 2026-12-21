import 'dart:async';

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
  final Duration _recheckInterval;
  final _commands = SerialTaskScheduler();
  List<String> _lan = const [];
  List<int> _sshPorts = const [22];
  Set<int> _nodePorts = const {};
  String? _interface;
  bool _left = false;
  bool _paused = false;
  bool _unanswered = false;
  Timer? _recheck;
  GuardStatus _status = const GuardStatus();
  final _sinceRead = Stopwatch();

  ConcordRunGuard(
    this._client, {
    required void Function(GuardStatus status) publish,
    Duration tunWait = const Duration(seconds: 2),
    Duration recheckInterval = const Duration(seconds: 5),
  }) : _publish = publish,
       _tunWait = tunWait,
       _recheckInterval = recheckInterval;

  bool get engaged => _interface != null;

  /// Whether a block stands that only a stop opens: a run's, a failed one's, or
  /// one an earlier run left behind.
  bool get holdsRun => engaged || _left;

  List<String> get lan => _lan;

  /// Blocking a port a node listens on would cut the Core off from it.
  set nodePorts(Set<int> ports) => _nodePorts = Set.unmodifiable(ports);

  List<int> get _guardedSshPorts => [
    for (final port in _sshPorts)
      if (!_nodePorts.contains(port)) port,
  ];

  /// A new Core begins with no run; the old one's block stays until a stop.
  void forget() {
    _interface = null;
    _left = false;
    _recheck?.cancel();
    _recheck = null;
  }

  /// The standard edition can lift the block they share, so it is read again
  /// while the run lasts, whatever is on screen.
  Future<void> engage(String interface) => _commands.run(() async {
    _interface = interface;
    _left = false;
    _recheck ??= Timer.periodic(_recheckInterval, (_) {
      if (_sinceRead.elapsed < _recheckInterval) return;
      unawaited(status(cached: false));
    });
    await _engage();
  });

  /// For a run that ends or fails to start without a stop.
  Future<void> hold() => _commands.run(() async {
    if (engaged) {
      await _hold();
      return;
    }
    try {
      final current = await _client.status();
      _left =
          current.state == GuardState.blocked &&
          !current.strict &&
          !current.foreign;
      _show(current);
    } on HelperException catch (_) {}
  });

  /// It leaves a block that guards the standard edition's run.
  Future<void> open() => _commands.run(() async {
    final ownRun = holdsRun;
    forget();
    try {
      final current = await _client.status();
      if (current.foreign ||
          !ownRun && current.state == GuardState.protected ||
          !current.installed) {
        _show(current);
      } else if (current.strict) {
        await _hold();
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
      if (!holdsRun) {
        _set(GuardStatus(paused: _paused));
      } else if (_unanswered || _status.state == GuardState.off) {
        _fail(GuardState.exposed, error);
      }
      _unanswered = true;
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
      current!.foreign ? _show(current) : await _hold();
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

  /// Strict mode holds SSH on these ports to the tunnel and the LAN.
  Future<void> setSshPorts(List<int> ports) => _commands.run(() async {
    _sshPorts = List.unmodifiable(ports);
    if (engaged) await _engage();
  });

  /// The refused entries go back as the app wrote them, so it can drop them.
  Future<void> setLan(List<String> entries) => _commands.run(() async {
    _lan = List.unmodifiable(entries);
    final List<String> refused;
    try {
      final current = await _client.checkLan(_lan);
      refused = [
        for (final entry in entries)
          if (current.refused.any((cidr) => isSameCidr(cidr, entry))) entry,
      ];
      _lan = List.unmodifiable(entries.where((e) => !refused.contains(e)));
      if (engaged) {
        await _engage();
      } else if (current.strict && !current.paused && !current.foreign) {
        await _hold();
      }
    } on HelperException catch (_) {
      return;
    }
    if (refused.isEmpty) return;
    throw CoreMethodException(
      code: 'strict_lan_refused',
      message: 'strict mode keeps to the local networks it was turned on with',
      details: refused,
    );
  });

  /// The TUN can come up a moment after its Core says so. Without one the
  /// block closes, so the gap blocks rather than leaks.
  Future<void> _engage() async {
    final waited = Stopwatch()..start();
    while (true) {
      try {
        final status = await _client.engage(
          tunInterface: _interface!,
          lan: _lan,
          strict: false,
          sshPorts: _guardedSshPorts,
        );
        return _show(status);
      } on HelperException catch (error) {
        if (error.code != 'invalidRequest') {
          return _fail(GuardState.exposed, error);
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
        sshPorts: _guardedSshPorts,
      );
    } on HelperException catch (_) {
      return null;
    }
  }

  Future<void> _hold({String message = ''}) async {
    try {
      _show(await _client.hold(_lan), message: message);
    } on HelperException catch (error) {
      _fail(GuardState.exposed, error);
    }
  }

  void _show(ConcordGuardStatus status, {String message = ''}) {
    _unanswered = false;
    final state = status.paused ? GuardState.off : status.state;
    _set(
      GuardStatus(
        state: holdsRun && state == GuardState.off ? GuardState.exposed : state,
        message: message,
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
