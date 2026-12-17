// tool/package.dart signs with this on the plain Dart VM: no Flutter imports.
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:fl_clash/common/release_asset.dart';

/// Installed apps accept only releases this key signed, so a new key reaches
/// users through a manual download alone.
const updateSigningPublicKey = 'dfpGI7tdP1xuhdwyzHCH70IoSmcky1XgCYMoQ79Ggu0=';

final _ed25519 = Ed25519();

String releaseSignatureName(
  String version, {
  ReleaseLine line = ReleaseLine.dev,
}) {
  return '${releaseChecksumsName(version, line: line)}.sig';
}

String updateSignatureName(String tag) {
  return '${updateChecksumsName(tag)}.sig';
}

Future<bool> verifyReleaseChecksums(
  List<int> checksums,
  String signature, {
  String publicKey = updateSigningPublicKey,
}) async {
  final List<int> signatureBytes;
  final List<int> keyBytes;
  try {
    signatureBytes = base64.decode(signature.trim());
    keyBytes = base64.decode(publicKey);
  } on FormatException {
    return false;
  }
  if (signatureBytes.length != 64 || keyBytes.length != 32) return false;
  return _ed25519.verify(
    checksums,
    signature: Signature(
      signatureBytes,
      publicKey: SimplePublicKey(keyBytes, type: KeyPairType.ed25519),
    ),
  );
}

Future<String> signReleaseChecksums(
  List<int> checksums,
  String privateKeySeed,
) async {
  final seed = base64.decode(privateKeySeed.trim());
  if (seed.length != 32) {
    throw const FormatException('an Ed25519 private key is a 32 byte seed');
  }
  final keyPair = await _ed25519.newKeyPairFromSeed(seed);
  final signature = await _ed25519.sign(checksums, keyPair: keyPair);
  return '${base64.encode(signature.bytes)}\n';
}

Future<({String privateKeySeed, String publicKey})>
newReleaseSigningKey() async {
  final keyPair = await _ed25519.newKeyPair();
  final seed = await keyPair.extractPrivateKeyBytes();
  final publicKey = await keyPair.extractPublicKey();
  return (
    privateKeySeed: base64.encode(seed),
    publicKey: base64.encode(publicKey.bytes),
  );
}
