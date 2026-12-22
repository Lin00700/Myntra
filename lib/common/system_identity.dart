import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:fl_clash/common/concord_home.dart';
import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/icu.dart';
import 'package:fl_clash/common/system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// [id] is what the system names it by: a bundle identifier on macOS, the
/// program identifier its links open through on Windows.
typedef Browser = ({String id, String name});

enum SystemChange {
  done,

  /// The person turned down the system's own prompt.
  declined,

  /// Windows lets no program pick the browser, so its settings page is open.
  handedOver,
}

/// What this machine tells every program that asks.
@immutable
class SystemIdentity {
  const SystemIdentity({
    this.timeZone,
    this.automaticTimeZone = false,
    this.languages = const [],
    this.region,
    this.browsers = const [],
    this.browserId,
    this.salesCountry,
  });

  final String? timeZone;
  final bool automaticTimeZone;

  /// Language tags, the preferred one first.
  final List<String> languages;

  /// The locale that formats dates and numbers.
  final String? region;
  final List<Browser> browsers;
  final String? browserId;

  /// The country this computer, or its Windows, was made to be sold in. No
  /// site can read it; every program installed here can.
  final String? salesCountry;

  Browser? get browser =>
      browsers.where((browser) => browser.id == browserId).firstOrNull;
}

abstract interface class SystemIdentityHost {
  Future<SystemIdentity> read();

  /// [prompt] explains the administrator's password dialog macOS shows.
  Future<SystemChange> setTimeZone(String zone, {required String prompt});

  Future<SystemChange> setLanguage(String tag);

  Future<SystemChange> setBrowser(Browser browser);
}

SystemIdentityHost? systemIdentityHostOf({
  required bool isMacOS,
  required bool isWindows,
}) => isMacOS
    ? MacOSIdentityHost()
    : isWindows
    ? WindowsIdentityHost()
    : null;

/// `zh-Hant-TW` as (`zh`, `Hant`, `TW`); a missing part is null.
({String language, String? script, String? region}) splitLanguageTag(
  String tag,
) {
  final parts = tag.split(RegExp('[-_@]'));
  String? partOf(RegExp pattern) =>
      parts.skip(1).where(pattern.hasMatch).firstOrNull;
  return (
    language: parts.first.toLowerCase(),
    script: partOf(RegExp(r'^[A-Za-z]{4}$')),
    region: partOf(RegExp(r'^([A-Za-z]{2}|\d{3})$'))?.toUpperCase(),
  );
}

class MacOSIdentityHost implements SystemIdentityHost {
  MacOSIdentityHost({
    this.run = Process.run,
    this.localTime = _localTime,
    this.runAsAdministrator,
  });

  final ProcessRunner run;
  final String localTime;
  final Future<bool> Function(String shell, String prompt)? runAsAdministrator;

  @visibleForTesting
  static const channel = MethodChannel('$packageName/default_browser');

  static const _localTime = '/etc/localtime';
  static const _zoneFiles = '/var/db/timezone/zoneinfo';
  static const _automaticTimeZone =
      '/Library/Preferences/com.apple.timezone.auto';

  @override
  Future<SystemIdentity> read() async {
    final (zone, automatic, languages, region, browsers, sold) = await (
      _timeZone(),
      _defaults([_automaticTimeZone, 'Active']),
      _defaults(['-g', 'AppleLanguages']),
      _defaults(['-g', 'AppleLocale']),
      _browsers(),
      _salesCountry(),
    ).wait;
    return SystemIdentity(
      timeZone: zone,
      automaticTimeZone: automatic == '1',
      languages: parseLanguages(languages ?? ''),
      region: region?.split('@').first.replaceAll('_', '-'),
      browsers: browsers.all,
      browserId: browsers.current,
      salesCountry: sold,
    );
  }

  Future<String?> _salesCountry() async {
    final result = await run('/usr/sbin/ioreg', [
      '-rd1',
      '-c',
      'IOPlatformExpertDevice',
    ]);
    return result.exitCode == 0
        ? parseSalesCountry(result.stdout.toString())
        : null;
  }

  static const _salesCodes = {
    'AM': 'US',
    'B': 'GB',
    'CH': 'CN',
    'D': 'DE',
    'FN': 'FR',
    'HN': 'IN',
    'J': 'JP',
    'KH': 'KR',
    'LL': 'US',
    'T': 'IT',
    'TA': 'TW',
    'X': 'AU',
    'Y': 'ES',
    'ZP': 'HK',
  };

  /// `KH/A`, which ends the model number of a Mac made for Korea, comes as
  /// text or as the hex of its bytes. Intel Macs do not tell.
  @visibleForTesting
  static String? parseSalesCountry(String output) {
    final found = RegExp(
      '"region-info" = <(?:"([^"]*)"|([0-9a-f]*))>',
    ).firstMatch(output);
    final hex = found?[2] ?? '';
    final code =
        found?[1] ??
        String.fromCharCodes([
          for (var i = 0; i + 1 < hex.length; i += 2)
            int.parse(hex.substring(i, i + 2), radix: 16),
        ]);
    return _salesCodes[code.split('/').first];
  }

  /// Reads the property list `defaults` prints, one quoted tag a line.
  @visibleForTesting
  static List<String> parseLanguages(String output) => [
    for (final match in RegExp('[A-Za-z][A-Za-z0-9-]+').allMatches(output))
      match[0]!,
  ];

  Future<String?> _timeZone() async {
    try {
      final target = await Link(localTime).target();
      final at = target.lastIndexOf('zoneinfo/');
      return at < 0 ? null : target.substring(at + 'zoneinfo/'.length);
    } on FileSystemException {
      return null;
    }
  }

  Future<String?> _defaults(List<String> key) async {
    final result = await run('/usr/bin/defaults', ['read', ...key]);
    return result.exitCode == 0 ? result.stdout.toString().trim() : null;
  }

  Future<({List<Browser> all, String? current})> _browsers() async {
    final Map<String, Object?>? answer;
    try {
      answer = await channel.invokeMapMethod<String, Object?>('read');
    } on MissingPluginException {
      return (all: const <Browser>[], current: null);
    }
    return (
      all: [
        for (final entry in (answer?['browsers'] as List? ?? const []))
          if (entry case {'id': final String id, 'name': final String name})
            (id: id, name: name),
      ],
      current: answer?['current'] as String?,
    );
  }

  @override
  Future<SystemChange> setTimeZone(
    String zone, {
    required String prompt,
  }) async {
    final elevate = runAsAdministrator ?? system.runShellAsMacOSAdministrator;
    final before = await _timeZone();
    if (!await elevate(timeZoneShell(zone), prompt)) {
      return SystemChange.declined;
    }
    // The system may keep the zone under an older name of the same place.
    final after = await _timeZone();
    if (after != zone && after == before) {
      throw ProcessException('systemsetup', [zone], 'time zone unchanged');
    }
    return SystemChange.done;
  }

  /// The location service would soon undo a zone picked by hand, so it goes
  /// off. `systemsetup` answers 0 for a zone it refuses, as it does for one of
  /// the two names India and Vietnam go by; the link is what it would write.
  @visibleForTesting
  static String timeZoneShell(String zone) {
    if (!RegExp(r'^[A-Za-z0-9_+-]+(/[A-Za-z0-9_+-]+)*$').hasMatch(zone)) {
      throw ArgumentError.value(zone, 'zone');
    }
    final file = '$_zoneFiles/$zone';
    return '/usr/bin/defaults write $_automaticTimeZone Active -bool false; '
        '/usr/sbin/systemsetup -settimezone $zone; '
        '${linkShell(file, _localTime)}';
  }

  @visibleForTesting
  static String linkShell(String file, String localTime) =>
      '[ ! -f $file ] || [ $file -ef $localTime ] || '
      '/bin/ln -sfn $file $localTime';

  @override
  Future<SystemChange> setLanguage(String tag) async {
    final wanted = splitLanguageTag(tag);
    final current = parseLanguages(
      await _defaults(['-g', 'AppleLanguages']) ?? '',
    );
    await _write([
      'AppleLanguages',
      '-array',
      ...reorderLanguages(current, tag),
    ]);
    await _write([
      'AppleLocale',
      [
        wanted.language,
        if (wanted.script case final script?) '-$script',
        if (wanted.region case final region?) '_$region',
      ].join(),
    ]);
    return SystemChange.done;
  }

  /// [tag] first, then the languages already there, moved to its region as
  /// macOS moves them when the region changes.
  @visibleForTesting
  static List<String> reorderLanguages(List<String> current, String tag) {
    final wanted = splitLanguageTag(tag);
    final seen = {(wanted.language, wanted.script)};
    return [
      tag,
      for (final other in current)
        if (splitLanguageTag(other) case final parts
            when seen.add((parts.language, parts.script)))
          [
            parts.language,
            ?parts.script,
            ?wanted.region ?? parts.region,
          ].join('-'),
    ];
  }

  Future<void> _write(List<String> arguments) async {
    final result = await run('/usr/bin/defaults', [
      'write',
      '-g',
      ...arguments,
    ]);
    if (result.exitCode != 0) {
      throw ProcessException(
        'defaults',
        arguments,
        result.stderr.toString().trim(),
        result.exitCode,
      );
    }
  }

  @override
  Future<SystemChange> setBrowser(Browser browser) async {
    final changed = await channel.invokeMethod<bool>('set', browser.id);
    return changed == true ? SystemChange.done : SystemChange.declined;
  }
}

class WindowsIdentityHost implements SystemIdentityHost {
  WindowsIdentityHost({
    this.run = _runPowerShell,
    this.runTool = Process.run,
    String? Function()? readBrowserId,
    this.ianaZoneOf,
    this.windowsZoneOf,
    this.openSettings = launchUrl,
  }) : readBrowserId = readBrowserId ?? _associatedProgram;

  final Future<ProcessResult> Function(
    String script,
    Map<String, String> environment,
  )
  run;
  final ProcessRunner runTool;
  final String? Function() readBrowserId;
  final String? Function(String windowsZone)? ianaZoneOf;
  final String? Function(String zone)? windowsZoneOf;
  final Future<bool> Function(Uri uri) openSettings;

  /// Windows 11 opens on the browser this names; Windows 10 ignores it and
  /// opens its list of defaults.
  final _settingsQueries = <String, (String, String)>{};

  static const _readScript = r'''
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$browsers = @(foreach ($root in 'HKCU', 'HKLM') {
  foreach ($key in Get-ChildItem "${root}:\Software\Clients\StartMenuInternet" -ErrorAction SilentlyContinue) {
    $capabilities = $key.OpenSubKey('Capabilities')
    if (!$capabilities) { continue }
    $urls = $capabilities.OpenSubKey('URLAssociations')
    if (!$urls -or !$urls.GetValue('https')) { continue }
    $name = [string]$key.GetValue('')
    if (!$name) { $name = $key.PSChildName }
    [pscustomobject]@{
      id = [string]$urls.GetValue('https')
      name = $name
      key = $key.PSChildName
      machine = $root -eq 'HKLM'
    }
  }
})
$auto = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\tzautoupdate' -ErrorAction SilentlyContinue
[pscustomobject]@{
  timeZone = [System.TimeZoneInfo]::Local.Id
  automatic = $auto.Start -eq 3
  languages = @(Get-WinUserLanguageList | ForEach-Object { $_.LanguageTag })
  region = (Get-ItemProperty 'HKCU:\Control Panel\International').LocaleName
  edition = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').EditionID
  browsers = $browsers
} | ConvertTo-Json -Depth 4 -Compress
''';

  /// The languages kept are the objects read, with their input methods.
  static const _languageScript = r'''
$ErrorActionPreference = 'Stop'
$current = Get-WinUserLanguageList
$list = New-WinUserLanguageList $env:MYNTRA_LANGUAGE
$tag = $list[0].LanguageTag
$kept = $current | Where-Object { $_.LanguageTag -eq $tag } | Select-Object -First 1
if ($kept) { $list[0] = $kept }
foreach ($language in $current) {
  if ($language.LanguageTag -ne $tag) { $list.Add($language) }
}
Set-WinUserLanguageList $list -Force
Set-Culture $env:MYNTRA_LANGUAGE
''';

  static Future<ProcessResult> _runPowerShell(
    String script,
    Map<String, String> environment,
  ) {
    final root = Platform.environment['SystemRoot'] ?? r'C:\Windows';
    return Process.run(
      concordPowerShellPath(root),
      ['-NoProfile', '-NonInteractive', '-Command', script],
      // PowerShell 7 hands its own modules on, which 5.1 cannot load.
      environment: {
        'PSModulePath': '$root\\System32\\WindowsPowerShell\\v1.0\\Modules',
        ...environment,
      },
      stdoutEncoding: utf8,
    );
  }

  /// The program https links open with, read past the hashed `UserChoice` keys
  /// that move between Windows releases.
  static String? _associatedProgram() => using((arena) {
    const programId = 20;
    const capacity = 512;
    final query = DynamicLibrary.open('shlwapi.dll')
        .lookupFunction<
          Int32 Function(
            Uint32,
            Uint32,
            Pointer<Utf16>,
            Pointer<Utf16>,
            Pointer<Utf16>,
            Pointer<Uint32>,
          ),
          int Function(
            int,
            int,
            Pointer<Utf16>,
            Pointer<Utf16>,
            Pointer<Utf16>,
            Pointer<Uint32>,
          )
        >('AssocQueryStringW');
    final out = arena<Uint16>(capacity).cast<Utf16>();
    final length = arena<Uint32>()..value = capacity;
    final result = query(
      0,
      programId,
      'https'.toNativeUtf16(allocator: arena),
      nullptr,
      out,
      length,
    );
    return result == 0 ? out.toDartString() : null;
  });

  @override
  Future<SystemIdentity> read() async {
    final result = await run(_readScript, const {});
    if (result.exitCode != 0) {
      throw ProcessException(
        'powershell',
        const [],
        result.stderr.toString().trim(),
        result.exitCode,
      );
    }
    final json = jsonDecode(result.stdout.toString()) as Map<String, dynamic>;
    final browsers = <Browser>[];
    _settingsQueries.clear();
    for (final entry in json['browsers'] as List? ?? const []) {
      if (entry case {
        'id': final String id,
        'name': final String name,
        'key': final String key,
        'machine': final bool machine,
      } when !_settingsQueries.containsKey(id)) {
        browsers.add((id: id, name: name));
        _settingsQueries[id] = (
          machine ? 'registeredAppMachine' : 'registeredAppUser',
          key,
        );
      }
    }
    final zone = json['timeZone'] as String?;
    return SystemIdentity(
      timeZone: zone == null
          ? null
          : (ianaZoneOf ?? Icu.instance?.timeZoneOfWindows)?.call(zone),
      automaticTimeZone: json['automatic'] == true,
      languages: [
        for (final tag in json['languages'] as List? ?? const [])
          if (tag is String) tag,
      ],
      region: json['region'] as String?,
      browsers: browsers,
      browserId: readBrowserId(),
      salesCountry: switch (json['edition']) {
        'CoreCountrySpecific' => 'CN',
        _ => null,
      },
    );
  }

  @override
  Future<SystemChange> setTimeZone(
    String zone, {
    required String prompt,
  }) async {
    final windowsZone = (windowsZoneOf ?? Icu.instance?.windowsTimeZoneOf)
        ?.call(zone);
    if (windowsZone == null) {
      throw ProcessException('tzutil', [zone], 'unknown time zone');
    }
    final result = await runTool('tzutil', ['/s', windowsZone]);
    if (result.exitCode != 0) {
      throw ProcessException(
        'tzutil',
        [windowsZone],
        result.stderr.toString().trim(),
        result.exitCode,
      );
    }
    return SystemChange.done;
  }

  @override
  Future<SystemChange> setLanguage(String tag) async {
    final parts = splitLanguageTag(tag);
    final result = await run(_languageScript, {
      'MYNTRA_LANGUAGE': [parts.language, ?parts.region].join('-'),
    });
    if (result.exitCode != 0) {
      throw ProcessException(
        'Set-WinUserLanguageList',
        [tag],
        result.stderr.toString().trim(),
        result.exitCode,
      );
    }
    return SystemChange.done;
  }

  @override
  Future<SystemChange> setBrowser(Browser browser) async {
    await openSettings(
      Uri.parse(switch (_settingsQueries[browser.id]) {
        null => 'ms-settings:defaultapps',
        (final name, final value) =>
          'ms-settings:defaultapps?$name=${Uri.encodeComponent(value)}',
      }),
    );
    return SystemChange.handedOver;
  }
}
