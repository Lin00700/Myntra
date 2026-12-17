import 'dart:io';
import 'dart:typed_data';

import 'package:async/async.dart';
import 'package:fl_clash/core/desktop/concord_transport.dart';
import 'package:fl_clash/core/desktop/transport.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ipc_peer.dart';

const _token = 'transport-test-token';
const _timeout = Duration(seconds: 3);

void _send(Socket socket, List<int> body) {
  final header = ByteData(4)..setUint32(0, body.length, Endian.little);
  socket.add([...header.buffer.asUint8List(), ...body]);
}

Future<Uint8List> _receive(ChunkedStreamReader<int> reader) async {
  final header = await reader.readBytes(4).timeout(_timeout);
  final size = ByteData.sublistView(header).getUint32(0, Endian.little);
  return reader.readBytes(size).timeout(_timeout);
}

void main() {
  late ConcordTransport transport;

  setUp(() => transport = ConcordTransport());
  tearDown(() => transport.close());

  Future<Socket> dial() async {
    final socket = await Socket.connect(
      InternetAddress.loopbackIPv4,
      int.parse(transport.address),
    );
    addTearDown(socket.destroy);
    return socket;
  }

  test('authenticates the peer and frames bidirectional messages', () async {
    expect(transport.state, DesktopTransportState.idle);
    final ready = transport.events.first;
    await transport.open();
    expect(await ready, isA<TransportReady>());
    expect(transport.state, DesktopTransportState.ready);
    expect(() => transport.send([1]), throwsStateError);
    final address = transport.address;
    await transport.open();
    expect(transport.address, address);
    transport.arm(_token);
    final socket = await dial();
    final reader = ChunkedStreamReader(socket);
    final peer = CoreHandshakePeer(_token);
    final connected = transport.waitUntilConnected(_timeout);
    _send(socket, peer.opening());
    _send(socket, peer.answer(await _receive(reader)));
    expect((await connected).generation, 1);
    expect(transport.state, DesktopTransportState.connected);
    expect((await transport.waitUntilConnected(_timeout)).generation, 1);

    final next = transport.frames.first;
    _send(socket, [1, 2, 3]);
    expect(await next.timeout(_timeout), [1, 2, 3]);
    transport.send([4, 5]);
    expect(await _receive(reader), [4, 5]);

    final disconnected = transport.events.first;
    socket.destroy();
    expect(await disconnected.timeout(_timeout), isA<TransportDisconnected>());
    await reader.cancel();
    expect(transport.connection, isNull);
    await transport.reset();
    expect(transport.state, DesktopTransportState.idle);
  });

  test(
    'rejects unauthenticated and malformed traffic before delivery',
    () async {
      await transport.open();
      final unarmed = await dial();
      expect(await unarmed.toList().timeout(_timeout), isEmpty);
      await unarmed.close();
      transport.arm(_token);
      final invalid = await dial();
      _send(invalid, []);
      expect(await invalid.toList().timeout(_timeout), isEmpty);
      expect(transport.connection, isNull);
    },
  );
}
