import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/panel/audit_actions.dart';
import 'package:fl_clash/views/profiles/panel/common.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _pageSize = 50;
const _tokenActor = 'token:';
const _keyActor = 'key:';

class PanelAuditView extends ConsumerStatefulWidget {
  const PanelAuditView({super.key, required this.serverId});

  final String serverId;

  @override
  ConsumerState<PanelAuditView> createState() => _PanelAuditViewState();
}

class _PanelAuditViewState extends ConsumerState<PanelAuditView> {
  /// The `before` of each page shown; null asks for the newest.
  var _cursors = const <int?>[null];

  AsyncValue<List<PanelAuditEntry>> _page(int? before) => ref.watch(
    panelAuditProvider(widget.serverId, limit: _pageSize, before: before),
  );

  void _refresh() {
    ref.invalidate(panelAuditProvider);
    setState(() => _cursors = const [null]);
  }

  Widget _end(
    AppLocalizations l,
    AsyncValue<List<PanelAuditEntry>> last,
    int? next,
  ) {
    final Widget child;
    if (!last.hasValue && last.hasError && !last.isLoading) {
      child = Column(
        spacing: 8,
        children: [
          Text(
            panelErrorMessage(last.error!),
            textAlign: TextAlign.center,
            style: RecordTextStyles.of(context).secondary,
          ),
          TonalButton(
            size: TonalButtonSize.compact,
            glyph: AppGlyphs.refresh,
            label: l.retry,
            onPressed: () => ref.invalidate(
              panelAuditProvider(
                widget.serverId,
                limit: _pageSize,
                before: _cursors.last,
              ),
            ),
          ),
        ],
      );
    } else if (!last.hasValue) {
      child = const ActivityIndicator(size: 20);
    } else if (next != null) {
      child = TonalButton(
        size: TonalButtonSize.compact,
        glyph: AppGlyphs.chevronDown,
        label: l.panelAuditLoadMore,
        onPressed: () => setState(() => _cursors = [..._cursors, next]),
      );
    } else {
      child = Text(
        l.panelAuditNoMore,
        style: RecordTextStyles.of(context).secondary,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(child: child),
    );
  }

  Widget _list(
    List<PanelAuditEntry> entries,
    AsyncValue<List<PanelAuditEntry>> last,
  ) {
    final l = context.appLocalizations;
    final lastPage = last.value;
    final next = lastPage != null && lastPage.length >= _pageSize
        ? lastPage.last.id
        : null;
    if (entries.isEmpty) {
      return NullStatus(
        illustration: NullStatusIllustration.logs,
        label: l.panelAuditEmpty,
      );
    }
    return PrismListView(
      padding: context.listInsets.page().copyWith(
        top: context.sectionsTopPadding,
        bottom: 16 + context.bottomInset,
      ),
      gap: recordListGap,
      estimatedItemExtent: recordListEstimatedExtent,
      itemCount: entries.length + 1,
      itemBuilder: (_, index) => index == entries.length
          ? _end(l, last, next)
          : _AuditItem(key: ValueKey(entries[index].id), entry: entries[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final pages = [for (final before in _cursors) _page(before)];
    final first = pages.first;
    final entries = [for (final page in pages) ...?page.value];
    return PanelBackdrop(
      child: Scaffold(
        backgroundColor: SkyColors.of(context).clear,
        title: l.panelAudit,
        iconActions: [
          IconButtonData(
            glyph: AppGlyphs.refresh,
            tooltip: l.refresh,
            isLoading: first.isLoading,
            onPressed: _refresh,
          ),
        ],
        body: PanelAsyncBody(
          value: first,
          onRetry: _refresh,
          builder: (_) => _list(entries, pages.last),
        ),
      ),
    );
  }
}

class _AuditItem extends StatelessWidget {
  const _AuditItem({super.key, required this.entry});

  final PanelAuditEntry entry;

  /// Null when no caller is named: the admin, a failed sign-in, a job's end.
  String? _actor(AppLocalizations l) => switch (entry.actor) {
    '' when entry.remoteIp.isEmpty => l.panelAuditByServer,
    '' => null,
    'cli' => l.panelAuditByCli,
    final actor when actor.startsWith(_tokenActor) => l.panelAuditByToken(
      actor.substring(_tokenActor.length),
    ),
    final actor when actor.startsWith(_keyActor) => l.panelAuditByKey(
      actor.substring(_keyActor.length),
    ),
    final actor => actor,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final styles = RecordTextStyles.of(context);
    final failed =
        entry.action.endsWith('.fail') || entry.action == 'token.refused';
    final action = panelAuditActionLabel(l, entry.action);
    final known = action != entry.action;
    final at = entry.at?.toLocal().showFull ?? '';
    final actor = _actor(l);
    final repeated = entry.count > 1
        ? l.panelAuditRepeated(
            entry.count,
            (entry.lastAt ?? entry.at)?.toLocal().showFull ?? '',
          )
        : '';
    final title = Text(
      action,
      style: failed
          ? styles.title.copyWith(color: context.colorScheme.error)
          : styles.title,
    );
    return ContextMenuRegion(
      menuItems: [
        copyMenuItem(
          l.copy,
          [
            at,
            known ? '$action (${entry.action})' : action,
            repeated,
            entry.target,
            entry.detail,
            ?actor,
            entry.remoteIp,
          ].where((part) => part.isNotEmpty).join('\n'),
        ),
      ],
      child: RecordListItem(
        header: RecordHeader(
          trailing: entry.remoteIp.isEmpty ? null : Text(entry.remoteIp),
          children: [
            RecordTimestamp(at),
            if (actor != null)
              RecordLabel(
                label: actor,
                tone: entry.actor.startsWith(_tokenActor)
                    ? RecordTone.warning
                    : RecordTone.neutral,
              ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            if (known)
              HoverTooltip(message: entry.action, child: title)
            else
              title,
            if (entry.target.isNotEmpty)
              Text(entry.target, style: styles.primary),
            if (entry.detail.isNotEmpty)
              Text(entry.detail, style: styles.secondary),
            if (repeated.isNotEmpty) Text(repeated, style: styles.secondary),
          ],
        ),
      ),
    );
  }
}
