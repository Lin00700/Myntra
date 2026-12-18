import 'dart:async';

import 'package:fl_clash/common/link.dart';
import 'package:fl_clash/common/protocol.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StreamController<Uri> links;
  late List<String> received;

  setUp(() {
    links = StreamController<Uri>.broadcast();
    received = [];
    linkManager.uriLinkStream = () => links.stream;
  });

  tearDown(() async {
    linkManager.destroy();
    await links.close();
  });

  Future<void> listen() async {
    await linkManager.initAppLinksListen(received.add);
  }

  Future<void> emit(String uri) async {
    links.add(Uri.parse(uri));
    await Future<void>.delayed(Duration.zero);
  }

  test('LinkManager is a singleton', () {
    expect(LinkManager(), same(linkManager));
  });

  test('Concord receives only its own valid web profile links', () async {
    await linkManager.initAppLinksListen(
      received.add,
      schemes: concordProtocolSchemes,
    );
    await emit('myntra://install-config?url=https://example.com/standard');
    await emit('myntra-concord://install-config?url=file:///etc/passwd');
    await emit('myntra-concord://panel?url=https://example.com/panel');
    await emit(
      'myntra-concord://install-config?url=https://example.com/concord',
    );
    expect(received, ['https://example.com/concord']);
  });

  test('standard edition ignores Concord links', () async {
    await listen();
    await emit(
      'myntra-concord://install-config?url=https://example.com/concord',
    );
    expect(received, isEmpty);
  });

  test('an install-config link reports its url', () async {
    await listen();

    await emit('myntra://install-config?url=https://example.com/a.yaml');

    expect(received, ['https://example.com/a.yaml']);
  });

  test('an install-config link without a url is ignored', () async {
    await listen();

    await emit('myntra://install-config');

    expect(received, isEmpty);
  });

  test('an install-config link with a blank url is ignored', () async {
    await listen();

    await emit('myntra://install-config?url=');
    await emit('myntra://install-config?url=%20');

    expect(received, isEmpty);
  });

  test('a malformed install-config link does not interrupt delivery', () async {
    await listen();

    await emit('myntra://install-config?url=%FF');
    await emit('myntra://install-config?url=https://example.com/a.yaml');

    expect(received, ['https://example.com/a.yaml']);
  });

  test('a link for another host is ignored', () async {
    await listen();

    await emit('myntra://open-profile?url=https://example.com/a.yaml');

    expect(received, isEmpty);
  });

  test('listening again replaces the previous subscription', () async {
    await listen();
    final first = linkManager.subscription;

    await listen();

    expect(linkManager.subscription, isNot(same(first)));

    await emit('myntra://install-config?url=https://example.com/a.yaml');

    expect(received, ['https://example.com/a.yaml']);
  });

  test('a panel link reaches the panel callback whole, and the log keeps '
      'only its scheme and host', () async {
    const link =
        'myntra://panel?url=https%3A%2F%2Fpanel.example.com'
        '&token=mtx_Q2hhbmdlTWVJbkNsZWFyVGV4dE5ldmVyX0V2ZXI';
    final panels = <String>[];
    final printed = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add(message ?? '');
    addTearDown(() => debugPrint = original);
    await linkManager.initAppLinksListen(
      received.add,
      panelCallBack: panels.add,
    );

    await emit(link);

    expect(panels, [link]);
    expect(received, isEmpty);
    expect(printed, ['[APP] onAppLink: myntra://panel']);
  });

  test('a panel link without a panel callback is dropped', () async {
    await listen();

    await emit('myntra://panel?url=https%3A%2F%2Fpanel.example.com');

    expect(received, isEmpty);
  });

  test('a pair link fires pairCallBack, ignores query params and logs only '
      'scheme and host', () async {
    var pairs = 0;
    final panels = <String>[];
    final printed = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add(message ?? '');
    addTearDown(() => debugPrint = original);
    await linkManager.initAppLinksListen(
      received.add,
      panelCallBack: panels.add,
      pairCallBack: () => pairs++,
    );

    await emit('myntra://pair');
    await emit('myntra://pair?token=mtx_should_never_be_read&secret=123');

    expect(pairs, 2);
    expect(panels, isEmpty);
    expect(received, isEmpty);
    expect(printed, [
      '[APP] onAppLink: myntra://pair',
      '[APP] onAppLink: myntra://pair',
    ]);
  });

  test('Concord fires pairCallBack for its own pair link only', () async {
    var pairs = 0;
    final panels = <String>[];
    await linkManager.initAppLinksListen(
      received.add,
      schemes: concordProtocolSchemes,
      panelCallBack: panels.add,
      pairCallBack: () => pairs++,
    );

    await emit('myntra://pair');
    await emit('myntra-concord://pair?token=mtx_should_never_be_read');
    await emit('myntra-concord://panel?url=https://example.com/panel');

    expect(pairs, 1);
    expect(panels, isEmpty);
    expect(received, isEmpty);
  });

  test('a link with a scheme the app does not claim is ignored', () async {
    await listen();

    await emit('https://install-config?url=https://example.com/a.yaml');

    expect(received, isEmpty);
  });

  group('androidLinks', () {
    const channel = MethodChannel('test/link');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    Future<void> push(String link) async {
      await messenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(MethodCall('link', link)),
        (_) {},
      );
    }

    test('delivers the held links, then pushed ones', () async {
      final calls = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return ['myntra://install-config?url=https://example.com/a.yaml'];
      });
      final uris = <Uri>[];
      final subscription = androidLinks(channel).listen(uris.add);
      await pumpEventQueue();

      await push('myntra://install-config?url=https://example.com/b.yaml');
      await pumpEventQueue();

      expect(calls, ['takeLinks']);
      expect(uris.map((uri) => uri.queryParameters['url']), [
        'https://example.com/a.yaml',
        'https://example.com/b.yaml',
      ]);
      await subscription.cancel();
    });
  });

  test('destroy stops delivery and is safe to repeat', () async {
    await listen();

    linkManager.destroy();
    linkManager.destroy();
    await emit('myntra://install-config?url=https://example.com/a.yaml');

    expect(linkManager.subscription, isNull);
    expect(received, isEmpty);
  });

  group('profileUrlFromQrCodes', () {
    test('accepts a bare url with surrounding whitespace', () {
      expect(
        profileUrlFromQrCodes([' https://example.com/sub?token=1\n']),
        'https://example.com/sub?token=1',
      );
    });

    test('unwraps the url of an install-config link for every scheme', () {
      for (final scheme in ['clash', 'clashmeta', 'myntra']) {
        expect(
          profileUrlFromQrCodes([
            '$scheme://install-config?url=https%3A%2F%2Fexample.com%2Fa.yaml',
          ]),
          'https://example.com/a.yaml',
        );
      }
    });

    test('rejects codes that carry no profile url', () {
      expect(
        profileUrlFromQrCodes([
          null,
          '',
          'plain text',
          'https://',
          'clash://install-config?url=not-a-url',
          'clash://open-profile?url=https://example.com/a.yaml',
          'other://install-config?url=https://example.com/a.yaml',
        ]),
        isNull,
      );
    });

    test('skips an install-config link with invalid UTF-8', () {
      expect(
        profileUrlFromQrCodes([
          'myntra://install-config?url=%FF',
          'https://example.com/valid.yaml',
        ]),
        'https://example.com/valid.yaml',
      );
    });

    test('accepts a proxy share link', () {
      expect(
        profileUrlFromQrCodes([
          'plain text',
          'vmess://eyJhZGQiOiIxLjIuMy40In0=',
        ]),
        'vmess://eyJhZGQiOiIxLjIuMy40In0=',
      );
    });

    test('returns the first code that carries a profile url', () {
      expect(
        profileUrlFromQrCodes([
          'plain text',
          'myntra://install-config?url=https://example.com/first.yaml',
          'https://example.com/second.yaml',
        ]),
        'https://example.com/first.yaml',
      );
    });
  });
}
