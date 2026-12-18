import 'dart:async';
import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/panel/attacks_common.dart';
import 'package:fl_clash/views/profiles/panel/attacks_report.dart';
import 'package:fl_clash/views/profiles/panel/common.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _attackPollInterval = Duration(seconds: 30);
const _attackPageSize = 50;

/// A round number at or above [max] for the top of the trend, so the tallest
/// bar never touches it.
int _trendTop(int max) {
  if (max <= 5) {
    return 5;
  }
  final power = math.pow(10, (math.log(max) / math.ln10).floor()).toInt();
  for (final factor in const [1, 2, 2.5, 5, 10]) {
    final top = factor * power;
    if (top >= max) {
      return top.ceil();
    }
  }
  return 10 * power;
}

enum _SourcesRow { filters, waiting, empty, more }

class PanelAttacksView extends ConsumerStatefulWidget {
  const PanelAttacksView({super.key, required this.serverId});

  final String serverId;

  @override
  ConsumerState<PanelAttacksView> createState() => _PanelAttacksViewState();
}

class _PanelAttacksViewState extends ConsumerState<PanelAttacksView>
    with WidgetsBindingObserver, ActivePollingMixin<PanelAttacksView> {
  var _kind = '';
  var _country = '';
  var _pages = 1;
  bool? _lookupSaving;

  String get _id => widget.serverId;

  @override
  Duration get pollInterval => _attackPollInterval;

  @override
  bool get pollOnStart => false;

  @override
  /// The list pages go with the summary: newer attacks reorder them, and an
  /// address that moved up would otherwise show on no page loaded.
  Future<void> poll(PollGuard isCurrent) async {
    ref
      ..invalidate(panelAttackSummaryProvider(_id))
      ..invalidate(panelAttackersProvider);
  }

  void _refresh() {
    if (ref.read(panelApiProvider(_id)).hasError) {
      ref.invalidate(panelApiProvider(_id));
    }
    ref
      ..invalidate(panelAttackSummaryProvider(_id))
      ..invalidate(panelAttackersProvider);
  }

  void _filter({String? kind, String? country}) {
    setState(() {
      _kind = kind ?? _kind;
      _country = country ?? _country;
      _pages = 1;
    });
  }

  PanelAttackersProvider _page(int index) => panelAttackersProvider(
    _id,
    kind: _kind,
    country: _country,
    offset: index * _attackPageSize,
  );

  Future<void> _clear(int sources) async {
    final appLocalizations = context.appLocalizations;
    final confirmed = await dialogs.showMessage(
      title: appLocalizations.panelAttackClear,
      message: TextSpan(
        text: appLocalizations.panelAttackClearConfirm(sources),
      ),
      confirmText: appLocalizations.panelAttackClear,
      destructive: true,
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final cleared = await panelRun(
      () => ref.read(panelAdminProvider.notifier).clearAttacks(_id),
    );
    if (!mounted || !cleared) {
      return;
    }
    _filter(kind: '', country: '');
    dialogs.showBanner(
      appLocalizations.panelAttackCleared,
      level: BannerLevel.success,
    );
  }

  Future<void> _setLookup(bool lookup) async {
    setState(() {
      _lookupSaving = lookup;
    });
    final saved = await panelRun(
      () => ref.read(panelAdminProvider.notifier).setAttackLookup(_id, lookup),
    );
    if (saved && mounted) {
      try {
        await ref.read(panelAttackSummaryProvider(_id).future);
      } catch (_) {
        // The page shows a reload that failed in place of the summary.
      }
    }
    if (mounted) {
      setState(() {
        _lookupSaving = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final summary = ref.watch(panelAttackSummaryProvider(_id));
    final sources = summary.value?.sources ?? 0;
    return PanelBackdrop(
      child: Scaffold(
        backgroundColor: SkyColors.of(context).clear,
        title: appLocalizations.panelAttacks,
        iconActions: [
          IconButtonData(
            glyph: AppGlyphs.refresh,
            tooltip: appLocalizations.refresh,
            isLoading: summary.isLoading,
            onPressed: _refresh,
          ),
        ],
        menuItems: [
          if (sources > 0)
            PopupMenuItem(
              danger: true,
              glyph: AppGlyphs.delete,
              label: appLocalizations.panelAttackClear,
              onPressed: () => _clear(sources),
            ),
        ],
        body: PanelAsyncBody(
          value: summary,
          onRetry: _refresh,
          builder: (summary) => _buildBody(context, summary),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, PanelAttackSummary summary) {
    final appLocalizations = context.appLocalizations;
    final empty = summary.sources == 0;
    final subtitle = appLocalizations.panelAttackSubtitle(
      summary.retentionDays,
    );
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: context.listInsets.page().copyWith(
            top: context.sectionsTopPadding,
            bottom: 16 + context.bottomInset,
          ),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: generateSection(
                  atTop: true,
                  items: _notes(context, summary),
                  footer: empty ? subtitle : null,
                ),
              ),
              if (!empty) ...[
                SliverToBoxAdapter(
                  child: generateSection(
                    items: [
                      _StatItem(
                        title: appLocalizations.panelAttackStatHits,
                        count: summary.hits,
                      ),
                      _StatItem(
                        title: appLocalizations.panelAttackStatSources,
                        count: summary.sources,
                      ),
                    ],
                    footer: subtitle,
                  ),
                ),
                SliverToBoxAdapter(child: _kindsSection(context, summary)),
                if (summary.daily.isNotEmpty)
                  SliverToBoxAdapter(
                    child: generateSection(
                      title: appLocalizations.panelAttackTrend(
                        summary.daily.length,
                      ),
                      items: [
                        DecorationListItem(
                          title: _AttackTrend(daily: summary.daily),
                        ),
                      ],
                      footer: appLocalizations.panelAttackTrendUtc,
                    ),
                  ),
                ..._originSections(context, summary),
                _sourcesSection(context, summary),
              ],
              SliverToBoxAdapter(child: _lookupSection(context, summary)),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _notes(BuildContext context, PanelAttackSummary summary) {
    final appLocalizations = context.appLocalizations;
    final warning = context.colorScheme.warning;
    return [
      if (summary.sshLog == 'unavailable' || summary.sshLog == 'error')
        DecorationListItem(
          alignment: ListRowAlignment.top,
          leading: GlyphIcon(AppGlyphs.warning, color: warning),
          title: Text(
            summary.sshLog == 'error'
                ? appLocalizations.panelAttackSshError
                : appLocalizations.panelAttackSshUnavailable,
          ),
        ),
      if (summary.sources == 0)
        DecorationListItem(
          title: Text(
            summary.sshLog == 'starting'
                ? appLocalizations.panelAttackEmptyStarting
                : appLocalizations.panelAttackEmpty,
            style: AppTextStyle.body.of(context).toLight,
          ),
        ),
    ];
  }

  Widget _kindsSection(BuildContext context, PanelAttackSummary summary) {
    final counts = {for (final count in summary.kinds) count.kind: count};
    final rows = sortAttackKinds([
      for (final kind in panelAttackKinds)
        counts[kind] ?? PanelAttackKindCount(kind: kind),
      for (final count in summary.kinds)
        if (!panelAttackKinds.contains(count.kind)) count,
    ], (count) => count.kind);
    return generateSection(
      title: context.appLocalizations.panelAttackKinds,
      items: [
        for (final count in rows)
          _KindItem(
            count: count,
            selected: _kind == count.kind,
            onPressed: () =>
                _filter(kind: _kind == count.kind ? '' : count.kind),
          ),
      ],
    );
  }

  List<Widget> _originSections(
    BuildContext context,
    PanelAttackSummary summary,
  ) {
    final appLocalizations = context.appLocalizations;
    final lookup = summary.lookup;
    final light = AppTextStyle.body.of(context).toLight;
    final pausedUntil = lookup.pausedUntil;
    final notes = <Widget>[
      if (!lookup.enabled)
        DecorationListItem(
          title: Text(appLocalizations.panelAttackOriginsOff, style: light),
        )
      else ...[
        if (pausedUntil != null)
          _warningItem(
            context,
            appLocalizations.panelAttackOriginsPaused(
              attackTimeText(pausedUntil),
            ),
          )
        else if (lookup.error.isNotEmpty)
          _warningItem(
            context,
            appLocalizations.panelAttackOriginsError(lookup.error),
          ),
        if (summary.countries.isEmpty)
          DecorationListItem(
            title: Text(
              lookup.pending > 0
                  ? appLocalizations.panelAttackOriginsWorking
                  : appLocalizations.panelAttackOriginsNone,
              style: light,
            ),
          ),
      ],
    ];
    final note = lookup.enabled
        ? appLocalizations.panelAttackOriginsNote(
            lookup.lookedUp,
            lookup.pending,
          )
        : null;
    final listed = lookup.enabled && summary.countries.isNotEmpty;
    final most = summary.countries.fold(
      1,
      (most, country) => math.max(most, country.sources),
    );
    return [
      SliverToBoxAdapter(
        child: generateSection(
          title: appLocalizations.panelAttackOrigins,
          items: notes,
          footer: listed ? null : note,
        ),
      ),
      if (listed) ...[
        generateSliverSection<PanelAttackCountry>(
          title: notes.isEmpty
              ? appLocalizations.panelAttackOrigins
              : appLocalizations.panelAttackCountries,
          items: summary.countries,
          itemBuilder: (country) => _CountryItem(
            key: ValueKey(country.country),
            country: country,
            share: country.sources / most,
            selected: _country.isNotEmpty && _country == country.country,
            onPressed: country.country.isEmpty
                ? null
                : () => _filter(
                    country: _country == country.country ? '' : country.country,
                  ),
          ),
        ),
        generateSliverSection<PanelAttackNetwork>(
          title: appLocalizations.panelAttackNetworks,
          items: summary.networks,
          itemBuilder: (network) => _NetworkItem(
            key: ValueKey(
              '${network.network}|${network.country}|${network.abuseEmail}',
            ),
            network: network,
          ),
          footer: note,
        ),
      ],
    ];
  }

  Widget _sourcesSection(BuildContext context, PanelAttackSummary summary) {
    final appLocalizations = context.appLocalizations;
    final pages = [for (var i = 0; i < _pages; i++) ref.watch(_page(i))];
    final attackers = <PanelAttacker>[];
    final shownIps = <String>{};
    var loaded = 0;
    AsyncValue<PanelAttackers>? waiting;
    var waitingIndex = 0;
    for (final (index, page) in pages.indexed) {
      final value = page.value;
      if (value == null) {
        waiting = page;
        waitingIndex = index;
        break;
      }
      loaded += value.attackers.length;
      // Each page is read when it is asked for, and newer attacks push an
      // address already shown onto the next page.
      attackers.addAll(
        value.attackers.where((attacker) => shownIps.add(attacker.ip)),
      );
    }
    final waitingError = waiting != null && !waiting.isLoading
        ? waiting.error
        : null;
    final total = pages.first.value?.total ?? 0;
    final last = pages.last.value;
    final hasNext =
        waiting == null &&
        last != null &&
        last.attackers.length == _attackPageSize &&
        loaded < last.total;
    final filtered = _kind.isNotEmpty || _country.isNotEmpty;
    final entries = <Object>[
      if (filtered) _SourcesRow.filters,
      ...attackers,
      if (waiting != null)
        _SourcesRow.waiting
      else if (attackers.isEmpty)
        _SourcesRow.empty
      else if (hasNext)
        _SourcesRow.more,
    ];
    final lookupEnabled = summary.lookup.enabled;
    return generateSliverSection<Object>(
      title: appLocalizations.panelAttackSources,
      actions: [
        IconButtonData(
          glyph: AppGlyphs.filter,
          tooltip: appLocalizations.panelAttackFilterKind,
          onPressed: null,
          menuItems: () => [
            PopupMenuItem(
              label: appLocalizations.panelAttackFilterAll,
              checked: _kind.isEmpty,
              onPressed: () => _filter(kind: ''),
            ),
            for (final kind in panelAttackKinds)
              PopupMenuItem(
                label: attackKindLabel(appLocalizations, kind),
                checked: _kind == kind,
                onPressed: () => _filter(kind: kind),
              ),
          ],
        ),
      ],
      items: entries,
      itemBuilder: (entry) => switch (entry) {
        final PanelAttacker attacker => _AttackerItem(
          key: ValueKey(attacker.ip),
          serverId: _id,
          attacker: attacker,
          lookupEnabled: lookupEnabled,
        ),
        _SourcesRow.filters => _FiltersItem(
          kind: _kind,
          country: _country,
          onClear: () => _filter(kind: '', country: ''),
        ),
        _SourcesRow.waiting when waitingError != null => DecorationListItem(
          title: Text(
            panelErrorMessage(waitingError),
            style: AppTextStyle.body.of(context).toLight,
          ),
          trailing: DetailButton(
            glyph: AppGlyphs.refresh,
            tooltip: appLocalizations.retry,
            onPressed: () => ref.invalidate(_page(waitingIndex)),
          ),
        ),
        _SourcesRow.waiting => panelSectionNote(context),
        _SourcesRow.empty => DecorationListItem(
          title: Text(
            appLocalizations.panelAttackEmptyFiltered,
            style: AppTextStyle.body.of(context).toLight,
          ),
        ),
        _ => DecorationListItem(
          title: Text(
            appLocalizations.panelAttackLoadMore,
            style: TextStyle(color: context.colorScheme.primary),
          ),
          onPressed: () => setState(() {
            _pages++;
          }),
        ),
      },
      footer: attackers.isEmpty
          ? null
          : appLocalizations.panelAttackShown(total),
    );
  }

  Widget _lookupSection(BuildContext context, PanelAttackSummary summary) {
    final appLocalizations = context.appLocalizations;
    final saving = _lookupSaving;
    return generateSection(
      title: appLocalizations.panelAttackLookupTitle,
      items: [
        ListItem.toggle(
          title: Text(appLocalizations.panelAttackLookup),
          value: saving ?? summary.lookup.enabled,
          onChanged: saving == null ? _setLookup : null,
        ),
      ],
      footer: appLocalizations.panelAttackLookupDisclosure,
      last: true,
    );
  }

  Widget _warningItem(BuildContext context, String text) {
    return DecorationListItem(
      alignment: ListRowAlignment.top,
      leading: GlyphIcon(AppGlyphs.warning, color: context.colorScheme.warning),
      title: Text(text),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return DecorationListItem(
      title: Text(title),
      trailing: Text(
        attackCount(count),
        style: AppTextStyle.title3.of(context, emphasized: true).toTabular,
      ),
    );
  }
}

/// Holds the place of a [SelectionCheck], so a row does not shift as its
/// filter turns on.
class _SelectionSlot extends StatelessWidget {
  const _SelectionSlot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: SelectionCheck.size,
      child: selected ? const SelectionCheck() : null,
    );
  }
}

class _KindItem extends StatelessWidget {
  const _KindItem({
    required this.count,
    required this.selected,
    required this.onPressed,
  });

  final PanelAttackKindCount count;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final description = attackKindDescription(appLocalizations, count.kind);
    return DecorationListItem(
      leading: AttackKindSwatch(kind: count.kind, size: 14),
      title: Text(attackKindLabel(appLocalizations, count.kind)),
      subtitle: description == null ? null : Text(description),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                attackCount(count.hits),
                style: AppTextStyle.body
                    .of(context, emphasized: true)
                    .toTabular,
              ),
              Text(
                appLocalizations.panelAttackIps(count.sources),
                style: context.listCaptionStyle.toTabular,
              ),
            ],
          ),
          _SelectionSlot(selected: selected),
        ],
      ),
      isSelected: selected,
      onPressed: onPressed,
    );
  }
}

typedef _TrendDay = ({String day, List<MapEntry<String, int>> segments});

int _trendTotal(_TrendDay day) =>
    day.segments.fold(0, (sum, segment) => sum + segment.value);

class _AttackTrend extends StatelessWidget {
  const _AttackTrend({required this.daily});

  final List<PanelAttackDay> daily;

  static const _height = 96.0;
  static const _barGap = 3.0;

  bool _ticks(int index) =>
      index == 0 ||
      index == daily.length - 1 ||
      index == (daily.length - 1) ~/ 2;

  String _summaryOf(AppLocalizations appLocalizations, _TrendDay day) {
    final total = appLocalizations.panelAttackHits(_trendTotal(day));
    return [
      '${day.day} · $total',
      for (final segment in day.segments)
        [
          attackKindLabel(appLocalizations, segment.key),
          attackCount(segment.value),
        ].join(' '),
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final caption = context.listCaptionStyle.toTabular;
    final days = <_TrendDay>[
      for (final day in daily)
        (
          day: day.day,
          segments: sortAttackKinds(
            day.hits.entries.where((entry) => entry.value > 0),
            (entry) => entry.key,
          ),
        ),
    ];
    final top = _trendTop(
      days.fold(0, (most, day) => math.max(most, _trendTotal(day))),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Text(attackCount(top), style: caption),
          SizedBox(
            height: _height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: _barGap,
              children: [
                for (final day in days)
                  Expanded(
                    child: Tooltip(
                      message: _summaryOf(appLocalizations, day),
                      child: _TrendBar(
                        segments: day.segments,
                        top: top,
                        height: _height,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            spacing: _barGap,
            children: [
              for (final (index, day) in days.indexed)
                Expanded(
                  child: _ticks(index)
                      ? Text(
                          day.day.length > 5 ? day.day.substring(5) : day.day,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.visible,
                          textAlign: TextAlign.center,
                          style: caption,
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One day's kinds stacked from the baseline up in the panel's order.
class _TrendBar extends StatelessWidget {
  const _TrendBar({
    required this.segments,
    required this.top,
    required this.height,
  });

  final List<MapEntry<String, int>> segments;
  final int top;
  final double height;

  static const _gap = 1.0;
  static const _minSegment = 2.0;

  /// Heights bottom first: a small kind's floor comes out of the larger
  /// ones, so the bar keeps to its share of [height].
  List<double> _heights() {
    final count = segments.length;
    final gaps = math.max(0, count - 1) * _gap;
    final total = segments.fold(0, (sum, segment) => sum + segment.value);
    final bar = math.min(
      height,
      math.max(total / top * height, count * _minSegment + gaps),
    );
    var space = bar - gaps;
    var rest = total;
    final floored = List.filled(count, false);
    for (var changed = true; changed && rest > 0;) {
      changed = false;
      for (final (index, segment) in segments.indexed) {
        if (!floored[index] && segment.value / rest * space < _minSegment) {
          floored[index] = true;
          space -= _minSegment;
          rest -= segment.value;
          changed = true;
        }
      }
    }
    return [
      for (final (index, segment) in segments.indexed)
        floored[index] ? _minSegment : segment.value / rest * space,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final brightness = context.colorScheme.brightness;
    final heights = _heights();
    final last = segments.length - 1;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: _gap,
      children: [
        for (var index = last; index >= 0; index--)
          SizedBox(
            height: heights[index],
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: attackKindColor(segments[index].key, brightness),
                shape: index == last
                    ? AppShape.top(AppCorner.xs / 2)
                    : AppShape.none,
              ),
              child: const SizedBox.expand(),
            ),
          ),
      ],
    );
  }
}

class _CountryItem extends StatelessWidget {
  const _CountryItem({
    super.key,
    required this.country,
    required this.share,
    required this.selected,
    required this.onPressed,
  });

  final PanelAttackCountry country;
  final double share;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    return DecorationListItem(
      title: country.country.isEmpty
          ? Text(appLocalizations.unknown)
          : EmojiText(attackCountryText(appLocalizations, country.country)),
      subtitle: Row(
        spacing: 8,
        children: [
          Expanded(
            child: SizedBox(
              height: 6,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: colorScheme.onSurface.opacity12,
                  shape: AppShape.full,
                ),
                child: FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: share.clamp(0, 1),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: colorScheme.primary,
                      shape: AppShape.full,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Text(
            appLocalizations.panelAttackIps(country.sources),
            style: context.listCaptionStyle.toTabular,
          ),
        ],
      ),
      trailing: _SelectionSlot(selected: selected),
      isSelected: selected,
      onPressed: onPressed,
    );
  }
}

class _NetworkItem extends StatelessWidget {
  const _NetworkItem({super.key, required this.network});

  final PanelAttackNetwork network;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final abuseEmail = network.abuseEmail;
    return ContextMenuRegion(
      menuItems: [
        if (abuseEmail.isNotEmpty)
          PopupMenuItem(
            glyph: AppGlyphs.copy,
            label: appLocalizations.panelAttackCopyEmail,
            onPressed: () => dialogs.copy(abuseEmail),
          ),
      ],
      child: DecorationListItem(
        alignment: ListRowAlignment.top,
        title: Text(
          network.network.isEmpty ? appLocalizations.unknown : network.network,
        ),
        subtitle: EmojiText(
          [
            if (network.country.isEmpty)
              appLocalizations.unknown
            else
              attackCountryText(appLocalizations, network.country),
            if (abuseEmail.isEmpty)
              appLocalizations.panelAttackNoAbuse
            else
              abuseEmail,
            appLocalizations.panelAttackHits(network.hits),
            appLocalizations.panelAttackIps(network.sources),
          ].join(' · '),
        ),
        trailing: abuseEmail.isEmpty
            ? null
            : DetailButton(
                glyph: AppGlyphs.copy,
                tooltip: appLocalizations.panelAttackCopyEmail,
                onPressed: () => dialogs.copy(abuseEmail),
              ),
      ),
    );
  }
}

class _FiltersItem extends StatelessWidget {
  const _FiltersItem({
    required this.kind,
    required this.country,
    required this.onClear,
  });

  final String kind;
  final String country;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return DecorationListItem(
      leading: const GlyphIcon(AppGlyphs.filter),
      title: EmojiText(
        [
          if (kind.isNotEmpty) attackKindLabel(appLocalizations, kind),
          if (country.isNotEmpty) attackCountryText(appLocalizations, country),
        ].join(' · '),
      ),
      trailing: DetailButton(
        glyph: AppGlyphs.close,
        tooltip: appLocalizations.panelAttackClearFilters,
        onPressed: onClear,
      ),
    );
  }
}

class _AttackerItem extends StatelessWidget {
  const _AttackerItem({
    super.key,
    required this.serverId,
    required this.attacker,
    required this.lookupEnabled,
  });

  final String serverId;
  final PanelAttacker attacker;
  final bool lookupEnabled;

  void _open(BuildContext context) {
    unawaited(
      BaseNavigator.push(
        context,
        PanelAttackerView(
          serverId: serverId,
          attacker: attacker,
          lookupEnabled: lookupEnabled,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return ContextMenuRegion(
      menuItems: [
        PopupMenuItem(
          glyph: AppGlyphs.copy,
          label: appLocalizations.panelAttackCopyIp,
          onPressed: () => dialogs.copy(attacker.ip),
        ),
        PopupMenuItem(
          glyph: AppGlyphs.send,
          label: appLocalizations.panelAttackReport,
          onPressed: () => _open(context),
        ),
      ],
      child: DecorationListItem(
        alignment: ListRowAlignment.top,
        title: Text(attacker.ip, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            EmojiText(
              attackerOrigin(
                appLocalizations,
                attacker,
                lookupEnabled: lookupEnabled,
              ),
            ),
            AttackKindTags(kinds: attacker.kinds),
            Text(
              appLocalizations.panelAttackLastSeen(
                attackTimeText(attacker.lastAt),
              ),
              style: context.listCaptionStyle,
            ),
          ],
        ),
        trailing: const DisclosureIndicator(),
        onPressed: () => _open(context),
      ),
    );
  }
}
