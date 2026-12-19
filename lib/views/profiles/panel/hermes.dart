import 'dart:async';
import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/panel/apps.dart';
import 'package:fl_clash/views/profiles/panel/common.dart';
import 'package:fl_clash/views/profiles/panel/logs.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _jobPollInterval = Duration(seconds: 2);
const _idlePollInterval = Duration(seconds: 30);
const _maxModel = 128;
const _maxPauseReason = 200;
const panelHermesMaxSoulBytes = 48 << 10;
final _modelName = RegExp(r'^[A-Za-z0-9][A-Za-z0-9._:/@+-]*$');

bool _outdated(Object? error) => error is PanelException && error.isOutdated;

({String text, Color? color}) _gatewayStatus(
  BuildContext context,
  PanelHermesGateway gateway,
) {
  final l = context.appLocalizations;
  final colors = context.colorScheme;
  return switch (gateway.status) {
    'running' => (text: l.running, color: colors.success),
    'failed' => (text: l.panelAppStatusFailed, color: colors.error),
    _ => (text: l.panelAppStatusStopped, color: null),
  };
}

String _agentSummary(BuildContext context, PanelHermesAgent agent) {
  final l = context.appLocalizations;
  final running = agent.gateways.where((g) => g.status == 'running').length;
  return [
    if (agent.paused) l.panelHermesPaused,
    if (agent.model.isNotEmpty) agent.model,
    if (agent.gateways.isEmpty)
      l.panelHermesGatewayMissing
    else
      l.panelHermesGatewaysUp(running, agent.gateways.length),
  ].join(' · ');
}

/// The Hermes Agents the panel found, each opening its own page; shown on the
/// Hermes Agent app's page.
class PanelHermesSection extends ConsumerWidget {
  const PanelHermesSection({super.key, required this.serverId});

  final String serverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.appLocalizations;
    final hermes = ref.watch(panelHermesProvider(serverId));
    final agents = hermes.value?.agents ?? const <PanelHermesAgent>[];
    final error = hermes.hasValue ? null : hermes.error;
    if (error == null && agents.isEmpty) {
      return const SizedBox.shrink();
    }
    return generateSection(
      title: l.panelHermesAgents,
      items: [
        if (error != null)
          DecorationListItem(
            leading: GlyphIcon(
              AppGlyphs.warning,
              color: context.colorScheme.warning,
            ),
            title: Text(
              _outdated(error)
                  ? l.panelHermesOutdated
                  : panelErrorMessage(error),
            ),
          ),
        for (final agent in agents)
          DecorationListItem(
            title: Text(agent.account),
            subtitle: Text(
              _agentSummary(context, agent),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const DisclosureIndicator(),
            onPressed: () => unawaited(
              BaseNavigator.push(
                context,
                PanelHermesView(serverId: serverId, account: agent.account),
              ),
            ),
          ),
      ],
      footer: error == null ? l.panelHermesAgentsTip : null,
    );
  }
}

class PanelHermesView extends ConsumerStatefulWidget {
  const PanelHermesView({
    super.key,
    required this.serverId,
    required this.account,
  });

  final String serverId;
  final String account;

  @override
  ConsumerState<PanelHermesView> createState() => _PanelHermesViewState();
}

class _PanelHermesViewState extends ConsumerState<PanelHermesView>
    with WidgetsBindingObserver, ActivePollingMixin<PanelHermesView> {
  /// The gateway or `pause` a request is out for.
  String? _sending;
  var _loadingSoul = false;

  String get _serverId => widget.serverId;

  bool get _jobRunning =>
      ref.read(panelHermesProvider(_serverId)).value?.job?.isRunning ?? false;

  @override
  Duration get pollInterval =>
      _jobRunning ? _jobPollInterval : _idlePollInterval;

  @override
  bool get pollOnStart => false;

  @override
  Future<void> poll(PollGuard isCurrent) =>
      ref.refresh(panelHermesProvider(_serverId).future);

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      panelHermesProvider(_serverId),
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
        after.target.isEmpty ||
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

  void _refresh() => ref.invalidate(panelHermesProvider(_serverId));

  bool _locked(PanelHermes hermes) =>
      !hermes.supported || _sending != null || (hermes.job?.isRunning ?? false);

  void _openForm(Widget form) {
    unawaited(
      showFormSheet<void>(
        context: context,
        props: SheetProps(backgroundColor: SkyColors.of(context).paper),
        builder: (_) => form,
      ),
    );
  }

  Future<void> _resume() async {
    setState(() => _sending = 'pause');
    await panelRun(
      () => ref
          .read(panelAdminProvider.notifier)
          .resumeHermes(_serverId, widget.account),
    );
    if (mounted) {
      setState(() => _sending = null);
    }
  }

  Future<void> _editSoul() async {
    setState(() => _loadingSoul = true);
    final soul = await globalState.safeRun(
      () => ref.refresh(
        panelHermesSoulProvider(_serverId, widget.account).future,
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() => _loadingSoul = false);
    if (soul != null) {
      _openForm(
        PanelHermesSoulForm(
          serverId: _serverId,
          account: widget.account,
          text: soul.text,
        ),
      );
    }
  }

  Future<void> _runGateway(PanelHermesGateway gateway, String action) async {
    final l = context.appLocalizations;
    if (action == 'stop') {
      final confirmed = await dialogs.showMessage(
        title: panelAppActionLabel(l, action),
        message: TextSpan(text: l.panelHermesGatewayStopConfirm(gateway.unit)),
        confirmText: panelAppActionLabel(l, action),
        destructive: true,
      );
      if (confirmed != true || !mounted) {
        return;
      }
    }
    final admin = ref.read(panelAdminProvider.notifier);
    setState(() => _sending = gateway.unit);
    await panelRun(() async {
      try {
        await admin.runGatewayAction(
          _serverId,
          widget.account,
          gateway.unit,
          action,
        );
      } on PanelException catch (error) {
        final message = switch (error) {
          PanelException(code: 'conflict', field: 'job') => l.panelAppJobBusy,
          PanelException(code: 'conflict', field: 'host') =>
            l.panelAppUnsupported,
          _ => null,
        };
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

  Widget _overview(PanelHermesAgent agent) {
    final l = context.appLocalizations;
    return generateSection(
      atTop: true,
      items: [
        if (agent.version.isNotEmpty)
          DecorationListItem(
            title: Text(l.panelAppVersion),
            trailing: Text(agent.version),
          ),
        DecorationListItem(
          title: Text(l.panelHermesModel),
          subtitle: agent.provider.isEmpty ? null : Text(agent.provider),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Flexible(
                child: Text(
                  agent.model.isEmpty ? l.unknown : agent.model,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const DisclosureIndicator(),
            ],
          ),
          onPressed: () => _openForm(
            PanelHermesModelForm(serverId: _serverId, agent: agent),
          ),
        ),
        DecorationListItem(
          title: Text(l.panelHermesSoul),
          trailing: _loadingSoul
              ? const ActivityIndicator(size: 20)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    if (!agent.soul) Text(l.panelSettingsNotSet),
                    const DisclosureIndicator(),
                  ],
                ),
          onPressed: _loadingSoul ? null : () => unawaited(_editSoul()),
        ),
      ],
      footer: l.panelHermesApplyTip,
    );
  }

  Widget _pause(PanelHermesAgent agent, bool locked) {
    final l = context.appLocalizations;
    final colors = context.colorScheme;
    final busy = _sending == 'pause';
    final color = locked ? colors.onSurface.opacity38 : null;
    return generateSection(
      items: [
        if (agent.paused)
          DecorationListItem(
            leading: GlyphIcon(AppGlyphs.warning, color: colors.warning),
            title: Text(l.panelHermesPaused),
            subtitle: agent.pauseReason.isEmpty
                ? null
                : Text(agent.pauseReason),
          ),
        DecorationListItem(
          leading: busy
              ? const ActivityIndicator(size: 20)
              : GlyphIcon(
                  agent.paused ? AppGlyphs.toggleOn : AppGlyphs.block,
                  color: agent.paused ? color : (color ?? colors.error),
                ),
          title: Text(
            agent.paused ? l.panelHermesResume : l.panelHermesPause,
            style: TextStyle(
              color: agent.paused ? color : (color ?? colors.error),
            ),
          ),
          onPressed: locked
              ? null
              : agent.paused
              ? () => unawaited(_resume())
              : () => _openForm(
                  PanelHermesPauseForm(
                    serverId: _serverId,
                    account: widget.account,
                  ),
                ),
        ),
      ],
      footer: l.panelHermesPauseTip,
    );
  }

  Widget _gateway(
    PanelHermes hermes,
    PanelHermesGateway gateway, {
    required bool locked,
    required bool last,
  }) {
    final l = context.appLocalizations;
    final colors = context.colorScheme;
    final status = _gatewayStatus(context, gateway);
    final job = hermes.job;
    final ownJob =
        job != null && job.app == panelHermesId && job.target == gateway.unit;
    final busy = _sending == gateway.unit || (ownJob && job.isRunning);
    final actionColor = locked ? colors.onSurface.opacity38 : null;
    final actions = gateway.status == 'running'
        ? ['restart', 'stop']
        : ['start'];
    return generateSection(
      title: gateway.unit,
      items: [
        DecorationListItem(
          title: Text(l.status),
          subtitle: gateway.description.isEmpty
              ? null
              : Text(
                  gateway.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
          trailing: busy
              ? const ActivityIndicator(size: 20)
              : Text(status.text, style: TextStyle(color: status.color)),
        ),
        if (ownJob && !job.isRunning && job.state == 'failed')
          DecorationListItem(
            leading: GlyphIcon(AppGlyphs.error, color: colors.error),
            title: Text(panelAppFailedText(l, job)),
            subtitle: job.error.isEmpty ? null : Text(job.error),
          ),
        for (final action in actions)
          DecorationListItem(
            leading: GlyphIcon(panelAppActionGlyph(action), color: actionColor),
            title: Text(
              panelAppActionLabel(l, action),
              style: TextStyle(color: actionColor),
            ),
            onPressed: locked
                ? null
                : () => unawaited(_runGateway(gateway, action)),
          ),
        DecorationListItem(
          leading: const GlyphIcon(AppGlyphs.logs),
          title: Text(l.panelHermesGatewayLog),
          trailing: const DisclosureIndicator(),
          onPressed: () => unawaited(
            BaseNavigator.push(
              context,
              PanelGatewayLogView(
                serverId: _serverId,
                account: widget.account,
                unit: gateway.unit,
              ),
            ),
          ),
        ),
      ],
      footer: last ? l.panelHermesGatewayTip : null,
      last: last,
    );
  }

  Widget _body(PanelHermes hermes) {
    final l = context.appLocalizations;
    final agent = hermes.agents
        .where((agent) => agent.account == widget.account)
        .firstOrNull;
    if (agent == null) {
      return const SizedBox.shrink();
    }
    final locked = _locked(hermes);
    return Column(
      children: [
        _overview(agent),
        _pause(agent, locked),
        if (agent.gateways.isEmpty)
          generateSection(
            title: l.panelHermesGateways,
            items: [
              DecorationListItem(title: Text(l.panelHermesGatewayMissing)),
            ],
            footer: l.panelHermesGatewayNone,
            last: true,
          ),
        for (final (index, gateway) in agent.gateways.indexed)
          _gateway(
            hermes,
            gateway,
            locked: locked,
            last: index == agent.gateways.length - 1,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final hermes = ref.watch(panelHermesProvider(_serverId));
    return PanelBackdrop(
      child: Scaffold(
        backgroundColor: SkyColors.of(context).clear,
        title: l.panelHermesTitle(widget.account),
        iconActions: [
          IconButtonData(
            glyph: AppGlyphs.refresh,
            tooltip: l.refresh,
            onPressed: _refresh,
          ),
        ],
        body: PanelAsyncBody(
          value: hermes,
          onRetry: _refresh,
          builder: (hermes) => ListView(
            padding: context.listInsets.page().copyWith(
              top: context.contentTopPadding,
              bottom: 16 + context.bottomInset,
            ),
            children: [_body(hermes)],
          ),
        ),
      ),
    );
  }
}

/// Saves through [change] and closes once the panel took it; [issue] is this
/// form's own objection, [refusal] its words for what the panel refused.
mixin _HermesForm<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  var _attempted = false;
  var _saving = false;
  Object? _serverError;

  String? issue();

  String? refusal(PanelException error);

  Future<void> change(PanelAdmin admin);

  String? get shownError {
    final own = _attempted ? issue() : null;
    if (own != null) {
      return own;
    }
    final error = _serverError;
    if (error == null) {
      return null;
    }
    return (error is PanelException ? refusal(error) : null) ??
        panelErrorMessage(error);
  }

  void edited() {
    if (_attempted || _serverError != null) {
      setState(() {
        _attempted = false;
        _serverError = null;
      });
    }
  }

  Future<void> save() async {
    if (_saving) {
      return;
    }
    if (issue() != null) {
      setState(() => _attempted = true);
      return;
    }
    final admin = ref.read(panelAdminProvider.notifier);
    setState(() {
      _saving = true;
      _serverError = null;
    });
    final error = await panelFormChange(() => change(admin));
    if (!mounted) {
      return;
    }
    setState(() {
      _saving = false;
      _attempted = true;
      _serverError = error;
    });
    if (error == null && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
    }
  }
}

class PanelHermesModelForm extends ConsumerStatefulWidget {
  const PanelHermesModelForm({
    super.key,
    required this.serverId,
    required this.agent,
  });

  final String serverId;
  final PanelHermesAgent agent;

  @override
  ConsumerState<PanelHermesModelForm> createState() =>
      _PanelHermesModelFormState();
}

class _PanelHermesModelFormState extends ConsumerState<PanelHermesModelForm>
    with _HermesForm<PanelHermesModelForm> {
  late final _model = TextEditingController(text: widget.agent.model);

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  String? issue() {
    final model = _model.text.trim();
    return model.length > _maxModel || !_modelName.hasMatch(model)
        ? context.appLocalizations.panelHermesModelInvalid
        : null;
  }

  @override
  String? refusal(PanelException error) => error.code == 'invalid'
      ? context.appLocalizations.panelHermesModelInvalid
      : null;

  @override
  Future<void> change(PanelAdmin admin) => admin.setHermesModel(
    widget.serverId,
    widget.agent.account,
    _model.text.trim(),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final error = shownError;
    return FormPage(
      title: l.panelHermesModel,
      onSave: save,
      saving: _saving,
      error: error,
      children: [
        generateSection(
          items: [
            FormRow(
              title: l.panelHermesModel,
              invalid: error != null,
              trailing: FormRowTextField(
                controller: _model,
                hintText: 'grok-4',
                autocorrect: false,
                inputFormatters: TextInputLimits.limit(_maxModel),
                onChanged: (_) => edited(),
                onFieldSubmitted: (_) => save(),
              ),
            ),
            if (widget.agent.provider.isNotEmpty)
              FormRow(
                title: l.panelHermesProvider,
                trailing: Text(widget.agent.provider),
              ),
          ],
          footer: l.panelHermesModelTip,
          last: true,
        ),
      ],
    );
  }
}

class PanelHermesPauseForm extends ConsumerStatefulWidget {
  const PanelHermesPauseForm({
    super.key,
    required this.serverId,
    required this.account,
  });

  final String serverId;
  final String account;

  @override
  ConsumerState<PanelHermesPauseForm> createState() =>
      _PanelHermesPauseFormState();
}

class _PanelHermesPauseFormState extends ConsumerState<PanelHermesPauseForm>
    with _HermesForm<PanelHermesPauseForm> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  String? issue() => _reason.text.trim().runes.length > _maxPauseReason
      ? context.appLocalizations.panelHermesPauseReasonInvalid
      : null;

  @override
  String? refusal(PanelException error) => error.code == 'invalid'
      ? context.appLocalizations.panelHermesPauseReasonInvalid
      : null;

  @override
  Future<void> change(PanelAdmin admin) =>
      admin.pauseHermes(widget.serverId, widget.account, _reason.text.trim());

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final error = shownError;
    return FormPage(
      title: l.panelHermesPause,
      saveLabel: l.panelHermesPause,
      onSave: save,
      saving: _saving,
      error: error,
      children: [
        generateSection(
          items: [
            FormRow(
              title: l.panelHermesPauseReason,
              invalid: error != null,
              trailing: FormRowTextField(
                controller: _reason,
                hintText: l.panelHermesPauseReasonHint,
                inputFormatters: TextInputLimits.limit(_maxPauseReason),
                onChanged: (_) => edited(),
                onFieldSubmitted: (_) => save(),
              ),
            ),
          ],
          footer: l.panelHermesPauseTip,
          last: true,
        ),
      ],
    );
  }
}

class PanelHermesSoulForm extends ConsumerStatefulWidget {
  const PanelHermesSoulForm({
    super.key,
    required this.serverId,
    required this.account,
    required this.text,
  });

  final String serverId;
  final String account;
  final String text;

  @override
  ConsumerState<PanelHermesSoulForm> createState() =>
      _PanelHermesSoulFormState();
}

class _PanelHermesSoulFormState extends ConsumerState<PanelHermesSoulForm>
    with _HermesForm<PanelHermesSoulForm> {
  late final _text = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  String? issue() {
    final text = _text.text;
    return utf8.encode(text).length > panelHermesMaxSoulBytes ||
            text.contains('\u0000')
        ? context.appLocalizations.panelHermesSoulTooLong
        : null;
  }

  @override
  String? refusal(PanelException error) => switch (error) {
    PanelException(code: 'invalid') =>
      context.appLocalizations.panelHermesSoulTooLong,
    PanelException(code: 'conflict', field: 'state') =>
      context.appLocalizations.panelHermesSoulRefused,
    _ => null,
  };

  @override
  Future<void> change(PanelAdmin admin) =>
      admin.setHermesSoul(widget.serverId, widget.account, _text.text);

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final error = shownError;
    return FormPage(
      title: l.panelHermesSoul,
      onSave: save,
      saving: _saving,
      error: error,
      children: [
        generateSection(
          items: [
            DecorationListItem(
              invalid: error != null,
              title: TextField(
                controller: _text,
                minLines: 12,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                style: AppTextStyle.footnote.of(context).toJetBrainsMono,
                onChanged: (_) => edited(),
                decoration: InputDecoration.collapsed(
                  border: const NoInputBorder(),
                  hintText: l.panelHermesSoulHint,
                ),
              ),
            ),
          ],
          footer: l.panelHermesSoulTip,
          last: true,
        ),
      ],
    );
  }
}
