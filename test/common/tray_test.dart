import 'dart:io';

import 'package:fl_clash/common/tray.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:test/test.dart';

void main() {
  group('AppTray.getTrayIcon', () {
    final windows = AppTray.forPlatform(isMacOS: false, isWindows: true);
    final macOS = AppTray.forPlatform(isMacOS: true, isWindows: false);
    final linux = AppTray.forPlatform(isMacOS: false, isWindows: false);

    test('windows loads ico files from the windows directory', () {
      expect(
        windows.getTrayIcon(isStart: false, tunEnable: false, safeMode: false),
        'assets/images/tray/windows/status_1.ico',
      );
      expect(
        windows.getTrayIcon(isStart: true, tunEnable: false, safeMode: false),
        'assets/images/tray/windows/status_2.ico',
      );
      expect(
        windows.getTrayIcon(isStart: true, tunEnable: true, safeMode: false),
        'assets/images/tray/windows/status_3.ico',
      );
    });

    test('linux loads png files from the unix directory', () {
      expect(
        linux.getTrayIcon(isStart: false, tunEnable: false, safeMode: false),
        'assets/images/tray/unix/status_1.png',
      );
      expect(
        linux.getTrayIcon(isStart: true, tunEnable: false, safeMode: false),
        'assets/images/tray/unix/status_2.png',
      );
      expect(
        linux.getTrayIcon(isStart: true, tunEnable: true, safeMode: false),
        'assets/images/tray/unix/status_3.png',
      );
    });

    test('macOS keeps the template icon in every state', () {
      for (final (isStart, tunEnable) in [
        (false, false),
        (true, false),
        (true, true),
      ]) {
        expect(
          macOS.getTrayIcon(
            isStart: isStart,
            tunEnable: tunEnable,
            safeMode: false,
          ),
          'assets/images/tray/macos/status_1.png',
        );
      }
    });

    test('macOS shows the color icons once monochrome is off', () {
      for (final (isStart, tunEnable, safeMode, status) in [
        (false, false, false, 1),
        (true, false, false, 2),
        (true, true, false, 3),
        (true, true, true, 4),
      ]) {
        expect(
          macOS.getTrayIcon(
            isStart: isStart,
            tunEnable: tunEnable,
            safeMode: safeMode,
            monochrome: false,
          ),
          'assets/images/tray/unix/status_$status.png',
        );
      }
    });

    test('safe mode shows its own icon whatever the core is doing', () {
      for (final (isStart, tunEnable) in [
        (false, false),
        (true, false),
        (true, true),
      ]) {
        expect(
          windows.getTrayIcon(
            isStart: isStart,
            tunEnable: tunEnable,
            safeMode: true,
          ),
          'assets/images/tray/windows/status_4.ico',
        );
        expect(
          linux.getTrayIcon(
            isStart: isStart,
            tunEnable: tunEnable,
            safeMode: true,
          ),
          'assets/images/tray/unix/status_4.png',
        );
        expect(
          macOS.getTrayIcon(
            isStart: isStart,
            tunEnable: tunEnable,
            safeMode: true,
          ),
          'assets/images/tray/macos/status_4.png',
        );
      }
    });

    test('a blocked or exposed guard shows its badge on every icon set', () {
      for (final (guardState, status) in [
        (GuardState.blocked, 5),
        (GuardState.exposed, 6),
      ]) {
        String icon(AppTray tray, {bool monochrome = true}) {
          return tray.getTrayIcon(
            isStart: true,
            tunEnable: true,
            safeMode: false,
            monochrome: monochrome,
            guardState: guardState,
          );
        }

        expect(icon(windows), 'assets/images/tray/windows/status_$status.ico');
        expect(icon(linux), 'assets/images/tray/unix/status_$status.png');
        expect(icon(macOS), 'assets/images/tray/macos/status_$status.png');
        expect(
          icon(macOS, monochrome: false),
          'assets/images/tray/unix/status_$status.png',
        );
      }
    });

    test('a protected guard keeps the running icon', () {
      expect(
        windows.getTrayIcon(
          isStart: true,
          tunEnable: true,
          safeMode: false,
          guardState: GuardState.protected,
        ),
        'assets/images/tray/windows/status_3.ico',
      );
    });

    test('a stopped core shows the stopped icon whatever its guard was', () {
      expect(
        windows.getTrayIcon(
          isStart: false,
          tunEnable: true,
          safeMode: false,
          guardState: GuardState.exposed,
        ),
        'assets/images/tray/windows/status_1.ico',
      );
    });

    test('a stopped run that nobody paused shows the exposed badge on every '
        'icon set', () {
      String icon(AppTray tray, {bool monochrome = true}) {
        return tray.getTrayIcon(
          isStart: false,
          tunEnable: true,
          safeMode: false,
          monochrome: monochrome,
          unprotected: true,
        );
      }

      expect(icon(windows), 'assets/images/tray/windows/status_6.ico');
      expect(icon(linux), 'assets/images/tray/unix/status_6.png');
      expect(icon(macOS), 'assets/images/tray/macos/status_6.png');
      expect(
        icon(macOS, monochrome: false),
        'assets/images/tray/unix/status_6.png',
      );
      expect(
        windows.getTrayIcon(
          isStart: false,
          tunEnable: true,
          safeMode: true,
          unprotected: true,
        ),
        'assets/images/tray/windows/status_4.ico',
      );
    });

    test('safe mode keeps its icon over an exposed guard', () {
      expect(
        windows.getTrayIcon(
          isStart: true,
          tunEnable: true,
          safeMode: true,
          guardState: GuardState.exposed,
        ),
        'assets/images/tray/windows/status_4.ico',
      );
    });

    test('every icon the tray can name ships in the assets', () {
      for (final tray in [windows, linux, macOS]) {
        for (final guardState in GuardState.values) {
          for (final (isStart, tunEnable, safeMode, monochrome) in [
            (false, false, false, true),
            (true, false, false, true),
            (true, true, false, true),
            (true, true, true, true),
            (true, true, false, false),
          ]) {
            final path = tray.getTrayIcon(
              isStart: isStart,
              tunEnable: tunEnable,
              safeMode: safeMode,
              monochrome: monochrome,
              guardState: guardState,
            );
            expect(File(path).existsSync(), isTrue, reason: path);
          }
        }
      }
    });
  });

  group('hasLinuxTrayHost', () {
    test('detects an active StatusNotifierHost through gdbus', () async {
      expect(
        await hasLinuxTrayHost(
          run: (exe, args) async {
            expect(exe, 'gdbus');
            return ProcessResult(0, 0, '(<true>,)\n', '');
          },
        ),
        isTrue,
      );
      expect(
        await hasLinuxTrayHost(
          run: (_, _) async => ProcessResult(0, 0, '(<false>,)\n', ''),
        ),
        isFalse,
      );
      expect(
        await hasLinuxTrayHost(
          run: (_, _) async => ProcessResult(
            0,
            1,
            '',
            'Error: GDBus.Error:org.freedesktop.DBus.Error.ServiceUnknown',
          ),
        ),
        isFalse,
      );
    });

    test('falls back to busctl when gdbus is absent', () async {
      expect(
        await hasLinuxTrayHost(
          run: (exe, args) async {
            if (exe == 'gdbus') throw ProcessException(exe, args);
            expect(exe, 'busctl');
            return ProcessResult(0, 0, 'b true\n', '');
          },
        ),
        isTrue,
      );
      expect(
        await hasLinuxTrayHost(
          run: (exe, args) async {
            if (exe == 'gdbus') throw ProcessException(exe, args);
            return ProcessResult(0, 0, 'b false\n', '');
          },
        ),
        isFalse,
      );
      expect(
        await hasLinuxTrayHost(
          run: (exe, args) async => throw ProcessException(exe, args),
        ),
        isTrue,
      );
    });

    test('macOS and Windows trays always report a host', () async {
      expect(
        await AppTray.forPlatform(isMacOS: true, isWindows: false).hasHost(),
        isTrue,
      );
      expect(
        await AppTray.forPlatform(isMacOS: false, isWindows: true).hasHost(),
        isTrue,
      );
    });
  });
}
