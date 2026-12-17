import 'dart:io';

import 'package:fl_clash/common/release_asset.dart';
import 'package:fl_clash/common/release_signature.dart';
import 'package:path/path.dart' as p;

import 'manifest.dart';
import 'steps.dart';

const signingKeyVariable = 'MYNTRA_UPDATE_SIGNING_KEY';

Future<String> signRelease(
  String directory,
  String privateKeySeed, {
  String publicKey = updateSigningPublicKey,
}) async {
  final version = releaseVersionIn(directory);
  final line = releaseLineIn(directory);
  final checksums = File(
    p.join(directory, releaseChecksumsName(version, line: line)),
  );
  final bytes = checksums.readAsBytesSync();
  final signature = await signReleaseChecksums(bytes, privateKeySeed);
  if (!await verifyReleaseChecksums(bytes, signature, publicKey: publicKey)) {
    throw const PackageError(
      '$signingKeyVariable is not the key of updateSigningPublicKey in '
      'lib/common/release_signature.dart',
    );
  }
  final name = releaseSignatureName(version, line: line);
  File(p.join(directory, name)).writeAsStringSync(signature);
  return name;
}

Future<String> writeSigningKey(String path, {required String root}) async {
  final file = File(p.absolute(path));
  if (p.isWithin(p.absolute(root), file.path)) {
    throw PackageError('$path is inside the checkout; keep the key out of it');
  }
  if (file.existsSync()) {
    throw PackageError(
      '$path exists, and the releases signed by that key may still need it',
    );
  }
  final key = await newReleaseSigningKey();
  file
    ..createSync(recursive: true)
    ..writeAsStringSync('${key.privateKeySeed}\n');
  if (!Platform.isWindows) {
    Process.runSync('chmod', ['600', file.path]);
  }
  return key.publicKey;
}
