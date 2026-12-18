import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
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

final _libc = DynamicLibrary.process();
final _chmod = Platform.isMacOS || Platform.isIOS
    ? _libc.lookupFunction<
        Int Function(Pointer<Utf8>, Uint16),
        int Function(Pointer<Utf8>, int)
      >('chmod')
    : _libc.lookupFunction<
        Int Function(Pointer<Utf8>, Uint32),
        int Function(Pointer<Utf8>, int)
      >('chmod');

/// The Helper runs the Core as SYSTEM on Windows, so that account gets in too.
/// `Set-Acl` would not load in a session started from PowerShell 7, which
/// passes its own module path on.
Future<void> protectConcordHome(Directory home) async {
  final exitCode = Platform.isWindows
      ? (await Process.run(
          concordPowerShellPath(Platform.environment['SystemRoot']),
          [
            '-NoProfile',
            '-NonInteractive',
            '-Command',
            r'''
$ErrorActionPreference = 'Stop'
$acl = [System.Security.AccessControl.DirectorySecurity]::new()
$acl.SetAccessRuleProtection($true, $false)
$user = [System.Security.Principal.WindowsIdentity]::GetCurrent().User
$system = [System.Security.Principal.SecurityIdentifier]::new('S-1-5-18')
foreach ($sid in $user, $system) {
  $acl.AddAccessRule([System.Security.AccessControl.FileSystemAccessRule]::new(
    $sid, 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow'))
}
[System.IO.Directory]::SetAccessControl($env:MYNTRA_CONCORD_SESSION_HOME, $acl)
''',
          ],
          environment: {'MYNTRA_CONCORD_SESSION_HOME': home.path},
        )).exitCode
      : using(
          (arena) => _chmod(home.path.toNativeUtf8(allocator: arena), 0x1c0),
        );
  if (exitCode != 0) {
    throw const FileSystemException('Could not protect Concord home');
  }
}
