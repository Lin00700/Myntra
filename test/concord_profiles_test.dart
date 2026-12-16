import 'package:fl_clash/views/connection/concord_profiles.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Linux ignores empty or relative XDG data roots', () {
    for (final xdg in ['', 'relative']) {
      expect(
        concordDeveloperDirectory(
          operatingSystem: 'linux',
          environment: {'HOME': '/home', 'XDG_DATA_HOME': xdg},
        ).path,
        '/home/.local/share/io.github.link2theworld.myntra.concord.developer',
      );
    }
  });

  test(
    'developer profile roots are distinct from release on both desktops',
    () {
      const identity = 'io.github.link2theworld.myntra.concord.developer';
      expect(
        concordDeveloperDirectory(
          operatingSystem: 'windows',
          environment: {'LOCALAPPDATA': r'C:\Data'},
        ).path,
        'C:\\Data\\$identity',
      );
      expect(
        concordDeveloperDirectory(
          operatingSystem: 'macos',
          environment: {'HOME': '/home'},
        ).path,
        '/home/Library/Application Support/$identity',
      );
      expect(
        () => concordDeveloperDirectory(
          operatingSystem: 'macos',
          environment: {},
        ),
        throwsStateError,
      );
    },
  );
}
