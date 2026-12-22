import 'dart:async';
import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/fingerprint_report.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/common/system_identity.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/fingerprint.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'labels.dart';
import 'pickers.dart';
import 'tiles.dart';

const _sectionGap = 20.0;
const _columnWidth = 760.0;
const _pairWidth = 1120.0;
const _minPairWidth = 860.0;
const _minSummaryWidth = 560.0;
const _eggTaps = 5;
const _eggGap = Duration(seconds: 1);

/// What sites and apps can tell about this computer, held against the country
/// its traffic comes out in, with the settings that can be moved to fit.
class FingerprintView extends ConsumerStatefulWidget {
  const FingerprintView({super.key});

  @override
  ConsumerState<FingerprintView> createState() => _FingerprintViewState();
}

class _FingerprintViewState extends ConsumerState<FingerprintView> {
  late final OutboundIpProbe _probe;
  late final AppLifecycleListener _lifecycle;
  late var _found =
      ref.read(appSettingProvider).fingerprintPersona?.isHidden ?? false;
  var _taps = 0;
  FingerprintPersona? _tapped;
  Timer? _tapGap;

  /// Any portrait gives the hidden persona away once pressed often enough in
  /// a row.
  void _countTap(FingerprintPersona persona) {
    if (_found) return;
    if (persona != _tapped) _taps = 0;
    _tapped = persona;
    _tapGap?.cancel();
    _tapGap = Timer(_eggGap, () => _taps = 0);
    if (++_taps < _eggTaps) return;
    _taps = 0;
    setState(() => _found = true);
    _pickPersona(ref, FingerprintPersona.beijing);
  }

  @override
  void initState() {
    super.initState();
    _probe = ref.read(outboundIpProbeProvider.notifier)..watch(routedOutbound);
    // The person may come back from changing one of these in the system.
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          unawaited(ref.read(systemIdentityStateProvider.notifier).refresh()),
    );
  }

  @override
  void dispose() {
    _tapGap?.cancel();
    _lifecycle.dispose();
    _probe.unwatch(routedOutbound);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: SkyBackdrop()),
        Scaffold(
          backgroundColor: SkyColors.of(context).clear,
          title: context.appLocalizations.fingerprint,
          body: WidthBuilder(
            builder: (context, width) {
              final paired = width >= _minPairWidth;
              final side = math.max(
                20.0,
                (width - (paired ? _pairWidth : _columnWidth)) / 2,
              );
              final machine = [
                const _SystemSection(),
                const _ExposureSection(),
              ];
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  side,
                  context.contentTopPadding,
                  side,
                  24 + context.bottomInset,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _sectionGap,
                  children: [
                    _ExitCard(onPortraitTap: _countTap),
                    _Personas(found: _found, onPortraitTap: _countTap),
                    if (paired)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: _sectionGap,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: _sectionGap,
                              children: machine,
                            ),
                          ),
                          const Expanded(child: _BrowserSection()),
                        ],
                      )
                    else ...[
                      ...machine,
                      const _BrowserSection(),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

FingerprintWording _wordingOf(BuildContext context, WidgetRef ref) =>
    FingerprintWording(
      context.appLocalizations,
      hideAddresses: ref.watch(
        appSettingProvider.select((state) => state.hideIp),
      ),
      icu: ref.watch(icuProvider),
      expectation: ref.watch(fingerprintExpectationProvider),
      exitCountry: ref.watch(
        fingerprintExitProvider.select((exit) => exit?.info.countryCode),
      ),
    );

/// Moves the exit, which only the person can tell which node does.
Future<void> _pickNode(
  BuildContext context,
  WidgetRef ref,
  VoidCallback onNone,
) async {
  final country = ref.read(fingerprintExpectationProvider)?.countryCode;
  final group = ref.read(serverGroupProvider);
  final nodes = [
    for (final proxy
        in ref.read(groupsProvider).getGroup(group)?.all ?? const <Proxy>[])
      if (!builtinOutbounds.contains(proxy.name)) proxy.name,
  ];
  if (nodes.isEmpty || country == null) return onNone();
  final node = await pickNode(
    context,
    current: ref.read(selectedProxyNameProvider(group)),
    nodes: nodes,
    country: country,
  );
  if (node != null && context.mounted) {
    ref.read(proxiesActionProvider.notifier).changeProxyDebounce(group, node);
  }
}

/// Tells the whole of what a tile had no room for.
void _explain(FingerprintWording wording, FingerprintItem item) => unawaited(
  dialogs.showAlert(
    title: item.check.label(wording.l),
    message: TextSpan(
      text: [wording.valueOf(item), ?wording.tipOf(item)].join('\n\n'),
    ),
  ),
);

/// Where the traffic comes out, and how the rest holds up against it.
class _ExitCard extends ConsumerStatefulWidget {
  const _ExitCard({required this.onPortraitTap});

  final ValueChanged<FingerprintPersona> onPortraitTap;

  @override
  ConsumerState<_ExitCard> createState() => _ExitCardState();
}

class _ExitCardState extends ConsumerState<_ExitCard> {
  var _matching = false;

  /// The computer first, then the node, which takes a choice.
  Future<void> _match({
    String? zone,
    String? language,
    VoidCallback? onExit,
  }) async {
    final changed =
        zone == null && language == null ||
        await _matchSettings(zone: zone, language: language);
    if (changed && mounted) onExit?.call();
  }

  Future<bool> _matchSettings({String? zone, String? language}) async {
    final l = context.appLocalizations;
    final icu = ref.read(icuProvider);
    final languageLabel = '${l.language} + ${l.fingerprintRegion}';
    final changes = [
      if (zone != null) '${l.fingerprintTimeZone}: ${cityNameOf(l, icu, zone)}',
      if (language != null)
        '$languageLabel: ${languageNameOf(l, icu, language)}',
    ];
    final confirmed = await dialogs.showMessage(
      title: l.fingerprintMatch,
      message: TextSpan(text: l.fingerprintMatchMessage(changes.join('\n'))),
    );
    if (confirmed != true || !mounted) return false;
    setState(() => _matching = true);
    try {
      return await _changeSettings(ref, l, zone: zone, language: language);
    } finally {
      if (mounted) setState(() => _matching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final colors = SkyColors.of(context);
    final report = ref.watch(fingerprintReportProvider);
    final expectation = ref.watch(fingerprintExpectationProvider);
    final risks = report.count(CheckVerdict.risk);
    final notices = report.count(CheckVerdict.notice);
    final ready = ref.watch(
      systemIdentityStateProvider.select((state) => state.hasValue),
    );
    final (title, color) = !ready
        ? (l.fingerprintChecking, colors.inkMuted)
        : risks > 0
        ? (l.fingerprintRisk(risks), colors.danger)
        : notices > 0
        ? (l.fingerprintNotice(notices), context.colorScheme.warning)
        : expectation == null
        ? (l.fingerprintOffline, colors.inkMuted)
        : (l.fingerprintGood, colors.ink);
    // A mark on what already fits is not for the match button to clear.
    bool off(FingerprintCheck check) => report.items.any(
      (item) => item.check == check && item.fit == CheckVerdict.notice,
    );
    final zone = off(FingerprintCheck.timeZone)
        ? expectation?.suggestedTimeZone
        : null;
    final language =
        off(FingerprintCheck.language) || off(FingerprintCheck.region)
        ? expectation?.language
        : null;
    final wording = _wordingOf(context, ref);
    final country = expectation?.countryCode;
    final persona = ref.watch(
      appSettingProvider.select((state) => state.fingerprintPersona),
    );
    final exitItems = report.of(FingerprintGroup.exit);
    final strayExit = exitItems
        .where(
          (item) =>
              item.check == FingerprintCheck.exitCountry &&
              item.fit == CheckVerdict.notice,
        )
        .firstOrNull;
    final onExit = strayExit == null
        ? null
        : () => unawaited(
            _pickNode(context, ref, () => _explain(wording, strayExit)),
          );
    final facts = [
      for (final item in exitItems)
        // The ring already flies the flag it follows.
        if (persona != null ||
            item.check != FingerprintCheck.exitCountry ||
            item.marks.isNotEmpty)
          _ExitFact(
            item: item,
            wording: wording,
            onPressed: identical(item, strayExit) ? onExit : null,
          ),
    ];
    final summary = Row(
      spacing: 20,
      children: [
        VerdictRing(
          report: report,
          child: persona != null
              ? GestureDetector(
                  onTap: () => widget.onPortraitTap(persona),
                  child: PersonaPortrait(persona, size: VerdictRing.innerSize),
                )
              : country == null
              ? GlyphIcon(
                  AppGlyphs.fingerprint,
                  size: 40,
                  color: colors.inkMuted,
                )
              : CountryFlag(country, size: 44),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                title,
                style: AppTextStyle.title1
                    .of(context, emphasized: true)
                    .copyWith(color: color),
              ),
              if (facts.isNotEmpty)
                Wrap(spacing: 6, runSpacing: 6, children: facts)
              else if (expectation == null && title != l.fingerprintOffline)
                Text(
                  l.fingerprintOffline,
                  style: AppTextStyle.footnote
                      .of(context)
                      .copyWith(color: colors.inkMuted),
                ),
            ],
          ),
        ),
      ],
    );
    final fits =
        expectation != null && ready && zone == null && language == null;
    final match = SkyButton(
      label: fits && onExit == null ? l.fingerprintMatched : l.fingerprintMatch,
      loading: _matching,
      onPressed: zone == null && language == null && onExit == null
          ? null
          : () => unawaited(
              _match(zone: zone, language: language, onExit: onExit),
            ),
    );
    return SkyCard(
      semanticLabel: [
        if (persona != null)
          persona.label(l)
        else if (country != null)
          countryNameOf(l, country),
        title,
      ].join(', '),
      child: WidthBuilder(
        builder: (context, width) => width < _minSummaryWidth
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [summary, match],
              )
            : Row(
                spacing: 16,
                children: [
                  Expanded(child: summary),
                  match,
                ],
              ),
      ),
    );
  }
}

void _pickPersona(WidgetRef ref, FingerprintPersona? persona) => ref
    .read(appSettingProvider.notifier)
    .update((state) => state.copyWith(fingerprintPersona: persona));

/// Who the match button makes this computer look like.
class _Personas extends ConsumerWidget {
  const _Personas({required this.found, required this.onPortraitTap});

  final bool found;
  final ValueChanged<FingerprintPersona> onPortraitTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.appLocalizations;
    final icu = ref.watch(icuProvider);
    final picked = ref.watch(
      appSettingProvider.select((state) => state.fingerprintPersona),
    );
    final exitCountry = ref.watch(
      fingerprintExitProvider.select((exit) => exit?.info.countryCode),
    );
    return Semantics(
      container: true,
      label: l.fingerprintPersonas,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(l.fingerprintPersonas),
          TileGrid(
            minTileWidth: 116,
            children: [
              PersonaTile(
                label: l.fingerprintPersonaFollow,
                selected: picked == null,
                onPressed: () => _pickPersona(ref, null),
                picture: exitCountry == null
                    ? GlyphIcon(
                        AppGlyphs.locate,
                        size: 36,
                        color: SkyColors.of(context).inkMuted,
                      )
                    : CountryFlag(exitCountry, size: 44),
              ),
              for (final persona in FingerprintPersona.values)
                if (found || !persona.isHidden)
                  PersonaTile(
                    label: persona.label(l),
                    detail:
                        '${cityNameOf(l, icu, persona.timeZone)} · '
                        '${languageNameOf(l, icu, persona.language)}',
                    selected: picked == persona,
                    onPressed: () {
                      _pickPersona(ref, persona);
                      onPortraitTap(persona);
                    },
                    countryCode: persona.countryCode,
                    picture: PersonaPortrait(persona),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label, {this.trailing});

  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: IconButton.minimumSize,
    child: Row(
      children: [
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: AppTextStyle.subheadline
                .of(context, emphasized: true)
                .copyWith(color: SkyColors.of(context).ink),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

class _ExitFact extends StatelessWidget {
  const _ExitFact({required this.item, required this.wording, this.onPressed});

  final FingerprintItem item;
  final FingerprintWording wording;

  /// Explains the item unless there is something to do about it.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    final (mark, tone) = verdictMark(context, item.verdict);
    final value = wording.valueOf(item);
    final face = item.check == FingerprintCheck.exitCountry
        ? wording.faceOf(item)
        : (country: null, text: value);
    final target = wording.targetOf(item);
    final style = AppTextStyle.footnote.of(context);
    return Semantics(
      button: true,
      label: [
        item.check.label(wording.l),
        value,
        ?wording.tipOf(item),
      ].join(', '),
      excludeSemantics: true,
      child: PressSurface(
        fill: colors.well,
        shape: AppShape.full,
        look: PressLook.tint,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        onPressed: onPressed ?? () => _explain(wording, item),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            GlyphIcon(
              mark == AppGlyphs.warning ? mark! : item.check.glyph,
              size: 16,
              color: tone,
            ),
            if (face.country case final country?)
              CountryFlag(country, size: 16),
            if (face.text case final text?)
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style.copyWith(color: colors.ink),
                ),
              ),
            if (target != null)
              GlyphIcon(AppGlyphs.chevronForward, size: 14, color: tone),
            if (target?.country case final country?)
              CountryFlag(country, size: 16),
            if (target?.text case final text?)
              Text(text, style: style.copyWith(color: tone)),
          ],
        ),
      ),
    );
  }
}

/// Leaves [language] alone when the person turns [zone] down. False unless
/// all of it was changed.
Future<bool> _changeSettings(
  WidgetRef ref,
  AppLocalizations l, {
  String? zone,
  String? language,
}) async {
  final state = ref.read(systemIdentityStateProvider.notifier);
  final change = await _attempt(l, () async {
    if (zone != null) {
      final change = await state.setTimeZone(
        zone,
        prompt: l.fingerprintTimeZoneAdminPrompt,
      );
      if (change != SystemChange.done) return change;
    }
    return language == null ? SystemChange.done : state.setLanguage(language);
  });
  final automatic =
      zone != null &&
      change == SystemChange.done &&
      ref.context.mounted &&
      (ref.read(systemIdentityStateProvider).value?.automaticTimeZone ?? false);
  if (automatic) {
    dialogs.showBanner(l.fingerprintTimeZoneAutomatic);
  } else {
    _announce(l, change);
  }
  return change == SystemChange.done;
}

/// Null when it failed, which the person has then been told.
Future<SystemChange?> _attempt(
  AppLocalizations l,
  Future<SystemChange> Function() change,
) => globalState.safeRun(() async {
  try {
    return await change();
  } on Object catch (error) {
    commonPrint.log(compactError(error), logLevel: LogLevel.warning);
    throw MessageException(l.fingerprintChangeFailed);
  }
});

void _announce(AppLocalizations l, SystemChange? change) {
  final (text, level) = switch (change) {
    null => ('', BannerLevel.info),
    SystemChange.done => (l.fingerprintChanged, BannerLevel.success),
    SystemChange.declined => (l.fingerprintUnchanged, BannerLevel.info),
    SystemChange.handedOver => (
      l.fingerprintBrowserHandedOver,
      BannerLevel.info,
    ),
  };
  dialogs.showBanner(text, level: level);
}

/// Says once what a check reaches out to, before it first does.
Future<bool> _agreed(AppLocalizations l, String title, String message) async =>
    await dialogs.showMessage(
      title: title,
      message: TextSpan(text: message),
      confirmText: l.fingerprintRunCheck,
    ) ??
    false;

class _ExposureSection extends ConsumerWidget {
  const _ExposureSection();

  Future<void> _check(WidgetRef ref, AppLocalizations l) async {
    final checked = ref.read(exposureCheckProvider).value != null;
    if (checked ||
        await _agreed(
          l,
          l.fingerprintGroupExposure,
          l.fingerprintExposureIntro,
        )) {
      if (!ref.context.mounted) return;
      await ref.read(exposureCheckProvider.notifier).check();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.appLocalizations;
    final connected = ref.watch(fingerprintExitProvider) != null;
    final loading = ref.watch(exposureCheckProvider).isLoading;
    return _Section(
      group: FingerprintGroup.exposure,
      loading: loading,
      onCheck: connected && !loading ? () => unawaited(_check(ref, l)) : null,
    );
  }
}

class _BrowserSection extends ConsumerWidget {
  const _BrowserSection();

  Future<void> _check(WidgetRef ref, AppLocalizations l) async {
    final state = ref.read(browserFingerprintCheckProvider);
    final known = state.isLoading || state.value != null;
    if (!known &&
        !await _agreed(
          l,
          l.fingerprintGroupBrowser,
          l.fingerprintBrowserIntro,
        )) {
      return;
    }
    if (!ref.context.mounted) return;
    final checks = ref.read(browserFingerprintCheckProvider.notifier);
    final outcome = await globalState.safeRun(
      () => checks.check((
        title: l.fingerprintPageTitle,
        running: l.fingerprintPageRunning,
        done: l.fingerprintPageDone,
        failed: l.fingerprintPageFailed,
      )),
    );
    if (outcome == BrowserCheckOutcome.unanswered) {
      dialogs.showBanner(
        l.fingerprintBrowserNoAnswer,
        level: BannerLevel.error,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.appLocalizations;
    final loading = ref.watch(browserFingerprintCheckProvider).isLoading;
    return _Section(
      group: FingerprintGroup.browser,
      loading: loading,
      // The page may have been closed before it answered.
      checkLabel: loading ? l.fingerprintBrowserReopen : null,
      onCheck: () => unawaited(_check(ref, l)),
    );
  }
}

class _SystemSection extends ConsumerWidget {
  const _SystemSection();

  Future<void> _pickTimeZone(BuildContext context, WidgetRef ref) async {
    final l = context.appLocalizations;
    final icu = ref.read(icuProvider);
    final zone = await pickTimeZone(
      context,
      current: ref.read(systemIdentityStateProvider).value?.timeZone,
      expectation: ref.read(fingerprintExpectationProvider),
      cityOf: (zone) => cityNameOf(l, icu, zone),
    );
    if (zone != null && context.mounted) {
      await _changeSettings(ref, l, zone: zone);
    }
  }

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final l = context.appLocalizations;
    final icu = ref.read(icuProvider);
    String nameOf(String tag) => languageNameOf(l, icu, tag);
    final tag = await pickLanguage(
      context,
      current: ref
          .read(systemIdentityStateProvider)
          .value
          ?.languages
          .firstOrNull,
      expectation: ref.read(fingerprintExpectationProvider),
      labelOf: nameOf,
    );
    if (tag == null || !context.mounted) return;
    final confirmed = await dialogs.showMessage(
      title: l.language,
      message: TextSpan(text: l.fingerprintLanguageMessage(nameOf(tag))),
    );
    if (confirmed == true && context.mounted) {
      await _changeSettings(ref, l, language: tag);
    }
  }

  Future<void> _pickBrowser(BuildContext context, WidgetRef ref) async {
    final l = context.appLocalizations;
    final identity = ref.read(systemIdentityStateProvider).value;
    if (identity == null) return;
    final browser = await pickBrowser(context, identity);
    if (browser == null || !context.mounted) return;
    final state = ref.read(systemIdentityStateProvider.notifier);
    _announce(l, await _attempt(l, () => state.setBrowser(browser)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _Section(
      group: FingerprintGroup.system,
      loading: !ref.watch(
        systemIdentityStateProvider.select((state) => state.hasValue),
      ),
      editorOf: (check) => switch (check) {
        FingerprintCheck.timeZone => () => unawaited(
          _pickTimeZone(context, ref),
        ),
        FingerprintCheck.language => () => unawaited(
          _pickLanguage(context, ref),
        ),
        FingerprintCheck.browser => () => unawaited(_pickBrowser(context, ref)),
        _ => null,
      },
    );
  }
}

/// The tiles of a group, or what it will look at once it is checked.
class _Section extends ConsumerWidget {
  const _Section({
    required this.group,
    required this.loading,
    this.checkLabel,
    this.onCheck,
    this.editorOf,
  });

  final FingerprintGroup group;
  final bool loading;
  final String? checkLabel;
  final VoidCallback? onCheck;
  final VoidCallback? Function(FingerprintCheck check)? editorOf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.appLocalizations;
    final colors = SkyColors.of(context);
    final items = ref.watch(fingerprintReportProvider).of(group).toList();
    final wording = _wordingOf(context, ref);
    final onCheck = this.onCheck;
    final label = group.label(l);
    return Semantics(
      container: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(
            label,
            trailing: items.isEmpty || onCheck == null
                ? null
                : IconButton(
                    tooltip: l.fingerprintCheckAgain,
                    onPressed: onCheck,
                    icon: GlyphIcon(
                      AppGlyphs.refresh,
                      size: 20,
                      color: colors.inkMuted,
                    ),
                  ),
          ),
          if (items.isNotEmpty)
            TileGrid(
              children: [
                for (final item in items)
                  if (editorOf?.call(item.check) case final edit?)
                    CheckTile(
                      item: item,
                      wording: wording,
                      editable: true,
                      onPressed: edit,
                    )
                  else
                    CheckTile(
                      item: item,
                      wording: wording,
                      onPressed: () => _explain(wording, item),
                    ),
              ],
            )
          else
            SkyCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                spacing: 16,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 7,
                      runSpacing: 8,
                      children: [
                        for (final check in FingerprintCheck.values)
                          if (check.group == group)
                            Tooltip(
                              message: check.label(l),
                              child: GlyphIcon(
                                check.glyph,
                                size: 18,
                                color: colors.inkMuted,
                              ),
                            ),
                      ],
                    ),
                  ),
                  if (loading)
                    ActivityIndicator(size: 18, color: colors.inkMuted),
                  if (editorOf == null && (!loading || onCheck != null))
                    TonalButton(
                      size: TonalButtonSize.compact,
                      label: checkLabel ?? l.fingerprintRunCheck,
                      onPressed: onCheck,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
