import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';
import 'package:fl_clash/common/release_asset.dart';

import '../../tool/src/package/concord.dart';

void main() {
  test('Windows Concord uses a separate debug bundle without the Go core', () {
    final build = File('tool/concord_windows.ps1').readAsStringSync();
    final cmake = File('windows/CMakeLists.txt').readAsStringSync();
    expect(build, contains('--flavor=concord'));
    expect(build, contains(r'--build-dir=$buildDir'));
    expect(build, contains(r'$env:APPDATA = Join-Path $root'));
    expect(build, contains('--dart-define=SAFE_MODE=true'));
    expect(build, contains(r'--dart-define=CONCORD_CORE=$packagedExe'));
    expect(
      cmake,
      contains(r'CMAKE_INSTALL_CONFIG_NAME MATCHES "^(Debug|Release)$"'),
    );
    final runtime = RegExp(
      r'install\(PROGRAMS "\$\{CONCORD_EXE\}"([\s\S]*?)else\(\)'
      r'([\s\S]*?)endif\(\)\r?\n\r?\n# Copy the native assets',
    ).firstMatch(cmake);
    expect(runtime, isNotNull);
    expect(runtime![1], contains('RENAME "concord.exe"'));
    expect(runtime[1], contains('CONFIGURATIONS Debug'));
    expect(runtime[1], contains('CONFIGURATIONS Debug Release'));
    expect(runtime[1], contains('RENAME "MyntraConcordHelper.exe"'));
    expect(build, contains(r'$env:CORE_SHA256 = (Get-FileHash'));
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

  test('Concord payload check rejects nested, mixed-case legacy binaries', () {
    const payload = [
      'Myntra Concord.exe',
      'concord.exe',
      'MyntraConcordHelper.exe',
      'geodata/cn_domain.mrs',
      'geodata/cn_ip.mrs',
    ];
    expect(concordPayloadFailures(payload, ReleaseOs.windows), isEmpty);
    expect(
      concordPayloadFailures([
        ...payload,
        r'data\nested\LIBCRONET.DLL',
        'data/MyntraCore.exe',
        'MyntraHelperService.exe',
        'manifest.json',
      ], ReleaseOs.windows),
      unorderedEquals([
        'legacy payload libcronet.dll',
        'legacy payload myntracore.exe',
        'legacy payload myntrahelperservice.exe',
        'legacy payload manifest.json',
      ]),
    );
  });

  test(
    'Concord has an independent Inno installation and no legacy cleanup',
    () {
      final script = File(
        'windows/packaging/exe/concord.iss',
      ).readAsStringSync();
      expect(script, contains('AppId={{APP_ID}}'));
      expect(script, contains('CloseApplications=yes'));
      expect(
        script,
        contains('CloseApplicationsFilter={{EXECUTABLE_NAME}},concord.exe'),
      );
      expect(script, isNot(contains('sc.exe')));
      expect(script, isNot(contains('ClearStaleProxy')));
    },
  );

  test('Concord installs MSVC debug runtime only in Debug', () {
    final cmake = File('windows/CMakeLists.txt').readAsStringSync();
    final before = cmake.indexOf('function(install_concord_debug_runtime)');
    expect(cmake.substring(0, before), isNot(contains('DEBUG_LIBRARIES')));
    final debug = cmake.substring(
      before,
      cmake.indexOf('endfunction()', before),
    );
    expect(debug, contains('set(CMAKE_INSTALL_DEBUG_LIBRARIES_ONLY TRUE)'));
    expect(debug, contains('CONFIGURATIONS Debug\n'));
  });

  test('Concord uninstall only closes executables in its own install', () {
    final script = File('windows/packaging/exe/concord.iss').readAsStringSync();
    final uninstall = script.split('procedure CurUninstallStepChanged').last;
    expect(uninstall, contains('CurUninstallStep <> usUninstall'));
    expect(uninstall, contains("ExpandConstant('{app}')"));
    expect(uninstall, contains("''{{EXECUTABLE_NAME}}'', ''concord.exe''"));
    expect(uninstall, contains(r'::Combine($dir, $file)'));
    expect(uninstall, contains(r'::Equals($_.Path, $path,'));
    expect(
      uninstall,
      contains(r"if Exec(ExpandConstant('{sys}\WindowsPowerShell"),
    );
    expect(
      uninstall,
      contains('ResultCode) then\n  begin\n    if ResultCode <> 0 then'),
    );
    expect(uninstall, contains('; exit 0'));
  });

  test('Concord updates and removes its Helper service, not the other one', () {
    final script = File('windows/packaging/exe/concord.iss').readAsStringSync();
    expect(
      script,
      contains("ExpandConstant('{app}\\MyntraConcordHelper.exe')"),
    );
    final prepare = script.split('function PrepareToInstall').last;
    expect(
      prepare.indexOf('ReadHelperOwnerSid;'),
      lessThan(prepare.indexOf("RunHelper('uninstall')")),
    );
    final uninstall = script.split('procedure CurUninstallStepChanged').last;
    expect(
      uninstall,
      stringContainsInOrder([
        "RunHelper('uninstall')",
        'RegKeyExists(HKLM, StandardServiceKey)',
        "RunHelper('--release-kill-switch')",
      ]),
    );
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
