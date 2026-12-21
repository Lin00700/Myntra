import 'package:fl_clash/common/ssh_ports.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SSH leaves by the default port, the panels and the config', () {
    const config = '''
Host one
  Port 7608
Host two
  port=2222 # moved
Host three
  Port 99999
  # Port 3333
  HostName example.com
''';
    expect(sshPortsOf(panelPorts: [22, 7608, 0], sshConfig: config), [
      22,
      2222,
      7608,
    ]);
    expect(sshPortsOf(panelPorts: const []), [22]);
  });
}
