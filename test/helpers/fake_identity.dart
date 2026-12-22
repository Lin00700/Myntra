import 'package:fl_clash/common/system_identity.dart';

const Browser chrome = (id: 'com.google.Chrome', name: 'Chrome');
const Browser safari = (id: 'com.apple.Safari', name: 'Safari');

const americanMac = SystemIdentity(
  timeZone: 'America/Los_Angeles',
  languages: ['en-US'],
  region: 'en-US',
  browsers: [chrome, safari],
  browserId: 'com.google.Chrome',
);

/// Holds the settings a test changes, and notes each change it is asked for.
class FakeIdentityHost implements SystemIdentityHost {
  FakeIdentityHost([this.identity = americanMac]);

  SystemIdentity identity;
  SystemChange answer = SystemChange.done;
  Exception? failure;
  var reads = 0;
  final changes = <String>[];

  @override
  Future<SystemIdentity> read() async {
    reads++;
    return identity;
  }

  @override
  Future<SystemChange> setTimeZone(String zone, {required String prompt}) =>
      _change('time zone $zone', timeZone: zone);

  @override
  Future<SystemChange> setLanguage(String tag) =>
      _change('language $tag', language: tag);

  @override
  Future<SystemChange> setBrowser(Browser browser) =>
      _change('browser ${browser.name}', browser: browser);

  Future<SystemChange> _change(
    String note, {
    String? timeZone,
    String? language,
    Browser? browser,
  }) async {
    changes.add(note);
    if (failure case final failure?) throw failure;
    if (answer == SystemChange.done) {
      identity = SystemIdentity(
        timeZone: timeZone ?? identity.timeZone,
        automaticTimeZone: identity.automaticTimeZone,
        languages: language == null ? identity.languages : [language],
        region: language ?? identity.region,
        browsers: identity.browsers,
        browserId: browser?.id ?? identity.browserId,
        salesCountry: identity.salesCountry,
      );
    }
    return answer;
  }
}
