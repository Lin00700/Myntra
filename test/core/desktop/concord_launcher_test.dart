import 'package:fl_clash/core/desktop/concord_transport.dart';
import 'package:fl_clash/core/desktop/launcher.dart';
import 'package:fl_clash/core/desktop/model.dart';
import 'package:flutter_test/flutter_test.dart';

final class _HelperLease implements CoreProcessLease {
  final List<String> log;

  _HelperLease(this.sessionId, this.log);

  @override
  final String sessionId;

  @override
  int get pid => 42;

  @override
  CoreProcessOwner get owner => CoreProcessOwner.helper;

  @override
  Future<CoreProcessStopResult> stop(Duration timeout) async {
    log.add('kill');
    return const CoreProcessStopResult(stopped: true, exitConfirmed: true);
  }
}

final class _HelperLauncher implements CoreProcessLauncher {
  final log = <String>[];

  @override
  Future<CoreProcessLease> start({
    required String sessionId,
    required String address,
  }) async => _HelperLease(sessionId, log);
}

void main() {
  test('a Core the Helper started still proves who it is', () async {
    final transport = ConcordTransport();
    addTearDown(transport.close);
    await transport.open();
    final lease = await ConcordHelperLauncher(
      _HelperLauncher(),
      transport,
    ).start(sessionId: 'a' * 32, address: transport.address);
    expect(lease.sessionId, 'a' * 32);
    expect(lease.owner, CoreProcessOwner.helper);
  });

  test('the Core gets to clean up before the Helper kills it', () async {
    final log = <String>[];
    var probes = 2;
    final lease = ConcordHelperLease(
      _HelperLease('session', log),
      () => log.add('hang up'),
      isAlive: (pid) async {
        log.add('alive $pid');
        return --probes > 0;
      },
    );
    await lease.stop(const Duration(seconds: 1));
    expect(log, ['hang up', 'alive 42', 'alive 42', 'kill']);
  });
}
