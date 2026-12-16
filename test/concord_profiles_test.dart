import 'package:fl_clash/views/connection/concord_profiles.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
