import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:fl_clash/common/mintyx_deploy_scripts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

Uint8List _elfHeader({required int machine, int elfClass = 2, int endian = 1}) {
  final bytes = Uint8List(64);
  bytes[0] = 0x7f;
  bytes[1] = 0x45;
  bytes[2] = 0x4c;
  bytes[3] = 0x46;
  bytes[4] = elfClass;
  bytes[5] = endian;
  bytes[6] = 1;
  final view = ByteData.sublistView(bytes);
  view.setUint16(16, 2, endian == 1 ? Endian.little : Endian.big);
  view.setUint16(18, machine, endian == 1 ? Endian.little : Endian.big);
  return bytes;
}

void main() {
  group('MintyxScript and MintyxCommandOutput', () {
    test('quotes shell variables safely and renders script header', () {
      const script = MintyxScript(
        name: 'quote-check',
        vars: [('PLAIN', '/var/lib/mintyx'), ('TRICKY', "a'b \$HOME `id`")],
        body: '\n\necho "\$PLAIN:\$TRICKY"',
      );
      final rendered = script.render();
      expect(
        rendered,
        '# mintyx:quote-check\n'
        'set -eu\n'
        "PLAIN='/var/lib/mintyx'\n"
        r"TRICKY='a'\''b $HOME `id`'"
        '\n'
        'echo "\$PLAIN:\$TRICKY"\n',
      );
    });

    test('parses key=value stdout lines and tails stdout/stderr', () {
      const out = MintyxCommandOutput(
        stdout:
            'noise line\n'
            'os=Linux\n'
            'token_json={"id":7,"token":"mtx_abcdefghijklmnop"}\n'
            '=ignored\n',
        stderr: 'l1\nl2\nl3\nl4\n',
      );
      expect(out.values, {
        'os': 'Linux',
        'token_json': '{"id":7,"token":"mtx_abcdefghijklmnop"}',
      });
      expect(out.lastStderrLines(2), 'l3\nl4');
      expect(out.lastStdoutLines(1), '=ignored');
    });
  });

  group('Validators and unit generation', () {
    test('generates systemd unit with optional geoDir and literal MAINPID', () {
      final defaultUnit = mintyxUnitFor();
      expect(
        defaultUnit,
        contains(
          'ExecStart=/usr/local/bin/mintyx -data /var/lib/mintyx '
          '-listen 127.0.0.1:8088 -xray /usr/local/lib/mintyx/xray\n',
        ),
      );
      expect(defaultUnit, contains(r'ExecReload=/bin/kill -HUP $MAINPID'));
      expect(defaultUnit, contains('KillMode=mixed'));

      final customGeoUnit = mintyxUnitFor('/opt/geodata');
      expect(customGeoUnit, contains(' -geo-dir /opt/geodata\n'));
    });

    test('maps uname machine strings to Go architectures', () {
      expect(mintyxGoArch('x86_64'), 'amd64');
      expect(mintyxGoArch('amd64'), 'amd64');
      expect(mintyxGoArch('aarch64'), 'arm64');
      expect(mintyxGoArch('arm64'), 'arm64');
      expect(mintyxGoArch('armv7l'), isNull);
      expect(mintyxGoArch('riscv64'), isNull);
    });

    test('validates geo directories and Let\'s Encrypt domains', () {
      expect(isValidMintyxGeoDir('/usr/local/share/xray'), isTrue);
      expect(isValidMintyxGeoDir('/opt/geo_1-2.d'), isTrue);
      for (final bad in [
        '',
        '/',
        'relative/path',
        '/opt//geo',
        '/opt/../etc',
        '/opt/geo/..',
        '/opt/with space',
        r'/opt/$HOME',
      ]) {
        expect(isValidMintyxGeoDir(bad), isFalse, reason: bad);
      }

      expect(isValidMintyxDomain('naive.example.com'), isTrue);
      expect(isValidMintyxDomain('a-1.b-2.co'), isTrue);
      for (final bad in [
        '',
        'localhost',
        '203.0.113.7',
        '2001:db8::1',
        '123.456',
        '-bad.example.com',
        'bad-.example.com',
        'https://naive.example.com',
        'naive.example.com:443',
        'UPPER.example.com',
      ]) {
        expect(isValidMintyxDomain(bad), isFalse, reason: bad);
      }
    });
  });

  group('ELF, SHA256SUMS, and release URL helpers', () {
    test('detects x86_64, arm64, unsupported ELF, and non-ELF headers', () {
      final x64 = inspectElfHeader(_elfHeader(machine: 62));
      expect(x64.status, MintyxElfInspectStatus.amd64);
      expect(x64.arch, 'amd64');

      final arm64 = inspectElfHeader(_elfHeader(machine: 183));
      expect(arm64.status, MintyxElfInspectStatus.arm64);
      expect(arm64.arch, 'arm64');

      final bigEndianArm64 = inspectElfHeader(
        _elfHeader(machine: 183, endian: 2),
      );
      expect(bigEndianArm64.status, MintyxElfInspectStatus.arm64);

      final riscv = inspectElfHeader(_elfHeader(machine: 243));
      expect(riscv.status, MintyxElfInspectStatus.unsupportedMachine);
      expect(riscv.arch, isNull);
      expect(riscv.machine, 243);

      expect(
        inspectElfHeader(utf8.encode('not an elf binary at all')).status,
        MintyxElfInspectStatus.notElf,
      );
      expect(
        inspectElfHeader(const [0x7f, 0x45, 0x4c, 0x46]).status,
        MintyxElfInspectStatus.notElf,
      );
    });

    test('parses SHA256SUMS.txt entries across standard formats', () {
      const amd64Sum =
          '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
      const arm64Sum =
          'fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210';
      final content = [
        '# Release checksums',
        '${amd64Sum.toUpperCase()}  mintyx-linux-amd64',
        '$arm64Sum *./mintyx-linux-arm64',
      ].join('\r\n');

      expect(parseSha256SumsForAsset(content, 'mintyx-linux-amd64'), amd64Sum);
      expect(parseSha256SumsForAsset(content, 'mintyx-linux-arm64'), arm64Sum);
      expect(parseSha256SumsForAsset(content, 'mintyx-linux-386'), isNull);
    });

    test('builds release asset URLs for pinned tags and latest releases', () {
      const base = 'https://github.com/Link2theWorld/mintyx/releases/download/';
      expect(
        mintyxReleaseAssetUrl(
          releaseBase: base,
          releaseTag: 'v2.1.2',
          assetName: 'mintyx-linux-amd64',
        ),
        'https://github.com/Link2theWorld/mintyx/releases/download/v2.1.2/mintyx-linux-amd64',
      );
      expect(
        mintyxReleaseAssetUrl(
          releaseBase: base,
          releaseTag: '',
          assetName: 'SHA256SUMS.txt',
        ),
        'https://github.com/Link2theWorld/mintyx/releases/latest/download/SHA256SUMS.txt',
      );
    });
  });

  group('Panel info and authorized_keys formatting', () {
    test('parses systemd ExecStart and /proc cmdline with wildcard hosts', () {
      final fromExec = parseMintyxPanelInfo(
        execLine:
            '-/opt/mintyx/bin/mintyx -data "/srv/mintyx data" '
            '-listen=0.0.0.0:9088',
        cmdline: '',
      );
      expect(fromExec.binary, '/opt/mintyx/bin/mintyx');
      expect(fromExec.dataDir, '/srv/mintyx data');
      expect(fromExec.listenAddr, '127.0.0.1:9088');
      expect(fromExec.hasTls, isFalse);

      final fromCmdline = parseMintyxPanelInfo(
        execLine: '/usr/local/bin/mintyx -listen 127.0.0.1:8088',
        cmdline: [
          '/custom/mintyx',
          '-data',
          '/custom/data',
          '-listen',
          '[::]:8444',
          '-tls-cert',
          '/etc/ssl/panel.pem',
          '',
        ].join('\x1f'),
      );
      expect(fromCmdline.binary, '/custom/mintyx');
      expect(fromCmdline.dataDir, '/custom/data');
      expect(fromCmdline.listenAddr, '[::1]:8444');
      expect(fromCmdline.hasTls, isTrue);
    });

    test('formats restricted authorized_keys line with sanitized comment', () {
      final line = formatMintyxAuthorizedKeyLine(
        panelAddr: '0.0.0.0:8088',
        publicKeyAuthorized: 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAITestKey',
        displayName: 'Tokyo\nNode\t#1',
        now: DateTime.utc(2026, 12, 18, 9, 30),
      );
      expect(
        line,
        'restrict,port-forwarding,permitopen="127.0.0.1:8088" '
        'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAITestKey '
        'myntra Tokyo Node #1 2026-12-18',
      );
      expect(sanitizeMintyxKeyCommentName('  \n\t '), 'server');
    });
  });

  group('POSIX sh script execution', () {
    test(
      'install-file, file-sha256, setup-key, and reset-password run under /bin/sh',
      () async {
        if (Platform.isWindows) {
          return;
        }
        final tempDir = await Directory.systemTemp.createTemp(
          'mintyx_sh_test_',
        );
        addTearDown(() => tempDir.delete(recursive: true));

        final srcFile = File(p.join(tempDir.path, 'upload.tmp'));
        final destFile = File(p.join(tempDir.path, 'bin', 'mintyx'));
        const payloadText =
            '#!/bin/sh\necho "username: admin"\necho "password: secret_pw"\n';
        await srcFile.writeAsString(payloadText);
        final digest = sha256.convert(utf8.encode(payloadText)).toString();

        final installProc = await Process.start('/bin/sh', ['-s']);
        installProc.stdin.write(
          MintyxScript(
            name: 'install-file',
            body: mintyxInstallFileBody,
            vars: [
              ('SRC', srcFile.path),
              ('DEST', destFile.path),
              ('SHA256', digest),
              ('MODE', '0755'),
            ],
          ).render(),
        );
        await installProc.stdin.close();
        expect(await installProc.exitCode, 0);
        expect(await srcFile.exists(), isFalse);
        expect(await destFile.exists(), isTrue);

        final shaProc = await Process.start('/bin/sh', ['-s']);
        shaProc.stdin.write(
          MintyxScript(
            name: 'file-sha256',
            body: mintyxFileSha256Body,
            vars: [('FILE', destFile.path)],
          ).render(),
        );
        await shaProc.stdin.close();
        final shaStdout = await utf8.decoder.bind(shaProc.stdout).join();
        expect(await shaProc.exitCode, 0);
        expect(
          MintyxCommandOutput(stdout: shaStdout, stderr: '').values['sha256'],
          digest,
        );

        final dataDir = Directory(p.join(tempDir.path, 'data'));
        await dataDir.create();
        await File(
          p.join(dataDir.path, 'setup-key'),
        ).writeAsString('setup_123\n');
        await File(p.join(dataDir.path, 'mintyx.db')).writeAsString('sqlite');

        final keyProc = await Process.start('/bin/sh', ['-s']);
        keyProc.stdin.write(
          MintyxScript(
            name: 'setup-key',
            body: mintyxSetupKeyBody,
            vars: [('DATA', dataDir.path)],
          ).render(),
        );
        await keyProc.stdin.close();
        final keyStdout = await utf8.decoder.bind(keyProc.stdout).join();
        expect(await keyProc.exitCode, 0);
        expect(
          MintyxCommandOutput(stdout: keyStdout, stderr: '').values['key'],
          'setup_123',
        );

        final resetProc = await Process.start('/bin/sh', ['-s']);
        resetProc.stdin.write(
          MintyxScript(
            name: 'reset-password',
            body: mintyxResetPasswordBody,
            vars: [
              ('BIN', destFile.path),
              ('DATA', dataDir.path),
              ('DISABLE_TOTP', '0'),
            ],
          ).render(),
        );
        await resetProc.stdin.close();
        final resetStdout = await utf8.decoder.bind(resetProc.stdout).join();
        expect(await resetProc.exitCode, 0);
        final resetValues = MintyxCommandOutput(
          stdout: resetStdout,
          stderr: '',
        ).values;
        expect(resetValues['user'], 'admin');
        expect(resetValues['password'], 'secret_pw');
        expect(resetValues['totp_disabled'], '0');
      },
    );
  });
}
