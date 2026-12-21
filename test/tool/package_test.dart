import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:fl_clash/common/release_asset.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../tool/package.dart' as package;
import '../../tool/src/package/concord.dart';
import '../../tool/src/package/context.dart';
import '../../tool/src/package/linux.dart';
import '../../tool/src/package/macos.dart';
import '../../tool/src/package/macos_signing.dart';
import '../../tool/src/package/manifest.dart';
import '../../tool/src/package/steps.dart';
import '../../tool/src/package/tools.dart';
import '../../tool/src/package/version.dart';
import '../../tool/src/package/windows.dart';

PackageContext _context(
  ReleaseOs os, {
  ReleaseArch arch = ReleaseArch.amd64,
  ReleaseLine line = ReleaseLine.rs,
  String channel = 'pre',
  String version = '0.9.4-pre.2',
  String output = 'dist',
  MacosSigning? macosSigning,
  RpmSigning? rpmSigning,
}) {
  return PackageContext(
    root: Directory.current.path,
    os: os,
    arch: arch,
    line: line,
    version: version,
    channel: channel,
    commit: '394f5bb82a524db3838aa441a8a348d038666ad7',
    pubspecVersion: '0.9.4+2026111612',
    description: 'A proxy client.',
    outputDirectory: output,
    macosSigning: macosSigning,
    rpmSigning: rpmSigning,
  );
}

(int, int) _bitmapSize(String path) {
  final bytes = File(path).readAsBytesSync();
  final header = ByteData.sublistView(bytes);
  expect(ascii.decode(bytes.sublist(0, 2)), 'BM');
  expect(header.getUint16(28, Endian.little), 24);
  expect(header.getUint32(30, Endian.little), 0);
  return (
    header.getInt32(18, Endian.little),
    header.getInt32(22, Endian.little),
  );
}

void main() {
  test('parses -v, --env and several Android ABIs', () {
    final results = package.createPackageArgParser().parse([
      'android',
      '-v',
      '--env',
      'dev',
      '--arch',
      'arm64,universal',
    ]);

    expect(results['verbose'], isTrue);
    expect(results['env'], 'dev');
    expect(results['arch'], ['arm64', 'universal']);
    expect(results.rest, ['android']);
  });

  group('flutter build arguments', () {
    test('split the APK per ABI the run asks for', () {
      expect(
        package.flutterBuildArguments(
          _context(ReleaseOs.android),
          androidArches: [ReleaseArch.arm64, ReleaseArch.armv7],
          verbose: false,
        ),
        [
          'build',
          'apk',
          '--dart-define-from-file=env.json',
          '--split-per-abi',
          '--target-platform',
          'android-arm64,android-arm',
          '--build-name',
          '0.9.4',
          '--build-number',
          '2026111612',
        ],
      );
    });

    test('build a desktop bundle, verbose with -v', () {
      expect(
        package.flutterBuildArguments(
          _context(ReleaseOs.windows),
          verbose: true,
        ),
        [
          'build',
          'windows',
          '--dart-define-from-file=env.json',
          '--build-name',
          '0.9.4',
          '--build-number',
          '2026111612',
          '--verbose',
        ],
      );
    });
  });

  test('hands the build its tag only when it has one', () {
    expect(package.buildDefines(env: 'pre', tag: 'v0.9.4-pre.2+1'), {
      'APP_ENV': 'pre',
      'RELEASE_TAG': 'v0.9.4-pre.2+1',
    });
    expect(package.buildDefines(env: 'pre'), {'APP_ENV': 'pre'});
  });

  test('refuses to package while a native build hook is skipped', () {
    const pubspec = '''
hooks:
  user_defines:
    setup:
      build_assets: false
    rust_api:
      build_assets: true
''';

    expect(package.packagesNotBuildingAssets(pubspec), ['setup']);
    expect(package.packagesNotBuildingAssets('name: x\n'), isEmpty);
  });

  test('packages every format of a platform by default', () {
    expect(package.defaultTargets, {
      ReleaseOs.android: ['apk'],
      ReleaseOs.linux: ['deb', 'appimage', 'rpm'],
      ReleaseOs.macos: ['dmg'],
      ReleaseOs.windows: ['exe', 'zip'],
    });
    expect(package.defaultTargetsFor(ReleaseOs.linux, concord: false), [
      'deb',
      'appimage',
      'rpm',
    ]);
    expect(package.defaultTargetsFor(ReleaseOs.linux, concord: true), [
      'rpm',
      'deb',
    ]);
  });

  test('skips AppImage tooling when only RPM is requested', () {
    final rpmOnly = linuxDebianPackages(const ['rpm']).expand((g) => g);
    expect(rpmOnly, containsAll(['rpm', 'patchelf', 'libgtk-3-dev']));
    expect(rpmOnly, isNot(contains('libfuse2')));
    expect(needsAppImageTool(const ['rpm']), isFalse);
    expect(needsAppImageTool(const []), isTrue);
    expect(needsAppImageTool(const ['appimage']), isTrue);
  });

  test('installs patchelf, and rpm only when asked, for a deb build', () {
    final debOnly = linuxDebianPackages(const ['deb']).expand((g) => g);
    expect(debOnly, containsAll(['patchelf', 'libgtk-3-dev']));
    expect(debOnly, isNot(contains('rpm')));
    expect(debOnly, isNot(contains('libfuse2')));
    expect(needsAppImageTool(const ['deb']), isFalse);

    final both = linuxDebianPackages(const ['rpm', 'deb']).expand((g) => g);
    expect(both.where((package) => package == 'patchelf'), hasLength(1));
    expect(both, contains('rpm'));
  });

  test('a desktop build takes the host arch, another only as a dry run', () {
    expect(
      package.desktopArch(const [], host: ReleaseArch.arm64, dryRun: false),
      ReleaseArch.arm64,
    );
    expect(
      package.desktopArch(const [ReleaseArch.amd64], host: null, dryRun: true),
      ReleaseArch.amd64,
    );
    expect(
      () => package.desktopArch(
        const [ReleaseArch.amd64],
        host: ReleaseArch.arm64,
        dryRun: false,
      ),
      throwsA(isA<PackageError>()),
    );
    expect(
      () => package.desktopArch(
        const [ReleaseArch.armv7],
        host: ReleaseArch.arm64,
        dryRun: true,
      ),
      throwsA(isA<PackageError>()),
    );
  });

  test('downloads the appimagetool build matching the host', () {
    expect(appImageToolArch(ReleaseArch.arm64), 'aarch64');
    expect(appImageToolArch(ReleaseArch.amd64), 'x86_64');
  });

  test('passes appimagetool the architecture under its own name', () {
    expect(
      appImageArch(_context(ReleaseOs.linux, arch: ReleaseArch.arm64)),
      'arm_aarch64',
    );
    expect(appImageArch(_context(ReleaseOs.linux)), 'x86_64');
  });

  test('the line follows the core build_config.yaml builds', () {
    expect(releaseLineOf('concord_dir: concord\n'), ReleaseLine.rs);
    expect(releaseLineOf('core_dir: core\n'), ReleaseLine.dev);
    expect(() => releaseLineOf('x: 1\n'), throwsA(isA<PackageError>()));
  });

  test('plans every target under its release name', () {
    String names(ReleaseOs os, List<String> targets, {ReleaseArch? arch}) {
      final context = _context(os, arch: arch ?? ReleaseArch.amd64);
      return [
        for (final target in targets)
          ...package
              .planTarget(
                context,
                target,
                androidArches: const [
                  ReleaseArch.arm64,
                  ReleaseArch.armv7,
                  ReleaseArch.amd64,
                  ReleaseArch.universal,
                ],
              )
              .artifacts
              .map((artifact) => artifact.name),
      ].join(' ');
    }

    expect(
      names(ReleaseOs.windows, ['exe', 'zip'], arch: ReleaseArch.arm64),
      'Myntra-0.9.4-pre.2-windows-arm64-setup.exe '
      'Myntra-0.9.4-pre.2-windows-arm64-portable.zip',
    );
    expect(
      names(ReleaseOs.linux, ['deb', 'rpm', 'appimage']),
      'Myntra-0.9.4-pre.2-linux-amd64.deb '
      'Myntra-0.9.4-pre.2-linux-amd64.rpm '
      'Myntra-0.9.4-pre.2-linux-amd64.AppImage',
    );
    expect(
      names(ReleaseOs.macos, ['dmg'], arch: ReleaseArch.arm64),
      'Myntra-0.9.4-pre.2-macos-arm64.dmg',
    );
    expect(
      names(ReleaseOs.android, ['apk']),
      'Myntra-0.9.4-pre.2-android-arm64.apk '
      'Myntra-0.9.4-pre.2-android-armv7.apk '
      'Myntra-0.9.4-pre.2-android-amd64.apk '
      'Myntra-0.9.4-pre.2-android-universal.apk',
    );
    expect(() => names(ReleaseOs.macos, ['deb']), throwsA(isA<PackageError>()));
  });

  group('Inno Setup script', () {
    test('fills placeholders and leaves Inno constants alone', () {
      expect(
        renderInnoScript(
          'AppId={{APP_ID}}\nDefaultDirName={autopf64}\\{{APP_NAME}}\n'
          'Check: {{{param:x}',
          {'APP_ID': 'GUID', 'APP_NAME': 'FlClash'},
        ),
        'AppId=GUID\nDefaultDirName={autopf64}\\FlClash\nCheck: {{{param:x}',
      );
    });

    test('refuses a placeholder without a value or a template tag', () {
      expect(
        () => renderInnoScript('{{MISSING}}', const {}),
        throwsA(isA<PackageError>()),
      );
      expect(
        () => renderInnoScript('{% if x %}', const {}),
        throwsA(isA<PackageError>()),
      );
    });

    test('the template has a value for every placeholder', () {
      final context = _context(ReleaseOs.windows, arch: ReleaseArch.arm64);
      final config = context.makeConfig('exe');
      final template = File(
        'windows/packaging/exe/${config['script_template']}',
      ).readAsStringSync();
      final variables = innoVariables(
        context,
        config,
        sourceDir: 'stage',
        outputBaseName: 'out',
      );

      expect(variables['ARCH'], 'arm64');
      expect(variables['APP_VERSION'], '0.9.4+2026111612');
      expect(variables['RELEASE_VERSION'], '0.9.4-pre.2');
      expect(
        RegExp(r'\{\{([A-Z_]+)\}\}')
            .allMatches(template)
            .map((match) => match[1])
            .where((name) => !variables.containsKey(name)),
        isEmpty,
      );
    });

    test('the wizard images are 24-bit bitmaps at each DPI the help lists', () {
      final context = _context(ReleaseOs.windows);
      final variables = innoVariables(
        context,
        context.makeConfig('exe'),
        sourceDir: 'stage',
        outputBaseName: 'out',
      );
      // The WizardImageFile and WizardSmallImageFile topics, 100% to 250%.
      const large = [
        (202, 386),
        (269, 515),
        (336, 643),
        (403, 772),
        (430, 824),
        (498, 953),
        (534, 1022),
      ];
      const small = [
        (58, 58),
        (77, 77),
        (97, 97),
        (116, 116),
        (124, 124),
        (143, 143),
        (159, 159),
      ];

      for (final (files, sizes) in [
        (variables['WIZARD_IMAGE_FILES']!, large),
        (variables['WIZARD_SMALL_IMAGE_FILES']!, small),
      ]) {
        final paths = files.split(',');
        expect(paths.every(p.isAbsolute), isTrue);
        expect(paths.map(_bitmapSize), sizes);
      }
    });
  });

  test('points absolute RUNPATH entries at the library directory', () {
    expect(
      sanitizeRpath(r'/home/runner/lib:$ORIGIN/x:/usr/lib'),
      r'$ORIGIN:$ORIGIN/x',
    );
    expect(sanitizeRpath(r'$ORIGIN'), r'$ORIGIN');
  });

  test(
    'the AppImage leaves the C++ runtime and graphics stack to the host',
    () {
      const ldd = '''
	linux-vdso.so.1 (0x0000ffff)
	libkeybinder-3.0.so.0 => /lib/aarch64-linux-gnu/libkeybinder-3.0.so.0 (0x1)
	libstdc++.so.6 => /lib/aarch64-linux-gnu/libstdc++.so.6 (0x2)
	libEGL.so.1 => /lib/aarch64-linux-gnu/libEGL.so.1 (0x3)
	/lib/ld-linux-aarch64.so.1 (0x4)
''';

      expect(bundledLibraries(ldd), {
        '/lib/aarch64-linux-gnu/libkeybinder-3.0.so.0',
      });
    },
  );

  test('the AppImage passes launch arguments on and keeps LD_LIBRARY_PATH', () {
    final appRun = appImageAppRun('FlClash');

    expect(appRun, contains('exec ./FlClash "\$@"'));
    expect(
      appRun,
      contains(
        'export LD_LIBRARY_PATH="\$PWD/usr/lib\${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}"',
      ),
    );
  });

  test('the rpm spec keeps the Core bytes and names the arch', () {
    final context = _context(ReleaseOs.linux, arch: ReleaseArch.arm64);
    final spec = rpmSpec(context, context.makeConfig('rpm'));

    expect(
      spec,
      startsWith(
        '%global debug_package %{nil}\n%global __os_install_post %{nil}\n\n',
      ),
    );
    expect(spec, contains('\nRelease: 2026111612%{?dist}\n'));
    expect(spec, contains('\nBuildArch: aarch64'));
    expect(spec, contains('\n%postun\nupdate-mime-database'));
  });

  group('Concord Linux RPM packaging', () {
    test('plans only Linux amd64 RPM and rejects other targets or arches', () {
      final context = _context(ReleaseOs.linux, line: ReleaseLine.concord);
      final plan = package.planTarget(context, 'rpm', androidArches: const []);
      expect(
        plan.artifacts.single.name,
        'Myntra-Concord-0.9.4-pre.2-linux-amd64.rpm',
      );
      expect(
        plan.steps.map((step) => step.describe()),
        containsAll([
          contains('rename FlClash to myntra-concord'),
          contains('inspect the Concord RPM'),
        ]),
      );

      for (final rejected in ['appimage', 'exe']) {
        expect(
          () => package.planTarget(context, rejected, androidArches: const []),
          throwsA(isA<PackageError>()),
        );
      }
      final arm64 = _context(
        ReleaseOs.linux,
        arch: ReleaseArch.arm64,
        line: ReleaseLine.concord,
      );
      expect(
        () => package.planTarget(arm64, 'rpm', androidArches: const []),
        throwsA(isA<PackageError>()),
      );
      expect(
        () => planConcordBuild(arm64, verbose: false),
        throwsA(isA<PackageError>()),
      );
    });

    test('plans Concord Linux build steps with core, Helper and bundle', () {
      final context = _context(ReleaseOs.linux, line: ReleaseLine.concord);
      final steps = planConcordBuild(
        context,
        verbose: false,
      ).map((step) => step.describe()).toList();

      expect(steps, [
        '# verify the pinned Concord submodule',
        contains(
          'cargo +1.100.0 build --locked --release -p concord-desktop '
          '--target x86_64-unknown-linux-gnu',
        ),
        contains('build the Concord Linux Helper against the SHA256'),
        contains('build the Concord Linux release bundle without the Go core'),
      ]);
    });

    test(
      'restores pubspec.yaml after disabling the setup build hook',
      () async {
        final temp = Directory.systemTemp.createTempSync('concord_pubspec_');
        addTearDown(() => temp.deleteSync(recursive: true));
        final pubspec = File(p.join(temp.path, 'pubspec.yaml'));
        const initial =
            'name: fl_clash\n'
            'hooks:\n'
            '  user_defines:\n'
            '    setup:\n'
            '      build_assets: true\n'
            '    rust_api:\n'
            '      build_assets: true\n';
        pubspec.writeAsStringSync(initial);

        await withSetupBuildAssetsDisabled(pubspec.path, () async {
          final during = pubspec.readAsStringSync();
          expect(during, contains('setup:\n      build_assets: false\n'));
          expect(during, contains('rust_api:\n      build_assets: true\n'));
        });
        expect(pubspec.readAsStringSync(), initial);

        await expectLater(
          () => withSetupBuildAssetsDisabled(pubspec.path, () async {
            throw const PackageError('boom');
          }),
          throwsA(isA<PackageError>()),
        );
        expect(pubspec.readAsStringSync(), initial);
      },
    );

    test('generates SELinux-safe RPM spec and desktop entry for Concord', () {
      final context = _context(ReleaseOs.linux, line: ReleaseLine.concord);
      final config = context.makeConfig('rpm');
      final spec = rpmSpec(context, config);
      final desktop = rpmDesktopEntry(context, config);

      expect(rpmVersion(context), '0.9.4~pre.2');
      expect(spec, contains('%global debug_package %{nil}\n'));
      expect(spec, contains('%global __os_install_post %{nil}\n'));
      expect(spec, contains('%global _build_id_links none\n'));
      expect(spec, contains('\nName: myntra-concord\n'));
      expect(spec, contains('\nVersion: 0.9.4~pre.2\n'));
      expect(spec, contains('\nAutoReqProv: no\n'));
      expect(
        spec,
        contains(
          '\nRequires: nftables, polkit, gtk3, libsecret, systemd-resolved\n',
        ),
      );
      expect(spec, contains('\nBuildArch: x86_64\n'));
      expect(spec, contains('/usr/libexec/%{name}'));
      expect(
        spec,
        contains(
          'ln -s "/usr/libexec/%{name}/myntra-concord" "%{buildroot}%{_bindir}/%{name}"',
        ),
      );
      expect(
        spec,
        contains(
          '%{_datadir}/applications/io.github.link2theworld.myntra.concord.desktop',
        ),
      );
      expect(
        spec,
        contains(
          '%attr(0644, root, root) %{_datadir}/icons/hicolor/256x256/apps/%{name}.png',
        ),
      );
      expect(
        spec,
        contains('%attr(0644, root, root) %{_datadir}/pixmaps/%{name}.png'),
      );
      expect(
        spec,
        contains(
          '%config(noreplace) %attr(0644, root, root) /etc/yum.repos.d/%{name}.repo',
        ),
      );
      expect(
        spec,
        contains(
          '%attr(0644, root, root) /etc/pki/rpm-gpg/RPM-GPG-KEY-%{name}',
        ),
      );
      expect(spec, isNot(contains('4755')));
      expect(spec, isNot(contains('%{_datadir}/%{name}')));
      expect(spec, contains('\n%preun\nif [ "\$1" = 0 ]; then\n'));
      expect(
        spec,
        contains(
          'if [ "\$1" -ge 2 ]; then systemctl try-restart myntra-concord-helper.service',
        ),
      );
      expect(spec, contains('nft delete table inet myntra_killswitch'));
      expect(spec, contains('resolvectl revert myntra0'));

      expect(desktop, contains('Name=Myntra Concord\n'));
      expect(desktop, contains('Icon=myntra-concord\n'));
      expect(desktop, contains('Exec=/usr/bin/myntra-concord %U\n'));
      expect(desktop, contains('MimeType=x-scheme-handler/myntra-concord;\n'));
      expect(
        desktop,
        contains('StartupWMClass=io.github.link2theworld.myntra.concord'),
      );
    });

    test('renders stable and prerelease dnf repository files', () {
      final stableRepo = concordRpmRepoFile(
        _context(ReleaseOs.linux, line: ReleaseLine.concord, channel: 'stable'),
      );
      expect(stableRepo, '''
[myntra-concord]
name=Myntra Concord (Stable)
baseurl=https://link2theworld.github.io/Myntra/rpm/stable/
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=file:///etc/pki/rpm-gpg/RPM-GPG-KEY-myntra-concord

[myntra-concord-pre]
name=Myntra Concord (Prerelease)
baseurl=https://link2theworld.github.io/Myntra/rpm/pre/
enabled=0
gpgcheck=1
repo_gpgcheck=1
gpgkey=file:///etc/pki/rpm-gpg/RPM-GPG-KEY-myntra-concord
''');

      final preRepo = concordRpmRepoFile(
        _context(ReleaseOs.linux, line: ReleaseLine.concord, channel: 'pre'),
      );
      expect(
        preRepo,
        contains(
          '[myntra-concord]\n'
          'name=Myntra Concord (Stable)\n'
          'baseurl=https://link2theworld.github.io/Myntra/rpm/stable/\n'
          'enabled=1\n',
        ),
      );
      expect(
        preRepo,
        contains(
          '[myntra-concord-pre]\n'
          'name=Myntra Concord (Prerelease)\n'
          'baseurl=https://link2theworld.github.io/Myntra/rpm/pre/\n'
          'enabled=1\n',
        ),
      );
    });

    test(
      'parses RPM GPG signing environment and orders rpmsign before inspect',
      () {
        const defaultKey = '/repo/linux/packaging/rpm/myntra-concord-rpm.asc';
        expect(
          RpmSigning.fromEnvironment(const {}, defaultPublicKey: defaultKey),
          isNull,
        );
        expect(
          RpmSigning.fromEnvironment(const {
            rpmGpgNameVariable: '  ',
          }, defaultPublicKey: defaultKey),
          isNull,
        );
        expect(
          () => RpmSigning.fromEnvironment(const {
            rpmGpgPubkeyVariable: '/tmp/key.asc',
          }, defaultPublicKey: defaultKey),
          throwsA(isA<PackageError>()),
        );

        final defaultSigning = RpmSigning.fromEnvironment(const {
          rpmGpgNameVariable: concordRpmGpgFingerprint,
        }, defaultPublicKey: defaultKey)!;
        expect(defaultSigning.gpgName, concordRpmGpgFingerprint);
        expect(defaultSigning.publicKeyPath, defaultKey);
        expect(
          defaultSigning.sign('dist/app.rpm').describe(),
          "rpmsign --define '_gpg_name $concordRpmGpgFingerprint' "
          '--addsign dist/app.rpm',
        );

        final customSigning = RpmSigning.fromEnvironment(const {
          rpmGpgNameVariable: 'TESTKEY',
          rpmGpgPubkeyVariable: '/tmp/test.asc',
        }, defaultPublicKey: defaultKey)!;
        expect(customSigning.gpgName, 'TESTKEY');
        expect(customSigning.publicKeyPath, p.absolute('/tmp/test.asc'));

        final unsignedSteps = planRpm(
          _context(ReleaseOs.linux, line: ReleaseLine.concord),
        ).steps.map((step) => step.describe()).toList();
        expect(
          unsignedSteps.any((step) => step.startsWith('rpmsign ')),
          isFalse,
        );

        final signedSteps = planRpm(
          _context(
            ReleaseOs.linux,
            line: ReleaseLine.concord,
            rpmSigning: defaultSigning,
          ),
        ).steps.map((step) => step.describe()).toList();
        final signIndex = signedSteps.indexWhere(
          (step) => step.startsWith(
            "rpmsign --define '_gpg_name $concordRpmGpgFingerprint' --addsign ",
          ),
        );
        final inspectIndex = signedSteps.indexWhere(
          (step) => step.startsWith('# inspect the Concord RPM'),
        );
        expect(signIndex, greaterThan(0));
        expect(inspectIndex, greaterThan(signIndex));
      },
    );

    test('recognizes rpm -K signature verification output', () {
      expect(
        isValidRpmSignatureOutput(
          'dist/Myntra-Concord-0.9.5-linux-amd64.rpm: digests signatures OK',
        ),
        isTrue,
      );
      expect(
        isValidRpmSignatureOutput(
          'dist/Myntra-Concord-0.9.5-linux-amd64.rpm: digests OK',
        ),
        isFalse,
      );
      expect(
        isValidRpmSignatureOutput(
          'dist/Myntra-Concord-0.9.5-linux-amd64.rpm: digests SIGNATURES NOT OK',
        ),
        isFalse,
      );
      expect(isValidRpmSignatureOutput(''), isFalse);
    });

    test(
      'supports cross-host dry-run CLI and rejects unsupported Linux flags',
      () {
        ProcessResult runPackage(
          List<String> args, {
          Map<String, String>? environment,
        }) => Process.runSync(
          'dart',
          ['tool/package.dart', ...args],
          environment: environment,
          runInShell: Platform.isWindows,
        );

        final ok = runPackage([
          'linux',
          '--concord',
          '--arch',
          'amd64',
          '--tag',
          'concord-v0.9.5-pre.1',
          '--dry-run',
        ]);
        expect(ok.exitCode, 0, reason: '${ok.stderr}');
        expect(
          ok.stdout,
          contains('Myntra-Concord-0.9.5-pre.1-linux-amd64.rpm'),
        );
        expect(
          ok.stdout,
          contains('Myntra-Concord-0.9.5-pre.1-linux-amd64.deb'),
        );
        expect(ok.stdout, contains('Myntra-Concord-0.9.5-pre.1-SHA256SUMS'));
        expect(
          ok.stdout,
          stringContainsInOrder([
            'rpmbuild',
            '# inspect the Concord RPM',
            'dpkg-deb --build --root-owner-group -Zxz',
            '# inspect the Concord deb',
          ]),
        );
        expect(
          '# build the Concord Linux release bundle'.allMatches(
            ok.stdout as String,
          ),
          hasLength(1),
        );
        expect(ok.stdout, isNot(contains('.AppImage')));
        expect(ok.stdout, isNot(contains('rpmsign')));

        final debOnly = runPackage([
          'linux',
          '--concord',
          '--arch',
          'amd64',
          '--targets',
          'deb',
          '--tag',
          'concord-v0.9.5-pre.1',
          '--dry-run',
        ]);
        expect(debOnly.exitCode, 0, reason: '${debOnly.stderr}');
        expect(
          debOnly.stdout,
          contains('Myntra-Concord-0.9.5-pre.1-linux-amd64.deb'),
        );
        expect(debOnly.stdout, isNot(contains('.rpm')));
        expect(debOnly.stdout, isNot(contains('rpmbuild')));

        final signed = runPackage(
          [
            'linux',
            '--concord',
            '--arch',
            'amd64',
            '--tag',
            'concord-v0.9.5-pre.1',
            '--dry-run',
          ],
          environment: {rpmGpgNameVariable: concordRpmGpgFingerprint},
        );
        expect(signed.exitCode, 0, reason: '${signed.stderr}');
        expect(
          signed.stdout,
          stringContainsInOrder([
            "rpmsign --define '_gpg_name $concordRpmGpgFingerprint' --addsign",
            '# inspect the Concord RPM',
          ]),
        );

        final badArch = runPackage([
          'linux',
          '--concord',
          '--arch',
          'arm64',
          '--dry-run',
        ]);
        expect(badArch.exitCode, isNot(0));
        expect(badArch.stderr, contains('amd64'));

        final badTarget = runPackage([
          'linux',
          '--concord',
          '--arch',
          'amd64',
          '--targets',
          'appimage',
          '--dry-run',
        ]);
        expect(badTarget.exitCode, isNot(0));
        expect(badTarget.stderr, contains('rpm and deb'));
      },
    );
  });

  group('Concord Linux deb packaging', () {
    PackageContext concordContext({
      String channel = 'pre',
      String version = '0.9.4-pre.2',
    }) => _context(
      ReleaseOs.linux,
      line: ReleaseLine.concord,
      channel: channel,
      version: version,
    );

    test('reads the Concord deb config only for the Concord line', () {
      expect(
        concordContext().makeConfig('deb')['package_name'],
        'myntra-concord',
      );
      expect(
        _context(ReleaseOs.linux).makeConfig('deb')['package_name'],
        'FlClash',
      );
    });

    test('plans the deb from the same bundle steps as the rpm', () {
      final context = concordContext();
      final deb = package.planTarget(context, 'deb', androidArches: const []);
      final rpm = package.planTarget(context, 'rpm', androidArches: const []);
      expect(
        deb.artifacts.single.name,
        'Myntra-Concord-0.9.4-pre.2-linux-amd64.deb',
      );

      final steps = deb.steps.map((step) => step.describe()).toList();
      final stage = context.stagingPath('deb');
      final root = p.join(stage, 'usr', 'libexec', 'myntra-concord');
      final output = context.outputPath(
        'Myntra-Concord-0.9.4-pre.2-linux-amd64.deb',
      );
      expect(steps, [
        '# stage the deb tree in $stage',
        allOf(startsWith('cp -r '), endsWith(' $root')),
        '# rename FlClash to myntra-concord and verify Concord bundle in $root',
        [
          'chmod 0755',
          for (final file in [
            'myntra-concord',
            'concord',
            'MyntraConcordHelper',
          ])
            p.join(root, file),
        ].join(' '),
        'chmod -R u=rwX,go=rX $root',
        contains('point every absolute RUNPATH in lib/*.so'),
        '# write DEBIAN/control with the installed size of $stage',
        [
          'chmod 0755',
          for (final script in ['postinst', 'prerm', 'postrm'])
            p.join(stage, 'DEBIAN', script),
        ].join(' '),
        'chmod -R u=rwX,go=rX $stage',
        'dpkg-deb --build --root-owner-group -Zxz $stage $output',
        '# inspect the Concord deb at $output',
      ]);

      final buildRoot = p.join(
        context.stagingPath('rpm'),
        'rpmbuild',
        'BUILD',
        'myntra-concord',
      );
      String shared(String step) =>
          step.replaceAll(buildRoot, '<bundle>').replaceAll(root, '<bundle>');
      final rpmSteps = rpm.steps.map((step) => shared(step.describe()));
      for (final step in steps.sublist(1, 6)) {
        expect(rpmSteps, contains(shared(step)));
      }
    });

    test('versions the deb as its release with ~ before a prerelease', () {
      expect(concordDebVersion(concordContext()), '0.9.4~pre.2');
      expect(concordDebVersion(concordContext(version: '3.5.0')), '3.5.0');
      expect(
        concordDebVersion(
          concordContext(version: '3.5.0-nightly.20261221.abcdef1'),
        ),
        '3.5.0~nightly.20261221.abcdef1',
      );
    });

    test('writes the control file Debian 13 and Ubuntu 26.04 install', () {
      final context = concordContext();
      expect(
        concordDebControl(
          context,
          context.makeConfig('deb'),
          installedSize: 1234,
        ),
        'Package: myntra-concord\n'
        'Version: 0.9.4~pre.2\n'
        'Architecture: amd64\n'
        'Maintainer: Link2theWorld\n'
        'Installed-Size: 1234\n'
        'Depends: nftables, pkexec, libgtk-3-0t64, libsecret-1-0, '
        'systemd-resolved\n'
        'Section: net\n'
        'Priority: optional\n'
        'Homepage: https://github.com/Link2theWorld/Myntra\n'
        'Description: Myntra Concord proxy client for Linux\n'
        ' Myntra Concord desktop proxy client with a system-wide kill '
        'switch.\n',
      );
    });

    test('renders stable and prerelease apt sources', () {
      const stable = '''
Types: deb
URIs: https://link2theworld.github.io/Myntra/deb/stable/
Suites: ./
Architectures: amd64
Signed-By: /usr/share/keyrings/myntra-concord.asc

Types: deb
URIs: https://link2theworld.github.io/Myntra/deb/pre/
Suites: ./
Architectures: amd64
Signed-By: /usr/share/keyrings/myntra-concord.asc
Enabled: no
''';
      expect(concordDebSourcesFile(concordContext(channel: 'stable')), stable);
      expect(
        concordDebSourcesFile(concordContext()),
        stable.replaceFirst('Enabled: no', 'Enabled: yes'),
      );
    });

    test('ships maintainer scripts, conffiles, sources and desktop entry', () {
      final context = concordContext();
      final config = context.makeConfig('deb');
      final files = concordDebFiles(context, config);

      expect(files.keys, {
        'DEBIAN/conffiles',
        'DEBIAN/postinst',
        'DEBIAN/prerm',
        'DEBIAN/postrm',
        'etc/apt/sources.list.d/myntra-concord.sources',
        'usr/share/applications/io.github.link2theworld.myntra.concord.desktop',
      });
      expect(
        files['DEBIAN/conffiles'],
        '/etc/apt/sources.list.d/myntra-concord.sources\n',
      );
      expect(
        files['etc/apt/sources.list.d/myntra-concord.sources'],
        concordDebSourcesFile(context),
      );
      expect(
        files['usr/share/applications/io.github.link2theworld.myntra.concord.desktop'],
        rpmDesktopEntry(context, context.makeConfig('rpm')),
      );

      for (final script in ['postinst', 'prerm', 'postrm']) {
        final text = files['DEBIAN/$script']!;
        expect(text, startsWith('#!/bin/sh\nset -e\n'));
        expect(text, endsWith('\nexit 0\n'));
        expect(text, isNot(contains('ln -s')));
        expect(text, isNot(contains('%{')));
        for (final line in text.split('\n')) {
          if (RegExp(
            r'^\s*(/|update-|gtk-|systemctl|nft|resolvectl|rm )',
          ).hasMatch(line)) {
            expect(line, endsWith('|| true'), reason: '$script: $line');
          }
        }
      }

      expect(
        files['DEBIAN/postinst'],
        '#!/bin/sh\n'
        'set -e\n'
        'if [ "\$1" = configure ]; then\n'
        '  update-desktop-database /usr/share/applications >/dev/null 2>&1 || true\n'
        '  gtk-update-icon-cache -f -t /usr/share/icons/hicolor >/dev/null 2>&1 || true\n'
        '  update-mime-database /usr/share/mime >/dev/null 2>&1 || true\n'
        '  if [ -n "\$2" ]; then\n'
        '    systemctl try-restart myntra-concord-helper.service >/dev/null 2>&1 || true\n'
        '  fi\n'
        'fi\n'
        'exit 0\n',
      );
      expect(
        files['DEBIAN/prerm'],
        '#!/bin/sh\n'
        'set -e\n'
        'if [ "\$1" = remove ]; then\n'
        '  if [ -x /usr/libexec/myntra-concord/MyntraConcordHelper ]; then\n'
        '    /usr/libexec/myntra-concord/MyntraConcordHelper uninstall >/dev/null 2>&1 || true\n'
        '    /usr/libexec/myntra-concord/MyntraConcordHelper --release-kill-switch >/dev/null 2>&1 || true\n'
        '  fi\n'
        'fi\n'
        'exit 0\n',
      );
      final postrm = files['DEBIAN/postrm']!;
      expect(
        postrm,
        stringContainsInOrder([
          'case "\$1" in\n  remove|purge)\n',
          'update-desktop-database /usr/share/applications',
          'gtk-update-icon-cache -f -t /usr/share/icons/hicolor',
          'systemctl disable --now myntra-concord-helper.service',
          'rm -f /etc/systemd/system/myntra-concord-helper.service',
          'systemctl daemon-reload',
          'nft delete table inet myntra_killswitch',
          'resolvectl revert myntra0',
          'rm -rf /etc/myntra-concord /var/lib/myntra-concord',
          '    ;;\nesac\nexit 0\n',
        ]),
      );
      expect(postrm, isNot(contains('upgrade')));
    });

    test('counts Installed-Size the way dpkg-gencontrol does', () {
      final temp = Directory.systemTemp.createTempSync('concord_deb_size_');
      addTearDown(() => temp.deleteSync(recursive: true));
      void file(String relative, int bytes) {
        File(p.join(temp.path, relative))
          ..parent.createSync(recursive: true)
          ..writeAsBytesSync(List.filled(bytes, 0));
      }

      file('DEBIAN/control', 4096);
      file('usr/libexec/app/empty', 0);
      file('usr/libexec/app/small', 1);
      file('usr/libexec/app/exact', 1024);
      file('usr/libexec/app/over', 1025);
      Directory(p.join(temp.path, 'usr/bin')).createSync();
      Link(p.join(temp.path, 'usr/bin/app')).createSync('../libexec/app/small');

      // usr, usr/libexec, usr/libexec/app, usr/bin and the link take 1 KiB
      // each; the files 0 + 1 + 1 + 2; DEBIAN counts for nothing.
      expect(debInstalledSize(temp.path), 9);
    });
  });

  test('the deb postrm removes the launcher link even when it is gone', () {
    final context = _context(ReleaseOs.linux);
    final binary = context.linuxBinaryName;
    final files = debFiles(context, context.makeConfig('deb'));

    expect(
      files['DEBIAN/postinst'],
      contains('\nln -s /opt/$binary/$binary /usr/bin/$binary\n'),
    );
    final postrm = files['DEBIAN/postrm']!;
    expect(postrm, contains('\nrm -f /usr/bin/$binary\n'));
    expect(postrm, isNot(contains('\nrm /usr/bin/')));
    expect(postrm, endsWith('\nexit 0'));
  });

  test('desktop entries name the GTK application id as their window class', () {
    final context = _context(ReleaseOs.linux);
    final wmClass = 'StartupWMClass=${context.linuxApplicationId}';

    expect(
      rpmDesktopEntry(context, context.makeConfig('rpm')),
      contains(wmClass),
    );
    expect(
      appImageDesktopEntry(context, context.makeConfig('appimage')),
      contains(wmClass),
    );
  });

  group('macOS signing', () {
    test(
      'takes the identity and the notary profile together or not at all',
      () {
        expect(MacosSigning.fromEnvironment(const {}), isNull);
        expect(
          MacosSigning.fromEnvironment(const {
            macosSigningIdentityVariable: ' ',
            macosNotaryProfileVariable: '',
          }),
          isNull,
        );
        final signing = MacosSigning.fromEnvironment(const {
          macosSigningIdentityVariable: 'ABC123',
          macosNotaryProfileVariable: 'notary',
          macosKeychainVariable: '/tmp/signing.keychain-db',
        })!;
        expect(signing.identity, 'ABC123');
        expect(signing.notaryProfile, 'notary');
        expect(signing.keychain, '/tmp/signing.keychain-db');
        expect(
          () => MacosSigning.fromEnvironment(const {
            macosSigningIdentityVariable: 'ABC123',
          }),
          throwsA(isA<PackageError>()),
        );
        expect(
          () => MacosSigning.fromEnvironment(const {
            macosNotaryProfileVariable: 'notary',
          }),
          throwsA(isA<PackageError>()),
        );
      },
    );

    test('signs code with a timestamp and the hardened runtime', () {
      const signing = MacosSigning(
        identity: 'ABC123',
        notaryProfile: 'notary',
        keychain: '/tmp/k',
      );
      expect(
        signing.sign('A.app', entitlements: 'R.entitlements').describe(),
        'codesign --force --timestamp --options runtime '
        '--entitlements R.entitlements --keychain /tmp/k --sign ABC123 A.app',
      );
      expect(
        signing.sign('a.dmg', hardenedRuntime: false).describe(),
        'codesign --force --timestamp --keychain /tmp/k --sign ABC123 a.dmg',
      );
    });

    test('notarizes and staples the disk image only when signing', () {
      List<String> steps(MacosSigning? signing) => [
        for (final step in planDmg(
          _context(
            ReleaseOs.macos,
            arch: ReleaseArch.arm64,
            macosSigning: signing,
          ),
        ).steps)
          step.describe(),
      ];
      const dmg = 'dist/Myntra-0.9.4-pre.2-macos-arm64.dmg';

      expect(steps(null), [
        startsWith('# copy the .app'),
        startsWith('appdmg '),
      ]);
      expect(
        steps(const MacosSigning(identity: 'ABC123', notaryProfile: 'n')),
        [
          startsWith('# copy the .app'),
          allOf(startsWith('# sign the frameworks'), endsWith('as ABC123')),
          startsWith('appdmg '),
          'codesign --force --timestamp --sign ABC123 $dmg',
          '# notarize $dmg as n',
          'xcrun stapler staple $dmg',
          startsWith('spctl --assess --type open'),
        ],
      );
    });

    test('reads the status of a notarytool submission', () {
      expect(
        notarySubmission(
          'Conducting pre-submission checks\n'
          '{"id":"2efe2717","status":"Accepted","message":"Processing complete"}',
        ),
        (id: '2efe2717', status: 'Accepted'),
      );
      expect(
        notarySubmission('{"id":"1","status":"Invalid"}')?.status,
        'Invalid',
      );
      expect(notarySubmission('Error: HTTP status code: 401'), isNull);
      expect(notarySubmission(''), isNull);
    });

    test('signs the frameworks and helpers before the app seals them', () {
      final app = Directory.systemTemp.createTempSync('package_test').path;
      addTearDown(() => Directory(app).deleteSync(recursive: true));
      for (final path in [
        'Contents/Frameworks/b.framework/Versions/A/b',
        'Contents/Frameworks/a.dylib',
        'Contents/MacOS/Myntra',
        'Contents/MacOS/MyntraCore',
      ]) {
        File(p.join(app, path)).createSync(recursive: true);
      }
      Directory(p.join(app, 'Contents/MacOS/data')).createSync();

      final code = nestedCode(app, executable: 'Myntra');
      expect(code.frameworks, [
        p.join(app, 'Contents/Frameworks/a.dylib'),
        p.join(app, 'Contents/Frameworks/b.framework'),
      ]);
      expect(code.programs, [p.join(app, 'Contents/MacOS/MyntraCore')]);
    });
  });

  group('manifest', () {
    late Directory temp;

    setUp(() => temp = Directory.systemTemp.createTempSync('package_test'));
    tearDown(() => temp.deleteSync(recursive: true));

    Future<ManifestEntry> artifact(
      String directory,
      ReleaseOs os,
      ReleaseArch arch,
      String extension, {
      ReleaseLine line = ReleaseLine.rs,
    }) {
      Directory(directory).createSync(recursive: true);
      final context = PackageContext(
        root: Directory.current.path,
        os: os,
        arch: arch,
        line: line,
        version: '0.9.4',
        channel: 'stable',
        commit: 'c' * 40,
        pubspecVersion: '0.9.4+1',
        description: '',
        outputDirectory: directory,
      );
      final name = context.assetName(arch, extension);
      File(p.join(directory, name)).writeAsStringSync(name);
      return describeArtifact(context, PlannedArtifact(name: name, arch: arch));
    }

    test('records each artifact and writes the checksum file', () async {
      final dir = p.join(temp.path, 'linux');
      final entry = await artifact(
        dir,
        ReleaseOs.linux,
        ReleaseArch.amd64,
        'deb',
      );
      final checksums = writeManifest(dir, [entry]);

      expect(checksums, 'Myntra-0.9.4-SHA256SUMS');
      expect(
        File(p.join(dir, checksums)).readAsStringSync(),
        '${sha256.convert(utf8.encode(entry.name))}  ${entry.name}\n',
      );
      final json = jsonDecode(
        File(p.join(dir, manifestName)).readAsStringSync(),
      );
      expect(json['checksums'], checksums);
      expect(json['artifacts'], [
        {
          'name': 'Myntra-0.9.4-linux-amd64.deb',
          'sha256': entry.sha256,
          'size': entry.name.length,
          'line': 'rs',
          'version': '0.9.4',
          'channel': 'stable',
          'os': 'linux',
          'arch': 'amd64',
          'form': null,
          'commit': 'c' * 40,
        },
      ]);
    });

    test('merges the manifests of several runs into one', () async {
      final linux = p.join(temp.path, 'a');
      final macos = p.join(temp.path, 'b');
      final out = p.join(temp.path, 'dist');
      writeManifest(linux, [
        await artifact(linux, ReleaseOs.linux, ReleaseArch.amd64, 'deb'),
      ]);
      writeManifest(macos, [
        await artifact(macos, ReleaseOs.macos, ReleaseArch.arm64, 'dmg'),
      ]);

      final checksums = await mergeManifests([linux, macos], out);

      expect(readManifest(out).map((entry) => entry.name), [
        'Myntra-0.9.4-linux-amd64.deb',
        'Myntra-0.9.4-macos-arm64.dmg',
      ]);
      expect(
        File(
          p.join(out, checksums),
        ).readAsLinesSync().map((l) => l.split('  ').last),
        ['Myntra-0.9.4-linux-amd64.deb', 'Myntra-0.9.4-macos-arm64.dmg'],
      );
      expect(
        File(p.join(out, 'Myntra-0.9.4-macos-arm64.dmg')).existsSync(),
        isTrue,
      );
    });

    test('refuses a file that changed after its run', () async {
      final dir = p.join(temp.path, 'a');
      final entry = await artifact(
        dir,
        ReleaseOs.linux,
        ReleaseArch.amd64,
        'deb',
      );
      writeManifest(dir, [entry]);
      File(p.join(dir, entry.name)).writeAsStringSync('changed');

      expect(
        mergeManifests([dir], p.join(temp.path, 'dist')),
        throwsA(isA<PackageError>()),
      );
    });

    test('keeps one line and version per manifest', () async {
      final dir = p.join(temp.path, 'a');
      final rs = await artifact(dir, ReleaseOs.linux, ReleaseArch.amd64, 'deb');
      final dev = await artifact(
        dir,
        ReleaseOs.linux,
        ReleaseArch.amd64,
        'rpm',
        line: ReleaseLine.dev,
      );

      expect(() => writeManifest(dir, [rs, dev]), throwsA(isA<PackageError>()));
    });
  });
}
