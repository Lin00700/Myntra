import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:fl_clash/common/release_asset.dart';
import 'package:path/path.dart' as p;

import 'context.dart';
import 'steps.dart';

const concordMacosApp = 'Myntra Concord.app';
const concordMacosBundleId = 'io.github.link2theworld.myntra.concord';
const concordWindowsRunner = 'Myntra Concord.exe';
const concordLinuxPackage = 'myntra-concord';
const concordLinuxBinary = 'myntra-concord';
const concordLinuxAppId = 'io.github.link2theworld.myntra.concord';
const concordLinuxHelper = 'MyntraConcordHelper';
const concordLinuxInstallRoot = '/usr/libexec/$concordLinuxPackage';
const concordDebSourcesPath =
    '/etc/apt/sources.list.d/$concordLinuxPackage.sources';
const concordDebKeyringPath = '/usr/share/keyrings/$concordLinuxPackage.asc';

const _concordLinuxInstalledPaths = [
  '$concordLinuxInstallRoot/$concordLinuxBinary',
  '$concordLinuxInstallRoot/concord',
  '$concordLinuxInstallRoot/$concordLinuxHelper',
  '$concordLinuxInstallRoot/geodata/cn_domain.mrs',
  '$concordLinuxInstallRoot/geodata/cn_ip.mrs',
  '/usr/bin/$concordLinuxBinary',
  '/usr/share/applications/$concordLinuxAppId.desktop',
  '/usr/share/icons/hicolor/256x256/apps/$concordLinuxPackage.png',
  '/usr/share/pixmaps/$concordLinuxPackage.png',
];

final _setupBuildAssetsPattern = RegExp(
  r'^(    setup:\r?\n      build_assets: )(true|false)(\r?$)',
  multiLine: true,
);

Task _verifyConcordSubmoduleStep(PackageContext context) {
  return Task('verify the pinned Concord submodule', () async {
    final status = await capture('git', [
      'submodule',
      'status',
      '--',
      'concord',
    ], workingDirectory: context.root);
    if (!RegExp(r'^[a-f0-9]+ concord(?: |$)').hasMatch(status)) {
      throw const PackageError('Run git submodule update --init concord');
    }
  });
}

Future<T> withSetupBuildAssetsDisabled<T>(
  String pubspecPath,
  Future<T> Function() action,
) async {
  final file = File(pubspecPath);
  final originalBytes = file.readAsBytesSync();
  final originalText = file.readAsStringSync();
  final matches = _setupBuildAssetsPattern.allMatches(originalText).length;
  if (matches != 1) {
    throw const PackageError(
      'Cannot find the setup build_assets switch in pubspec.yaml',
    );
  }
  final updatedText = originalText.replaceFirstMapped(
    _setupBuildAssetsPattern,
    (match) => '${match[1]}false${match[3]}',
  );
  final changed = updatedText != originalText;
  if (changed) file.writeAsStringSync(updatedText);
  var drifted = false;
  late final T result;
  try {
    result = await action();
  } finally {
    if (changed) {
      if (file.readAsStringSync() == updatedText) {
        file.writeAsBytesSync(originalBytes);
      } else {
        drifted = true;
      }
    }
  }
  if (drifted) {
    throw const PackageError(
      'pubspec.yaml changed during the build; restore setup build_assets manually',
    );
  }
  return result;
}

List<Step> planConcordBuild(PackageContext context, {required bool verbose}) {
  if (context.os == ReleaseOs.windows) {
    return [
      Command('powershell.exe', [
        '-NoProfile',
        '-File',
        context.path('tool/concord_windows.ps1'),
        '-Release',
        '-BuildName',
        context.buildName,
        '-BuildNumber',
        context.buildNumber,
      ], workingDirectory: context.root),
    ];
  }
  if (context.os == ReleaseOs.linux) {
    if (context.arch != ReleaseArch.amd64) {
      throw const PackageError(
        'Concord Linux packaging supports only amd64 (x86_64)',
      );
    }
    const triple = 'x86_64-unknown-linux-gnu';
    final source = context.path('concord');
    final executable = context.path('concord/target/$triple/release/concord');
    final helperTarget = context.path('build/concord-helper');
    final helper = p.join(helperTarget, triple, 'release', 'helper');
    return [
      _verifyConcordSubmoduleStep(context),
      Command('cargo', [
        '+1.100.0',
        'build',
        '--locked',
        '--release',
        '-p',
        'concord-desktop',
        '--target',
        triple,
        '--target-dir',
        context.path('concord/target'),
      ], workingDirectory: source),
      Task(
        'build the Concord Linux Helper against the SHA256 of $executable',
        () async {
          final coreFile = File(executable);
          if (!coreFile.existsSync()) {
            throw PackageError('missing built Concord core at $executable');
          }
          final coreSha = (await sha256.bind(coreFile.openRead()).first)
              .toString();
          await Command(
            'cargo',
            [
              '+1.100.0',
              'build',
              '--locked',
              '--release',
              '--manifest-path',
              'services/helper/Cargo.toml',
              '--target',
              triple,
              '--target-dir',
              helperTarget,
            ],
            workingDirectory: context.root,
            environment: {'CORE_NAME': 'concord', 'CORE_SHA256': coreSha},
          ).run(verbose: verbose);
        },
      ),
      Task(
        'build the Concord Linux release bundle without the Go core build hook',
        () => withSetupBuildAssetsDisabled(
          context.path('pubspec.yaml'),
          () => Command(
            'flutter',
            [
              'build',
              'linux',
              '--release',
              '--no-pub',
              '--target=lib/main_concord.dart',
              '--dart-define-from-file=env.json',
              '--build-name',
              context.buildName,
              '--build-number',
              context.buildNumber,
              if (verbose) '--verbose',
            ],
            workingDirectory: context.root,
            environment: {
              'MYNTRA_CONCORD_EXE': executable,
              'MYNTRA_CONCORD_HELPER': helper,
            },
          ).run(verbose: verbose),
        ),
      ),
    ];
  }
  if (context.os != ReleaseOs.macos) {
    throw const PackageError(
      'Concord release packaging supports Windows, macOS and Linux',
    );
  }
  final arch = context.arch == ReleaseArch.arm64 ? 'aarch64' : 'x86_64';
  final triple = '$arch-apple-darwin';
  final source = context.path('concord');
  final executable = context.path('concord/target/$triple/release/concord');
  final helperTarget = context.path('build/concord-helper');
  return [
    _verifyConcordSubmoduleStep(context),
    Command('cargo', [
      '+1.100.0',
      'build',
      '--locked',
      '--release',
      '-p',
      'concord-desktop',
      '--target',
      triple,
      '--target-dir',
      context.path('concord/target'),
    ], workingDirectory: source),
    Command(
      'cargo',
      [
        '+1.100.0',
        'build',
        '--locked',
        '--release',
        '--manifest-path',
        'services/helper/Cargo.toml',
        '--target',
        triple,
        '--target-dir',
        helperTarget,
      ],
      workingDirectory: context.root,
      environment: {'CORE_NAME': 'concord'},
    ),
    Command(
      'flutter',
      [
        'build',
        'macos',
        '--release',
        '--target=lib/main_concord.dart',
        '--dart-define-from-file=env.json',
        '--build-name',
        context.buildName,
        '--build-number',
        context.buildNumber,
        if (verbose) '--verbose',
      ],
      workingDirectory: context.root,
      environment: {
        'XCODE_XCCONFIG_FILE': context.path(
          'macos/Runner/Configs/Concord.xcconfig',
        ),
        'MYNTRA_CONCORD_EXE': executable,
        'MYNTRA_CONCORD_HELPER': p.join(
          helperTarget,
          triple,
          'release',
          'helper',
        ),
        'MYNTRA_CONCORD_EXCLUDED_ARCHS': arch == 'aarch64' ? 'x86_64' : 'arm64',
        if (context.arch == ReleaseArch.arm64)
          'FLUTTER_MACOS_ARM64_ONLY': 'true',
      },
    ),
  ];
}

List<String> concordPayloadFailures(Iterable<String> paths, ReleaseOs os) {
  final names = paths
      .map((path) => p.posix.basename(path.replaceAll('\\', '/')).toLowerCase())
      .toSet();
  final required = {
    ...switch (os) {
      ReleaseOs.windows => {
        concordWindowsRunner.toLowerCase(),
        'concord.exe',
        'myntraconcordhelper.exe',
      },
      ReleaseOs.macos => {'myntra concord', 'concord', 'myntraconcordhelper'},
      ReleaseOs.linux => {
        concordLinuxBinary,
        'concord',
        concordLinuxHelper.toLowerCase(),
      },
      _ => throw ArgumentError.value(os, 'os'),
    },
    'cn_domain.mrs',
    'cn_ip.mrs',
  };
  return [
    for (final name in required)
      if (!names.contains(name)) 'missing Concord payload $name',
    for (final name in names)
      if (name.startsWith('myntracore') ||
          name.startsWith('flclashcore') ||
          name.contains('helperservice') ||
          name.contains('cronet') ||
          ((os == ReleaseOs.windows || os == ReleaseOs.linux) &&
              name == 'manifest.json') ||
          (os == ReleaseOs.linux && name == 'flclash') ||
          name == 'enableloopback.exe' ||
          name == 'myntra.exe')
        'legacy payload $name',
  ];
}

List<String> concordRpmListingFailures(Iterable<String> paths) {
  final normalized = paths
      .map((path) => path.trim())
      .where((path) => path.isNotEmpty)
      .toSet();
  const requiredPaths = [
    ..._concordLinuxInstalledPaths,
    '/etc/yum.repos.d/$concordLinuxPackage.repo',
    '/etc/pki/rpm-gpg/RPM-GPG-KEY-$concordLinuxPackage',
  ];
  return [
    ...concordPayloadFailures(normalized, ReleaseOs.linux),
    for (final requiredPath in requiredPaths)
      if (!normalized.contains(requiredPath))
        'missing Concord RPM path $requiredPath',
    for (final entry in normalized)
      if (_isForbiddenConcordLinuxPath(entry))
        'forbidden Concord RPM path $entry',
  ];
}

bool _isForbiddenConcordLinuxPath(String path) {
  return path.startsWith('/opt/') ||
      path.startsWith('/usr/share/FlClash') ||
      path.startsWith('/usr/share/$concordLinuxPackage');
}

final _debContentsLine = RegExp(r'^(\S)\S*\s+\S+\s+\d+\s+\S+\s+\S+\s+\.(/.*)$');

/// The kind (`-`, `d`, `l`, ...) of every entry `dpkg-deb --contents` lists,
/// by its absolute path.
Map<String, String> debContentsEntries(String listing) {
  return {
    for (final line in listing.split('\n'))
      if (_debContentsLine.firstMatch(line.trim()) case final match?)
        _debContentsPath(match[1]!, match[2]!): match[1]!,
  };
}

String _debContentsPath(String kind, String name) {
  final path = kind == 'l' ? name.split(' -> ').first : name;
  return path.length > 1 && path.endsWith('/')
      ? path.substring(0, path.length - 1)
      : path;
}

List<String> concordDebListingFailures(
  String contents, {
  required String conffiles,
}) {
  final entries = debContentsEntries(contents);
  final paths = entries.keys.where((path) => path != '/').toList();
  const requiredPaths = [
    ..._concordLinuxInstalledPaths,
    concordDebSourcesPath,
    concordDebKeyringPath,
  ];
  const launcher = '/usr/bin/$concordLinuxBinary';
  return [
    ...concordPayloadFailures(paths, ReleaseOs.linux),
    for (final requiredPath in requiredPaths)
      if (!entries.containsKey(requiredPath))
        'missing Concord deb path $requiredPath',
    if (entries[launcher] case final kind? when kind != 'l')
      '$launcher is not a symbolic link',
    for (final entry in paths)
      if (_isForbiddenConcordLinuxPath(entry))
        'forbidden Concord deb path $entry',
    if (!conffiles
        .split('\n')
        .map((line) => line.trim())
        .contains(concordDebSourcesPath))
      'conffiles leaves out $concordDebSourcesPath',
  ];
}

List<String> concordDebFieldFailures(String fields, {required String version}) {
  final values = {
    for (final line in fields.split('\n'))
      if (line.indexOf(':') case final colon when colon > 0)
        line.substring(0, colon).trim(): line.substring(colon + 1).trim(),
  };
  return [
    for (final (field, expected) in [
      ('Package', concordLinuxPackage),
      ('Architecture', 'amd64'),
      ('Version', version),
    ])
      if (values[field] != expected)
        'deb $field is ${values[field]}, expected $expected',
  ];
}

Future<void> verifyConcordDeb(String path, {required String version}) async {
  final fields = await capture('dpkg-deb', [
    '--field',
    path,
    'Package',
    'Architecture',
    'Version',
  ]);
  final contents = await capture('dpkg-deb', ['--contents', path]);
  final conffiles = await capture('dpkg-deb', ['--info', path, 'conffiles']);
  final failures = [
    ...concordDebFieldFailures(fields, version: version),
    ...concordDebListingFailures(contents, conffiles: conffiles),
  ];
  if (failures.isNotEmpty) {
    throw PackageError('$path: ${failures.join('; ')}');
  }
}

bool isValidRpmSignatureOutput(String output) {
  return output
      .split('\n')
      .any(
        (line) => RegExp(r':\s+digests signatures OK$').hasMatch(line.trim()),
      );
}

Future<void> verifyConcordRpm(String path, {RpmSigning? signing}) async {
  final metadata = await capture('rpm', [
    '-qp',
    '--qf',
    '%{NAME}\n%{ARCH}\n',
    path,
  ]);
  final fields = metadata.split('\n').map((line) => line.trim()).toList();
  if (fields.length != 2 ||
      fields[0] != concordLinuxPackage ||
      fields[1] != 'x86_64') {
    throw PackageError('$path contains unexpected RPM metadata: $metadata');
  }
  final listing = await capture('rpm', ['-qpl', path]);
  final failures = concordRpmListingFailures(listing.split('\n'));
  if (failures.isNotEmpty) {
    throw PackageError('$path: ${failures.join('; ')}');
  }
  if (signing != null) {
    if (!File(signing.publicKeyPath).existsSync()) {
      throw PackageError(
        'RPM GPG public key is missing at ${signing.publicKeyPath}',
      );
    }
    final db = await Directory.systemTemp.createTemp('concord-rpmdb-');
    try {
      await Command('rpm', [
        '--dbpath',
        db.path,
        '--import',
        signing.publicKeyPath,
      ]).run(verbose: false);
      final checked = await capture('rpm', ['--dbpath', db.path, '-K', path]);
      if (!isValidRpmSignatureOutput(checked)) {
        throw PackageError('$path failed RPM GPG signature check: $checked');
      }
    } finally {
      await db.delete(recursive: true);
    }
  }
}

void verifyConcordBundle(String path, ReleaseOs os) {
  final entries = Directory(path).listSync(recursive: true, followLinks: false);
  final failures = concordPayloadFailures(
    entries.map((entry) => entry.path),
    os,
  );
  if (failures.isNotEmpty) throw PackageError('$path: ${failures.join('; ')}');
}

void verifyConcordZip(String path) {
  final input = InputFileStream(path);
  try {
    final archive = ZipDecoder().decodeStream(input);
    final failures = concordPayloadFailures(
      archive.files.map((entry) => entry.name),
      ReleaseOs.windows,
    );
    if (failures.isNotEmpty) {
      throw PackageError('$path: ${failures.join('; ')}');
    }
  } finally {
    input.closeSync();
  }
}

Future<void> verifyConcordDmg(String path) async {
  final mount = await Directory.systemTemp.createTemp('concord-dmg-');
  try {
    await Command('hdiutil', [
      'attach',
      path,
      '-nobrowse',
      '-readonly',
      '-noautoopen',
      '-mountpoint',
      mount.path,
    ]).run(verbose: false);
    try {
      final app = p.join(mount.path, concordMacosApp);
      verifyConcordBundle(mount.path, ReleaseOs.macos);
      final id = await capture('plutil', [
        '-extract',
        'CFBundleIdentifier',
        'raw',
        '-o',
        '-',
        p.join(app, 'Contents', 'Info.plist'),
      ]);
      if (id != concordMacosBundleId) {
        throw PackageError('$path contains the wrong app identity: $id');
      }
    } finally {
      await Command('hdiutil', ['detach', mount.path]).run(verbose: false);
    }
  } finally {
    await mount.delete();
  }
}

/// Installs twice, as an update does, and expects the Helper's service to keep
/// its account and to go with the app. The service takes no folder that other
/// accounts can write, such as the temporary one.
Future<void> verifyConcordInstaller(String path) async {
  const service = 'MyntraConcordHelper';
  final directory = await Directory(
    Platform.environment['ProgramFiles']!,
  ).createTemp('concord-installer-');
  final helper = p.join(directory.path, '$service.exe');
  final uninstall = p.join(directory.path, 'unins000.exe');
  const silent = ['/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART'];
  Future<void> install() => Command(path, [
    ...silent,
    '/SP-',
    '/DIR=${directory.path}',
    '/NOICONS',
  ]).run(verbose: false);
  Future<String> imagePath() async {
    const key = r'HKLM\SYSTEM\CurrentControlSet\Services\' + service;
    final value = await Process.run('reg', ['query', key, '/v', 'ImagePath']);
    return value.exitCode == 0 ? '${value.stdout}'.trim() : '';
  }

  try {
    await install();
    verifyConcordBundle(directory.path, ReleaseOs.windows);
    // Git Bash puts a `whoami` of its own first.
    final whoami = p.join(
      Platform.environment['SystemRoot'] ?? r'C:\Windows',
      'System32',
      'whoami.exe',
    );
    final account = await capture(whoami, ['/user', '/fo', 'csv', '/nh']);
    final sid = account.split(',').last.replaceAll('"', '');
    await Command(helper, ['install', '--owner-sid', sid]).run(verbose: false);
    final registered = await imagePath();
    await install();
    final updated = await imagePath();
    if (!registered.contains(sid) || updated != registered) {
      throw PackageError('$service changed from "$registered" to "$updated"');
    }
  } finally {
    if (File(uninstall).existsSync()) {
      await Command(uninstall, silent).run(verbose: false);
    }
    await _deleteOnceUninstalled(directory, uninstall);
  }
  final left = await imagePath();
  if (left.isNotEmpty) throw PackageError('$service is left behind: $left');
}

Future<void> _deleteOnceUninstalled(
  Directory directory,
  String uninstall,
) async {
  for (var second = 0; directory.existsSync(); second++) {
    if (second == 120) {
      throw PackageError('${directory.path} is still in use after 2 minutes');
    }
    if (second > 0) await Future<void>.delayed(const Duration(seconds: 1));
    if (File(uninstall).existsSync()) continue;
    try {
      await directory.delete(recursive: true);
    } on FileSystemException {
      continue;
    }
  }
}
