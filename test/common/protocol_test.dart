import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/protocol.dart';
import 'package:test/test.dart';

void main() {
  test('safe-mode Concord registers only its own scheme', () {
    expect(desktopProtocolSchemes(isConcord: true, safeMode: true), [
      'myntra-concord',
    ]);
    expect(desktopProtocolSchemes(isConcord: false, safeMode: true), isEmpty);
    expect(
      desktopProtocolSchemes(isConcord: false, safeMode: false),
      protocolSchemes,
    );
  });

  group('LinuxProtocolRegistrationPlan', () {
    const plan = LinuxProtocolRegistrationPlan(
      schemes: protocolSchemes,
      executable: '/home/me/Apps/FlClash.AppImage',
      applicationsDir: '/home/me/.local/share/applications',
    );

    test('writes a hidden desktop entry claiming every scheme', () {
      expect(
        plan.desktopPath,
        '/home/me/.local/share/applications/flclash-url-handler.desktop',
      );
      expect(
        plan.desktopEntry,
        '[Desktop Entry]\n'
        'Type=Application\n'
        'Name=$appName\n'
        'NoDisplay=true\n'
        'Exec="/home/me/Apps/FlClash.AppImage" %u\n'
        'MimeType=x-scheme-handler/clash;x-scheme-handler/clashmeta;'
        'x-scheme-handler/myntra;\n',
      );
    });

    test('makes the entry the default handler for every scheme', () {
      expect(plan.xdgMimeArguments, [
        'default',
        'flclash-url-handler.desktop',
        'x-scheme-handler/clash',
        'x-scheme-handler/clashmeta',
        'x-scheme-handler/myntra',
      ]);
    });

    test('escapes reserved characters in the executable path', () {
      const plan = LinuxProtocolRegistrationPlan(
        schemes: ['flclash'],
        executable: r'/opt/my "apps"/$HOME/100%/Fl`Clash\bin',
        applicationsDir: '/tmp',
      );

      expect(plan.exec, r'"/opt/my \"apps\"/\$HOME/100%%/Fl\`Clash\\bin" %u');
    });

    test('Concord uses a different desktop entry and only its own scheme', () {
      const concord = LinuxProtocolRegistrationPlan(
        schemes: concordProtocolSchemes,
        executable: '/opt/concord',
        applicationsDir: '/tmp',
      );
      expect(concord.desktopPath, isNot(plan.desktopPath));
      expect(concord.xdgMimeArguments, [
        'default',
        'myntra-concord-url-handler.desktop',
        'x-scheme-handler/myntra-concord',
      ]);
    });
  });
}
