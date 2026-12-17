import 'dart:convert';

import 'package:fl_clash/core/desktop/concord_session_rpc.dart';
import 'package:fl_clash/core/method.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeDesktopCoreTransport transport;
  late ConcordRpc rpc;

  setUp(() {
    transport = FakeDesktopCoreTransport.connected();
    rpc = ConcordRpc(transport);
  });

  tearDown(() async {
    await rpc.close();
    await transport.close();
  });

  ConcordJson sent(int index) =>
      jsonDecode(transport.sentMessages[index]) as ConcordJson;

  void reply(int index, ConcordJson result) => transport.addJson({
    'jsonrpc': '2.0',
    'id': sent(index)['id'],
    'result': result,
  });

  void event(ConcordJson params) => transport.addJson({
    'jsonrpc': '2.0',
    'method': '\$/event',
    'params': params,
  });

  test(
    'matches out-of-order results and typed errors to their requests',
    () async {
      final first = rpc.call('config.apply');
      final second = rpc.call('core.capabilities');
      final rejected = expectLater(
        first,
        throwsA(
          isA<ConcordRpcError>()
              .having((error) => error.method, 'method', 'config.apply')
              .having((error) => error.code, 'kind', 'rejected')
              .having((error) => error.fellBack, 'fell back', true),
        ),
      );
      reply(1, {'implementation': 'concord'});
      transport.addJson({
        'jsonrpc': '2.0',
        'id': sent(0)['id'],
        'error': {
          'code': -32011,
          'message': 'rejected',
          'data': {'kind': 'rejected', 'fellBack': true},
        },
      });
      expect(await second, {'implementation': 'concord'});
      await rejected;
    },
  );

  test(
    'delivers snapshot and events, replenishes credit and resubscribes',
    () async {
      final values = <Object?>[];
      final watch = rpc.watch('engine.state').listen(values.add);
      reply(0, {'sub': 20, 'snapshot': 'configured'});
      event({
        'sub': 20,
        'seq': 1,
        'data': ['running'],
      });
      await Future<void>.delayed(Duration.zero);
      expect(values, ['configured', 'running']);
      expect(sent(1)['method'], '\$/credit');
      expect(sent(1)['params'], {'sub': 20, 'n': 1});
      event({'sub': 20, 'seq': 2, 'resync': true});
      await Future<void>.delayed(Duration.zero);
      expect(sent(2)['method'], '\$/cancel');
      expect(sent(2)['params'], {'id': sent(0)['id']});
      expect(sent(3)['method'], 'engine.state');
      reply(3, {'sub': 21, 'snapshot': 'stopped'});
      await Future<void>.delayed(Duration.zero);
      expect(values, ['configured', 'running', 'stopped']);
      await watch.cancel();
      expect(sent(4)['params'], {'id': sent(3)['id']});
    },
  );

  test(
    'disconnect fails in-flight calls without waiting for a timeout',
    () async {
      final pending = expectLater(
        rpc.call('config.apply'),
        throwsA(
          isA<CoreMethodException>().having(
            (error) => error.isCoreUnavailable,
            'unavailable',
            true,
          ),
        ),
      );
      transport.disconnect(1);
      await pending;
    },
  );
}
