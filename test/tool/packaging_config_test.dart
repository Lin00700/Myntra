import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

void main() {
  test('Windows Concord uses a separate debug bundle without the Go core', () {
    final build = File('tool/concord_windows.ps1').readAsStringSync();
    final cmake = File('windows/CMakeLists.txt').readAsStringSync();
    expect(build, contains('--flavor=concord'));
    expect(build, contains(r'--build-dir=$buildDir'));
    expect(build, contains(r'$env:APPDATA = Join-Path $root'));
    expect(build, contains('--dart-define=SAFE_MODE=true'));
    expect(build, contains(r'--dart-define=CONCORD_CORE=$packagedExe'));
    final runtime = RegExp(
      r'install\(PROGRAMS "\$\{CONCORD_EXE\}"([\s\S]*?)else\(\)'
      r'([\s\S]*?)endif\(\)\r?\n\r?\n# Copy the native assets',
    ).firstMatch(cmake);
    expect(runtime, isNotNull);
    expect(runtime![1], contains('RENAME "concord.exe"'));
    expect(runtime[1], contains('CONFIGURATIONS Debug'));
    for (final legacy in [
      'MyntraCore.exe',
      'MyntraHelperService.exe',
      'libcronet.dll',
      'manifest.json',
      'EnableLoopback.exe',
    ]) {
      expect(runtime[1], isNot(contains(legacy)));
      expect(runtime[2], contains(legacy));
    }
  });

  group('Linux packaging teardown', () {
    for (final format in ['deb', 'rpm']) {
      test('$format removes the Helper unit only on a real uninstall', () {
        final config =
            loadYaml(
                  File(
                    'linux/packaging/$format/make_config.yaml',
                  ).readAsStringSync(),
                )
                as YamlMap;
        final scripts = (config['postuninstall_scripts'] as YamlList)
            .cast<String>();

        expect(scripts.first, contains('exit 0'));
        expect(
          scripts,
          contains('rm -f /etc/systemd/system/flclash-helper.service'),
        );
        expect(
          scripts.any((script) => script.contains('systemctl daemon-reload')),
          isTrue,
        );
      });
    }
  });

  test('rpm keeps the Core bytes the Helper was built against', () {
    final config =
        loadYaml(
              File('linux/packaging/rpm/make_config.yaml').readAsStringSync(),
            )
            as YamlMap;
    final macros = (config['spec_macros'] as YamlList).cast<String>();

    expect(macros, contains('%global debug_package %{nil}'));
    expect(macros, contains('%global __os_install_post %{nil}'));
  });
}
