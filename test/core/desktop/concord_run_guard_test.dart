import 'package:fl_clash/core/desktop/concord_run_guard.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_concord_helper.dart';

Matcher _refusal(String code) =>
    throwsA(isA<CoreMethodException>().having((e) => e.code, 'code', code));

void main() {
  late FakeConcordHelper helper;
  late List<GuardState> published;
  late ConcordRunGuard guard;

  setUp(() {
    helper = FakeConcordHelper();
    published = [];
    guard = ConcordRunGuard(
      helper.client,
      publish: (status) => published.add(status.state),
      tunWait: const Duration(milliseconds: 250),
    );
  });

  Future<GuardState> state() async => (await guard.status(cached: false)).state;

  test('a run is protected, and its stop lets the machine out', () async {
    await guard.setLan(['192.168.1.0/24']);
    expect(helper.requests, isEmpty);
    await guard.engage('utun64');
    expect(helper.interface, 'utun64');
    expect(helper.lan, ['192.168.1.0/24']);
    expect(await state(), GuardState.protected);
    await guard.open();
    expect(helper.paused, isTrue);
    expect(await state(), GuardState.off);
    expect(published, [GuardState.protected, GuardState.off]);
  });

  test('a failed run stays blocked until it is stopped', () async {
    await guard.hold();
    expect(helper.requests, isEmpty);
    await guard.engage('utun64');
    await guard.hold();
    expect(guard.engaged, isTrue);
    expect(helper.state, 'blocked');
    await guard.open();
    expect(guard.engaged, isFalse);
    expect(await state(), GuardState.off);
  });

  test('a TUN that comes up late is waited for', () async {
    helper.tunLate = 1;
    await guard.engage('utun64');
    expect(helper.requests, ['engage', 'engage']);
    expect(await state(), GuardState.protected);
  });

  test('a run whose TUN never comes up is blocked, not exposed', () async {
    helper.tunLate = 100;
    await guard.engage('utun64');
    expect(helper.requests.last, 'hold');
    expect(published, [GuardState.blocked]);
    helper.tunLate = 0;
    expect(await state(), GuardState.protected);
  });

  test('a run the Helper cannot guard says it is exposed', () async {
    helper.engageError = 'guardFailed';
    await guard.engage('utun64');
    expect(published, [GuardState.exposed]);
    expect((await guard.status()).message, 'guardFailed');
  });

  test('without the Helper there is nothing to open or hold', () async {
    helper.reachable = false;
    await guard.setLan(['10.0.0.0/8']);
    await guard.setPaused(true);
    await guard.open();
    expect(await state(), GuardState.off);
    expect((await guard.status()).paused, isTrue);
  });

  test("a stop leaves another edition's live run alone", () async {
    helper
      ..installed = true
      ..state = 'protected';
    await guard.open();
    expect(helper.requests, isEmpty);
    helper.state = 'blocked';
    await guard.open();
    expect(helper.requests, ['pause']);
  });

  test('strict mode holds the block after a stop', () async {
    await guard.setLan(['192.168.1.0/24']);
    await guard.setStrict(true);
    expect(await state(), GuardState.blocked);
    await guard.engage('utun64');
    await guard.open();
    expect(helper.requests.last, 'hold');
    expect(await state(), GuardState.blocked);
    await expectLater(guard.setPaused(true), _refusal('strict_pause_refused'));
    await expectLater(guard.setStrict(false), _refusal('strict_needs_admin'));
  });

  test('strict mode names the LAN entries it refused', () async {
    await guard.setLan(['192.168.1.0/24']);
    await guard.setStrict(true);
    await expectLater(
      guard.setLan(['192.168.1.0/24', '10.0.0.0/8']),
      throwsA(
        isA<CoreMethodException>()
            .having((e) => e.code, 'code', 'strict_lan_refused')
            .having((e) => e.details, 'details', ['10.0.0.0/8']),
      ),
    );
    expect(guard.lan, ['192.168.1.0/24']);
  });

  test('direct access takes strict mode, a stop and an allowance', () async {
    await expectLater(guard.allowDirect(), _refusal('strict_off'));
    await guard.setStrict(true);
    await guard.engage('utun64');
    await expectLater(guard.allowDirect(), _refusal('strict_running'));
    await guard.open();
    await expectLater(guard.allowDirect(), _refusal('strict_no_allowance'));
    helper.allowance = true;
    await guard.allowDirect();
    expect(await state(), GuardState.off);
  });

  test('a block still in place refuses the pause', () async {
    await guard.engage('utun64');
    await expectLater(guard.setPaused(true), _refusal('guard_held'));
  });
}
