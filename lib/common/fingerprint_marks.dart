import 'package:fl_clash/common/system_identity.dart';

/// What is odd about a value whatever it is held against.
enum FingerprintMark {
  /// Points to mainland China.
  china,
  outdated,

  /// Not what an untouched browser on a real computer answers.
  altered,
}

const _chineseZones = {
  'Asia/Shanghai',
  'Asia/Chongqing',
  'Asia/Chungking',
  'Asia/Harbin',
  'Asia/Kashgar',
  'Asia/Urumqi',
  'PRC',
};

final _chineseOperator = RegExp(
  r'\bchina|chinanet|cernet|alibaba|aliyun|tencent|huawei|baidu|bytedance|'
  'byteplus|ucloud|kingsoft',
  caseSensitive: false,
);

/// The program names Windows makes up can hold any digits, so a number alone
/// counts in a name only.
final _chineseBrowserId = RegExp(
  '^360|qihoo|qihu|qqbrowser|tencent|sogou|quark|baidu|ucbrowser|ucweb|'
  'liebao|maxthon|lenovo|slbrowser|huawei|doubao|centbrowser|twinkstar|xiaomi',
  caseSensitive: false,
);
final _chineseBrowserName = RegExp(
  '360|2345|^115|qq ?browser|sogou|quark|baidu|uc ?browser|liebao|maxthon|'
  'lenovo|huawei|doubao|cent ?browser|twinkstar|xiaomi|浏览器|瀏覽器|夸克|'
  '豆包|百度|搜狗|猎豹|傲游|联想|华为|小米|世界之窗',
  caseSensitive: false,
);
final _chineseAgent = RegExp(
  'QQBrowser|MetaSr|360SE|360EE|QIHU|LBBROWSER|2345Explorer|Maxthon|'
  'UBrowser|UCBrowser|BIDUBrowser|Baidu|TheWorld|Quark|SLBrowser|'
  'HuaweiBrowser|MiuiBrowser|115Browser|MicroMessenger|Doubao',
  caseSensitive: false,
);

bool isChineseTimeZone(String? zone) => _chineseZones.contains(zone);

/// Singapore and Malaysia write the simplified script as well.
bool isChineseLocale(String? tag) {
  if (tag == null) return false;
  final (:language, :script, :region) = splitLanguageTag(tag);
  if (region == 'CN') return true;
  if (language != 'zh' || region == 'SG' || region == 'MY') return false;
  return script == 'Hans' || (script == null && region == null);
}

bool isChineseOperator(String? name) =>
    name != null && _chineseOperator.hasMatch(name);

bool isChineseBrowser(Browser? browser) =>
    browser != null &&
    (_chineseBrowserId.hasMatch(browser.id) ||
        _chineseBrowserName.hasMatch(browser.name));

bool isChineseUserAgent(String? userAgent) =>
    userAgent != null && _chineseAgent.hasMatch(userAgent);

/// Apple names a version after the year ahead, each September. The first was
/// 26, straight after macOS 15 and Safari 18.
int _appleRelease(int version, {required int before26}) =>
    version >= 26 ? version : version + 25 - before26;

int _newestAppleRelease(DateTime now) =>
    now.year - 2000 + (now.month >= 10 ? 1 : 0);

/// Whether the maker has stopped fixing it: Apple looks after three releases,
/// and 24H2 is the oldest Windows any edition still gets fixes for.
bool isOutdatedSystem(String version, DateTime now) {
  int? find(String pattern) =>
      int.tryParse(RegExp(pattern).firstMatch(version)?[1] ?? '');
  if (find(r'^Version (\d+)') case final major?) {
    return _newestAppleRelease(now) - _appleRelease(major, before26: 15) > 2;
  }
  final build = find(r'^"Windows.*Build (\d+)');
  return build != null && build < 26100;
}

typedef _Releases = ({RegExp version, int anchor, DateTime at, int maxDays});

/// Both moved from a release every four weeks to one every two in September
/// 2026. Firefox keeps a long-lived release for a year.
final _releases = <_Releases>[
  (
    version: RegExp(r'Firefox/(\d+)'),
    anchor: 155,
    at: DateTime.utc(2026, 9),
    maxDays: 365,
  ),
  (
    version: RegExp(r'Chrome/(\d+)'),
    anchor: 153,
    at: DateTime.utc(2026, 9, 8),
    maxDays: 182,
  ),
];

/// Reckons the age of a browser from its number, without asking anyone.
bool isOutdatedBrowser(String? userAgent, DateTime now) {
  if (userAgent == null) return false;
  for (final (:version, :anchor, :at, :maxDays) in _releases) {
    final found = version.firstMatch(userAgent)?[1];
    if (found == null) continue;
    final since = int.parse(found) - anchor;
    final released = at.add(Duration(days: since * (since < 0 ? 28 : 14)));
    return now.difference(released).inDays > maxDays;
  }
  final safari = RegExp(
    r'Version/(\d+)[\d.]* Safari/',
  ).firstMatch(userAgent)?[1];
  return safari != null &&
      _newestAppleRelease(now) -
              _appleRelease(int.parse(safari), before26: 18) >
          1;
}
