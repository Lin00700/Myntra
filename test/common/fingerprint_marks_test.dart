import 'package:fl_clash/common/fingerprint_marks.dart';
import 'package:flutter_test/flutter_test.dart';

String _chrome(int version) =>
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
    '(KHTML, like Gecko) Chrome/$version.0.0.0 Safari/537.36';
String _firefox(int version) =>
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:$version.0) '
    'Gecko/20100101 Firefox/$version.0';
String _safari(String version) =>
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 '
    '(KHTML, like Gecko) Version/$version Safari/605.1.15';

void main() {
  final december = DateTime.utc(2026, 12, 22);

  test('mainland China is told from the places next to it', () {
    for (final zone in ['Asia/Shanghai', 'Asia/Urumqi', 'PRC']) {
      expect(isChineseTimeZone(zone), isTrue, reason: zone);
    }
    for (final zone in ['Asia/Hong_Kong', 'Asia/Taipei', 'Asia/Tokyo', null]) {
      expect(isChineseTimeZone(zone), isFalse, reason: zone);
    }
    for (final tag in ['zh', 'zh-CN', 'zh-Hans-US', 'zh_Hans_CN', 'en-CN']) {
      expect(isChineseLocale(tag), isTrue, reason: tag);
    }
    for (final tag in ['zh-TW', 'zh-Hant', 'zh-HK', 'zh-Hans-SG', 'en-US']) {
      expect(isChineseLocale(tag), isFalse, reason: tag);
    }
  });

  test('a Chinese browser is known by its program, its name or its agent', () {
    for (final browser in [
      (id: 'com.360.browser.mac', name: '360极速浏览器'),
      (id: '360ChromeURL', name: 'Browser'),
      (id: 'com.tencent.QQBrowserLite', name: 'QQBrowser'),
      (id: 'com.example.other', name: '夸克'),
      (id: 'SogouExplorerHTTP', name: 'Sogou Explorer'),
    ]) {
      expect(isChineseBrowser(browser), isTrue, reason: browser.id);
    }
    for (final browser in [
      (id: 'FirefoxURL-3602345AF4A39CB', name: 'Mozilla Firefox'),
      (id: 'com.google.Chrome', name: 'Google Chrome'),
      (id: 'com.apple.Safari', name: 'Safari'),
      (id: 'MSEdgeHTM', name: 'Microsoft Edge'),
      null,
    ]) {
      expect(isChineseBrowser(browser), isFalse, reason: browser?.id);
    }
    expect(isChineseUserAgent('${_chrome(120)} QIHU 360SE'), isTrue);
    expect(isChineseUserAgent('${_chrome(120)} SE 2.X MetaSr 1.0'), isTrue);
    expect(isChineseUserAgent(_chrome(159)), isFalse);
  });

  test('an operator from China is known by its name', () {
    for (final name in ['China Telecom', 'CHINANET Backbone', 'Alibaba US']) {
      expect(isChineseOperator(name), isTrue, reason: name);
    }
    for (final name in ['AT&T Enterprises, LLC', 'Indochina Net', null]) {
      expect(isChineseOperator(name), isFalse, reason: name);
    }
  });

  test('a system is old once its maker stops fixing it', () {
    for (final (version, old) in [
      ('Version 27.1 (Build 27B1)', false),
      ('Version 26.5.2 (Build 25F84)', false),
      ('Version 15.7 (Build 24G1)', false),
      ('Version 14.8 (Build 23J1)', true),
      ('Version 10.15.7 (Build 19H1)', true),
      ('"Windows 11 Pro" 10.0 (Build 26200)', false),
      ('"Windows 11 Pro" 10.0 (Build 22631)', true),
      ('"Windows 10 Home" 10.0 (Build 19045)', true),
      ('Linux 6.1', false),
    ]) {
      expect(isOutdatedSystem(version, december), old, reason: version);
    }
    expect(
      isOutdatedSystem('Version 14.8 (Build 23J1)', DateTime.utc(2026, 8)),
      isFalse,
    );
  });

  test('a browser is old half a year on', () {
    for (final (agent, old) in [
      (_chrome(160), false),
      (_chrome(159), false),
      (_chrome(151), false),
      (_chrome(150), true),
      (_chrome(109), true),
      (_firefox(153), false),
      (_firefox(140), true),
      (_safari('26.5'), false),
      (_safari('27.1'), false),
      (_safari('18.6'), true),
      ('curl/8.7', false),
      (null, false),
    ]) {
      expect(isOutdatedBrowser(agent, december), old, reason: agent);
    }
  });
}
