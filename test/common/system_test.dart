import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_paths.dart';

class _RecordedRun {
  const _RecordedRun(this.executable, this.arguments);

  final String executable;
  final List<String> arguments;

  String get key =>
      arguments.isEmpty ? executable : '$executable ${arguments.first}';

  String get commandLine => [executable, ...arguments].join(' ');
}

/// Stands in for `Process.run`, keyed by executable plus its first argument so
/// the several `networksetup` subcommands can answer differently.
class _FakeProcesses {
  final List<_RecordedRun> runs = [];
  final Map<String, String> _stdout = {};
  final Map<String, int> _exitCodes = {};
  final Set<String> _failures = {};

  void stub(String key, String stdout, {int exitCode = 0}) {
    _stdout[key] = stdout;
    _exitCodes[key] = exitCode;
  }

  void stubThrow(String key) {
    _failures.add(key);
  }

  final List<String> inputs = [];

  Future<ProcessResult> runWithInput(
    String executable,
    List<String> arguments,
    String input,
  ) {
    inputs.add(input);
    return run(executable, arguments);
  }

  Future<ProcessResult> run(String executable, List<String> arguments) async {
    final recorded = _RecordedRun(executable, arguments);
    runs.add(recorded);
    if (_failures.contains(recorded.key) || _failures.contains(executable)) {
      throw ProcessException(executable, arguments);
    }
    return ProcessResult(
      0,
      _exitCodes[recorded.commandLine] ??
          _exitCodes[recorded.key] ??
          _exitCodes[executable] ??
          0,
      _stdout[recorded.commandLine] ??
          _stdout[recorded.key] ??
          _stdout[executable] ??
          '',
      '',
    );
  }

  List<String> argumentsFor(String key) => runs
      .firstWhere((run) => run.key == key || run.executable == key)
      .arguments;

  bool ran(String key) =>
      runs.any((run) => run.key == key || run.executable == key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late _FakeProcesses processes;
  String? password;

  setUpAll(() async {
    root = Directory.systemTemp.createTempSync('system_test');
    await useAppPaths(root);
  });

  tearDownAll(() {
    // The shared system temp dir is not exclusively ours; another suite running
    // alongside this one can take the tree out from under the teardown.
    if (root.existsSync()) {
      root.deleteSync(recursive: true);
    }
  });

  setUp(() {
    processes = _FakeProcesses();
    system.runProcess = processes.run;
    MacOS().runProcess = processes.run;
    Linux().runProcess = processes.run;
    linuxElevation.run = processes.run;
    linuxElevation.runWithInput = processes.runWithInput;
    linuxElevation.askPassword = () async => password;
    password = null;
  });

  tearDown(() {
    system.runProcess = Process.run;
    MacOS().runProcess = Process.run;
    Linux().runProcess = Process.run;
    linuxElevation.run = Process.run;
  });

  group('statArguments', () {
    test('selects the BSD format on macOS and the GNU one elsewhere', () {
      expect(System.statArguments('/a/core', isMacOS: true), [
        '-f',
        '%Su:%Sg %Sp',
        '/a/core',
      ]);
      expect(System.statArguments('/a/core', isMacOS: false), [
        '-c',
        '%U:%G %A',
        '/a/core',
      ]);
    });

    test('passes a path containing spaces through untouched', () {
      const path = '/Users/a b/FlClash.app/Contents/MacOS/FlClashCore';
      for (final isMacOS in [true, false]) {
        final arguments = System.statArguments(path, isMacOS: isMacOS);
        expect(arguments.last, path);
        expect(arguments.last, isNot(contains(r'\')));
      }
    });
  });

  group('aclArguments', () {
    test('grants the inheriting user access to the whole tree', () {
      final arguments = System.aclArguments('/Users/a/Support', 'alice');

      expect(arguments.first, '-R');
      expect(arguments[1], '+a');
      expect(arguments[2], startsWith('user:alice allow '));
      expect(arguments.last, '/Users/a/Support');
      expect(
        arguments[2].split(' allow ').last.split(','),
        unorderedEquals(const [
          'list',
          'search',
          'add_file',
          'add_subdirectory',
          'delete',
          'delete_child',
          'file_inherit',
          'directory_inherit',
        ]),
      );
    });

    test('never hands out ownership or the ACL itself', () {
      final arguments = System.aclArguments('/Users/a/Support', 'alice');

      expect(arguments[2], isNot(contains('writesecurity')));
      expect(arguments[2], isNot(contains('chown')));
    });

    test('passes a path containing spaces through untouched', () {
      const path = '/Users/a b/Library/Application Support/com.follow.clash';

      final arguments = System.aclArguments(path, 'alice');

      expect(arguments.last, path);
      expect(arguments.last, isNot(contains(r'\')));
    });
  });

  group('grantHomeDirAccess', () {
    test('only touches the filesystem on macOS', () async {
      await system.grantHomeDirAccess('/Users/a/Support');

      final userName = Platform.environment['USER'];
      expect(
        processes.ran('chmod'),
        system.isMacOS && userName != null && userName.isNotEmpty,
      );
    });

    test('survives a chmod that cannot apply an ACL', () async {
      processes.stub('chmod', '', exitCode: 1);

      await expectLater(
        system.grantHomeDirAccess('/Users/a/Support'),
        completes,
      );

      processes.stubThrow('chmod');

      await expectLater(
        system.grantHomeDirAccess('/Users/a/Support'),
        completes,
      );
    });
  });

  group('isPrivilegedStatOutput', () {
    test('accepts a root-owned setuid binary closed to others', () {
      expect(
        System.isPrivilegedStatOutput(
          'root:admin -rwsr-x---\n',
          ownerPrefix: 'root:admin',
        ),
        isTrue,
      );
      expect(
        System.isPrivilegedStatOutput(
          'root:alice -rws------+',
          ownerPrefix: 'root:',
        ),
        isTrue,
      );
    });

    test('rejects a setuid binary that others can execute', () {
      for (final mode in [
        '-rwsr-sr-x',
        '-rwsr-xr-x',
        '-rwsr-x--x',
        '-rwsr-x--t',
      ]) {
        expect(
          System.isPrivilegedStatOutput(
            'root:admin $mode',
            ownerPrefix: 'root:admin',
          ),
          isFalse,
          reason: mode,
        );
      }
    });

    test('rejects a root-owned binary without the setuid bit', () {
      expect(
        System.isPrivilegedStatOutput(
          'root:admin -rwxr-xr-x',
          ownerPrefix: 'root:admin',
        ),
        isFalse,
      );
    });

    test('rejects a setuid binary owned by somebody else', () {
      expect(
        System.isPrivilegedStatOutput(
          'alice:staff -rwsr-sr-x',
          ownerPrefix: 'root:admin',
        ),
        isFalse,
      );
    });

    test('rejects the empty output stat leaves for a missing file', () {
      expect(
        System.isPrivilegedStatOutput('', ownerPrefix: 'root:admin'),
        isFalse,
      );
    });
  });

  group(
    'checkIsAdmin',
    () {
      test('stats the core path verbatim', () async {
        processes.stub('stat', 'root:admin -rwsr-x---');

        expect(await system.checkIsAdmin(), isTrue);
        expect(processes.argumentsFor('stat').last, appPath.corePath);
      });

      test(
        'does not trust a core earlier versions left executable by all',
        () async {
          processes.stub('stat', 'root:admin -rwsr-sr-x');

          expect(await system.checkIsAdmin(), isFalse);
        },
      );

      test('reports a core that is not setuid root', () async {
        processes.stub('stat', 'alice:staff -rwxr-xr-x');

        expect(await system.checkIsAdmin(), isFalse);
      });

      test('reports a core stat could not find', () async {
        processes.stub('stat', '');

        expect(await system.checkIsAdmin(), isFalse);
      });
    },
    skip: system.hasHelperService
        ? 'the Helper probe replaces stat here'
        : system.isMacOS
        ? 'macOS checks the installed copy'
        : false,
  );

  const rootDirs =
      '0 755 Directory\n0 755 Directory\n0 755 Directory\n'
      '0 755 Directory\n0 755 Directory\n';
  const copyStat = 'stat -f %Su:%Sg %Sp ${System.macOSInstalledCore}';

  group('macOSCoreInstalled', () {
    const bundled = '/Applications/My App.app/Contents/MacOS/MyntraCore';

    void installed({
      String stat = 'root:admin -rwsr-x---',
      String dirs = rootDirs,
      String source = bundled,
      int cmp = 0,
    }) {
      processes
        ..stub(copyStat, stat)
        ..stub('stat', dirs)
        ..stub('cat', source)
        ..stub('cmp', '', exitCode: cmp);
    }

    test(
      'trusts a root copy that records and matches this app\'s Core',
      () async {
        installed();

        expect(await system.macOSCoreInstalled(bundled), isTrue);
        expect(processes.argumentsFor('stat').last, System.macOSInstalledCore);
        expect(processes.argumentsFor('cmp'), [
          '-s',
          bundled,
          System.macOSInstalledCore,
        ]);
      },
    );

    test(
      'refuses a copy that is not setuid root for the admin group',
      () async {
        installed(stat: 'root:admin -rwsr-xr-x');

        expect(await system.macOSCoreInstalled(bundled), isFalse);
        expect(processes.ran('cmp'), isFalse);
      },
    );

    test('refuses a copy installed for another app', () async {
      installed(source: '/Users/a/Debug/Myntra.app/Contents/MacOS/MyntraCore');

      expect(await system.macOSCoreInstalled(bundled), isFalse);
      expect(processes.ran('cmp'), isFalse);
    });

    test('refuses a copy an update left behind', () async {
      installed(cmp: 1);

      expect(await system.macOSCoreInstalled(bundled), isFalse);
    });

    test('reads a missing copy as not installed', () async {
      installed(stat: '');

      expect(await system.macOSCoreInstalled(bundled), isFalse);
    });

    test('checks every directory above the copy', () async {
      installed();

      await system.macOSCoreInstalled(bundled);

      expect(processes.runs[1].arguments, [
        '-f',
        '%u %OLp %HT',
        macOSInstalledCoreDir,
        '/Library/Application Support/Myntra',
        '/Library/Application Support',
        '/Library',
        '/',
      ]);
    });

    test('refuses a copy under a directory another account can write, which '
        'the Core would refuse too', () async {
      installed(
        dirs: rootDirs.replaceFirst('0 755 Directory', '0 775 Directory'),
      );

      expect(await system.macOSCoreInstalled(bundled), isFalse);
      expect(processes.ran('cmp'), isFalse);
    });

    test('refuses a copy under a link or a directory root does not own', () {
      for (final line in [
        '0 755 Symbolic Link',
        '501 755 Directory',
        '0 x Directory',
      ]) {
        expect(
          System.isRootOnlyDirsOutput(
            rootDirs.replaceFirst('0 755 Directory', line),
          ),
          isFalse,
          reason: line,
        );
      }
      expect(System.isRootOnlyDirsOutput('0 755 Directory\n'), isFalse);
      expect(System.isRootOnlyDirsOutput(rootDirs), isTrue);
    });
  });

  group('macOSLaunchPath', () {
    const bundled = '/Applications/Myntra.app/Contents/MacOS/MyntraCore';

    test('runs the installed copy while it matches this app', () async {
      processes
        ..stub(copyStat, 'root:admin -rwsr-x---')
        ..stub('stat', rootDirs)
        ..stub('cat', bundled);

      expect(await system.macOSLaunchPath(bundled), System.macOSInstalledCore);
    });

    test('runs the bundled Core once an update replaced it', () async {
      processes
        ..stub(copyStat, 'root:admin -rwsr-x---')
        ..stub('stat', rootDirs)
        ..stub('cat', bundled)
        ..stub('cmp', '', exitCode: 1);

      expect(await system.macOSLaunchPath(bundled), bundled);
    });
  });

  test('the installed Core sits where the Core looks for it', () {
    final go = File('core/killswitch/bundled_darwin.go').readAsStringSync();

    expect(go, contains('"${System.macOSInstalledCore}"'));
    expect(go, contains('"$macOSInstalledCoreDir/source"'));
  });

  group('elevation shells', () {
    test('macOS installs a copy for the admin group and nobody else', () {
      final shell = System.macOSInstallShell('/Apps/Fl Clash/core');

      expect(
        shell,
        contains(
          "cd '/Library/Application Support/Myntra/Core' && "
          'chown root:wheel . .. && chmod 755 . .. && ',
        ),
      );
      expect(shell, contains("cp -X '/Apps/Fl Clash/core' MyntraCore.new && "));
      expect(
        shell,
        contains(
          'chown root:admin MyntraCore.new && chmod 4750 MyntraCore.new',
        ),
      );
      expect(shell, contains("printf %s '/Apps/Fl Clash/core' > source.new"));
      expect(
        shell,
        endsWith(
          '{ [ ! -e MyntraCore ] || chmod 0 MyntraCore; } && '
          'mv -f MyntraCore.new MyntraCore',
        ),
      );
      expect(shell, isNot(contains(' -R ')));
    });

    test('macOS writes nothing as root before it trusts the directories it '
        'writes into', () {
      final steps = System.macOSInstallShell('/core').split(' && ');
      final checks = steps
          .take(steps.indexWhere((step) => step.startsWith('mkdir ')))
          .join(' && ');

      expect(
        checks,
        contains(
          "find '/Library/Application Support' '/Library' '/' -maxdepth 0 "
          r'\( ! -type d -o ! -user root -o -perm +022 \)',
        ),
      );
      expect(
        checks,
        contains(
          "find '/Library/Application Support/Myntra/Core' "
          "'/Library/Application Support/Myntra' -maxdepth 0 "
          r'\( ! -type d -o ! -user root \)',
        ),
      );
      expect(
        steps.indexOf('rm -f MyntraCore.new source.new'),
        allOf(
          greaterThan(steps.indexOf('chmod 755 . ..')),
          lessThan(steps.indexWhere((step) => step.startsWith('cp '))),
        ),
      );
    });

    test('macOS never changes the app it copies the Core from', () {
      final steps = System.macOSInstallShell(
        '/Apps/Fl Clash/core',
      ).split(' && ');

      expect(steps.where((step) => step.contains('/Apps')), [
        "cp -X '/Apps/Fl Clash/core' MyntraCore.new",
        "printf %s '/Apps/Fl Clash/core' > source.new",
      ]);
      for (final step in steps.where(
        (step) => step.startsWith('chown ') || step.startsWith('chmod '),
      )) {
        expect(
          step.split(' ').skip(2).join(' '),
          isIn(['MyntraCore.new', '. ..']),
          reason: step,
        );
      }
    });

    test('Linux hands the Core to the requesting user\'s group', () {
      final shell = System.linuxElevationShell('/opt/FlClash/FlClashCore');

      expect(
        shell,
        startsWith(r'group=$(id -g "${PKEXEC_UID:-$SUDO_UID}") && '),
      );
      expect(shell, contains(r'chown "root:$group" '));
      expect(shell, endsWith("chmod 4750 '/opt/FlClash/FlClashCore'"));
    });

    test('neither leaves execute to others', () {
      for (final shell in [
        System.macOSInstallShell('/core'),
        System.linuxElevationShell('/core'),
      ]) {
        expect(shell, isNot(contains('+sx')));
        expect(shell, contains('chmod 4750'));
      }
    });
  });

  test('the macOS release runs the Core as root behind the admin password', () {
    final script = System.macOSAdminScript(
      r'''/Applications/My "Apps"/MyntraCore''',
      releaseKillSwitchFlag,
      r'''Enter the \admin password''',
    );

    expect(
      script,
      r'''do shell script "'/Applications/My \"Apps\"/MyntraCore' '''
      r'''--release-kill-switch" with prompt "Enter the \\admin password" '''
      'with administrator privileges',
    );
  });

  test('the macOS install asks with the prompt it is given', () {
    expect(
      System.macOSInstallScript('/core', 'Enter the "admin" password'),
      allOf(
        startsWith('do shell script "umask 022 && '),
        endsWith(
          r'with prompt "Enter the \"admin\" password" '
          'with administrator privileges',
        ),
      ),
    );
  });

  test('the Concord Helper is not installed from a disk image', () async {
    expect(
      await system.installMacOSConcordHelper(
        '/Volumes/Myntra/Myntra.app/Contents/MacOS/MyntraConcordHelper',
        'prompt',
      ),
      AuthorizeCode.notInApplications,
    );
    expect(processes.ran('osascript'), isFalse);
  });

  group('installMacOSCore', () {
    const bundled = '/Applications/Myntra.app/Contents/MacOS/MyntraCore';

    test('refuses an account outside the admin group', () async {
      processes.stub('id', 'alice staff everyone');

      expect(
        await system.installMacOSCore(bundled, 'prompt'),
        AuthorizeCode.notAdmin,
      );
      expect(processes.ran('osascript'), isFalse);
    });

    test('refuses an app run from a disk image or translocated', () async {
      processes.stub('id', 'alice staff admin');

      for (final core in [
        '/Volumes/Myntra/Myntra.app/Contents/MacOS/MyntraCore',
        '/private/var/folders/x/T/AppTranslocation/0A/d/Myntra.app/MyntraCore',
      ]) {
        expect(
          await system.installMacOSCore(core, 'prompt'),
          AuthorizeCode.notInApplications,
          reason: core,
        );
      }
      expect(processes.ran('osascript'), isFalse);
    });

    test('installs the Core for an admin account', () async {
      processes
        ..stub('id', 'alice staff admin')
        ..stub(copyStat, 'root:admin -rwsr-x---')
        ..stub('stat', rootDirs)
        ..stub('cat', bundled);

      expect(
        await system.installMacOSCore(bundled, 'prompt'),
        AuthorizeCode.success,
      );
      expect(processes.argumentsFor('osascript').last, contains('chmod 4750'));
    });

    test('reports a declined password', () async {
      processes
        ..stub('id', 'alice staff admin')
        ..stub('osascript', '', exitCode: 1);

      expect(
        await system.installMacOSCore(bundled, 'prompt'),
        AuthorizeCode.error,
      );
    });

    test('reports a copy that did not land', () async {
      processes
        ..stub('id', 'alice staff admin')
        ..stub('stat', 'alice:staff -rwxr-xr-x');

      expect(
        await system.installMacOSCore(bundled, 'prompt'),
        AuthorizeCode.error,
      );
    });
  });

  group('under flutter test', () {
    setUp(() => processes.stub('id', 'alice staff admin'));

    test('authorizeCore shows no administrator prompt', () async {
      expect(
        await system.authorizeCore(prompt: 'prompt'),
        AuthorizeCode.unavailable,
      );
      expect(processes.runs, isEmpty);
    });

    test('runCoreAsAdministrator shows no administrator prompt', () async {
      expect(
        await system.runCoreAsAdministrator('--flag', 'prompt'),
        !system.isWindows && !system.isMacOS,
      );
      expect(processes.runs, isEmpty);
    });
  });

  test('iOSMajorVersion reads the major version iOS reports', () {
    expect(System.iOSMajorVersion('Version 18.2 (Build 22C152)'), 18);
    expect(System.iOSMajorVersion('unknown'), 0);
  });

  group('Windows installArguments', () {
    test('names this process as the account the Helper serves', () {
      expect(Windows.installArguments(4242), 'install --owner-pid 4242');
    });
  });

  group('Linux installService', () {
    test('asks pkexec to install the bundled Helper', () async {
      expect(await Linux().installService(), isTrue);
      expect(processes.argumentsFor('pkexec'), [appPath.helperPath, 'install']);
    });

    test('reports an installation the user dismissed', () async {
      processes.stub('pkexec', '', exitCode: 126);

      expect(await Linux().installService(), isFalse);
    });

    test('installs through cached sudo credentials without pkexec', () async {
      processes.stubThrow('pkexec');

      expect(await Linux().installService(), isTrue);
      expect(processes.argumentsFor('sudo'), [
        '-n',
        '--',
        appPath.helperPath,
        'install',
      ]);
      expect(processes.inputs, isEmpty);
    });

    test('asks for the sudo password when no polkit agent answers', () async {
      processes.stub('pkexec', '', exitCode: 127);
      processes.stub('sudo -n', '', exitCode: 1);
      password = 'secret';

      expect(await Linux().installService(), isTrue);
      expect(processes.runs.last.arguments, [
        '-S',
        '-p',
        '',
        '--',
        appPath.helperPath,
        'install',
      ]);
      expect(processes.inputs, ['secret\n']);
    });

    test('reports a command that failed under cached sudo', () async {
      processes.stubThrow('pkexec');
      processes.stub('sudo -n', '', exitCode: 1);
      processes.stub('sudo -n true', '');
      password = 'secret';

      expect(await Linux().installService(), isFalse);
      expect(processes.ran('sudo -S'), isFalse);
      expect(processes.inputs, isEmpty);
    });

    test('gives up when the sudo prompt is cancelled', () async {
      processes.stubThrow('pkexec');
      processes.stub('sudo -n', '', exitCode: 1);

      expect(await Linux().installService(), isFalse);
      expect(processes.ran('sudo -S'), isFalse);
    });

    test('does not ask sudo after the polkit dialog is dismissed', () async {
      processes.stub('pkexec', '', exitCode: 126);

      expect(await Linux().installService(), isFalse);
      expect(processes.ran('sudo'), isFalse);
    });
  });

  group('Linux Concord Helper support', () {
    test(
      'enables Concord Helper on Linux systemd, excluding AppImage and safe mode',
      () {
        expect(
          System.supportsConcordHelper(
            isConcord: true,
            safeMode: false,
            isWindows: false,
            isMacOS: false,
            isLinux: true,
            isAppImage: false,
            hasSystemd: true,
          ),
          isTrue,
        );
        expect(
          System.supportsHelperService(
            isConcord: true,
            safeMode: false,
            isWindows: false,
            isMacOS: false,
            isLinux: true,
            isAppImage: false,
            hasSystemd: true,
          ),
          isTrue,
        );
        for (final (safeMode, isAppImage, hasSystemd) in [
          (true, false, true),
          (false, true, true),
          (false, false, false),
        ]) {
          expect(
            System.supportsConcordHelper(
              isConcord: true,
              safeMode: safeMode,
              isWindows: false,
              isMacOS: false,
              isLinux: true,
              isAppImage: isAppImage,
              hasSystemd: hasSystemd,
            ),
            isFalse,
          );
          expect(
            System.supportsHelperService(
              isConcord: true,
              safeMode: safeMode,
              isWindows: false,
              isMacOS: false,
              isLinux: true,
              isAppImage: isAppImage,
              hasSystemd: hasSystemd,
            ),
            isFalse,
          );
        }
        expect(
          System.supportsConcordHelper(
            isConcord: false,
            safeMode: false,
            isWindows: false,
            isMacOS: false,
            isLinux: true,
            isAppImage: false,
            hasSystemd: true,
          ),
          isFalse,
        );
        expect(
          System.supportsHelperService(
            isConcord: false,
            safeMode: false,
            isWindows: false,
            isMacOS: false,
            isLinux: true,
            isAppImage: false,
            hasSystemd: true,
          ),
          isTrue,
        );
      },
    );

    test(
      'elevates Concord Helper guard flags through pkexec and sudo',
      () async {
        const helper = '/usr/libexec/myntra-concord/MyntraConcordHelper';
        for (final flag in [
          releaseKillSwitchFlag,
          allowDirectFlag,
          strictOffFlag,
        ]) {
          processes.runs.clear();
          expect(await system.runLinuxConcordHelperFlag(helper, flag), isTrue);
          expect(processes.argumentsFor('pkexec'), [helper, flag]);
        }

        processes.runs.clear();
        processes.stub('pkexec', '', exitCode: 127);
        expect(
          await system.runLinuxConcordHelperFlag(helper, strictOffFlag),
          isTrue,
        );
        expect(processes.argumentsFor('sudo'), [
          '-n',
          '--',
          helper,
          strictOffFlag,
        ]);
      },
    );

    test('uses Concord systemd unit and socket paths on Linux', () async {
      expect(Linux.helperUnitPathFor(isConcord: true), linuxConcordHelperUnit);
      expect(
        Linux.helperSocketPathFor(isConcord: true),
        linuxConcordHelperSocket,
      );
      expect(Linux.helperUnitPathFor(isConcord: false), helperUnitPath);
      expect(Linux.helperSocketPathFor(isConcord: false), helperSocketPath);

      final dir = await Directory.systemTemp.createTemp('linux_helper_boot_');
      addTearDown(() => dir.delete(recursive: true));
      final unit = File('${dir.path}/myntra-concord-helper.service')
        ..writeAsStringSync('[Unit]\n');
      final missingSocket = '${dir.path}/helper.sock';

      processes.stub('systemctl', 'starting\n');
      expect(
        await Linux().isHelperStillStarting(
          unitPath: unit.path,
          socketPath: missingSocket,
        ),
        isTrue,
      );

      processes.stub('systemctl', 'running\n');
      expect(
        await Linux().isHelperStillStarting(
          unitPath: unit.path,
          socketPath: missingSocket,
        ),
        isFalse,
      );

      File(missingSocket).writeAsStringSync('');
      processes.stub('systemctl', 'starting\n');
      expect(
        await Linux().isHelperStillStarting(
          unitPath: unit.path,
          socketPath: missingSocket,
        ),
        isFalse,
      );
    });
  });

  group('writeDnsServers', () {
    test('writes the requested servers', () async {
      expect(await MacOS().writeDnsServers('Wi-Fi', ['1.1.1.1']), isTrue);
      expect(processes.argumentsFor('networksetup -setdnsservers'), [
        '-setdnsservers',
        'Wi-Fi',
        '1.1.1.1',
      ]);
    });

    test('clears the servers with the literal networksetup keyword', () async {
      expect(await MacOS().writeDnsServers('Wi-Fi', []), isTrue);
      expect(processes.argumentsFor('networksetup -setdnsservers'), [
        '-setdnsservers',
        'Wi-Fi',
        'Empty',
      ]);
    });

    test('reports a rejected write instead of assuming success', () async {
      processes.stub('networksetup -setdnsservers', '', exitCode: 1);

      expect(await MacOS().writeDnsServers('Wi-Fi', ['1.1.1.1']), isFalse);
    });
  });
}
