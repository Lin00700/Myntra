import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/fingerprint_report.dart';
import 'package:fl_clash/common/system_identity.dart';
import 'package:fl_clash/features/form/selection_sheet.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/views/profiles/panel/settings_time_zones.dart';
import 'package:flutter/widgets.dart';

import 'labels.dart';
import 'tiles.dart';

const _languages = [
  'en-US',
  'en-GB',
  'en-CA',
  'en-AU',
  'en-SG',
  'zh-Hans-CN',
  'zh-Hant-TW',
  'zh-Hant-HK',
  'ja-JP',
  'ko-KR',
  'de-DE',
  'fr-FR',
  'fr-CA',
  'es-ES',
  'es-MX',
  'pt-BR',
  'pt-PT',
  'it-IT',
  'nl-NL',
  'sv-SE',
  'da-DK',
  'nb-NO',
  'fi-FI',
  'pl-PL',
  'cs-CZ',
  'uk-UA',
  'ru-RU',
  'tr-TR',
  'ar-SA',
  'he-IL',
  'hi-IN',
  'id-ID',
  'ms-MY',
  'th-TH',
  'vi-VN',
];

Future<String?> pickTimeZone(
  BuildContext context, {
  required String? current,
  required FingerprintExpectation? expectation,
  required String Function(String zone) cityOf,
}) {
  final suggested = {?expectation?.timeZone, ...?expectation?.countryTimeZones};
  return _pick(
    context,
    title: context.appLocalizations.fingerprintTimeZone,
    current: current,
    suggested: suggested.toList(),
    others: panelTimeZones,
    labelOf: cityOf,
    detailOf: (zone) => zone,
  );
}

Future<String?> pickLanguage(
  BuildContext context, {
  required String? current,
  required FingerprintExpectation? expectation,
  required String Function(String tag) labelOf,
}) => _pick(
  context,
  title: context.appLocalizations.language,
  current: current,
  suggested: [?expectation?.language],
  others: _languages,
  labelOf: labelOf,
  countryOf: (tag) => splitLanguageTag(tag).region,
);

Future<Browser?> pickBrowser(BuildContext context, SystemIdentity identity) =>
    _pick(
      context,
      title: context.appLocalizations.fingerprintDefaultBrowser,
      current: identity.browser,
      others: identity.browsers,
      labelOf: (browser) => browser.name,
    );

/// Nodes carry no country but the one in their name, so the ones that say so
/// come first and the choice stays with the person.
Future<String?> pickNode(
  BuildContext context, {
  required String? current,
  required List<String> nodes,
  required String country,
}) => _pick(
  context,
  title: context.appLocalizations.fingerprintPickNode,
  current: current,
  suggested: [
    for (final node in nodes)
      if (namesCountry(node, country)) node,
  ],
  others: nodes,
  labelOf: (node) => node,
);

/// Null when the sheet closes on the value it opened with.
Future<T?> _pick<T extends Object>(
  BuildContext context, {
  required String title,
  required T? current,
  List<T> suggested = const [],
  required List<T> others,
  required String Function(T value) labelOf,
  String Function(T value)? detailOf,
  String? Function(T value)? countryOf,
}) async {
  final l = context.appLocalizations;
  final leading = {?current, ...suggested};
  SelectionSection<T> section(String label, List<T> items) => SelectionSection(
    label: label,
    items: items,
    subtitleBuilder: detailOf == null ? null : (_, value) => detailOf(value),
  );
  final picked = await showNestedSheet<T>(
    context,
    builder: (context) => SelectionSheet<T>(
      title: title,
      sections: [
        // The sheet opens on the value in use, which must not hide the ones
        // that fit.
        if (current != null && !suggested.contains(current))
          section(l.fingerprintCurrent, [current]),
        if (suggested.isNotEmpty) section(l.fingerprintSuggested, suggested),
        section(l.fingerprintOthers, [
          for (final value in others)
            if (!leading.contains(value)) value,
        ]),
      ],
      labelBuilder: labelOf,
      titleBuilder: countryOf == null
          ? null
          : (value, title) => Row(
              spacing: 10,
              children: [
                if (countryOf(value) case final country?)
                  CountryFlag(country, size: 20),
                Flexible(child: title),
              ],
            ),
      selectedOf: (_) => current,
      onSelected: (value) => Navigator.of(context).pop(value),
    ),
  );
  return picked == current ? null : picked;
}
