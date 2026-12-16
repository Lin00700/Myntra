import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'concord.dart';

final class ConcordCheck {
  final ConcordDesktop core;

  const ConcordCheck(this.core);

  Future<int> run() async {
    final origin = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    var hits = 0;
    origin.listen((request) {
      hits++;
      request.response.write('Myntra:$hits');
      unawaited(request.response.close());
    });
    try {
      final reservation = await ServerSocket.bind(
        InternetAddress.loopbackIPv4,
        0,
      );
      final port = reservation.port;
      await reservation.close();
      final uri = Uri.http('127.0.0.1:${origin.port}', '/check');
      await core.forwardLocal(
        proxyPort: port,
        originPort: origin.port,
        whileRunning: () async {
          if (await _fetch(uri, port) != 'Myntra:1' || hits != 1) {
            throw StateError('Unexpected loopback response');
          }
        },
      );
      // Use the same route with a fresh connection after confirmed process exit.
      try {
        await _fetch(uri, port);
      } on SocketException {
        if (hits == 1) {
          return port;
        }
      }
      throw StateError('Request did not fail closed after Concord stopped');
    } finally {
      await origin.close(force: true);
    }
  }

  Future<String> _fetch(Uri uri, int port) async {
    const timeout = Duration(seconds: 5);
    final client = HttpClient()
      ..connectionTimeout = timeout
      ..findProxy = (_) => 'PROXY 127.0.0.1:$port';
    try {
      final request = await client.getUrl(uri).timeout(timeout);
      request.followRedirects = false;
      final response = await request.close().timeout(timeout);
      return await utf8.decoder.bind(response).join().timeout(timeout);
    } finally {
      client.close(force: true);
    }
  }
}
