import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:fl_clash/common/release_asset.dart';
import 'package:fl_clash/common/release_signature.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'manifest.dart';
import 'concord.dart';
import 'steps.dart';

const siteScript = 'site/assets/app.js';
const releaseNotesTemplate = '.github/release_template.md';

typedef ReleaseLookup = ({String reader, String name});

const _desktopArches = ['amd64', 'arm64'];

List<String> siteAssetNames(String script, String version) {
  const naming = '`$releaseFilePrefix-\${release.version}-\${id}`';
  if (!script.contains(naming)) {
    throw const PackageError(
      '$siteScript no longer builds names as $naming; '
      'teach tool/src/package/release_contract.dart its new form',
    );
  }
  final ids = [
    for (final match in RegExp(
      r"\bid: (?:'([^']+)'|`([^`]+)`)",
    ).allMatches(script))
      match[1] ?? match[2]!,
    for (final match in RegExp(
      r"assetName\(release, '([^']+)'\)",
    ).allMatches(script))
      match[1]!,
  ];
  return [
    for (final id in ids)
      for (final expanded in _expandArch(id, r'${goArch(arch)}'))
        '$releaseFilePrefix-$version-$expanded',
  ];
}

List<String> releaseNotesAssetNames(String template, String version) {
  return [
    for (final match in RegExp(
      r'releases/download/TAG/([^"]+)"',
    ).allMatches(template))
      _placeholderFree(
        match[1]!.replaceAll('VERSION', version),
        releaseNotesTemplate,
      ),
  ];
}

List<String> updaterAssetNames(String version) {
  final assets = {
    for (final abi in Abi.values) ?selfUpdateAssetFor(abi, replaceable: true),
  };
  return [
    for (final asset in assets)
      releaseAssetName(
        version: version,
        os: asset.os,
        arch: asset.arch,
        form: asset.form,
        extension: asset.extension,
      ),
  ];
}

List<String> concordReleaseAssets(String version) => [
  for (final arch in [ReleaseArch.amd64, ReleaseArch.arm64])
    for (final (os, form, extension) in [
      (ReleaseOs.windows, ReleaseForm.setup, 'exe'),
      (ReleaseOs.windows, ReleaseForm.portable, 'zip'),
      (ReleaseOs.macos, null, 'dmg'),
    ])
      releaseAssetName(
        line: ReleaseLine.concord,
        version: version,
        os: os,
        arch: arch,
        form: form,
        extension: extension,
      ),
  for (final extension in ['rpm', 'deb'])
    releaseAssetName(
      line: ReleaseLine.concord,
      version: version,
      os: ReleaseOs.linux,
      arch: ReleaseArch.amd64,
      extension: extension,
    ),
];

List<ReleaseLookup> releaseLookups(String root, String version) {
  String read(String relative) =>
      File(p.join(root, relative)).readAsStringSync();
  return [
    for (final name in siteAssetNames(read(siteScript), version))
      (reader: siteScript, name: name),
    for (final name in releaseNotesAssetNames(
      read(releaseNotesTemplate),
      version,
    ))
      (reader: releaseNotesTemplate, name: name),
    for (final name in [
      ...updaterAssetNames(version),
      releaseChecksumsName(version),
      releaseSignatureName(version),
    ])
      (reader: 'in-app updater', name: name),
  ];
}

/// Every lookup the release gathered in [directory] would fail, as one line
/// each; empty when the release serves them all.
Future<List<String>> releaseContractFailures(
  String root,
  String directory, {
  String publicKey = updateSigningPublicKey,
}) async {
  final entries = readManifest(directory);
  final version = releaseVersionIn(directory);
  final line = releaseLineIn(directory);
  final concord = line == ReleaseLine.concord;
  final present = {
    for (final file in Directory(directory).listSync().whereType<File>())
      p.basename(file.path),
  };
  final assets = concord
      ? concordReleaseAssets(version)
      : updaterAssetNames(version);
  final checksums = releaseChecksumsName(version, line: line);
  final signature = releaseSignatureName(version, line: line);
  final lookups = concord
      ? [
          for (final name in [...assets, checksums, signature])
            (reader: 'Concord release', name: name),
        ]
      : releaseLookups(root, version);
  final failures = <String>[
    for (final lookup in lookups)
      if (!present.contains(lookup.name))
        '${lookup.reader} looks for ${lookup.name}, which is missing',
  ];
  if (!present.contains(checksums)) return failures;
  final sumsBytes = File(p.join(directory, checksums)).readAsBytesSync();
  if (present.contains(signature) &&
      !await verifyReleaseChecksums(
        sumsBytes,
        File(p.join(directory, signature)).readAsStringSync(),
        publicKey: publicKey,
      )) {
    failures.add(
      'in-app updater finds $signature does not sign $checksums '
      'with updateSigningPublicKey',
    );
  }
  final sums = utf8.decode(sumsBytes);
  final digests = {for (final entry in entries) entry.name: entry.sha256};
  for (final name in assets) {
    if (!present.contains(name)) continue;
    final digest = digests[name];
    if (digest == null) {
      failures.add('in-app updater finds no sha256 for $name in the manifest');
    } else if (releaseChecksum(sums, name) != digest) {
      failures.add(
        'in-app updater finds no matching sha256 for $name in $checksums',
      );
    }
    if (concord) {
      final path = p.join(directory, name);
      final actual = (await sha256.bind(File(path).openRead()).first)
          .toString();
      if (actual != digest) {
        failures.add('$name differs from its signed manifest');
      }
      if (name.endsWith('.zip')) {
        try {
          verifyConcordZip(path);
        } on Exception catch (error) {
          failures.add('$name: $error');
        }
      }
    }
  }
  if (concord) {
    for (final name in present.difference({
      ...assets,
      checksums,
      signature,
      manifestName,
    })) {
      failures.add('unexpected Concord release file $name');
    }
  }
  return failures;
}

Iterable<String> _expandArch(String id, String placeholder) {
  if (!id.contains(placeholder)) return [_placeholderFree(id, siteScript)];
  return [
    for (final arch in _desktopArches)
      _placeholderFree(id.replaceAll(placeholder, arch), siteScript),
  ];
}

String _placeholderFree(String name, String source) {
  if (RegExp(r'\$\{|#\{|TAG|LINE').hasMatch(name)) {
    throw PackageError('$source names $name, with a placeholder left in it');
  }
  return name;
}
