import 'dart:convert';

import 'package:fl_clash/core/desktop/concord.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('imported profiles reject traffic the selector cannot handle', () {
    final config = buildConcordProfile(
      'proxies: [{name: A, type: http, server: 127.0.0.1, port: 8080}]',
      7890,
    );

    final content = jsonDecode(config.content) as Map<String, dynamic>;
    expect(content['rules'], [
      'NETWORK,TCP,Myntra-Select',
      'NETWORK,UDP,Myntra-Select',
      'MATCH,REJECT',
    ]);
  });
}
