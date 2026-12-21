import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:fl_clash/common/app_update.dart';
import 'package:fl_clash/common/release_asset.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String? nameOn(Abi abi, {required bool replaceable}) {
    final asset = selfUpdateAssetFor(abi, replaceable: replaceable);
    return asset == null ? null : updateAssetName('v0.9.4', asset);
  }

  group('selfUpdateAssetFor', () {
    test('names the Windows installer only for an installed build', () {
      expect(
        nameOn(Abi.windowsX64, replaceable: true),
        'Myntra-0.9.4-windows-amd64-setup.exe',
      );
      expect(
        nameOn(Abi.windowsArm64, replaceable: true),
        'Myntra-0.9.4-windows-arm64-setup.exe',
      );
      expect(nameOn(Abi.windowsX64, replaceable: false), isNull);
    });

    test('names the macOS dmg only for a bundle the updater can replace', () {
      expect(
        nameOn(Abi.macosArm64, replaceable: true),
        'Myntra-0.9.4-macos-arm64.dmg',
      );
      expect(
        nameOn(Abi.macosX64, replaceable: true),
        'Myntra-0.9.4-macos-amd64.dmg',
      );
      expect(nameOn(Abi.macosArm64, replaceable: false), isNull);
    });

    test('leaves Android and Linux, which ship no release, to the release '
        'page', () {
      for (final abi in [
        Abi.androidArm64,
        Abi.androidArm,
        Abi.androidX64,
        Abi.linuxX64,
        Abi.linuxArm64,
      ]) {
        expect(nameOn(abi, replaceable: true), isNull);
      }
    });
  });

  group('defaultSelfUpdateAsset', () {
    test('uses the Linux package asset only for Concord with the Helper', () {
      for (final package in LinuxPackage.values) {
        final asset = defaultSelfUpdateAsset(
          abi: Abi.linuxX64,
          isConcord: true,
          isWindows: false,
          isLinux: true,
          hasConcordHelper: true,
          isInstalledWindows: false,
          canReplaceMacos: false,
          linuxPackage: () => package,
        );
        expect(asset, isNotNull);
        expect(
          updateAssetName('concord-v0.9.5-pre.1', asset!),
          'Myntra-Concord-0.9.5-pre.1-linux-amd64.${package.name}',
        );
      }
      for (final (abi, isConcord, hasHelper) in [
        (Abi.linuxX64, true, false),
        (Abi.linuxX64, false, true),
      ]) {
        expect(
          defaultSelfUpdateAsset(
            abi: abi,
            isConcord: isConcord,
            isWindows: false,
            isLinux: true,
            hasConcordHelper: hasHelper,
            isInstalledWindows: false,
            canReplaceMacos: false,
            linuxPackage: () => fail('asked for the package of $abi'),
          ),
          isNull,
        );
      }
      expect(
        defaultSelfUpdateAsset(
          abi: Abi.linuxArm64,
          isConcord: true,
          isWindows: false,
          isLinux: true,
          hasConcordHelper: true,
          isInstalledWindows: false,
          canReplaceMacos: false,
          linuxPackage: () => LinuxPackage.deb,
        ),
        isNull,
      );
    });

    test('takes the package kind the dpkg database lists', () {
      final dpkg = installedByDpkg;
      addTearDown(() => installedByDpkg = dpkg);

      installedByDpkg = () => true;
      expect(installedLinuxPackage, LinuxPackage.deb);
      installedByDpkg = () => false;
      expect(installedLinuxPackage, LinuxPackage.rpm);
      expect(concordDpkgFileList, '/var/lib/dpkg/info/myntra-concord.list');
    });
  });

  test('concordTagOfVersion round-trips stable, pre, and rebuild versions', () {
    for (final (version, tag) in [
      ('0.9.5', 'concord-v0.9.5'),
      ('0.9.5-pre.1', 'concord-v0.9.5-pre.1'),
      ('0.9.5-pre.1.2', 'concord-v0.9.5-pre.1+2'),
    ]) {
      expect(concordTagOfVersion(version), tag);
      expect(isConcordReleaseTag(tag), isTrue);
      expect(releaseVersionOfTag(tag), version);
    }
  });

  test('asks for the files a rebuild tag published', () {
    final asset = selfUpdateAssetFor(Abi.windowsX64, replaceable: true)!;

    expect(
      updateAssetName('v0.9.4-pre.1+2', asset),
      'Myntra-0.9.4-pre.1.2-windows-amd64-setup.exe',
    );
    expect(
      updateChecksumsName('v0.9.4-pre.1+2'),
      'Myntra-0.9.4-pre.1.2-SHA256SUMS',
    );
  });

  group('releaseChecksum', () {
    const digest =
        'ff6a953c0f5c12e6bdc97b49428b565b64c4a62d85e50081823ba297407529b1';

    test('reads the entry sha256sum wrote for a file', () {
      final sums =
          '$digest  FlClash-0.9.5-android-arm64.apk\n'
          '${'0' * 64}  FlClash-0.9.5-windows-amd64-setup.exe\n';

      expect(releaseChecksum(sums, 'FlClash-0.9.5-android-arm64.apk'), digest);
    });

    test('accepts the binary marker, upper case and CRLF', () {
      final sums = '${digest.toUpperCase()} *FlClash.apk\r\n';

      expect(releaseChecksum(sums, 'FlClash.apk'), digest);
    });

    test('answers null for a file the listing does not name', () {
      expect(releaseChecksum('$digest  other.apk\n', 'FlClash.apk'), isNull);
      expect(releaseChecksum('not a listing', 'FlClash.apk'), isNull);
    });
  });

  test('fileSha256 hashes the file on disk', () async {
    final directory = await Directory.systemTemp.createTemp('app_update');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/package');
    await file.writeAsString('package');

    expect(
      await fileSha256(file.path),
      sha256.convert(utf8.encode('package')).toString(),
    );
  });

  test('windowsUpdateArguments installs silently on behalf of a pid', () {
    final arguments = windowsUpdateArguments(4242).split(' ');

    expect(arguments, containsAll(['/SILENT', '/SUPPRESSMSGBOXES']));
    expect(arguments, contains('/updatefrom=4242'));
    expect(arguments.where((a) => a.contains('updatefor')), isEmpty);
  });

  test('windowsUpdateArguments names the user whose app it replaces', () {
    expect(
      windowsUpdateArguments(4242, user: 'Li Lei'),
      endsWith(' /updatefrom=4242 "/updatefor=Li Lei"'),
    );
  });
}
