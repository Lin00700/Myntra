import 'package:fl_clash/common/fingerprint_marks.dart';
import 'package:fl_clash/common/fingerprint_report.dart';
import 'package:fl_clash/common/icu.dart';
import 'package:fl_clash/common/string.dart';
import 'package:fl_clash/common/system_identity.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/panel/attacks_regions.dart';

const _hiddenAddress = '*****';

String countryNameOf(AppLocalizations l, String code) =>
    attackRegionName(code, l.localeName) ?? code;

String languageNameOf(AppLocalizations l, Icu? icu, String tag) =>
    icu?.displayNameOf(tag, inLanguage: l.localeName) ?? tag;

String cityNameOf(AppLocalizations l, Icu? icu, String zone) =>
    icu?.cityOf(zone, inLanguage: l.localeName) ??
    zone.split('/').last.replaceAll('_', ' ');

/// What a tile has room for: a country, shown as its flag, or a few words.
typedef FingerprintFace = ({String? country, String? text});

extension FingerprintPersonaLabel on FingerprintPersona {
  String label(AppLocalizations l) => switch (this) {
    FingerprintPersona.usEast => l.fingerprintPersonaUsEast,
    FingerprintPersona.usWest => l.fingerprintPersonaUsWest,
    FingerprintPersona.usDesigner => l.fingerprintPersonaUsDesigner,
    FingerprintPersona.tokyo => l.fingerprintPersonaTokyo,
    FingerprintPersona.seoul => l.fingerprintPersonaSeoul,
    FingerprintPersona.singapore => l.fingerprintPersonaSingapore,
    FingerprintPersona.beijing => l.fingerprintPersonaBeijing,
  };

  String get portrait => 'assets/images/personas/$name.webp';
}

/// Whether a node's name says it leaves from [code]; nothing else does.
bool namesCountry(String name, String code) {
  final lower = name.toLowerCase();
  return name.contains(code.countryFlagEmoji) ||
      AppLocalizations.supportedLocales.any(
        (locale) => switch (attackRegionName(code, locale.languageCode)) {
          final country? => lower.contains(country.toLowerCase()),
          null => false,
        },
      );
}

extension FingerprintGroupLabel on FingerprintGroup {
  String label(AppLocalizations l) => switch (this) {
    FingerprintGroup.exit => l.fingerprintGroupExit,
    FingerprintGroup.exposure => l.fingerprintGroupExposure,
    FingerprintGroup.system => l.fingerprintGroupSystem,
    FingerprintGroup.browser => l.fingerprintGroupBrowser,
  };
}

extension FingerprintCheckLabel on FingerprintCheck {
  String label(AppLocalizations l) => switch (this) {
    FingerprintCheck.exitAddress ||
    FingerprintCheck.browserAddress => l.fingerprintAddress,
    FingerprintCheck.exitCountry => l.fingerprintCountry,
    FingerprintCheck.exitOperator => l.fingerprintOperator,
    FingerprintCheck.exitType => l.fingerprintIpType,
    FingerprintCheck.exitReputation => l.fingerprintReputation,
    FingerprintCheck.directV4 => l.fingerprintDirectV4,
    FingerprintCheck.directV6 => l.fingerprintDirectV6,
    FingerprintCheck.resolver ||
    FingerprintCheck.browserResolver => l.fingerprintResolver,
    FingerprintCheck.timeZone ||
    FingerprintCheck.browserTimeZone => l.fingerprintTimeZone,
    FingerprintCheck.language || FingerprintCheck.browserLanguage => l.language,
    FingerprintCheck.region => l.fingerprintRegion,
    FingerprintCheck.browser => l.fingerprintDefaultBrowser,
    FingerprintCheck.systemVersion => l.fingerprintSystemVersion,
    FingerprintCheck.salesCountry => l.fingerprintSalesCountry,
    FingerprintCheck.webRtc => l.fingerprintWebRtc,
    FingerprintCheck.userAgent => l.fingerprintUserAgent,
    FingerprintCheck.automation => l.fingerprintAutomation,
    FingerprintCheck.gpu => l.fingerprintGpu,
    FingerprintCheck.screen => l.fingerprintScreen,
    FingerprintCheck.hardware => l.fingerprintHardware,
    FingerprintCheck.canvas => l.fingerprintCanvas,
    FingerprintCheck.audio => l.fingerprintAudio,
    FingerprintCheck.fonts => l.fingerprintFonts,
  };

  Glyph get glyph => switch (this) {
    FingerprintCheck.exitAddress ||
    FingerprintCheck.exitCountry => AppGlyphs.locate,
    FingerprintCheck.exitOperator => AppGlyphs.nodeGroup,
    FingerprintCheck.exitType => AppGlyphs.layers,
    FingerprintCheck.exitReputation => AppGlyphs.verified,
    FingerprintCheck.directV4 => AppGlyphs.bolt,
    FingerprintCheck.directV6 => AppGlyphs.split,
    FingerprintCheck.resolver ||
    FingerprintCheck.browserResolver => AppGlyphs.dns,
    FingerprintCheck.timeZone ||
    FingerprintCheck.browserTimeZone => AppGlyphs.clock,
    FingerprintCheck.language ||
    FingerprintCheck.browserLanguage => AppGlyphs.language,
    FingerprintCheck.region => AppGlyphs.locate,
    FingerprintCheck.browser || FingerprintCheck.userAgent => AppGlyphs.target,
    FingerprintCheck.systemVersion => AppGlyphs.settings,
    FingerprintCheck.salesCountry => AppGlyphs.devices,
    FingerprintCheck.browserAddress => AppGlyphs.eye,
    FingerprintCheck.webRtc => AppGlyphs.camera,
    FingerprintCheck.automation => AppGlyphs.wrench,
    FingerprintCheck.gpu => AppGlyphs.memory,
    FingerprintCheck.screen => AppGlyphs.devices,
    FingerprintCheck.hardware => AppGlyphs.cpu,
    FingerprintCheck.canvas => AppGlyphs.paintbrush,
    FingerprintCheck.audio => AppGlyphs.status,
    FingerprintCheck.fonts => AppGlyphs.font,
  };

  bool get _showsAddress => switch (this) {
    FingerprintCheck.exitAddress ||
    FingerprintCheck.directV4 ||
    FingerprintCheck.directV6 ||
    FingerprintCheck.resolver ||
    FingerprintCheck.browserAddress ||
    FingerprintCheck.webRtc ||
    FingerprintCheck.browserResolver => true,
    _ => false,
  };
}

/// Writes out the items of a report in the app's language.
class FingerprintWording {
  const FingerprintWording(
    this.l, {
    required this.hideAddresses,
    this.icu,
    this.expectation,
    this.exitCountry,
  });

  static const _hashLength = 8;

  final AppLocalizations l;
  final bool hideAddresses;
  final Icu? icu;
  final FingerprintExpectation? expectation;
  final String? exitCountry;

  /// The whole of it.
  String valueOf(FingerprintItem item) {
    final FingerprintItem(:check, :verdict, :value) = item;
    if (value == null) return _absent(check, verdict);
    if (hideAddresses && check._showsAddress) return _hiddenAddress;
    return switch (check) {
      FingerprintCheck.exitCountry => switch (value.split(' · ')) {
        [final country, final zone] =>
          '${countryNameOf(l, country)} · ${cityNameOf(l, icu, zone)}',
        _ => countryNameOf(l, value),
      },
      FingerprintCheck.exitType => _ipType(value),
      FingerprintCheck.timeZone || FingerprintCheck.browserTimeZone =>
        '${cityNameOf(l, icu, value)} ($value)',
      FingerprintCheck.language ||
      FingerprintCheck.browserLanguage ||
      FingerprintCheck.region =>
        value.split(', ').map((tag) => languageNameOf(l, icu, tag)).join(', '),
      FingerprintCheck.salesCountry => countryNameOf(l, value),
      _ => value,
    };
  }

  FingerprintFace faceOf(FingerprintItem item) {
    final FingerprintItem(:check, :fit, :value) = item;
    if (value == null) return (country: null, text: valueOf(item));
    final good = fit == CheckVerdict.good;
    return switch (check) {
      FingerprintCheck.exitCountry => switch (value.split(' · ')) {
        // The right country, at another of its clocks.
        [final country, final zone]
            when fit == CheckVerdict.notice &&
                country == expectation?.countryCode =>
          (country: null, text: cityNameOf(l, icu, zone)),
        final parts => _country(parts.first),
      },
      FingerprintCheck.timeZone || FingerprintCheck.browserTimeZone => (
        country: null,
        text: cityNameOf(l, icu, value),
      ),
      FingerprintCheck.language ||
      FingerprintCheck.browserLanguage => _language(
        value.split(',').first,
        against: fit == CheckVerdict.notice ? expectation?.language : null,
      ),
      FingerprintCheck.region => switch (splitLanguageTag(value).region) {
        final region? => _country(region),
        null => (country: null, text: valueOf(item)),
      },
      FingerprintCheck.resolver ||
      FingerprintCheck.browserResolver => switch (value.split(' · ')) {
        [_, final country] => _country(country),
        _ => (country: null, text: valueOf(item)),
      },
      FingerprintCheck.browserAddress when good && exitCountry != null =>
        _country(exitCountry!),
      FingerprintCheck.directV4 || FingerprintCheck.directV6 when good => (
        country: null,
        text: l.fingerprintNotExposed,
      ),
      FingerprintCheck.salesCountry => (
        country: value,
        text: item.marks.isEmpty ? null : l.fingerprintChineseModel,
      ),
      FingerprintCheck.userAgent => (
        country: null,
        text: value.split(' · ').first,
      ),
      FingerprintCheck.gpu => (country: null, text: describeGpu(value)),
      FingerprintCheck.screen => (country: null, text: value.split(' ').first),
      FingerprintCheck.canvas || FingerprintCheck.audio => (
        country: null,
        text: value.length > _hashLength
            ? value.substring(0, _hashLength)
            : value,
      ),
      _ => (country: null, text: valueOf(item)),
    };
  }

  /// What would fit the exit, for an item that does not.
  FingerprintFace? targetOf(FingerprintItem item) {
    if (item.fit != CheckVerdict.notice) return null;
    final zone = expectation?.suggestedTimeZone;
    final city = zone == null
        ? null
        : (country: null, text: cityNameOf(l, icu, zone));
    return switch (item.check) {
      FingerprintCheck.exitCountry =>
        faceOf(item).country == null
            ? city
            : _country(expectation!.countryCode),
      FingerprintCheck.timeZone || FingerprintCheck.browserTimeZone => city,
      FingerprintCheck.language ||
      FingerprintCheck.browserLanguage => switch (expectation?.language) {
        final tag? => _language(tag, against: item.value?.split(',').first),
        null => null,
      },
      FingerprintCheck.region => switch (expectation?.countryCode) {
        final code? => _country(code),
        null => null,
      },
      _ => null,
    };
  }

  FingerprintFace _country(String code) => (country: code, text: null);

  /// Next to what it should be, only the part that differs has room.
  FingerprintFace _language(String tag, {String? against}) {
    final (:language, script: _, :region) = splitLanguageTag(tag);
    final other = against == null ? null : splitLanguageTag(against).region;
    final byFlag = region != null && other != null && region != other;
    return (
      country: against == null || byFlag ? region : null,
      text: byFlag ? null : languageNameOf(l, icu, language),
    );
  }

  String _absent(FingerprintCheck check, CheckVerdict verdict) =>
      switch (check) {
        FingerprintCheck.exitReputation => switch (verdict) {
          CheckVerdict.good => l.fingerprintReputationClean,
          CheckVerdict.notice => l.fingerprintReputationProxy,
          CheckVerdict.risk => l.fingerprintReputationAbuse,
          CheckVerdict.neutral => l.fingerprintUnknown,
        },
        FingerprintCheck.directV4 ||
        FingerprintCheck.directV6 ||
        FingerprintCheck.webRtc when verdict == CheckVerdict.good =>
          l.fingerprintNotExposed,
        FingerprintCheck.automation =>
          verdict == CheckVerdict.risk
              ? l.fingerprintFound
              : l.fingerprintNotFound,
        _ => l.fingerprintUnknown,
      };

  String _ipType(String name) => switch (IpType.values.byName(name)) {
    IpType.residential => l.ipTypeResidential,
    IpType.mobile => l.ipTypeMobile,
    IpType.business => l.ipTypeBusiness,
    IpType.hosting => l.ipTypeHosting,
  };

  /// Why an item is marked; null for one that is fine.
  String? tipOf(FingerprintItem item) {
    final tips = [
      ?_misfitTip(item),
      for (final mark in item.marks)
        switch (mark) {
          FingerprintMark.china => switch (item.check) {
            FingerprintCheck.salesCountry => l.fingerprintChineseModelTip,
            FingerprintCheck.browser ||
            FingerprintCheck.userAgent => l.fingerprintChineseBrowserTip,
            FingerprintCheck.language => l.fingerprintChineseLanguageTip,
            _ => l.fingerprintChinaTip,
          },
          FingerprintMark.outdated => l.fingerprintOutdatedTip,
          FingerprintMark.altered => l.fingerprintAlteredTip,
        },
      if (item.check == FingerprintCheck.browserLanguage &&
          item.verdict == CheckVerdict.notice)
        l.fingerprintBrowserLanguageTip,
    ];
    return tips.isEmpty ? null : tips.join('\n');
  }

  String? _misfitTip(FingerprintItem item) {
    if (item.fit != CheckVerdict.notice && item.fit != CheckVerdict.risk) {
      return null;
    }
    return switch (item.check) {
      FingerprintCheck.timeZone || FingerprintCheck.browserTimeZone =>
        switch (expectation?.suggestedTimeZone) {
          final zone? => l.fingerprintTimeZoneTip(cityNameOf(l, icu, zone)),
          null => null,
        },
      FingerprintCheck.language ||
      FingerprintCheck.browserLanguage => switch (expectation?.language) {
        final tag? => l.fingerprintLanguageTip(languageNameOf(l, icu, tag)),
        null => null,
      },
      FingerprintCheck.region => l.fingerprintRegionTip,
      FingerprintCheck.exitCountry => l.fingerprintExitTip,
      FingerprintCheck.exitType => l.fingerprintHostingTip,
      FingerprintCheck.exitReputation => l.fingerprintReputationTip,
      FingerprintCheck.directV4 ||
      FingerprintCheck.directV6 => l.fingerprintDirectTip,
      FingerprintCheck.resolver ||
      FingerprintCheck.browserResolver => l.fingerprintResolverTip,
      FingerprintCheck.browserAddress => l.fingerprintBrowserAddressTip,
      FingerprintCheck.webRtc => l.fingerprintWebRtcTip,
      FingerprintCheck.userAgent => l.fingerprintUserAgentTip,
      FingerprintCheck.automation => l.fingerprintAutomationTip,
      FingerprintCheck.gpu => l.fingerprintGpuTip,
      _ => null,
    };
  }
}
