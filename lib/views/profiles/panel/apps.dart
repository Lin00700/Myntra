import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/panel/common.dart';
import 'package:fl_clash/views/profiles/panel/hermes.dart';
import 'package:fl_clash/views/profiles/panel/terminal.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

const _jobPollInterval = Duration(seconds: 2);
const _idlePollInterval = Duration(seconds: 30);
final _portInMessage = RegExp(r'port (\d+)');

String panelAppName(String id) => switch (id) {
  'nginx' => 'Nginx',
  'caddy' => 'Caddy',
  'docker' => 'Docker',
  'vnstat' => 'vnStat',
  'iperf3' => 'iPerf3',
  'fail2ban' => 'Fail2Ban',
  'claude-code' => 'Claude Code',
  'hermes-agent' => 'Hermes Agent',
  'codex' => 'Codex',
  'openclaw' => 'OpenClaw',
  _ => id,
};

String? _appDescription(AppLocalizations l, String id) => switch (id) {
  'nginx' => l.panelAppDescNginx,
  'caddy' => l.panelAppDescCaddy,
  'docker' => l.panelAppDescDocker,
  'vnstat' => l.panelAppDescVnstat,
  'iperf3' => l.panelAppDescIperf3,
  'htop' => l.panelAppDescHtop,
  'fail2ban' => l.panelAppDescFail2ban,
  'claude-code' => l.panelAppDescClaudeCode,
  'codex' => l.panelAppDescCodex,
  'hermes-agent' => l.panelAppDescHermesAgent,
  'openclaw' => l.panelAppDescOpenclaw,
  _ => null,
};

String _categoryTitle(AppLocalizations l, String category) =>
    switch (category) {
      'web' => l.panelAppCategoryWeb,
      'container' => l.panelAppCategoryContainer,
      'tools' => l.panelAppCategoryTools,
      'ai' => l.panelAppCategoryAi,
      _ => category,
    };

String panelAppUnsupportedReason(AppLocalizations l, String reason) =>
    switch (reason) {
      'os' => l.panelAppUnsupportedOs,
      'root' => l.panelAppUnsupportedRoot,
      'systemd' => l.panelAppUnsupportedSystemd,
      'apt' => l.panelAppUnsupportedApt,
      _ => reason,
    };

String panelAppActionLabel(AppLocalizations l, String action) =>
    switch (action) {
      'install' => l.panelAppInstall,
      'remove' => l.panelAppUninstall,
      'start' => l.panelAppStart,
      'stop' => l.panelAppStop,
      'restart' => l.restart,
      _ => action,
    };

Glyph panelAppActionGlyph(String action) => switch (action) {
  'install' => AppGlyphs.cloudDownload,
  'remove' => AppGlyphs.delete,
  'start' => AppGlyphs.toggleOn,
  'stop' => AppGlyphs.toggle,
  _ => AppGlyphs.reset,
};

String panelAppBusyText(AppLocalizations l, String action) => switch (action) {
  'install' => l.panelAppBusyInstall,
  'remove' => l.panelAppBusyRemove,
  'start' => l.panelAppBusyStart,
  'stop' => l.panelAppBusyStop,
  'restart' => l.panelAppBusyRestart,
  _ => action,
};

/// What a job acted on: a Hermes Agent gateway names its service.
String _jobSubject(PanelAppJob job) =>
    job.target.isEmpty ? panelAppName(job.app) : job.target;

String panelAppDoneText(AppLocalizations l, PanelAppJob job) {
  final name = _jobSubject(job);
  return switch (job.action) {
    'install' => l.panelAppDoneInstall(name),
    'remove' => l.panelAppDoneRemove(name),
    'start' => l.panelAppDoneStart(name),
    'stop' => l.panelAppDoneStop(name),
    _ => l.panelAppDoneRestart(name),
  };
}

String panelAppFailedText(AppLocalizations l, PanelAppJob job) {
  final name = _jobSubject(job);
  return switch (job.action) {
    'install' => l.panelAppFailedInstall(name),
    'remove' => l.panelAppFailedRemove(name),
    'start' => l.panelAppFailedStart(name),
    'stop' => l.panelAppFailedStop(name),
    _ => l.panelAppFailedRestart(name),
  };
}

List<String> _actionsOf(PanelApp app) => [
  if (!app.installed) 'install',
  if (app.installed && app.service)
    ...(app.status == 'running' ? ['restart', 'stop'] : ['start']),
  if (app.installed) 'remove',
];

({String text, Color? color}) _statusOf(BuildContext context, PanelApp app) {
  final l = context.appLocalizations;
  final colors = context.colorScheme;
  if (!app.installed) {
    return (
      text: app.others.isEmpty
          ? l.panelAppStatusNotInstalled
          : l.panelAppStatusOthers,
      color: null,
    );
  }
  return switch (app.service ? app.status : '') {
    'running' => (text: l.running, color: colors.success),
    'stopped' => (text: l.panelAppStatusStopped, color: null),
    'failed' => (text: l.panelAppStatusFailed, color: colors.error),
    _ => (text: l.panelAppStatusInstalled, color: null),
  };
}

String? _conflictMessage(
  AppLocalizations l,
  PanelException error,
  PanelApp app,
) {
  if (error.code != 'conflict') {
    return null;
  }
  return switch (error.field) {
    'port' => switch (int.tryParse(
          _portInMessage.firstMatch(error.message)?.group(1) ?? '',
        ) ??
        app.ports.firstOrNull) {
      final port? => l.panelAppPortTaken(port),
      null => l.panelPortTaken,
    },
    'job' => l.panelAppJobBusy,
    'state' => l.panelAppStateChanged,
    'host' => l.panelAppUnsupported,
    _ => null,
  };
}

/// Polls fast while a job runs, and tells how a job it saw running ended.
mixin _AppsPage<T extends ConsumerStatefulWidget>
    on ConsumerState<T>, ActivePollingMixin<T> {
  String get serverId;

  String? _sending;

  bool get _jobRunning =>
      ref.read(panelAppsProvider(serverId)).value?.job?.isRunning ?? false;

  @override
  Duration get pollInterval =>
      _jobRunning ? _jobPollInterval : _idlePollInterval;

  @override
  bool get pollOnStart => false;

  @override
  Future<void> poll(PollGuard isCurrent) =>
      ref.refresh(panelAppsProvider(serverId).future);

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      panelAppsProvider(serverId),
      (previous, next) => _jobChanged(previous?.value?.job, next.value?.job),
    );
  }

  void _jobChanged(PanelAppJob? before, PanelAppJob? after) {
    final wasRunning = before?.isRunning ?? false;
    if (wasRunning == (after?.isRunning ?? false)) {
      return;
    }
    restartPolling();
    if (!wasRunning ||
        after == null ||
        after.startedAt != before?.startedAt ||
        !canPoll) {
      return;
    }
    final l = context.appLocalizations;
    switch (after.state) {
      case 'done':
        dialogs.showBanner(
          panelAppDoneText(l, after),
          level: BannerLevel.success,
        );
      case 'failed':
        dialogs.showBanner(
          panelAppFailedText(l, after),
          level: BannerLevel.error,
        );
    }
  }

  bool _locked(PanelApps apps) =>
      !apps.supported || _sending != null || (apps.job?.isRunning ?? false);

  void _refresh() => ref
    ..invalidate(panelAppsProvider(serverId))
    ..invalidate(panelHermesProvider(serverId));

  Future<void> _run(PanelApp app, String action) async {
    final l = context.appLocalizations;
    final admin = ref.read(panelAdminProvider.notifier);
    final id = serverId;
    final name = panelAppName(app.id);
    final confirm = switch (action) {
      'stop' => l.panelAppStopConfirm(name),
      'remove' => l.panelAppRemoveConfirm(name),
      _ => null,
    };
    if (confirm != null) {
      final confirmed = await dialogs.showMessage(
        title: panelAppActionLabel(l, action),
        message: TextSpan(text: confirm),
        confirmText: panelAppActionLabel(l, action),
        destructive: true,
      );
      if (confirmed != true || !mounted) {
        return;
      }
    }
    setState(() => _sending = app.id);
    await panelRun(() async {
      try {
        await admin.runAppAction(id, app.id, action);
      } on PanelException catch (error) {
        final message = _conflictMessage(l, error, app);
        if (message == null) {
          rethrow;
        }
        throw MessageException(message);
      }
    });
    if (mounted) {
      setState(() => _sending = null);
    }
  }

  void _open(String appId) {
    unawaited(
      BaseNavigator.push(
        context,
        PanelAppView(serverId: serverId, appId: appId),
      ),
    );
  }

  /// [opensOnHeader]: the body opens on a section title that has its own gap.
  Widget _scaffold({
    required String title,
    required Widget Function(PanelApps apps) builder,
    required bool Function(PanelApps apps) opensOnHeader,
  }) {
    final apps = ref.watch(panelAppsProvider(serverId));
    return PanelBackdrop(
      child: Scaffold(
        backgroundColor: SkyColors.of(context).clear,
        title: title,
        iconActions: [
          IconButtonData(
            glyph: AppGlyphs.refresh,
            tooltip: context.appLocalizations.refresh,
            onPressed: _refresh,
          ),
        ],
        body: PanelAsyncBody(
          value: apps,
          onRetry: _refresh,
          builder: (apps) => ListView(
            padding: context.listInsets.page().copyWith(
              top: opensOnHeader(apps)
                  ? context.sectionsTopPadding
                  : context.contentTopPadding,
              bottom: 16 + context.bottomInset,
            ),
            children: [builder(apps)],
          ),
        ),
      ),
    );
  }
}

class PanelAppsView extends ConsumerStatefulWidget {
  const PanelAppsView({super.key, required this.serverId});

  final String serverId;

  @override
  ConsumerState<PanelAppsView> createState() => _PanelAppsViewState();
}

class _PanelAppsViewState extends ConsumerState<PanelAppsView>
    with
        WidgetsBindingObserver,
        ActivePollingMixin<PanelAppsView>,
        _AppsPage<PanelAppsView> {
  DateTime? _dismissed;

  @override
  String get serverId => widget.serverId;

  Widget _jobSection(PanelAppJob job) {
    final l = context.appLocalizations;
    final colors = context.colorScheme;
    final running = job.isRunning;
    final detail = running || job.error.isEmpty
        ? job.log.lastOrNull
        : job.error;
    return generateSection(
      title: l.panelAppLastAction,
      atTop: true,
      actions: [
        if (!running)
          IconButtonData(
            glyph: AppGlyphs.close,
            tooltip: l.close,
            onPressed: () => setState(() => _dismissed = job.startedAt),
          ),
      ],
      items: [
        DecorationListItem(
          leading: running
              ? const ActivityIndicator(size: 20)
              : GlyphIcon(AppGlyphs.error, color: colors.error),
          title: Text(
            running
                ? '${panelAppName(job.app)} · ${panelAppBusyText(l, job.action)}'
                : panelAppFailedText(l, job),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: detail == null
              ? null
              : Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: const DisclosureIndicator(),
          onPressed: () => _open(job.app),
        ),
      ],
    );
  }

  Widget _appRow(PanelApps apps, PanelApp app) {
    final l = context.appLocalizations;
    final job = apps.job;
    final jobAction = job != null && job.isRunning && job.app == app.id
        ? job.action
        : null;
    final busy = _sending == app.id || jobAction != null;
    final status = _statusOf(context, app);
    final locked = _locked(apps);
    final subtitle = switch (jobAction) {
      _ when !apps.supported => _appDescription(l, app.id) ?? '',
      final action? => panelAppBusyText(l, action),
      null => [
        status.text,
        if (app.version.isNotEmpty) app.version,
      ].join(' · '),
    };
    return ContextMenuRegion(
      key: ValueKey(app.id),
      menuItems: apps.supported
          ? [
              for (final action in _actionsOf(app))
                PopupMenuItem(
                  glyph: panelAppActionGlyph(action),
                  label: panelAppActionLabel(l, action),
                  danger: action == 'remove',
                  onPressed: locked ? null : () => _run(app, action),
                ),
            ]
          : null,
      child: DecorationListItem(
        title: Text(panelAppName(app.id)),
        subtitle: Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: busy || !apps.supported
              ? null
              : TextStyle(color: status.color),
        ),
        trailing: busy
            ? const ActivityIndicator(size: 20)
            : const DisclosureIndicator(),
        onPressed: () => _open(app.id),
      ),
    );
  }

  Widget _body(PanelApps apps) {
    final l = context.appLocalizations;
    final job = apps.job;
    final categories = <String, List<PanelApp>>{};
    for (final app in apps.apps) {
      (categories[app.category] ??= []).add(app);
    }
    final showJob =
        job != null &&
        (job.isRunning ||
            (job.state == 'failed' && job.startedAt != _dismissed));
    return Column(
      children: [
        if (!apps.supported)
          generateSection(
            atTop: true,
            items: [
              DecorationListItem(
                leading: GlyphIcon(
                  AppGlyphs.warning,
                  color: context.colorScheme.warning,
                ),
                title: Text(l.panelAppUnsupported),
                subtitle: Text(panelAppUnsupportedReason(l, apps.reason)),
              ),
            ],
          ),
        if (showJob && apps.supported) _jobSection(job),
        for (final (index, MapEntry(key: category, value: items))
            in categories.entries.indexed)
          generateSection(
            title: _categoryTitle(l, category),
            atTop: index == 0 && apps.supported && !showJob,
            items: [for (final app in items) _appRow(apps, app)],
            footer: index == categories.length - 1 && apps.supported
                ? l.panelAppSource
                : null,
            last: index == categories.length - 1,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return _scaffold(
      title: context.appLocalizations.panelApps,
      builder: _body,
      opensOnHeader: (apps) => apps.supported,
    );
  }
}

class PanelAppView extends ConsumerStatefulWidget {
  const PanelAppView({
    super.key,
    required this.serverId,
    required this.appId,
    this.onOpenTerminal,
  });

  final String serverId;
  final String appId;
  final ValueChanged<String>? onOpenTerminal;

  @override
  ConsumerState<PanelAppView> createState() => _PanelAppViewState();
}

class _PanelAppViewState extends ConsumerState<PanelAppView>
    with
        WidgetsBindingObserver,
        ActivePollingMixin<PanelAppView>,
        _AppsPage<PanelAppView> {
  @override
  String get serverId => widget.serverId;

  List<Widget> _jobSections(PanelAppJob job) {
    final l = context.appLocalizations;
    final colors = context.colorScheme;
    final log = job.log.join('\n');
    return [
      generateSection(
        title: l.panelAppLastAction,
        items: [
          DecorationListItem(
            leading: switch (job.state) {
              _ when job.isRunning => const ActivityIndicator(size: 20),
              'done' => GlyphIcon(AppGlyphs.checkCircle, color: colors.success),
              _ => GlyphIcon(AppGlyphs.error, color: colors.error),
            },
            title: Text(switch (job.state) {
              _ when job.isRunning => panelAppBusyText(l, job.action),
              'done' => panelAppDoneText(l, job),
              _ => panelAppFailedText(l, job),
            }),
            subtitle: job.error.isEmpty ? null : Text(job.error),
          ),
        ],
      ),
      if (log.isNotEmpty)
        generateSection(
          title: l.panelAppLog,
          actions: [
            IconButtonData(
              glyph: AppGlyphs.copy,
              tooltip: l.copy,
              onPressed: () => dialogs.copy(log),
            ),
          ],
          items: [
            DecorationListItem(
              title: SelectionArea(
                child: Text(
                  log,
                  style: AppTextStyle.footnote.of(context).toJetBrainsMono,
                ),
              ),
            ),
          ],
        ),
    ];
  }

  Future<void> _openInstalled(PanelApp app) async {
    final open = app.open;
    if (open == null) {
      return;
    }
    final l = context.appLocalizations;
    if (app.service && app.status != 'running') {
      final confirmed = await dialogs.showMessage(
        title: l.panelAppOpen,
        message: TextSpan(
          text: l.panelAppOpenStartConfirm(panelAppName(app.id)),
        ),
        confirmText: l.panelAppStart,
      );
      if (confirmed == true && mounted) {
        unawaited(_run(app, 'start'));
      }
      return;
    }
    if (open.kind == 'cli') {
      final opener = widget.onOpenTerminal;
      if (opener != null) {
        opener(open.command);
        return;
      }
      unawaited(
        BaseNavigator.push(
          context,
          PanelBackdrop(
            child: Scaffold(
              title: panelAppName(app.id),
              body: PanelTerminalView(
                serverId: serverId,
                command: open.command,
              ),
            ),
          ),
        ),
      );
      return;
    }
    if (open.kind == 'web') {
      await panelRun(() async {
        final api = await ref.read(panelApiProvider(serverId).future);
        await launchUrl(await api.openApp(app.id));
      });
    }
  }

  Widget _body(PanelApps apps) {
    final l = context.appLocalizations;
    final colors = context.colorScheme;
    final app = apps.apps.where((app) => app.id == widget.appId).firstOrNull;
    if (app == null) {
      return const SizedBox.shrink();
    }
    final job = apps.job;
    final status = _statusOf(context, app);
    final locked = _locked(apps);
    final otherJob = job != null && job.isRunning && job.app != app.id;
    Color? actionColor(String action) => locked
        ? colors.onSurface.opacity38
        : action == 'remove'
        ? colors.error
        : null;
    return Column(
      children: [
        generateSection(
          atTop: true,
          items: [
            DecorationListItem(
              title: Text(l.status),
              trailing: Text(
                apps.supported ? status.text : l.unknown,
                style: TextStyle(color: status.color),
              ),
            ),
            if (app.version.isNotEmpty)
              DecorationListItem(
                title: Text(l.panelAppVersion),
                trailing: Text(app.version),
              ),
            if (app.ports.isNotEmpty)
              DecorationListItem(
                title: Text(l.ports),
                trailing: Text(app.ports.join(', ')),
              ),
            if (app.open != null)
              DecorationListItem(
                title: Text(l.panelAppOpen),
                trailing: const DisclosureIndicator(),
                onPressed: locked ? null : () => unawaited(_openInstalled(app)),
              ),
          ],
          footer: _appDescription(l, app.id),
        ),
        if (app.id == panelHermesId && app.onServer)
          PanelHermesSection(serverId: serverId)
        else if (app.others.isNotEmpty)
          generateSection(
            title: l.panelAppOthers,
            items: [
              for (final copy in app.others)
                DecorationListItem(
                  title: Text(copy.account),
                  trailing: copy.version.isEmpty ? null : Text(copy.version),
                ),
            ],
            footer: l.panelAppOthersTip,
          ),
        if (job != null && job.app == app.id) ..._jobSections(job),
        generateSection(
          items: [
            for (final action in _actionsOf(app))
              DecorationListItem(
                leading: GlyphIcon(
                  panelAppActionGlyph(action),
                  color: actionColor(action),
                ),
                title: Text(
                  panelAppActionLabel(l, action),
                  style: TextStyle(color: actionColor(action)),
                ),
                onPressed: locked ? null : () => _run(app, action),
              ),
          ],
          footer: switch (apps.supported) {
            false => panelAppUnsupportedReason(l, apps.reason),
            true when otherJob => l.panelAppJobBusy,
            true => null,
          },
          last: true,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return _scaffold(
      title: panelAppName(widget.appId),
      builder: _body,
      opensOnHeader: (_) => false,
    );
  }
}
