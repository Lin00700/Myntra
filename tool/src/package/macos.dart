import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'context.dart';
import 'concord.dart';
import 'macos_signing.dart';
import 'steps.dart';

const macosProductsPath = 'build/macos/Build/Products/Release';

/// appdmg writes the window layout into `.DS_Store` itself, so packaging
/// never drives Finder.
TargetPlan planDmg(PackageContext context) {
  final config = context.makeConfig('dmg');
  if (context.concord) {
    config['title'] = 'Myntra Concord';
    for (final item in config['contents'] as List) {
      if (item['type'] == 'file') item['path'] = concordMacosApp;
    }
  }
  final name = context.assetName(context.arch, 'dmg');
  final stage = context.stagingPath('dmg');
  final spec = p.join(stage, 'appdmg.json');
  final output = context.outputPath(name);
  final signing = context.macosSigning;

  return TargetPlan(
    steps: [
      Task(
        'copy the .app from $macosProductsPath into $stage and write $spec',
        () async {
          await recreateDirectory(stage);
          final apps = Directory(context.path(macosProductsPath))
              .listSync()
              .where(
                (entity) => context.concord
                    ? p.basename(entity.path) == concordMacosApp
                    : entity.path.endsWith('.app') &&
                          p.basename(entity.path) != concordMacosApp,
              )
              .toList();
          if (apps.length != 1) {
            throw PackageError(
              '$macosProductsPath holds ${apps.length} .app bundles, expected 1',
            );
          }
          await Command('cp', [
            '-RH',
            apps.single.path,
            stage,
          ]).run(verbose: false);
          if (context.concord) {
            verifyConcordBundle(p.join(stage, concordMacosApp), context.os);
          }
          File(spec).writeAsStringSync(jsonEncode(config));
          final previous = File(output);
          if (previous.existsSync()) previous.deleteSync();
        },
      ),
      if (signing != null)
        Task(
          'sign the frameworks and helpers of the .app in $stage, then the '
          '.app with $macosEntitlementsPath, as ${signing.identity}',
          () async {
            final app = Directory(
              stage,
            ).listSync().singleWhere((entity) => entity.path.endsWith('.app'));
            await signing.signApp(
              app.path,
              entitlements: context.path(macosEntitlementsPath),
            );
          },
        ),
      Command('appdmg', [spec, output]),
      if (signing != null) ...[
        signing.sign(output, hardenedRuntime: false),
        Task('notarize $output as ${signing.notaryProfile}', () {
          return signing.notarize(output);
        }),
        Command('xcrun', ['stapler', 'staple', output]),
        Command('spctl', [
          '--assess',
          '--type',
          'open',
          '--context',
          'context:primary-signature',
          '--verbose=2',
          output,
        ]),
      ],
      if (context.concord)
        Task(
          'inspect the Concord app inside $output',
          () => verifyConcordDmg(output),
        ),
    ],
    artifacts: [PlannedArtifact(name: name, arch: context.arch)],
  );
}
