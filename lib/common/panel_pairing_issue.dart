import 'dart:io';

import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';

/// A refused connection or a timeout is none of these; it is unreachable.
enum PanelPairingIssue { missing, rejected, hostKeyChanged }

PanelPairingIssue? panelPairingIssueOf(Object error) => switch (error) {
  PanelTokenMissingException() => PanelPairingIssue.missing,
  PanelKeyRejectedException() ||
  PanelKeyCannotSignException() => PanelPairingIssue.rejected,
  PanelException(status: 401) => PanelPairingIssue.rejected,
  PanelSshException(
    issue: PanelSshIssue.authFailed || PanelSshIssue.invalidKey,
  ) =>
    PanelPairingIssue.rejected,
  PanelSshException(issue: PanelSshIssue.hostKeyMismatch) ||
  PanelCertificateException(changed: true) => PanelPairingIssue.hostKeyChanged,
  _ => null,
};

/// Pairing matches the stored host and port; -no-client spares the visitors.
bool canRepairPanelServerOverSsh(PanelServer server) =>
    server.isSsh && normalizeSshHost(server.sshHost) != null;

String? panelRepairCommand(PanelServer server, {bool? windows}) {
  final normalized = normalizeSshHost(server.sshHost);
  final quote = (windows ?? Platform.isWindows) ? _windowsQuoted : _posixQuoted;
  final host = normalized == null ? null : quote(normalized);
  if (host == null) {
    return null;
  }
  final name = server.name.trim();
  final quotedName = _deployerTakesName(name) ? quote(name) : null;
  return [
    'mintyx-deploy',
    'myntra',
    '-host',
    host,
    if (server.sshPort != 22) ...['-port', '${server.sshPort}'],
    if (quotedName != null) ...['-name', quotedName],
    '-no-client',
  ].join(' ');
}

/// What to do about a server that needs pairing again. With a [command], an
/// SSH server, [text] walks through the deployer and the command is the way
/// for whoever uses a terminal.
typedef PanelRepairHint = ({String text, String? command});

PanelRepairHint panelRepairHint(
  AppLocalizations appLocalizations,
  PanelServer server,
) {
  final host = server.isSsh ? normalizeSshHost(server.sshHost) : null;
  final command = host == null ? null : panelRepairCommand(server);
  return host == null || command == null
      ? (text: appLocalizations.panelNeedsPairingDirect, command: null)
      : (
          text: appLocalizations.panelNeedsPairingSsh(
            host,
            '${server.sshPort}',
          ),
          command: command,
        );
}

bool _deployerTakesName(String name) =>
    name.isNotEmpty && name.runes.length <= 64 && !name.contains(_control);

final _control = RegExp(r'\p{Cc}', unicode: true);
final _posixPlain = RegExp(r'^[A-Za-z0-9@%+=:,./_-]+$');
final _windowsPlain = RegExp(r'^[A-Za-z0-9._-]+$');

/// Cut short or expanded inside double quotes by cmd.exe or PowerShell.
final _windowsUnquotable = RegExp(
  '["\u201C-\u201F\$`%!\\p{Cc}\u2028\u2029]|\\\\\$',
  unicode: true,
);

String _posixQuoted(String value) =>
    _posixPlain.hasMatch(value) ? value : "'${value.replaceAll("'", r"'\''")}'";

String? _windowsQuoted(String value) {
  if (_windowsPlain.hasMatch(value)) {
    return value;
  }
  return _windowsUnquotable.hasMatch(value) ? null : '"$value"';
}
