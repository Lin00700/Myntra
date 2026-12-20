import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/common/panel_pairing_issue.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('panelPairingIssueOf', () {
    test('missing credentials need pairing again', () {
      expect(
        panelPairingIssueOf(const PanelTokenMissingException()),
        PanelPairingIssue.missing,
      );
    });

    test('rejected credentials need pairing again', () {
      expect(
        panelPairingIssueOf(const PanelException(status: 401)),
        PanelPairingIssue.rejected,
      );
      expect(
        panelPairingIssueOf(const PanelSshException(PanelSshIssue.authFailed)),
        PanelPairingIssue.rejected,
      );
      expect(
        panelPairingIssueOf(const PanelSshException(PanelSshIssue.invalidKey)),
        PanelPairingIssue.rejected,
      );
      expect(
        panelPairingIssueOf(const PanelKeyRejectedException()),
        PanelPairingIssue.rejected,
      );
      expect(
        panelPairingIssueOf(const PanelKeyCannotSignException()),
        PanelPairingIssue.rejected,
      );
    });

    test('a changed host key or certificate needs pairing again', () {
      expect(
        panelPairingIssueOf(
          const PanelSshException(PanelSshIssue.hostKeyMismatch),
        ),
        PanelPairingIssue.hostKeyChanged,
      );
      expect(
        panelPairingIssueOf(
          const PanelCertificateException(presented: 'new', pinned: 'old'),
        ),
        PanelPairingIssue.hostKeyChanged,
      );
    });

    test('a server that cannot be reached stays unreachable', () {
      for (final error in <Object>[
        const PanelSshException(PanelSshIssue.connection),
        const PanelSshException(PanelSshIssue.channelFailed),
        const PanelException(status: 500),
        const PanelException(status: 403),
        const PanelCertificateException(presented: 'unknown'),
        const SocketException('refused'),
        TimeoutException('slow'),
      ]) {
        expect(panelPairingIssueOf(error), isNull, reason: '$error');
      }
    });
  });

  group('panelRepairCommand', () {
    const server = PanelServer(
      id: 's1',
      name: 'Tokyo',
      transport: PanelTransport.ssh,
      sshHost: '203.0.113.7',
    );

    test('names the stored host and leaves the default port out', () {
      expect(
        panelRepairCommand(server, windows: false),
        'mintyx-deploy myntra -host 203.0.113.7 -name Tokyo -no-client',
      );
    });

    test('names a port other than 22', () {
      expect(
        panelRepairCommand(server.copyWith(sshPort: 2222), windows: false),
        'mintyx-deploy myntra -host 203.0.113.7 -port 2222 -name Tokyo '
        '-no-client',
      );
    });

    test('quotes a name a shell would split', () {
      expect(
        panelRepairCommand(server.copyWith(name: "Bob's box"), windows: false),
        "mintyx-deploy myntra -host 203.0.113.7 -name 'Bob'\\''s box' "
        '-no-client',
      );
      expect(
        panelRepairCommand(server.copyWith(name: 'Zürich 1'), windows: false),
        "mintyx-deploy myntra -host 203.0.113.7 -name 'Zürich 1' -no-client",
      );
    });

    test(
      'on Windows quotes a name so cmd.exe and PowerShell read it alike',
      () {
        for (final (name, quoted) in [
          ("Bob's box", '"Bob\'s box"'),
          ('Zürich 1', '"Zürich 1"'),
          ('Bob & co', '"Bob & co"'),
          ('a|b^c<d>(e)', '"a|b^c<d>(e)"'),
          ("x' & calc & '", '"x\' & calc & \'"'),
          ('a,b', '"a,b"'),
          ('@home', '"@home"'),
        ]) {
          expect(
            panelRepairCommand(server.copyWith(name: name), windows: true),
            'mintyx-deploy myntra -host 203.0.113.7 -name $quoted -no-client',
            reason: name,
          );
        }
      },
    );

    test('on Windows leaves out a name either shell would expand or cut '
        'short', () {
      for (final name in [
        '50% off',
        '%PATH%',
        'wow!',
        r'$(calc)',
        'a`b',
        'a"b',
        'say “hi”',
        r'C:\dir\',
      ]) {
        expect(
          panelRepairCommand(server.copyWith(name: name), windows: true),
          'mintyx-deploy myntra -host 203.0.113.7 -no-client',
          reason: name,
        );
      }
      expect(
        panelRepairCommand(server.copyWith(name: '50% off'), windows: false),
        "mintyx-deploy myntra -host 203.0.113.7 -name '50% off' -no-client",
      );
    });

    test('leaves out a name the deployer refuses', () {
      final longest = '😀' * 64;
      for (final windows in [false, true]) {
        for (final name in ['あ' * 65, 'Tokyo\nOsaka', 'Tok\u0085yo']) {
          expect(
            panelRepairCommand(server.copyWith(name: name), windows: windows),
            'mintyx-deploy myntra -host 203.0.113.7 -no-client',
            reason: name,
          );
        }
        expect(
          panelRepairCommand(server.copyWith(name: longest), windows: windows),
          contains('-name '),
        );
      }
    });

    test('names the host as pairing matches it', () {
      final ipv6 = server.copyWith(sshHost: '[2001:DB8::7]');
      expect(
        panelRepairCommand(ipv6, windows: false),
        'mintyx-deploy myntra -host 2001:db8::7 -name Tokyo -no-client',
      );
      expect(
        panelRepairCommand(ipv6, windows: true),
        'mintyx-deploy myntra -host "2001:db8::7" -name Tokyo -no-client',
      );
      expect(
        panelRepairCommand(
          server.copyWith(sshHost: 'VPS.Example.com.'),
          windows: true,
        ),
        'mintyx-deploy myntra -host vps.example.com -name Tokyo -no-client',
      );
    });

    test('has no command for a host the deployer refuses', () {
      for (final windows in [false, true]) {
        expect(
          panelRepairCommand(
            server.copyWith(sshHost: 'fe80::1%a&calc'),
            windows: windows,
          ),
          isNull,
        );
      }
    });

    test('leaves an empty name to the deployer', () {
      expect(
        panelRepairCommand(server.copyWith(name: ' '), windows: false),
        'mintyx-deploy myntra -host 203.0.113.7 -no-client',
      );
    });
  });

  group('panelRepairHint', () {
    final l = lookupAppLocalizations(const Locale('en'));

    test('walks an SSH server through the deployer, with the command that '
        'pairs it again for a terminal', () {
      const server = PanelServer(
        id: 's1',
        name: 'Tokyo',
        transport: PanelTransport.ssh,
        sshHost: '203.0.113.7',
        sshPort: 2222,
      );

      expect(panelRepairHint(l, server), (
        text: l.panelNeedsPairingSsh('203.0.113.7', '2222'),
        command: panelRepairCommand(server),
      ));
      expect(
        panelRepairHint(l, server).text,
        contains('address 203.0.113.7, SSH port 2222'),
      );
    });

    test('names the host as the deployer takes it', () {
      const server = PanelServer(
        id: 's1',
        name: 'Tokyo',
        transport: PanelTransport.ssh,
        sshHost: '[2001:DB8::7]',
      );

      expect(
        panelRepairHint(l, server).text,
        l.panelNeedsPairingSsh('2001:db8::7', '22'),
      );
    });

    test('sends an SSH server the deployer cannot reach back to the panel', () {
      const server = PanelServer(
        id: 's1',
        name: 'Tokyo',
        transport: PanelTransport.ssh,
        sshHost: 'fe80::1%eth0',
      );

      expect(panelRepairHint(l, server), (
        text: l.panelNeedsPairingDirect,
        command: null,
      ));
    });

    test('sends a direct server back for a new connection code', () {
      const server = PanelServer(
        id: 'd1',
        name: 'Osaka',
        url: 'https://osaka.example.com',
      );

      expect(panelRepairHint(l, server), (
        text: l.panelNeedsPairingDirect,
        command: null,
      ));
    });
  });

  group('canRepairPanelServerOverSsh', () {
    test('allows SSH servers with a normalizable host and rejects direct or '
        'zone-scoped hosts', () {
      expect(
        canRepairPanelServerOverSsh(
          const PanelServer(
            id: 's1',
            name: 'Tokyo',
            transport: PanelTransport.ssh,
            sshHost: '[2001:DB8::7]',
          ),
        ),
        isTrue,
      );
      expect(
        canRepairPanelServerOverSsh(
          const PanelServer(
            id: 's2',
            name: 'LinkLocal',
            transport: PanelTransport.ssh,
            sshHost: 'fe80::1%eth0',
          ),
        ),
        isFalse,
      );
      expect(
        canRepairPanelServerOverSsh(
          const PanelServer(
            id: 'd1',
            name: 'Osaka',
            url: 'https://osaka.example.com',
          ),
        ),
        isFalse,
      );
    });
  });
}
