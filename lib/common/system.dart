import 'dart:ffi';
import 'dart:io';
import 'dart:io' as io show exit;
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:fl_clash/common/boot_record.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/system_dns.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:rust_api/rust_api.dart' as rust_api;

typedef ProcessRunner =
    Future<ProcessResult> Function(String executable, List<String> arguments);

class System {
  static System? _instance;
  bool _isTV = false;

  @visibleForTesting
  ProcessRunner runProcess = Process.run;

  System._internal();

  factory System() {
    _instance ??= System._internal();
    return _instance!;
  }

  bool get isDesktop => isWindows || isMacOS || isLinux;

  bool get isWindows => Platform.isWindows;

  bool get isMacOS => Platform.isMacOS;

  bool get isAndroid => Platform.isAndroid;

  bool get isIOS => Platform.isIOS;

  /// The platforms that load the Core in-process and run it under a VPN.
  bool get isMobile => isAndroid || isIOS;

  bool get isLinux => Platform.isLinux;

  bool get isTV => _isTV;

  /// Unattended desktop installs, such as a container nobody watches, accept
  /// up front and skip the first-run tips.
  bool get isUnattended =>
      isDesktop && Platform.environment['FLCLASH_ACCEPT_DISCLAIMER'] == '1';

  @visibleForTesting
  static const sessionChannel = MethodChannel('$packageName/session');

  /// Whether macOS is asking every app to quit for a log out, restart or shut
  /// down, which nothing may hold up. An unanswered ask counts as one.
  Future<bool> get isSessionEnding async {
    if (!isMacOS) return false;
    try {
      return await sessionChannel.invokeMethod<bool>('isSessionEnding') ?? true;
    } catch (_) {
      return true;
    }
  }

  /// The OS major version: the API level on Android, the macOS or iOS major
  /// version, 10 on Windows 10 and 11 alike, and 0 elsewhere.
  Future<int> init() async {
    if (isAndroid) {
      final info = await app!.getDeviceInfo();
      _isTV = info.isTelevision;
      return info.sdkInt;
    }
    if (isIOS) {
      return iOSMajorVersion(Platform.operatingSystemVersion);
    }
    return rust_api.osMajorVersion();
  }

  /// Reads `Version 18.2 (Build 22C152)`, the form iOS reports.
  @visibleForTesting
  static int iOSMajorVersion(String operatingSystemVersion) {
    final match = RegExp(r'(\d+)').firstMatch(operatingSystemVersion);
    return int.tryParse(match?.group(1) ?? '') ?? 0;
  }

  Future<AppExitInfo?> lastExitInfo() async {
    if (!isAndroid) return null;
    return app?.getLastExitInfo();
  }

  /// [corePath] is handed to `Process.run` as an argv entry, so it must stay
  /// verbatim. Shell-quoting or escaping it here reaches `stat` as part of the
  /// file name and turns every path containing a space into a miss.
  @visibleForTesting
  static List<String> statArguments(String corePath, {required bool isMacOS}) {
    return isMacOS
        ? ['-f', '%Su:%Sg %Sp', corePath]
        : ['-c', '%U:%G %A', corePath];
  }

  /// Execute for others fails it, so an older `+sx` Core is re-authorized.
  @visibleForTesting
  static bool isPrivilegedStatOutput(
    String output, {
    required String ownerPrefix,
  }) {
    final trimmed = output.trim();
    if (!trimmed.startsWith(ownerPrefix)) {
      return false;
    }
    final mode = trimmed.split(RegExp(r'\s+')).last;
    return mode.length >= 10 &&
        mode[3] == 's' &&
        mode[9] != 'x' &&
        mode[9] != 't';
  }

  static const macOSInstalledCore = '$macOSInstalledCoreDir/MyntraCore';
  static const _macOSInstalledSource = '$macOSInstalledCoreDir/source';

  /// A Developer ID app refuses every change to its files, root's included, so
  /// the setuid Core is a copy outside it, swapped in whole under a Core it runs.
  /// The copy it replaces loses its mode, so a hard link cannot keep it setuid.
  /// Root writes nothing until only root can have placed what it writes into.
  @visibleForTesting
  static String macOSInstallShell(String corePath) {
    final source = _shellEscape(corePath);
    String dirs(Iterable<String> paths) => paths.map(_shellEscape).join(' ');
    return 'umask 022 && '
        '[ -z "\$(find ${dirs(macOSInstalledDirs.skip(2))} -maxdepth 0 '
        r'\( ! -type d -o ! -user root -o -perm +022 \))" ] && '
        '[ -z "\$(find ${dirs(macOSInstalledDirs.take(2))} '
        r'-maxdepth 0 \( ! -type d -o ! -user root \) 2>/dev/null)" ] && '
        'mkdir -p ${_shellEscape(macOSInstalledCoreDir)} && '
        'cd ${_shellEscape(macOSInstalledCoreDir)} && '
        'chown root:wheel . .. && chmod 755 . .. && '
        'rm -f MyntraCore.new source.new && '
        'cp -X $source MyntraCore.new && '
        'chown root:admin MyntraCore.new && chmod 4750 MyntraCore.new && '
        'printf %s $source > source.new && '
        'mv -f source.new source && '
        '{ [ ! -e MyntraCore ] || chmod 0 MyntraCore; } && '
        'mv -f MyntraCore.new MyntraCore';
  }

  @visibleForTesting
  static String linuxElevationShell(String corePath) {
    final path = _shellEscape(corePath);
    return 'group=\$(id -g "\${PKEXEC_UID:-\$SUDO_UID}") && '
        'chown "root:\$group" $path && '
        'chmod 4750 $path';
  }

  Future<bool> _isInAdminGroup() async {
    try {
      final result = await runProcess('id', ['-Gn']);
      return result.exitCode == 0 &&
          result.stdout
              .toString()
              .trim()
              .split(RegExp(r'\s+'))
              .contains('admin');
    } on ProcessException {
      return false;
    }
  }

  /// A read-only nosuid mount at a path that changes every run: no elevation sticks.
  bool get isAppImage =>
      isLinux && Platform.environment.containsKey('APPIMAGE');

  late final bool _hasSystemd = Directory('/run/systemd/system').existsSync();

  @visibleForTesting
  static bool supportsConcordHelper({
    required bool isConcord,
    required bool safeMode,
    required bool isWindows,
    required bool isMacOS,
    required bool isLinux,
    required bool isAppImage,
    required bool hasSystemd,
  }) =>
      isConcord &&
      !safeMode &&
      (isWindows || isMacOS || (isLinux && !isAppImage && hasSystemd));

  @visibleForTesting
  static bool supportsHelperService({
    required bool isConcord,
    required bool safeMode,
    required bool isWindows,
    required bool isMacOS,
    required bool isLinux,
    required bool isAppImage,
    required bool hasSystemd,
  }) => isConcord
      ? supportsConcordHelper(
          isConcord: isConcord,
          safeMode: safeMode,
          isWindows: isWindows,
          isMacOS: isMacOS,
          isLinux: isLinux,
          isAppImage: isAppImage,
          hasSystemd: hasSystemd,
        )
      : isWindows || (isLinux && !isAppImage && hasSystemd);

  bool get hasHelperService => supportsHelperService(
    isConcord: appPath.isConcord,
    safeMode: safeModeBuild,
    isWindows: isWindows,
    isMacOS: isMacOS,
    isLinux: isLinux,
    isAppImage: isAppImage,
    hasSystemd: _hasSystemd,
  );

  /// Concord has no kill switch of its own, so its TUN and block both take the
  /// Helper, which a safe mode build never reaches.
  bool get hasConcordHelper => supportsConcordHelper(
    isConcord: appPath.isConcord,
    safeMode: safeModeBuild,
    isWindows: isWindows,
    isMacOS: isMacOS,
    isLinux: isLinux,
    isAppImage: isAppImage,
    hasSystemd: _hasSystemd,
  );

  Future<bool> checkIsAdmin() async {
    if (hasHelperService) {
      return await helperClient.readiness() == HelperReadiness.ready;
    }
    if (system.isMacOS) {
      return macOSCoreInstalled(appPath.corePath);
    }
    if (system.isLinux) {
      final result = await runProcess(
        'stat',
        statArguments(appPath.corePath, isMacOS: false),
      );
      return isPrivilegedStatOutput(
        result.stdout.toString(),
        ownerPrefix: 'root:',
      );
    }
    return true;
  }

  @visibleForTesting
  static const macOSInstalledDirs = [
    macOSInstalledCoreDir,
    '/Library/Application Support/Myntra',
    '/Library/Application Support',
    '/Library',
    '/',
  ];

  /// `rootOnly` in core/killswitch: the copy refuses its record otherwise.
  @visibleForTesting
  static bool isRootOnlyDirsOutput(String output) {
    const groupOrOtherWrite = 0x12;
    final lines = output.trim().split('\n');
    return lines.length == macOSInstalledDirs.length &&
        lines.every(
          (line) => switch (line.trim().split(' ')) {
            [final uid, final mode, ...final type] =>
              uid == '0' &&
                  type.join(' ') == 'Directory' &&
                  (int.tryParse(mode, radix: 8) ?? groupOrOtherWrite) &
                          groupOrOtherWrite ==
                      0,
            _ => false,
          },
        );
  }

  /// The copy looks for its host beside the bundled Core it records.
  @visibleForTesting
  Future<bool> macOSCoreInstalled(String corePath) async {
    try {
      final stat = await runProcess(
        'stat',
        statArguments(macOSInstalledCore, isMacOS: true),
      );
      if (!isPrivilegedStatOutput(
        stat.stdout.toString(),
        ownerPrefix: 'root:admin',
      )) {
        return false;
      }
      final dirs = await runProcess('stat', [
        '-f',
        '%u %OLp %HT',
        ...macOSInstalledDirs,
      ]);
      if (dirs.exitCode != 0 || !isRootOnlyDirsOutput(dirs.stdout.toString())) {
        return false;
      }
      final source = await runProcess('cat', [_macOSInstalledSource]);
      if (source.exitCode != 0 || source.stdout.toString() != corePath) {
        return false;
      }
      final same = await runProcess('cmp', [
        '-s',
        corePath,
        macOSInstalledCore,
      ]);
      return same.exitCode == 0;
    } on ProcessException {
      return false;
    }
  }

  Future<String> coreLaunchPath() async =>
      isMacOS ? macOSLaunchPath(appPath.corePath) : appPath.corePath;

  @visibleForTesting
  Future<String> macOSLaunchPath(String corePath) async =>
      await macOSCoreInstalled(corePath) ? macOSInstalledCore : corePath;

  static const _inheritedAclPermissions =
      'list,search,add_file,add_subdirectory,delete,delete_child,'
      'file_inherit,directory_inherit';

  @visibleForTesting
  static List<String> aclArguments(String homeDirPath, String userName) {
    return [
      '-R',
      '+a',
      'user:$userName allow $_inheritedAclPermissions',
      homeDirPath,
    ];
  }

  Future<void> grantHomeDirAccess(String homeDirPath) async {
    if (!isMacOS) {
      return;
    }
    final userName = Platform.environment['USER'];
    if (userName == null || userName.isEmpty) {
      return;
    }
    try {
      final result = await runProcess(
        'chmod',
        aclArguments(homeDirPath, userName),
      );
      if (result.exitCode != 0) {
        commonPrint.log(
          'chmod +a exited with ${result.exitCode}: ${result.stderr.toString().trim()}',
          logLevel: LogLevel.warning,
        );
      }
    } catch (error) {
      commonPrint.log(
        'chmod +a failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  static String _shellEscape(String value) {
    return "'${value.replaceAll("'", "'\\''")}'";
  }

  static String _appleScriptString(String value) {
    return '"${value.replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"';
  }

  @visibleForTesting
  static String macOSAdminScript(String corePath, String flag, String prompt) {
    return _macOSAdminShell('${_shellEscape(corePath)} $flag', prompt);
  }

  static String _macOSAdminShell(String shell, String prompt) {
    return 'do shell script ${_appleScriptString(shell)} '
        'with prompt ${_appleScriptString(prompt)} '
        'with administrator privileges';
  }

  @visibleForTesting
  static String macOSInstallScript(String corePath, String prompt) {
    return _macOSAdminShell(macOSInstallShell(corePath), prompt);
  }

  /// The Core runs [flag] only for a real administrator: UAC on Windows, the
  /// admin password on macOS, where its setuid bit alone is refused. Linux has
  /// no kill switch to guard.
  Future<bool> runCoreAsAdministrator(String flag, String prompt) async {
    if (!isWindows && !isMacOS && !hasConcordHelper) return true;
    if (_refusesAdminPrompt()) return false;
    final program = appPath.isConcord ? appPath.helperPath : appPath.corePath;
    if (isWindows) {
      return await windows?.runasAndWait(program, flag) == 0;
    }
    if (isLinux) {
      return runLinuxConcordHelperFlag(program, flag);
    }
    return _runAsMacOSAdministrator(program, flag, prompt);
  }

  /// False when the person turns the password dialog down or [shell] fails.
  Future<bool> runShellAsMacOSAdministrator(String shell, String prompt) async {
    if (_refusesAdminPrompt()) return false;
    final result = await runProcess('osascript', [
      '-e',
      _macOSAdminShell(shell, prompt),
    ]);
    return result.exitCode == 0;
  }

  @visibleForTesting
  Future<bool> runLinuxConcordHelperFlag(String helperPath, String flag) =>
      linuxElevation.elevate([helperPath, flag]);

  Future<bool> _runAsMacOSAdministrator(
    String program,
    String arguments,
    String prompt,
  ) async {
    final result = await runProcess('osascript', [
      '-e',
      macOSAdminScript(program, arguments, prompt),
    ]);
    return result.exitCode == 0;
  }

  /// Unanswered prompts from `flutter test` pile up in authd and jam unlock.
  bool _refusesAdminPrompt() {
    if (!Platform.environment.containsKey('FLUTTER_TEST')) return false;
    commonPrint.log(
      'no administrator prompt under flutter test',
      logLevel: LogLevel.warning,
    );
    return true;
  }

  Future<AuthorizeCode> authorizeCore({required String prompt}) async {
    if (system.isMobile) {
      return AuthorizeCode.unavailable;
    }
    if (_refusesAdminPrompt()) return AuthorizeCode.unavailable;
    if (system.isWindows) {
      return await windows?.registerService() ?? AuthorizeCode.error;
    }
    if (isMacOS && hasConcordHelper) {
      return installMacOSConcordHelper(appPath.helperPath, prompt);
    }
    if (hasHelperService) {
      return await linux?.registerService() ?? AuthorizeCode.error;
    }
    if (appPath.isConcord) {
      return AuthorizeCode.unavailable;
    }
    if (isAppImage) {
      commonPrint.log(
        'TUN cannot be authorized inside an AppImage: '
        'the bundled Core is on a read-only nosuid mount',
        logLevel: LogLevel.error,
      );
      return AuthorizeCode.unavailable;
    }
    final isAdmin = await checkIsAdmin();
    if (isAdmin) {
      return AuthorizeCode.none;
    }

    if (system.isMacOS) {
      return installMacOSCore(appPath.corePath, prompt);
    } else if (system.isLinux) {
      final elevated = await linuxElevation.elevate([
        '/bin/sh',
        '-c',
        linuxElevationShell(appPath.corePath),
      ]);
      return elevated ? AuthorizeCode.success : AuthorizeCode.error;
    }
    return AuthorizeCode.error;
  }

  /// Neither is there at boot, when the boot guard looks for the app.
  @visibleForTesting
  static bool onStartupDisk(String corePath) =>
      !corePath.startsWith('/Volumes/') &&
      !corePath.contains('/AppTranslocation/');

  bool _installsFrom(String path) {
    if (onStartupDisk(path)) return true;
    commonPrint.log(
      'TUN is not installed for an app run from $path',
      logLevel: LogLevel.warning,
    );
    return false;
  }

  /// The Helper serves the account that installs it, so unlike the setuid Core
  /// that account needs no admin group, only an administrator's password.
  @visibleForTesting
  Future<AuthorizeCode> installMacOSConcordHelper(
    String helperPath,
    String prompt,
  ) async {
    if (!_installsFrom(helperPath)) return AuthorizeCode.notInApplications;
    return registerHelperService(() async {
      final uid = await runProcess('id', ['-u']);
      return _runAsMacOSAdministrator(
        helperPath,
        'install --owner-uid ${int.parse(uid.stdout.toString().trim())}',
        prompt,
      );
    });
  }

  @visibleForTesting
  Future<AuthorizeCode> installMacOSCore(String corePath, String prompt) async {
    if (!_installsFrom(corePath)) return AuthorizeCode.notInApplications;
    if (!await _isInAdminGroup()) {
      commonPrint.log(
        'TUN needs an administrator account: only the admin group may run '
        'the elevated Core',
        logLevel: LogLevel.error,
      );
      return AuthorizeCode.notAdmin;
    }
    final ProcessResult result;
    try {
      result = await runProcess('osascript', [
        '-e',
        macOSInstallScript(corePath, prompt),
      ]);
    } on ProcessException catch (error) {
      commonPrint.log(
        'Installing the Core failed: ${compactError(error)}',
        logLevel: LogLevel.error,
      );
      return AuthorizeCode.error;
    }
    if (result.exitCode != 0) {
      commonPrint.log(
        'Installing the Core failed: ${result.stderr.toString().trim()}',
        logLevel: LogLevel.warning,
      );
      return AuthorizeCode.error;
    }
    return await macOSCoreInstalled(corePath)
        ? AuthorizeCode.success
        : AuthorizeCode.error;
  }

  Future<void> back() async {
    await app?.moveTaskToBack();
  }

  /// iOS has no activity to finish, so the app would stay up with its Core
  /// closed.
  Future<void> exit() async {
    if (system.isAndroid) {
      await SystemNavigator.pop();
    } else if (system.isIOS) {
      io.exit(0);
    }
  }
}

final system = System();

class Windows {
  static Windows? _instance;
  static const _swHide = 0;
  static const _swShowNormal = 1;
  late DynamicLibrary _shell32;

  Windows._internal() {
    _shell32 = DynamicLibrary.open('shell32.dll');
  }

  factory Windows() {
    _instance ??= Windows._internal();
    return _instance!;
  }

  bool runas(String command, String arguments, {bool showWindow = true}) {
    final commandPtr = command.toNativeUtf16();
    final argumentsPtr = arguments.toNativeUtf16();
    final operationPtr = 'runas'.toNativeUtf16();

    final shellExecute = _shell32
        .lookupFunction<
          Int32 Function(
            Pointer<Utf16> hwnd,
            Pointer<Utf16> lpOperation,
            Pointer<Utf16> lpFile,
            Pointer<Utf16> lpParameters,
            Pointer<Utf16> lpDirectory,
            Int32 nShowCmd,
          ),
          int Function(
            Pointer<Utf16> hwnd,
            Pointer<Utf16> lpOperation,
            Pointer<Utf16> lpFile,
            Pointer<Utf16> lpParameters,
            Pointer<Utf16> lpDirectory,
            int nShowCmd,
          )
        >('ShellExecuteW');

    final result = shellExecute(
      nullptr,
      operationPtr,
      commandPtr,
      argumentsPtr,
      nullptr,
      showWindow ? _swShowNormal : _swHide,
    );

    calloc.free(commandPtr);
    calloc.free(argumentsPtr);
    calloc.free(operationPtr);

    commonPrint.log(
      'windows runas: $command $arguments resultCode:$result',
      logLevel: LogLevel.warning,
    );

    if (result <= 32) {
      return false;
    }
    return true;
  }

  /// The exit code of [command] run elevated, or null when UAC was declined
  /// or it did not finish in time. The wait runs off the UI isolate.
  Future<int?> runasAndWait(String command, String arguments) {
    return Isolate.run(() => _runElevatedAndWait(command, arguments));
  }

  /// The installer may be another administrator, so this process names the owner.
  @visibleForTesting
  static String installArguments(int ownerPid) =>
      'install --owner-pid $ownerPid';

  Future<AuthorizeCode> registerService() {
    return registerHelperService(
      () async =>
          runas(appPath.helperPath, installArguments(pid), showWindow: false),
    );
  }
}

typedef ElevatedHelperInstaller = Future<bool> Function();

@visibleForTesting
Future<AuthorizeCode> registerHelperService(
  ElevatedHelperInstaller install,
) async {
  final readiness = await helperClient.readiness();
  switch (readiness) {
    case HelperReadiness.ready:
      commonPrint.log('helper service is ready');
      return AuthorizeCode.none;
    case HelperReadiness.manifestMissing:
      commonPrint.log(
        'Core manifest is missing or invalid; Helper service unavailable, '
        'falling back to direct Core',
        logLevel: LogLevel.warning,
      );
      return AuthorizeCode.unavailable;
    case HelperReadiness.notReady:
      break;
  }

  commonPrint.log(
    'helper service is unavailable, requesting elevated installation',
    logLevel: LogLevel.warning,
  );
  if (!await install()) {
    commonPrint.log(
      'failed to launch elevated helper installation',
      logLevel: LogLevel.error,
    );
    return AuthorizeCode.error;
  }

  final isRunning = await _waitForHelperService();
  commonPrint.log(
    isRunning
        ? 'helper service installation completed'
        : 'helper service did not become ready after installation',
    logLevel: isRunning ? LogLevel.info : LogLevel.error,
  );
  return isRunning ? AuthorizeCode.success : AuthorizeCode.error;
}

Future<bool> _waitForHelperService({
  Duration timeout = const Duration(seconds: 6),
}) async {
  const interval = Duration(seconds: 1);
  final stopwatch = Stopwatch()..start();
  while (true) {
    final remaining = timeout - stopwatch.elapsed;
    if (remaining <= Duration.zero) return false;
    final isRunning =
        await helperClient.readiness(timeout: remaining, logFailure: false) ==
        HelperReadiness.ready;
    if (isRunning) return true;
    final delay = timeout - stopwatch.elapsed;
    if (delay <= Duration.zero) return false;
    await Future.delayed(delay < interval ? delay : interval);
  }
}

final class _ShellExecuteInfo extends Struct {
  @Uint32()
  external int cbSize;
  @Uint32()
  external int fMask;
  external Pointer<Void> hwnd;
  external Pointer<Utf16> lpVerb;
  external Pointer<Utf16> lpFile;
  external Pointer<Utf16> lpParameters;
  external Pointer<Utf16> lpDirectory;
  @Int32()
  external int nShow;
  external Pointer<Void> hInstApp;
  external Pointer<Void> lpIDList;
  external Pointer<Utf16> lpClass;
  external Pointer<Void> hkeyClass;
  @Uint32()
  external int dwHotKey;
  external Pointer<Void> hIconOrMonitor;
  external Pointer<Void> hProcess;
}

const _seeMaskNoCloseProcess = 0x40;
const _seeMaskNoAsync = 0x100;
const _seeMaskFlagNoUi = 0x400;
const _elevatedWaitMilliseconds = 60000;
const _waitObject0 = 0;

int? _runElevatedAndWait(String command, String arguments) {
  final shell32 = DynamicLibrary.open('shell32.dll');
  final kernel32 = DynamicLibrary.open('kernel32.dll');
  final shellExecuteEx = shell32
      .lookupFunction<
        Int32 Function(Pointer<_ShellExecuteInfo>),
        int Function(Pointer<_ShellExecuteInfo>)
      >('ShellExecuteExW');
  final waitForSingleObject = kernel32
      .lookupFunction<
        Uint32 Function(Pointer<Void>, Uint32),
        int Function(Pointer<Void>, int)
      >('WaitForSingleObject');
  final getExitCodeProcess = kernel32
      .lookupFunction<
        Int32 Function(Pointer<Void>, Pointer<Uint32>),
        int Function(Pointer<Void>, Pointer<Uint32>)
      >('GetExitCodeProcess');
  final closeHandle = kernel32
      .lookupFunction<
        Int32 Function(Pointer<Void>),
        int Function(Pointer<Void>)
      >('CloseHandle');

  final info = calloc<_ShellExecuteInfo>();
  final verb = 'runas'.toNativeUtf16();
  final file = command.toNativeUtf16();
  final parameters = arguments.toNativeUtf16();
  final exitCode = calloc<Uint32>();
  try {
    info.ref
      ..cbSize = sizeOf<_ShellExecuteInfo>()
      ..fMask = _seeMaskNoCloseProcess | _seeMaskNoAsync | _seeMaskFlagNoUi
      ..lpVerb = verb
      ..lpFile = file
      ..lpParameters = parameters
      ..nShow = Windows._swHide;
    if (shellExecuteEx(info) == 0) return null;
    final process = info.ref.hProcess;
    if (process == nullptr) return null;
    try {
      if (waitForSingleObject(process, _elevatedWaitMilliseconds) !=
              _waitObject0 ||
          getExitCodeProcess(process, exitCode) == 0) {
        return null;
      }
      return exitCode.value;
    } finally {
      closeHandle(process);
    }
  } finally {
    calloc
      ..free(info)
      ..free(verb)
      ..free(file)
      ..free(parameters)
      ..free(exitCode);
  }
}

final windows = system.isWindows ? Windows() : null;

class Linux {
  static Linux? _instance;

  @visibleForTesting
  ProcessRunner runProcess = Process.run;

  Linux._internal();

  factory Linux() {
    _instance ??= Linux._internal();
    return _instance!;
  }

  @visibleForTesting
  static String helperUnitPathFor({required bool isConcord}) =>
      isConcord ? linuxConcordHelperUnit : helperUnitPath;

  @visibleForTesting
  static String helperSocketPathFor({required bool isConcord}) =>
      isConcord ? linuxConcordHelperSocket : helperSocketPath;

  /// An autostarted session can beat systemd to starting the installed Helper.
  Future<AuthorizeCode> registerService() async {
    if (await isHelperStillStarting()) {
      commonPrint.log(
        'waiting for the helper service to start with the system',
      );
      if (await _waitForHelperService(timeout: const Duration(seconds: 30))) {
        commonPrint.log('helper service started with the system');
        return AuthorizeCode.success;
      }
    }
    return registerHelperService(installService);
  }

  @visibleForTesting
  Future<bool> isHelperStillStarting({
    String? unitPath,
    String? socketPath,
  }) async {
    final unit = unitPath ?? helperUnitPathFor(isConcord: appPath.isConcord);
    final socket =
        socketPath ?? helperSocketPathFor(isConcord: appPath.isConcord);
    if (!File(unit).existsSync() ||
        FileSystemEntity.typeSync(socket) != FileSystemEntityType.notFound) {
      return false;
    }
    try {
      final result = await runProcess('systemctl', ['is-system-running']);
      final state = result.stdout.toString().trim();
      return state == 'starting' || state == 'initializing';
    } catch (_) {
      return false;
    }
  }

  /// pkexec and sudo both name the requesting user to the installer, which is
  /// where the unit takes the account it grants the Helper socket to.
  @visibleForTesting
  Future<bool> installService() {
    return linuxElevation.elevate([appPath.helperPath, 'install']);
  }
}

final linux = system.isLinux && system.hasHelperService ? Linux() : null;

class MacOS implements SystemDnsPort {
  static MacOS? _instance;

  @visibleForTesting
  ProcessRunner runProcess = Process.run;

  MacOS._internal();

  factory MacOS() {
    _instance ??= MacOS._internal();
    return _instance!;
  }

  @override
  Future<bool> writeDnsServers(String service, List<String> servers) async {
    final result = await _run('networksetup', [
      '-setdnsservers',
      service,
      if (servers.isEmpty) 'Empty',
      if (servers.isNotEmpty) ...servers,
    ]);
    return result != null;
  }

  Future<ProcessResult?> _run(String executable, List<String> arguments) async {
    final label = '$executable ${arguments.first}';
    try {
      final result = await runProcess(executable, arguments);
      if (result.exitCode != 0) {
        commonPrint.log(
          '$label exited with ${result.exitCode}: ${result.stderr.toString().trim()}',
          logLevel: LogLevel.error,
        );
        return null;
      }
      return result;
    } catch (error) {
      commonPrint.log(
        '$label failed: ${compactError(error)}',
        logLevel: LogLevel.error,
      );
      return null;
    }
  }
}

final macOS = system.isMacOS ? MacOS() : null;
