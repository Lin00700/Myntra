import 'dart:io';

import 'package:fl_clash/common/release_asset.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'macos_signing.dart';
import 'steps.dart';

class PackageContext {
  PackageContext({
    required this.root,
    required this.os,
    required this.arch,
    required this.line,
    required this.version,
    required this.channel,
    required this.commit,
    required this.pubspecVersion,
    required this.description,
    required this.outputDirectory,
    this.macosSigning,
  });

  final String root;
  final ReleaseOs os;
  final ReleaseArch arch;
  final ReleaseLine line;
  final String version;
  final String channel;
  final String commit;

  /// `X.Y.Z+N`, which the installers and package managers record.
  final String pubspecVersion;
  final String description;
  final String outputDirectory;

  /// Null keeps the macOS app ad hoc signed and its disk image unnotarized.
  final MacosSigning? macosSigning;

  bool get concord => line == ReleaseLine.concord;

  String get buildName => pubspecVersion.split('+').first;

  String get buildNumber => pubspecVersion.split('+').last;

  String path(String relative) => p.join(root, relative);

  String outputPath(String name) => p.join(outputDirectory, name);

  String stagingPath(String name) => p.join(outputDirectory, '.staging', name);

  String assetName(ReleaseArch arch, String extension, {ReleaseForm? form}) {
    return releaseAssetName(
      version: version,
      os: os,
      arch: arch,
      form: form,
      extension: extension,
      line: line,
    );
  }

  Map<String, dynamic> makeConfig(String format) {
    final name = concord && os == ReleaseOs.linux && format == 'rpm'
        ? 'concord_make_config.yaml'
        : 'make_config.yaml';
    final file = File(path('${os.name}/packaging/$format/$name'));
    if (!file.existsSync()) {
      throw PackageError('${file.path} is missing');
    }
    return _plainYaml(loadYaml(file.readAsStringSync()))
        as Map<String, dynamic>;
  }

  String get linuxBinaryName {
    final cmake = File(path('linux/CMakeLists.txt')).readAsStringSync();
    final match = RegExp(r'set\(BINARY_NAME "([^"]+)"\)').firstMatch(cmake);
    if (match == null) {
      throw const PackageError('no BINARY_NAME in linux/CMakeLists.txt');
    }
    return match[1]!;
  }

  String get linuxApplicationId {
    if (concord) return 'io.github.link2theworld.myntra.concord';
    final cmake = File(path('linux/CMakeLists.txt')).readAsStringSync();
    final match = RegExp(r'set\(APPLICATION_ID "([^"]+)"\)').firstMatch(cmake);
    if (match == null) {
      throw const PackageError('no APPLICATION_ID in linux/CMakeLists.txt');
    }
    return match[1]!;
  }
}

class PlannedArtifact {
  const PlannedArtifact({required this.name, required this.arch, this.form});

  final String name;
  final ReleaseArch arch;
  final ReleaseForm? form;
}

class TargetPlan {
  const TargetPlan({required this.steps, required this.artifacts});

  final List<Step> steps;
  final List<PlannedArtifact> artifacts;
}

Object? _plainYaml(Object? node) {
  return switch (node) {
    YamlMap() => <String, dynamic>{
      for (final MapEntry(:key, :value) in node.entries)
        key.toString(): _plainYaml(value),
    },
    YamlList() => [for (final value in node) _plainYaml(value)],
    _ => node,
  };
}

List<String> stringList(Object? value) {
  return value == null ? const [] : (value as List).cast<String>();
}
