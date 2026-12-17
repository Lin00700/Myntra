import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;

@visibleForTesting
String concordPowerShellPath(String? systemRoot) => p.windows.join(
  systemRoot != null && RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(systemRoot)
      ? systemRoot
      : r'C:\Windows',
  'System32',
  'WindowsPowerShell',
  'v1.0',
  'powershell.exe',
);

Future<void> protectConcordHome(Directory home) async {
  final result = Platform.isWindows
      ? await Process.run(
          concordPowerShellPath(Platform.environment['SystemRoot']),
          [
            '-NoProfile',
            '-NonInteractive',
            '-Command',
            r'''
$ErrorActionPreference = 'Stop'
$acl = [System.Security.AccessControl.DirectorySecurity]::new()
$acl.SetAccessRuleProtection($true, $false)
$sid = [System.Security.Principal.WindowsIdentity]::GetCurrent().User
$acl.AddAccessRule([System.Security.AccessControl.FileSystemAccessRule]::new(
  $sid, 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow'))
Set-Acl -LiteralPath $env:MYNTRA_CONCORD_SESSION_HOME -AclObject $acl
''',
          ],
          environment: {'MYNTRA_CONCORD_SESSION_HOME': home.path},
        )
      : await Process.run('/bin/chmod', ['700', home.path]);
  if (result.exitCode != 0) {
    throw const FileSystemException('Could not protect Concord home');
  }
}
