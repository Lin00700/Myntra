import 'package:dio/dio.dart';
import 'package:fl_clash/core/desktop/concord_guard.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';

/// Keeps the Helper's block as `killswitch/mod.rs` does, so a test reads what
/// the machine would let out.
final class FakeConcordHelper {
  final requests = <String>[];
  String state = 'off';
  String? interface;
  List<Object?> lan = const [];
  List<Object?>? sshPorts;
  List<Object?>? strictLan;
  bool allowance = false;
  bool paused = false;
  bool installed = false;
  bool foreign = false;
  bool reachable = true;

  /// How many engage requests come before the TUN is there.
  int tunLate = 0;
  String? engageError;

  late final helper = HelperClient(
    dio: Dio()..interceptors.add(InterceptorsWrapper(onRequest: _answer)),
    baseUrl: 'http://localhost:47890',
  );
  late final client = ConcordGuardClient(helper: helper);

  void _answer(RequestOptions options, RequestInterceptorHandler handler) {
    if (!reachable) {
      return handler.reject(
        DioException.connectionError(requestOptions: options, reason: 'gone'),
      );
    }
    final route = options.uri.pathSegments.last;
    if (route != 'status' && route != 'lan') requests.add(route);
    final (status, data) = _serve(route, options.data as Map?);
    if (status == 200) {
      return handler.resolve(
        Response(requestOptions: options, statusCode: status, data: data),
      );
    }
    handler.reject(
      DioException.badResponse(
        statusCode: status,
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: status,
          data: data,
        ),
      ),
    );
  }

  (int, Object?) _refuse(int status, String code) =>
      (status, {'code': code, 'message': code});

  (int, Object?) _serve(String route, Map? body) {
    var refused = <Object?>[];
    void take(List<Object?> requested) {
      final allowed = strictLan;
      refused = [
        for (final entry in requested)
          if (allowed != null && !allowed.contains(entry)) entry,
      ];
      lan = [...requested.where((entry) => !refused.contains(entry))];
      installed = true;
      foreign = false;
      paused = false;
    }

    switch (route) {
      case 'lan':
        final allowed = strictLan;
        refused = [
          for (final entry in body!['lan'] as List)
            if (allowed != null && !allowed.contains(entry)) entry,
        ];
      case 'engage':
        if (tunLate-- > 0) return _refuse(400, 'invalidRequest');
        if (engageError case final error?) return _refuse(500, error);
        take(body!['lan'] as List);
        interface = body['tun_interface'] as String;
        sshPorts = body['ssh_ports'] as List?;
        state = 'protected';
      case 'hold':
        take(body!['lan'] as List);
        state = 'blocked';
      case 'strict':
        strictLan ??= body!['lan'] as List;
        installed = true;
        if (state != 'protected') state = 'blocked';
      case 'pause':
        if (strictLan != null) return _refuse(403, 'guardRefused');
        paused = true;
        state = 'exposed';
      case 'allow-direct':
        if (!allowance) return _refuse(403, 'guardRefused');
        allowance = false;
        paused = true;
        state = 'exposed';
    }
    return (
      200,
      {
        'state': state,
        'paused': paused,
        'wsl': null,
        'wsl_pinned_at': null,
        'strict': strictLan != null,
        'installed': installed,
        'foreign': foreign,
        'lan': lan,
        'refused': refused,
      },
    );
  }
}
