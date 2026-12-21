import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';
import 'package:fl_clash/common/release_asset.dart';

import '../../tool/src/package/concord.dart';
import '../../tool/src/package/context.dart';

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

  group('Concord Linux packaging configuration', () {
    test('payload and RPM listing checks enforce SELinux-safe layout', () {
      const payload = [
        '/usr/libexec/myntra-concord/myntra-concord',
        '/usr/libexec/myntra-concord/concord',
        '/usr/libexec/myntra-concord/MyntraConcordHelper',
        '/usr/libexec/myntra-concord/geodata/cn_domain.mrs',
        '/usr/libexec/myntra-concord/geodata/cn_ip.mrs',
        '/usr/bin/myntra-concord',
        '/usr/share/applications/io.github.link2theworld.myntra.concord.desktop',
        '/usr/share/icons/hicolor/256x256/apps/myntra-concord.png',
        '/usr/share/pixmaps/myntra-concord.png',
        '/etc/yum.repos.d/myntra-concord.repo',
        '/etc/pki/rpm-gpg/RPM-GPG-KEY-myntra-concord',
      ];
      expect(concordPayloadFailures(payload, ReleaseOs.linux), isEmpty);
      expect(concordRpmListingFailures(payload), isEmpty);
      expect(
        concordRpmListingFailures(
          payload.where((path) => !path.startsWith('/etc/')),
        ),
        unorderedEquals([
          'missing Concord RPM path /etc/yum.repos.d/myntra-concord.repo',
          'missing Concord RPM path /etc/pki/rpm-gpg/RPM-GPG-KEY-myntra-concord',
        ]),
      );
      expect(
        concordRpmListingFailures([
          ...payload,
          '/opt/myntra-concord/FlClash',
          '/usr/libexec/myntra-concord/MyntraCore',
          '/usr/libexec/myntra-concord/manifest.json',
        ]),
        unorderedEquals([
          'legacy payload flclash',
          'legacy payload myntracore',
          'legacy payload manifest.json',
          'forbidden Concord RPM path /opt/myntra-concord/FlClash',
        ]),
      );
    });

    test('deb listing check reads dpkg-deb --contents and conffiles', () {
      String row(String mode, String path, {int size = 0}) =>
          '$mode root/root ${'$size'.padLeft(9)} 2026-12-21 10:00 .$path';
      final listing = [
        row('drwxr-xr-x', '/'),
        row('drwxr-xr-x', '/etc/'),
        row('drwxr-xr-x', '/etc/apt/sources.list.d/'),
        row('-rw-r--r--', '/etc/apt/sources.list.d/myntra-concord.sources'),
        row('drwxr-xr-x', '/usr/bin/'),
        '${row('lrwxrwxrwx', '/usr/bin/myntra-concord')} -> ../libexec/myntra-concord/myntra-concord',
        row('drwxr-xr-x', '/usr/libexec/myntra-concord/'),
        row('-rwxr-xr-x', '/usr/libexec/myntra-concord/myntra-concord'),
        row('-rwxr-xr-x', '/usr/libexec/myntra-concord/concord'),
        row('-rwxr-xr-x', '/usr/libexec/myntra-concord/MyntraConcordHelper'),
        row('-rw-r--r--', '/usr/libexec/myntra-concord/geodata/cn_domain.mrs'),
        row('-rw-r--r--', '/usr/libexec/myntra-concord/geodata/cn_ip.mrs'),
        row(
          '-rw-r--r--',
          '/usr/libexec/myntra-concord/data/flutter_assets/My Asset.png',
        ),
        row(
          '-rw-r--r--',
          '/usr/share/applications/io.github.link2theworld.myntra.concord.desktop',
        ),
        row(
          '-rw-r--r--',
          '/usr/share/icons/hicolor/256x256/apps/myntra-concord.png',
        ),
        row('-rw-r--r--', '/usr/share/keyrings/myntra-concord.asc'),
        row('-rw-r--r--', '/usr/share/pixmaps/myntra-concord.png', size: 512),
      ].join('\n');
      const conffiles = '/etc/apt/sources.list.d/myntra-concord.sources';

      final entries = debContentsEntries(listing);
      expect(entries['/usr/bin/myntra-concord'], 'l');
      expect(entries['/usr/libexec/myntra-concord'], 'd');
      expect(entries['/usr/share/pixmaps/myntra-concord.png'], '-');
      expect(
        entries,
        contains(
          '/usr/libexec/myntra-concord/data/flutter_assets/My Asset.png',
        ),
      );
      expect(entries, contains('/'));
      expect(concordDebListingFailures(listing, conffiles: conffiles), isEmpty);

      expect(
        concordDebListingFailures(
          listing
              .split('\n')
              .where((line) => !line.contains('/keyrings/'))
              .join('\n'),
          conffiles: '',
        ),
        unorderedEquals([
          'missing Concord deb path /usr/share/keyrings/myntra-concord.asc',
          'conffiles leaves out /etc/apt/sources.list.d/myntra-concord.sources',
        ]),
      );
      expect(
        concordDebListingFailures(
          [
            ...listing
                .split('\n')
                .where((line) => !line.contains('./usr/bin/myntra-concord')),
            row('-rwxr-xr-x', '/usr/bin/myntra-concord'),
            row('-rwxr-xr-x', '/opt/myntra-concord/FlClash'),
            row('-rwxr-xr-x', '/usr/libexec/myntra-concord/MyntraCore'),
            row('-rw-r--r--', '/usr/libexec/myntra-concord/manifest.json'),
          ].join('\n'),
          conffiles: conffiles,
        ),
        unorderedEquals([
          '/usr/bin/myntra-concord is not a symbolic link',
          'legacy payload flclash',
          'legacy payload myntracore',
          'legacy payload manifest.json',
          'forbidden Concord deb path /opt/myntra-concord/FlClash',
        ]),
      );
      expect(
        concordDebListingFailures('', conffiles: conffiles),
        hasLength(
          greaterThan(concordPayloadFailures(const [], ReleaseOs.linux).length),
        ),
      );
    });

    test('deb field check wants the Concord package, amd64 and version', () {
      const fields =
          'Package: myntra-concord\n'
          'Architecture: amd64\n'
          'Version: 3.5.0~pre.1';
      expect(concordDebFieldFailures(fields, version: '3.5.0~pre.1'), isEmpty);
      expect(
        concordDebFieldFailures(
          fields
              .replaceFirst('amd64', 'arm64')
              .replaceFirst('myntra-concord', 'flclash'),
          version: '3.5.0',
        ),
        [
          'deb Package is flclash, expected myntra-concord',
          'deb Architecture is arm64, expected amd64',
          'deb Version is 3.5.0~pre.1, expected 3.5.0',
        ],
      );
      expect(concordDebFieldFailures('', version: '3.5.0'), hasLength(3));
    });

    test('ships the pinned Concord RPM GPG public key', () {
      final keyFile = File(concordRpmGpgKeyPath);
      expect(keyFile.existsSync(), isTrue);
      final text = keyFile.readAsStringSync();
      expect(text, startsWith('-----BEGIN PGP PUBLIC KEY BLOCK-----\n\n'));
      expect(text, endsWith('\n=aXk7\n-----END PGP PUBLIC KEY BLOCK-----\n'));
      try {
        final gpg = Process.runSync('gpg', [
          '--show-keys',
          '--with-colons',
          keyFile.path,
        ]);
        if (gpg.exitCode == 0) {
          final out = gpg.stdout as String;
          expect(out, contains('fpr:::::::::$concordRpmGpgFingerprint:'));
          expect(out, contains(':Myntra Concord rpm signing:'));
          expect(out, contains('pub:-:4096:1:0AA57416EDF040CF:'));
        }
      } on ProcessException {
        // Skip GPG packet verification on hosts without gpg installed.
      }
    });

    test('CMake keeps BINARY_NAME and stages Concord release artifacts', () {
      final cmake = File('linux/CMakeLists.txt').readAsStringSync();
      expect(cmake, contains('set(BINARY_NAME "FlClash")'));
      expect(
        cmake,
        contains(
          'set(APPLICATION_ID "io.github.link2theworld.myntra.concord")',
        ),
      );
      expect(
        cmake,
        contains(
          'set(APPLICATION_ID "io.github.link2theworld.myntra.concord.dev")',
        ),
      );
      expect(
        cmake,
        contains('add_compile_definitions(MYNTRA_CONCORD_DESKTOP=1)'),
      );
      expect(cmake, contains(r'set(CONCORD_EXE "$ENV{MYNTRA_CONCORD_EXE}")'));
      expect(
        cmake,
        contains(r'set(CONCORD_HELPER "$ENV{MYNTRA_CONCORD_HELPER}")'),
      );
      expect(cmake, contains('RENAME "concord"'));
      expect(cmake, contains('RENAME "MyntraConcordHelper"'));
      expect(cmake, contains('core/geodata/cn_domain.mrs'));
      expect(cmake, contains('core/geodata/cn_ip.mrs'));
    });

    test('Concord RPM config sets Fedora requires and uninstall-only cleanup', () {
      final config =
          loadYaml(
                File(
                  'linux/packaging/rpm/concord_make_config.yaml',
                ).readAsStringSync(),
              )
              as YamlMap;
      expect(config['display_name'], 'Myntra Concord');
      expect(config['package_name'], 'myntra-concord');
      expect(config['desktop_id'], 'io.github.link2theworld.myntra.concord');
      expect(config['auto_req_prov'], isFalse);
      expect(
        (config['requires'] as YamlList).cast<String>(),
        containsAll([
          'nftables',
          'polkit',
          'gtk3',
          'libsecret',
          'systemd-resolved',
        ]),
      );
      expect((config['supported_mime_type'] as YamlList).cast<String>(), [
        'x-scheme-handler/myntra-concord',
      ]);
      final macros = (config['spec_macros'] as YamlList).cast<String>();
      expect(
        macros,
        containsAll([
          '%global debug_package %{nil}',
          '%global __os_install_post %{nil}',
          '%global _build_id_links none',
        ]),
      );
      final preun = (config['preuninstall_scripts'] as YamlList)
          .cast<String>()
          .join('\n');
      expect(preun, contains('if [ "\$1" = 0 ]; then'));
      expect(
        preun,
        stringContainsInOrder([
          '/usr/libexec/myntra-concord/MyntraConcordHelper uninstall',
          '/usr/libexec/myntra-concord/MyntraConcordHelper --release-kill-switch',
        ]),
      );
      final post = (config['postinstall_scripts'] as YamlList)
          .cast<String>()
          .join('\n');
      expect(
        post,
        contains(
          'if [ "\$1" -ge 2 ]; then systemctl try-restart myntra-concord-helper.service',
        ),
      );
      final postun = (config['postuninstall_scripts'] as YamlList)
          .cast<String>()
          .join('\n');
      expect(postun, contains('if [ "\$1" = 0 ]; then'));
      expect(postun, contains('myntra-concord-helper.service'));
      expect(postun, contains('myntra-concord-bootguard.service'));
      expect(postun, contains('nft delete table inet myntra_killswitch'));
      expect(postun, contains('resolvectl revert myntra0'));
      expect(
        postun,
        contains(
          'rm -rf /etc/myntra-concord /var/lib/myntra-concord /run/myntra-concord',
        ),
      );
    });

    test('Concord deb config sets Debian depends and remove-only cleanup', () {
      YamlMap read(String format) =>
          loadYaml(
                File(
                  'linux/packaging/$format/concord_make_config.yaml',
                ).readAsStringSync(),
              )
              as YamlMap;
      final config = read('deb');
      final rpm = read('rpm');
      for (final key in [
        'display_name',
        'package_name',
        'executable_name',
        'desktop_id',
        'summary',
        'description',
        'icon',
        'generic_name',
        'startup_notify',
      ]) {
        expect(config[key], rpm[key], reason: key);
      }
      for (final key in ['supported_mime_type', 'categories', 'keywords']) {
        expect(
          (config[key] as YamlList).cast<String>(),
          (rpm[key] as YamlList).cast<String>(),
          reason: key,
        );
      }
      expect(config['maintainer'], 'Link2theWorld');
      expect(config['homepage'], 'https://github.com/Link2theWorld/Myntra');
      expect(config['priority'], 'optional');
      expect(config['section'], isNotEmpty);
      expect((config['depends'] as YamlList).cast<String>(), [
        'nftables',
        'pkexec',
        'libgtk-3-0t64',
        'libsecret-1-0',
        'systemd-resolved',
      ]);
      expect(config['requires'], isNull);
      expect(config['spec_macros'], isNull);

      String script(String key) =>
          (config[key] as YamlList).cast<String>().join('\n');
      final scripts = [
        for (final key in [
          'postinstall_scripts',
          'preuninstall_scripts',
          'postuninstall_scripts',
        ])
          script(key),
      ].join('\n');
      expect(scripts, isNot(contains('%{')));
      expect(scripts, isNot(contains(r'$1" -ge')));
      expect(scripts, isNot(contains(r'$1" = 0')));
      expect(scripts, isNot(contains('|| :')));

      final post = script('postinstall_scripts');
      expect(post, startsWith('if [ "\$1" = configure ]; then\n'));
      expect(
        post,
        stringContainsInOrder([
          'update-desktop-database /usr/share/applications',
          'gtk-update-icon-cache -f -t /usr/share/icons/hicolor',
          'update-mime-database /usr/share/mime',
          'if [ -n "\$2" ]; then',
          'systemctl try-restart myntra-concord-helper.service',
        ]),
      );

      final prerm = script('preuninstall_scripts');
      expect(prerm, startsWith('if [ "\$1" = remove ]; then\n'));
      expect(
        prerm,
        stringContainsInOrder([
          '/usr/libexec/myntra-concord/MyntraConcordHelper uninstall',
          '/usr/libexec/myntra-concord/MyntraConcordHelper --release-kill-switch',
        ]),
      );

      final postrm = script('postuninstall_scripts');
      expect(postrm, startsWith('case "\$1" in\n  remove|purge)\n'));
      expect(postrm, endsWith('\n    ;;\nesac'));
      for (final line
          in (rpm['postuninstall_scripts'] as YamlList)
              .cast<String>()
              .map((line) => line.trim())
              .where((line) => line != 'fi' && !line.startsWith('if '))) {
        expect(
          postrm,
          contains(
            line
                .replaceAll('%{_datadir}', '/usr/share')
                .replaceFirst(RegExp(r'\|\| :$'), '|| true'),
          ),
        );
      }
    });
  });
}
