import 'dart:io';

import 'package:archive/archive.dart';
import 'package:fl_clash/common/release_asset.dart';
import 'package:fl_clash/common/release_signature.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../../tool/package.dart' as package;
import '../../tool/src/package/context.dart';
import '../../tool/src/package/manifest.dart';
import '../../tool/src/package/release_contract.dart';
import '../../tool/src/package/signature.dart';
import '../../tool/src/package/steps.dart';

const _version = '0.9.5';

late final ({String privateKeySeed, String publicKey}) _key;

String _read(String relative) =>
    File(p.join(Directory.current.path, relative)).readAsStringSync();

/// Packages every row of the release matrix in build.yaml the way CI does,
/// with each file holding its own name, and merges them into [directory].
Future<void> _writeRelease(String directory) async {
  final workflow = loadYaml(_read('.github/workflows/build.yaml')) as YamlMap;
  final rows =
      (((workflow['jobs'] as YamlMap)['build'] as YamlMap)['strategy']
              as YamlMap)['matrix']['include']
          as YamlList;
  final entries = <ManifestEntry>[];
  for (final row in rows.cast<YamlMap>()) {
    final os = ReleaseOs.values.byName(row['platform'] as String);
    final context = PackageContext(
      root: Directory.current.path,
      os: os,
      arch: os == ReleaseOs.android
          ? ReleaseArch.universal
          : ReleaseArch.values.byName(row['arch'] as String),
      line: ReleaseLine.dev,
      version: _version,
      channel: 'stable',
      commit: 'c' * 40,
      pubspecVersion: '$_version+1',
      description: '',
      outputDirectory: directory,
    );
    for (final target in package.defaultTargets[os]!) {
      final plan = package.planTarget(
        context,
        target,
        androidArches: const [
          ReleaseArch.arm64,
          ReleaseArch.armv7,
          ReleaseArch.amd64,
        ],
      );
      for (final artifact in plan.artifacts) {
        File(
          context.outputPath(artifact.name),
        ).writeAsStringSync(artifact.name);
        entries.add(await describeArtifact(context, artifact));
      }
    }
  }
  writeManifest(directory, entries);
  await signRelease(directory, _key.privateKeySeed, publicKey: _key.publicKey);
}

Future<List<String>> _failures(String directory) {
  return releaseContractFailures(
    Directory.current.path,
    directory,
    publicKey: _key.publicKey,
  );
}

void main() {
  test(
    'Concord requires its own signed assets and rejects legacy ZIP contents',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'concord-contract',
      );
      addTearDown(() => directory.delete(recursive: true));
      final entries = <ManifestEntry>[];
      final targets = [
        for (final arch in [ReleaseArch.amd64, ReleaseArch.arm64])
          for (final os in [ReleaseOs.windows, ReleaseOs.macos]) (os, arch),
        (ReleaseOs.linux, ReleaseArch.amd64),
      ];
      for (final (os, arch) in targets) {
        final context = PackageContext(
          root: Directory.current.path,
          os: os,
          arch: arch,
          line: ReleaseLine.concord,
          version: _version,
          channel: 'stable',
          commit: 'c' * 40,
          pubspecVersion: '$_version+1',
          description: '',
          outputDirectory: directory.path,
        );
        for (final target in package.defaultTargetsFor(os, concord: true)) {
          final artifact = package
              .planTarget(context, target, androidArches: [])
              .artifacts
              .single;
          final file = File(context.outputPath(artifact.name));
          if (target == 'zip') {
            file.writeAsBytesSync(
              ZipEncoder().encode(
                Archive()
                  ..addFile(ArchiveFile('Myntra Concord.exe', 1, [0]))
                  ..addFile(ArchiveFile('concord.exe', 1, [0]))
                  ..addFile(ArchiveFile('MyntraConcordHelper.exe', 1, [0]))
                  ..addFile(ArchiveFile('geodata/cn_domain.mrs', 1, [0]))
                  ..addFile(ArchiveFile('geodata/cn_ip.mrs', 1, [0])),
              ),
            );
          } else {
            file.writeAsStringSync(artifact.name);
          }
          entries.add(await describeArtifact(context, artifact));
        }
      }
      expect(
        entries.map((entry) => entry.name),
        containsAll([
          'Myntra-Concord-$_version-linux-amd64.rpm',
          'Myntra-Concord-$_version-linux-amd64.deb',
        ]),
      );
      expect(
        entries.map((entry) => entry.name),
        unorderedEquals(concordReleaseAssets(_version)),
      );
      expect(
        writeManifest(directory.path, entries),
        'Myntra-Concord-$_version-SHA256SUMS',
      );
      final key = await newReleaseSigningKey();
      expect(
        await signRelease(
          directory.path,
          key.privateKeySeed,
          publicKey: key.publicKey,
        ),
        'Myntra-Concord-$_version-SHA256SUMS.sig',
      );
      Future<List<String>> check() => releaseContractFailures(
        Directory.current.path,
        directory.path,
        publicKey: key.publicKey,
      );
      expect(await check(), isEmpty);
      final rpm = File(
        p.join(directory.path, 'Myntra-Concord-$_version-linux-amd64.rpm'),
      );
      final rpmContent = rpm.readAsBytesSync();
      rpm.deleteSync();
      expect(
        await check(),
        contains(
          'Concord release looks for Myntra-Concord-$_version-linux-amd64.rpm, which is missing',
        ),
      );
      rpm.writeAsBytesSync(rpmContent);
      final deb = File(
        p.join(directory.path, 'Myntra-Concord-$_version-linux-amd64.deb'),
      );
      final debContent = deb.readAsBytesSync();
      deb.deleteSync();
      expect(await check(), [
        'Concord release looks for Myntra-Concord-$_version-linux-amd64.deb, which is missing',
      ]);
      deb.writeAsBytesSync(debContent);
      expect(await check(), isEmpty);
      final zip = entries.firstWhere((entry) => entry.name.endsWith('.zip'));
      File(p.join(directory.path, zip.name)).writeAsBytesSync(
        ZipEncoder().encode(
          Archive()
            ..addFile(ArchiveFile('Myntra Concord.exe', 1, [0]))
            ..addFile(ArchiveFile('concord.exe', 1, [0]))
            ..addFile(ArchiveFile('data/MyntraCore.exe', 1, [0])),
        ),
      );
      expect(
        await check(),
        containsAll([
          contains('differs from its signed manifest'),
          contains('legacy payload myntracore.exe'),
        ]),
      );
    },
  );

  test('a Concord release ships the Linux rpm and deb for amd64 only', () {
    expect(
      concordReleaseAssets(_version).where((name) => name.contains('-linux-')),
      [
        'Myntra-Concord-$_version-linux-amd64.rpm',
        'Myntra-Concord-$_version-linux-amd64.deb',
      ],
    );
  });

  test('reads the names the site asks for from its script', () {
    expect(siteAssetNames(_read(siteScript), _version), [
      'Myntra-0.9.5-windows-amd64-setup.exe',
      'Myntra-0.9.5-windows-arm64-setup.exe',
      'Myntra-0.9.5-windows-amd64-portable.zip',
      'Myntra-0.9.5-windows-arm64-portable.zip',
      'Myntra-0.9.5-macos-arm64.dmg',
      'Myntra-0.9.5-macos-amd64.dmg',
      'Myntra-0.9.5-SHA256SUMS',
    ]);
  });

  test('reads every link of the release notes template', () {
    expect(
      releaseNotesAssetNames(_read(releaseNotesTemplate), _version),
      unorderedEquals([
        'Myntra-0.9.5-windows-amd64-setup.exe',
        'Myntra-0.9.5-windows-amd64-portable.zip',
        'Myntra-0.9.5-windows-arm64-setup.exe',
        'Myntra-0.9.5-windows-arm64-portable.zip',
        'Myntra-0.9.5-macos-arm64.dmg',
        'Myntra-0.9.5-macos-amd64.dmg',
      ]),
    );
  });

  test('lists each installer the updater downloads', () {
    expect(
      updaterAssetNames(_version),
      unorderedEquals([
        'Myntra-0.9.5-windows-amd64-setup.exe',
        'Myntra-0.9.5-windows-arm64-setup.exe',
        'Myntra-0.9.5-macos-arm64.dmg',
        'Myntra-0.9.5-macos-amd64.dmg',
      ]),
    );
  });

  test('refuses a source that still holds a placeholder', () {
    expect(
      () => siteAssetNames(
        _read(siteScript).replaceFirst('macos-arm64.dmg', r'macos-${arch}.dmg'),
        _version,
      ),
      throwsA(isA<PackageError>()),
    );
  });

  group('a release built by the CI matrix', () {
    late Directory temp;

    setUpAll(() async => _key = await newReleaseSigningKey());

    setUp(() => temp = Directory.systemTemp.createTempSync('release_contract'));
    tearDown(() => temp.deleteSync(recursive: true));

    test('serves every name it is looked up by', () async {
      await _writeRelease(temp.path);

      expect(await _failures(temp.path), []);
    });

    test('names each reader of a missing file', () async {
      await _writeRelease(temp.path);
      File(
        p.join(temp.path, 'Myntra-0.9.5-windows-arm64-setup.exe'),
      ).deleteSync();

      const missing = 'Myntra-0.9.5-windows-arm64-setup.exe, which is missing';
      expect(await _failures(temp.path), [
        '$siteScript looks for $missing',
        '$releaseNotesTemplate looks for $missing',
        'in-app updater looks for $missing',
      ]);
    });

    test('catches a checksum file that misstates an installer', () async {
      await _writeRelease(temp.path);
      final sums = File(p.join(temp.path, 'Myntra-0.9.5-SHA256SUMS'));
      sums.writeAsStringSync(
        sums
            .readAsLinesSync()
            .map((line) {
              return line.endsWith('windows-amd64-setup.exe')
                  ? line.replaceRange(0, 64, '0' * 64)
                  : line;
            })
            .join('\n'),
      );
      await signRelease(
        temp.path,
        _key.privateKeySeed,
        publicKey: _key.publicKey,
      );

      const failure =
          'in-app updater finds no matching sha256 for '
          'Myntra-0.9.5-windows-amd64-setup.exe in Myntra-0.9.5-SHA256SUMS';
      expect(await _failures(temp.path), [failure]);
    });

    test('catches an installer left from an earlier run that neither list '
        'names', () async {
      await _writeRelease(temp.path);
      const stale = 'Myntra-0.9.5-macos-arm64.dmg';
      writeManifest(temp.path, [
        for (final entry in readManifest(temp.path))
          if (entry.name != stale) entry,
      ]);
      await signRelease(
        temp.path,
        _key.privateKeySeed,
        publicKey: _key.publicKey,
      );

      expect(File(p.join(temp.path, stale)).existsSync(), isTrue);
      expect(await _failures(temp.path), [
        'in-app updater finds no sha256 for $stale in the manifest',
      ]);
    });

    test('names a signature the release lacks', () async {
      await _writeRelease(temp.path);
      File(p.join(temp.path, 'Myntra-0.9.5-SHA256SUMS.sig')).deleteSync();

      const failure =
          'in-app updater looks for Myntra-0.9.5-SHA256SUMS.sig, '
          'which is missing';
      expect(await _failures(temp.path), [failure]);
    });

    test('catches a checksum file changed after signing', () async {
      await _writeRelease(temp.path);
      File(
        p.join(temp.path, 'Myntra-0.9.5-SHA256SUMS'),
      ).writeAsStringSync('\n', mode: FileMode.append);

      const failure =
          'in-app updater finds Myntra-0.9.5-SHA256SUMS.sig does not sign '
          'Myntra-0.9.5-SHA256SUMS with updateSigningPublicKey';
      expect(await _failures(temp.path), [failure]);
    });
  });
}
