import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/mintyx_deploy.dart';
import 'package:fl_clash/common/pairing_inbox.dart';
import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/secret_store.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/panel_account.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/providers/panel_overview.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/panel/common.dart';
import 'package:fl_clash/views/profiles/panel_server.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class MintyxDeployRunner {
  Future<MintyxDeployResult> deploy(
    MintyxDeployRequest request, {
    MintyxStepReport? onStep,
    MintyxHostKeyPrompt? onHostKeyChanged,
    PairingHandler? onPair,
  });

  Future<MintyxRepairResult> repairPairing(
    MintyxRepairRequest request, {
    MintyxHostKeyPrompt? onHostKeyChanged,
    required PairingHandler onPair,
  });

  Future<MintyxUpgradeResult> upgradeServer(
    MintyxUpgradeRequest request, {
    MintyxHostKeyPrompt? onHostKeyChanged,
  });

  Future<MintyxResetPasswordResult> resetPassword({
    required String host,
    int port = 22,
    String user = 'root',
    required MintyxSshAuth auth,
    bool disableTotp = false,
    MintyxHostKeyPrompt? onHostKeyChanged,
  });
}

class _DefaultMintyxDeployRunner implements MintyxDeployRunner {
  const _DefaultMintyxDeployRunner();

  @override
  Future<MintyxDeployResult> deploy(
    MintyxDeployRequest request, {
    MintyxStepReport? onStep,
    MintyxHostKeyPrompt? onHostKeyChanged,
    PairingHandler? onPair,
  }) {
    return MintyxDeployer().deploy(
      request,
      onStep: onStep,
      onHostKeyChanged: onHostKeyChanged,
      onPair: onPair,
    );
  }

  @override
  Future<MintyxRepairResult> repairPairing(
    MintyxRepairRequest request, {
    MintyxHostKeyPrompt? onHostKeyChanged,
    required PairingHandler onPair,
  }) {
    return MintyxDeployer().repairPairing(
      request,
      onHostKeyChanged: onHostKeyChanged,
      onPair: onPair,
    );
  }

  @override
  Future<MintyxUpgradeResult> upgradeServer(
    MintyxUpgradeRequest request, {
    MintyxHostKeyPrompt? onHostKeyChanged,
  }) {
    return MintyxDeployer().upgradeServer(
      request,
      onHostKeyChanged: onHostKeyChanged,
    );
  }

  @override
  Future<MintyxResetPasswordResult> resetPassword({
    required String host,
    int port = 22,
    String user = 'root',
    required MintyxSshAuth auth,
    bool disableTotp = false,
    MintyxHostKeyPrompt? onHostKeyChanged,
  }) {
    return MintyxDeployer().resetPassword(
      host: host,
      port: port,
      user: user,
      auth: auth,
      disableTotp: disableTotp,
      onHostKeyChanged: onHostKeyChanged,
    );
  }
}

final mintyxDeployRunnerProvider = Provider<MintyxDeployRunner>(
  (ref) => const _DefaultMintyxDeployRunner(),
);

Future<void> showDeployPanelServerSheet(
  BuildContext context, {
  bool closeCallerOnSuccess = false,
}) async {
  final navigator = Navigator.of(context);
  final inPopup = closeCallerOnSuccess && ModalRoute.of(context) is PopupRoute;
  final outcome = await showFormSheet<String>(
    context: context,
    props: SheetProps(backgroundColor: SkyColors.of(context).paper),
    builder: (_) => const DeployPanelServerSheet(),
  );
  if (outcome == null) {
    return;
  }
  if (inPopup && context.mounted) {
    navigator.pop();
  }
  if (outcome.isNotEmpty && navigator.mounted) {
    unawaited(
      BaseNavigator.push(navigator.context, PanelServerView(serverId: outcome)),
    );
  }
}

Future<bool> showRepairPanelServerSheet(
  BuildContext context,
  PanelServer server,
) async {
  final repaired = await showFormSheet<bool>(
    context: context,
    props: SheetProps(backgroundColor: SkyColors.of(context).paper),
    builder: (_) => RepairPanelServerSheet(server: server),
  );
  return repaired == true;
}

Future<MintyxUpgradeResult?> showUpgradePanelServerSheet(
  BuildContext context,
  PanelServer server,
) {
  return showFormSheet<MintyxUpgradeResult>(
    context: context,
    props: SheetProps(backgroundColor: SkyColors.of(context).paper),
    builder: (_) => UpgradePanelServerSheet(server: server),
  );
}

Future<MintyxResetPasswordResult?> showResetPanelPasswordSheet(
  BuildContext context,
  PanelServer server,
) {
  return showFormSheet<MintyxResetPasswordResult>(
    context: context,
    props: SheetProps(backgroundColor: SkyColors.of(context).paper),
    builder: (_) => ResetPanelPasswordSheet(server: server),
  );
}

String mintyxDeployStepLabel(MintyxDeployStep step, AppLocalizations l) =>
    switch (step) {
      MintyxDeployStep.inspect => l.mintyxStepInspect,
      MintyxDeployStep.panel => l.mintyxStepPanel,
      MintyxDeployStep.xray => l.mintyxStepXray,
      MintyxDeployStep.service => l.mintyxStepService,
      MintyxDeployStep.setup => l.mintyxStepSetup,
      MintyxDeployStep.line => l.mintyxStepLine,
      MintyxDeployStep.firewall => l.mintyxStepFirewall,
      MintyxDeployStep.myntra => l.mintyxStepMyntra,
    };

String mintyxDeployErrorMessage(Object error, AppLocalizations l) {
  if (error is! MintyxDeployException) {
    return userFacingErrorMessage(error, l);
  }
  final detail = error.message.trim();
  return switch (error.code) {
    MintyxDeployErrorCode.invalidInput =>
      detail.isEmpty ? l.mintyxErrorUnknown : l.mintyxErrorInvalidInput(detail),
    MintyxDeployErrorCode.unreachable => l.mintyxErrorUnreachable,
    MintyxDeployErrorCode.authFailed => l.mintyxErrorAuthFailed,
    MintyxDeployErrorCode.hostKeyChanged => l.mintyxErrorHostKeyChanged,
    MintyxDeployErrorCode.needsRoot => l.mintyxErrorNeedsRoot,
    MintyxDeployErrorCode.passphraseRequired => l.mintyxErrorPassphraseRequired,
    MintyxDeployErrorCode.passphraseWrong => l.mintyxErrorPassphraseWrong,
    MintyxDeployErrorCode.badKey => l.mintyxErrorBadKey,
    MintyxDeployErrorCode.unsupportedServer => l.mintyxErrorUnsupportedServer(
      detail.isEmpty ? '?' : detail,
    ),
    MintyxDeployErrorCode.noPayload => l.mintyxErrorNoPayload,
    MintyxDeployErrorCode.uploadCorrupt => l.mintyxErrorUploadCorrupt,
    MintyxDeployErrorCode.noCoverSite => l.mintyxErrorNoCoverSite,
    MintyxDeployErrorCode.panelNotAnswering => l.mintyxErrorPanelNotAnswering,
    MintyxDeployErrorCode.panelTaken => l.mintyxErrorPanelTaken,
    MintyxDeployErrorCode.panelError =>
      detail.isEmpty ? l.mintyxErrorUnknown : l.mintyxErrorPanel(detail),
    MintyxDeployErrorCode.notDeployed => l.mintyxErrorNotDeployed,
    MintyxDeployErrorCode.panelTooOld => l.mintyxErrorPanelTooOld,
    MintyxDeployErrorCode.tooManyTokens => l.mintyxErrorTooManyTokens,
    MintyxDeployErrorCode.panelServesTls => l.mintyxErrorPanelServesTls,
    MintyxDeployErrorCode.sshdForwardingDisabled =>
      l.mintyxErrorSshdForwardingDisabled,
    MintyxDeployErrorCode.linkVerifyFailed => l.mintyxErrorLinkVerifyFailed,
    MintyxDeployErrorCode.pairingFailed => l.mintyxErrorPairingFailed,
    MintyxDeployErrorCode.timeout => l.mintyxErrorTimeout,
    MintyxDeployErrorCode.canceled => l.mintyxErrorCanceled,
    MintyxDeployErrorCode.unknown =>
      detail.isEmpty ? l.mintyxErrorUnknown : detail,
  };
}

final _hexFingerprint = RegExp(r'^[0-9a-fA-F]{64}$');
final _whitespace = RegExp(r'[\s\x00-\x1f\x7f]');
final _domainLabel = RegExp(r'^[a-z0-9-]{1,63}$');
final _allDigits = RegExp(r'^[0-9]+$');

String _shownHostKey(String? fingerprint, AppLocalizations l) {
  final trimmed = (fingerprint ?? '').trim();
  if (trimmed.isEmpty) {
    return l.panelSettingsNotSet;
  }
  return _hexFingerprint.hasMatch(trimmed)
      ? formatFingerprint(trimmed)
      : trimmed;
}

String _formatHostEndpoint(String host, int port) {
  final formattedHost = host.contains(':') && !host.startsWith('[')
      ? '[$host]'
      : host;
  return port == 22 ? formattedHost : '$formattedHost:$port';
}

Future<bool> confirmMintyxHostKeyChange({
  required String host,
  required int port,
  required String keyType,
  required String fingerprint,
  String? previousFingerprint,
}) async {
  final l = currentAppLocalizations;
  final accepted = await dialogs.showMessage(
    title: l.mintyxHostKeyChangedTitle,
    message: TextSpan(
      text: l.mintyxHostKeyChangedDesc(
        _formatHostEndpoint(host, port),
        keyType,
        _shownHostKey(previousFingerprint, l),
        _shownHostKey(fingerprint, l),
      ),
    ),
    confirmText: l.replace,
    destructive: true,
  );
  return accepted == true;
}

bool _isValidDomain(String domain) {
  if (domain.isEmpty || domain.length > 253 || !domain.contains('.')) {
    return false;
  }
  final labels = domain.split('.');
  if (labels.length < 2 || _allDigits.hasMatch(labels.last)) {
    return false;
  }
  return labels.every(
    (label) =>
        _domainLabel.hasMatch(label) &&
        !label.startsWith('-') &&
        !label.endsWith('-'),
  );
}

Future<({String? tokenSha256, String? publicKey})> _previousCredentialsFor(
  WidgetRef ref, {
  required String host,
  required int port,
  String? preferredServerId,
}) async {
  final store = ref.read(secretStoreProvider);
  if (store == null) {
    return (tokenSha256: null, publicKey: null);
  }
  final servers = await ref.read(panelServersProvider.notifier).ensureLoaded();
  final lower = host.toLowerCase();
  PanelServer? existing;
  if (preferredServerId != null) {
    existing = servers.firstWhereOrNull((s) => s.id == preferredServerId);
  }
  existing ??= servers.firstWhereOrNull(
    (s) =>
        s.isSsh &&
        normalizeSshHost(s.sshHost)?.toLowerCase() == lower &&
        s.sshPort == port,
  );
  if (existing == null) {
    return (tokenSha256: null, publicKey: null);
  }
  try {
    final secrets = PanelSecrets.decode(await store.read(existing.id));
    return previousPairingCredentialsOf(secrets);
  } on SecretStoreException {
    return (tokenSha256: null, publicKey: null);
  }
}

PairingHandler _pairingHandlerOf(WidgetRef ref) {
  return (req) async {
    final res = await ref
        .read(panelActionsProvider.notifier)
        .pairFromInbox(req);
    ref
      ..invalidate(panelHostHealthProvider(res.server.id))
      ..invalidate(panelReachStatusProvider(res.server.id));
    return (serverId: res.server.id, importedLinks: res.importedLinks);
  };
}

enum _SshAuthMode { password, privateKey }

typedef _ValidatedSshInput = ({
  String host,
  int port,
  String user,
  MintyxSshAuth auth,
});

class _SshInputControllers {
  _SshInputControllers({
    String initialHost = '',
    int initialPort = 22,
    String initialUser = 'root',
  }) : host = TextEditingController(text: initialHost),
       port = TextEditingController(text: '$initialPort'),
       user = TextEditingController(text: initialUser),
       password = TextEditingController(),
       privateKey = TextEditingController(),
       passphrase = TextEditingController();

  final TextEditingController host;
  final TextEditingController port;
  final TextEditingController user;
  final TextEditingController password;
  final TextEditingController privateKey;
  final TextEditingController passphrase;
  var authMode = _SshAuthMode.password;

  ({_ValidatedSshInput? value, String? error}) validate(AppLocalizations l) {
    final normalizedHost = normalizeSshHost(host.text);
    if (normalizedHost == null) {
      return (value: null, error: l.mintyxInvalidHost);
    }
    final portText = port.text.trim();
    final parsedPort = portText.isEmpty ? 22 : int.tryParse(portText);
    if (parsedPort == null || parsedPort < 1 || parsedPort > 65535) {
      return (value: null, error: l.mintyxInvalidPort);
    }
    final trimmedUser = user.text.trim();
    if (trimmedUser.isEmpty || _whitespace.hasMatch(trimmedUser)) {
      return (value: null, error: l.mintyxInvalidUser);
    }
    final MintyxSshAuth auth;
    switch (authMode) {
      case _SshAuthMode.password:
        if (password.text.isEmpty) {
          return (value: null, error: l.mintyxPasswordRequired);
        }
        auth = MintyxPasswordAuth(password.text);
      case _SshAuthMode.privateKey:
        final pem = privateKey.text.trim();
        if (pem.isEmpty) {
          return (value: null, error: l.mintyxPrivateKeyRequired);
        }
        final phrase = passphrase.text;
        auth = MintyxKeyAuth(
          privateKeyPem: pem,
          passphrase: phrase.isEmpty ? null : phrase,
        );
    }
    return (
      value: (
        host: normalizedHost,
        port: parsedPort,
        user: trimmedUser,
        auth: auth,
      ),
      error: null,
    );
  }

  void dispose() {
    password.clear();
    privateKey.clear();
    passphrase.clear();
    host.dispose();
    port.dispose();
    user.dispose();
    password.dispose();
    privateKey.dispose();
    passphrase.dispose();
  }
}

Widget _skyTextField(
  BuildContext context, {
  required TextEditingController controller,
  required String hint,
  bool enabled = true,
  bool autofocus = false,
  bool monospace = false,
  int minLines = 1,
  int? maxLines = 1,
  TextInputType? keyboardType,
  List<TextInputFormatter>? inputFormatters,
  ValueChanged<String>? onChanged,
}) {
  final colors = SkyColors.of(context);
  final baseStyle = monospace
      ? AppTextStyle.footnote.of(context).toJetBrainsMono
      : AppTextStyle.callout.of(context);
  return FilledInputTheme(
    borderRadius: AppRadius.lg,
    fillColor: colors.well,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: TextField(
      controller: controller,
      enabled: enabled,
      autofocus: autofocus,
      autocorrect: false,
      minLines: minLines,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      style: baseStyle.copyWith(color: colors.ink),
      decoration: InputDecoration(hintText: hint),
    ),
  );
}

Widget _skySecretField(
  BuildContext context, {
  required TextEditingController controller,
  required String hint,
  ValueChanged<String>? onSubmitted,
}) {
  final colors = SkyColors.of(context);
  return FilledInputTheme(
    borderRadius: AppRadius.lg,
    fillColor: colors.well,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: SecretTextFormField(
      controller: controller,
      decoration: InputDecoration(hintText: hint),
      textInputAction: TextInputAction.done,
      onFieldSubmitted: onSubmitted,
    ),
  );
}

Widget _skyPillButton(
  BuildContext context, {
  required Glyph glyph,
  required String label,
  required VoidCallback? onPressed,
}) {
  final colors = SkyColors.of(context);
  return SizedBox(
    height: 34,
    child: PressSurface(
      fill: colors.well,
      shape: AppShape.full,
      look: PressLook.tint,
      foreground: colors.ink,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          GlyphIcon(glyph, size: 16, color: colors.ink),
          Text(
            label,
            style: AppTextStyle.footnote
                .of(context)
                .copyWith(color: colors.ink),
          ),
        ],
      ),
    ),
  );
}

Widget _skyNote(
  BuildContext context, {
  required Glyph glyph,
  required String text,
  required Color color,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 1),
        child: GlyphIcon(glyph, size: 15, color: color),
      ),
      Expanded(
        child: Text(
          text,
          style: AppTextStyle.footnote.of(context).copyWith(color: color),
        ),
      ),
    ],
  );
}

Widget _skyToggleWell(
  BuildContext context, {
  required String title,
  String? subtitle,
  required bool value,
  required ValueChanged<bool>? onChanged,
}) {
  final colors = SkyColors.of(context);
  return PressSurface(
    fill: colors.well,
    shape: AppShape.lg,
    look: PressLook.ink,
    foreground: colors.ink,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    onPressed: onChanged == null ? null : () => onChanged(!value),
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                title,
                style: AppTextStyle.callout
                    .of(context)
                    .copyWith(color: colors.ink),
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: AppTextStyle.footnote
                      .of(context)
                      .copyWith(color: colors.inkMuted),
                ),
            ],
          ),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    ),
  );
}

class _SshConnectionSection extends StatelessWidget {
  const _SshConnectionSection({
    required this.controllers,
    required this.width,
    required this.busy,
    required this.autofocusHost,
    required this.onChanged,
    required this.onAuthModeChanged,
    required this.onSubmit,
  });

  final _SshInputControllers controllers;
  final double width;
  final bool busy;
  final bool autofocusHost;
  final VoidCallback onChanged;
  final ValueChanged<_SshAuthMode> onAuthModeChanged;
  final VoidCallback onSubmit;

  Future<void> _pasteKey() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim();
    if (text == null || text.isEmpty) {
      return;
    }
    controllers.privateKey.text = text;
    onChanged();
  }

  Future<void> _importKeyFile() async {
    final file = await globalState.safeRun(picker.pickerFile);
    if (file == null) {
      return;
    }
    final bytes = await globalState.safeRun(file.readBytes);
    if (bytes == null || bytes.isEmpty) {
      return;
    }
    controllers.privateKey.text = utf8
        .decode(bytes, allowMalformed: true)
        .trim();
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final hostField = _skyTextField(
      context,
      controller: controllers.host,
      hint: l.mintyxServerHostHint,
      enabled: !busy,
      autofocus: autofocusHost,
      keyboardType: TextInputType.url,
      onChanged: (_) => onChanged(),
    );
    final portField = _skyTextField(
      context,
      controller: controllers.port,
      hint: l.mintyxSshPortHint,
      enabled: !busy,
      keyboardType: TextInputType.number,
      inputFormatters: TextInputLimits.digitsOnly(TextInputLimits.port),
      onChanged: (_) => onChanged(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (width >= 360)
          Row(
            spacing: 10,
            children: [
              Expanded(child: hostField),
              SizedBox(width: 104, child: portField),
            ],
          )
        else ...[
          hostField,
          portField,
        ],
        _skyTextField(
          context,
          controller: controllers.user,
          hint: l.mintyxSshUserHint,
          enabled: !busy,
          onChanged: (_) => onChanged(),
        ),
        IgnorePointer(
          ignoring: busy,
          child: SkySegmented<_SshAuthMode>(
            values: _SshAuthMode.values,
            selected: controllers.authMode,
            labelOf: (mode) => switch (mode) {
              _SshAuthMode.password => l.password,
              _SshAuthMode.privateKey => l.mintyxAuthPrivateKey,
            },
            onChanged: onAuthModeChanged,
          ),
        ),
        if (controllers.authMode == _SshAuthMode.password)
          IgnorePointer(
            ignoring: busy,
            child: _skySecretField(
              context,
              controller: controllers.password,
              hint: l.mintyxSshPasswordHint,
              onSubmitted: (_) => onSubmit(),
            ),
          )
        else ...[
          _skyTextField(
            context,
            controller: controllers.privateKey,
            hint: l.mintyxPrivateKeyHint,
            enabled: !busy,
            monospace: true,
            minLines: 3,
            maxLines: 6,
            keyboardType: TextInputType.multiline,
            onChanged: (_) => onChanged(),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _skyPillButton(
                context,
                glyph: AppGlyphs.paste,
                label: l.paste,
                onPressed: busy ? null : _pasteKey,
              ),
              _skyPillButton(
                context,
                glyph: AppGlyphs.importFile,
                label: l.mintyxImportKeyFile,
                onPressed: busy ? null : _importKeyFile,
              ),
            ],
          ),
          IgnorePointer(
            ignoring: busy,
            child: _skySecretField(
              context,
              controller: controllers.passphrase,
              hint: l.mintyxKeyPassphraseHint,
              onSubmitted: (_) => onSubmit(),
            ),
          ),
        ],
      ],
    );
  }
}

class _AdminCredentialsCard extends StatelessWidget {
  const _AdminCredentialsCard({
    required this.adminUser,
    required this.adminPassword,
  });

  final String adminUser;
  final String adminPassword;

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final colors = SkyColors.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(color: colors.well, shape: AppShape.lg),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Row(
              spacing: 6,
              children: [
                GlyphIcon(AppGlyphs.key, size: 16, color: colors.accent),
                Expanded(
                  child: Text(
                    l.mintyxAdminCredentials,
                    style: AppTextStyle.subheadline
                        .of(context, emphasized: true)
                        .copyWith(color: colors.ink),
                  ),
                ),
              ],
            ),
            Text(
              l.mintyxAdminPasswordOnceNote,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colors.accent),
            ),
            Row(
              children: [
                Text(
                  '${l.username}: ',
                  style: AppTextStyle.footnote
                      .of(context)
                      .copyWith(color: colors.inkMuted),
                ),
                Expanded(
                  child: SelectableText(
                    adminUser.isEmpty ? 'admin' : adminUser,
                    style: AppTextStyle.footnote
                        .of(context, emphasized: true)
                        .toJetBrainsMono
                        .copyWith(color: colors.ink),
                  ),
                ),
              ],
            ),
            DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.paper,
                shape: AppShape.md,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: SelectableText(
                        adminPassword,
                        style: AppTextStyle.callout
                            .of(context, emphasized: true)
                            .toJetBrainsMono
                            .copyWith(color: colors.ink),
                      ),
                    ),
                    _skyPillButton(
                      context,
                      glyph: AppGlyphs.copy,
                      label: l.mintyxCopyPassword,
                      onPressed: () => dialogs.copy(adminPassword),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

typedef _StepProgressEntry = ({MintyxStepStatus status, String detail});

class DeployPanelServerSheet extends ConsumerStatefulWidget {
  const DeployPanelServerSheet({super.key});

  @override
  ConsumerState<DeployPanelServerSheet> createState() =>
      _DeployPanelServerSheetState();
}

class _DeployPanelServerSheetState
    extends ConsumerState<DeployPanelServerSheet> {
  final _ssh = _SshInputControllers();
  final _serverName = TextEditingController();
  final _domain = TextEditingController();
  var _region = '';
  var _showAdvanced = false;
  var _skipFirstLine = false;
  var _busy = false;
  String? _error;
  MintyxDeployResult? _result;
  MintyxDeployResult? _partialResult;
  Map<MintyxDeployStep, _StepProgressEntry>? _steps;

  @override
  void dispose() {
    _ssh.dispose();
    _serverName.dispose();
    _domain.dispose();
    super.dispose();
  }

  void _clearFeedback() {
    if (_error != null) {
      setState(() => _error = null);
    }
  }

  Future<void> _pickRegion() async {
    if (_busy) {
      return;
    }
    final l = context.appLocalizations;
    final options = ['', ...mintyxRegions];
    final current = _region;
    final picked = await showNestedSheet<String>(
      context,
      builder: (sheetContext) => SelectionSheet<String>(
        title: l.panelSettingsRegion,
        sections: [SelectionSection(items: options)],
        labelBuilder: (code) => panelRegionLabel(l, code),
        selectedOf: (_) => current,
        onSelected: (code) => Navigator.of(sheetContext).pop(code),
      ),
    );
    if (picked != null && mounted && picked != _region) {
      setState(() => _region = picked);
    }
  }

  void _handleStep(
    MintyxDeployStep step,
    MintyxStepStatus status,
    String detail,
  ) {
    if (!mounted) {
      return;
    }
    setState(() {
      final next = Map<MintyxDeployStep, _StepProgressEntry>.of(
        _steps ?? _initialSteps(),
      );
      next[step] = (status: status, detail: detail);
      _steps = next;
    });
  }

  Map<MintyxDeployStep, _StepProgressEntry> _initialSteps() => {
    for (final step in MintyxDeployStep.values)
      step: (status: MintyxStepStatus.pending, detail: ''),
  };

  Future<void> _submit() async {
    if (_busy) {
      return;
    }
    final l = context.appLocalizations;
    final (:value, :error) = _ssh.validate(l);
    if (value == null) {
      setState(() => _error = error);
      return;
    }
    final cleanedDomain = _domain.text
        .trim()
        .replaceAll(RegExp(r'\.+$'), '')
        .toLowerCase();
    if (cleanedDomain.isNotEmpty && !_isValidDomain(cleanedDomain)) {
      setState(() => _error = l.panelSettingsPublicHostInvalid);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
      _result = null;
      _partialResult = null;
      _steps = _initialSteps();
    });

    try {
      final previous = await _previousCredentialsFor(
        ref,
        host: value.host,
        port: value.port,
      );
      final request = MintyxDeployRequest(
        host: value.host,
        port: value.port,
        user: value.user,
        auth: value.auth,
        serverName: _serverName.text.trim(),
        region: _region,
        domain: cleanedDomain,
        skipFirstLine: _skipFirstLine,
        previousTokenSha256: previous.tokenSha256,
        previousPublicKey: previous.publicKey,
      );
      final result = await ref
          .read(mintyxDeployRunnerProvider)
          .deploy(
            request,
            onStep: _handleStep,
            onHostKeyChanged: confirmMintyxHostKeyChange,
            onPair: _pairingHandlerOf(ref),
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _result = result;
      });
    } on MintyxDeployException catch (e) {
      commonPrint.log(
        'deploy panel server failed: ${e.code.name}',
        logLevel: LogLevel.warning,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _partialResult = e.partialResult;
        _error = mintyxDeployErrorMessage(e, l);
      });
    } catch (e) {
      commonPrint.log(
        'deploy panel server failed: ${compactError(e)}',
        logLevel: LogLevel.warning,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _error = mintyxDeployErrorMessage(e, l);
      });
    }
  }

  Widget _buildStepList(
    BuildContext context,
    Map<MintyxDeployStep, _StepProgressEntry> steps,
  ) {
    final l = context.appLocalizations;
    final colors = SkyColors.of(context);
    final successColor = context.colorScheme.success;
    return DecoratedBox(
      decoration: ShapeDecoration(color: colors.well, shape: AppShape.lg),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            for (final step in MintyxDeployStep.values)
              _buildStepRow(
                context,
                label: mintyxDeployStepLabel(step, l),
                entry:
                    steps[step] ??
                    (status: MintyxStepStatus.pending, detail: ''),
                colors: colors,
                successColor: successColor,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepRow(
    BuildContext context, {
    required String label,
    required _StepProgressEntry entry,
    required SkyColors colors,
    required Color successColor,
  }) {
    final leading = switch (entry.status) {
      MintyxStepStatus.pending => DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.inkMuted.withValues(alpha: 0.35),
          shape: AppShape.circle,
        ),
        child: const SizedBox.square(dimension: 8),
      ),
      MintyxStepStatus.running => const RepaintBoundary(
        child: ActivityIndicator(size: 16),
      ),
      MintyxStepStatus.done => GlyphIcon(
        AppGlyphs.checkCircle,
        size: 16,
        color: successColor,
      ),
      MintyxStepStatus.skipped => GlyphIcon(
        AppGlyphs.removeCircle,
        size: 16,
        color: colors.inkMuted,
      ),
      MintyxStepStatus.failed => GlyphIcon(
        AppGlyphs.error,
        size: 16,
        color: colors.danger,
      ),
    };
    final textColor = switch (entry.status) {
      MintyxStepStatus.pending || MintyxStepStatus.skipped => colors.inkMuted,
      MintyxStepStatus.failed => colors.danger,
      MintyxStepStatus.running || MintyxStepStatus.done => colors.ink,
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        SizedBox(width: 18, height: 18, child: Center(child: leading)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                label,
                style: AppTextStyle.footnote
                    .of(
                      context,
                      emphasized: entry.status == MintyxStepStatus.running,
                    )
                    .copyWith(color: textColor),
              ),
              if (entry.detail.trim().isNotEmpty)
                Text(
                  entry.detail.trim(),
                  style: AppTextStyle.caption1
                      .of(context)
                      .copyWith(color: colors.inkMuted),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResultBody(BuildContext context, MintyxDeployResult result) {
    final l = context.appLocalizations;
    final colors = SkyColors.of(context);
    final successColor = context.colorScheme.success;
    final pairedId = result.pairedServerId;
    final hasPassword = result.adminPassword.isNotEmpty;
    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(
        20,
        context.contentTopPadding,
        20,
        20 + context.bottomInset,
      ),
      children: [
        Row(
          spacing: 8,
          children: [
            GlyphIcon(AppGlyphs.checkCircle, size: 20, color: successColor),
            Expanded(
              child: Text(
                result.alreadyDeployed
                    ? l.mintyxAlreadyDeployedTitle
                    : l.mintyxDeploySuccessTitle,
                style: AppTextStyle.headline
                    .of(context)
                    .copyWith(color: colors.ink),
              ),
            ),
          ],
        ),
        if (result.alreadyDeployed && !hasPassword) ...[
          const SizedBox(height: 10),
          Text(
            l.mintyxAlreadyDeployedNote,
            style: AppTextStyle.footnote
                .of(context)
                .copyWith(color: colors.inkMuted),
          ),
        ],
        if (hasPassword) ...[
          const SizedBox(height: 14),
          _AdminCredentialsCard(
            adminUser: result.adminUser,
            adminPassword: result.adminPassword,
          ),
        ],
        const SizedBox(height: 14),
        DecoratedBox(
          decoration: ShapeDecoration(color: colors.well, shape: AppShape.lg),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                if (pairedId != null && pairedId.isNotEmpty)
                  _skyNote(
                    context,
                    glyph: AppGlyphs.verified,
                    text: [
                      l.mintyxPairedStatus,
                      if (result.importedLinks > 0)
                        l.serverLinksCount(result.importedLinks),
                    ].join(' · '),
                    color: successColor,
                  ),
                if (result.lineSkipped)
                  _skyNote(
                    context,
                    glyph: AppGlyphs.info,
                    text: l.mintyxLineSkippedNote,
                    color: colors.inkMuted,
                  ),
                if (result.lineName case final lineName?
                    when lineName.isNotEmpty)
                  _skyNote(
                    context,
                    glyph: AppGlyphs.link,
                    text: result.port == null
                        ? lineName
                        : '$lineName · ${result.port}',
                    color: colors.ink,
                  ),
                if (result.domainLines.trim().isNotEmpty)
                  _skyNote(
                    context,
                    glyph: AppGlyphs.certificate,
                    text: [
                      result.domainLines.trim(),
                      if (result.naivePort != null)
                        'NaiveProxy ${result.naivePort}',
                      if (result.hysteria2Port != null)
                        'Hysteria2 ${result.hysteria2Port}',
                    ].join(' · '),
                    color: colors.ink,
                  ),
                if (result.domainError case final domainError?
                    when domainError.trim().isNotEmpty)
                  _skyNote(
                    context,
                    glyph: AppGlyphs.warning,
                    text: domainError.trim(),
                    color: colors.danger,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 10,
          children: [
            if (pairedId != null && pairedId.isNotEmpty) ...[
              _skyPillButton(
                context,
                glyph: AppGlyphs.check,
                label: l.done,
                onPressed: () => Navigator.of(context).pop(''),
              ),
              SkyButton(
                label: l.mintyxOpenServer,
                onPressed: () => Navigator.of(context).pop(pairedId),
              ),
            ] else
              SkyButton(
                label: l.done,
                onPressed: () => Navigator.of(context).pop(''),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final colors = SkyColors.of(context);
    final result = _result;
    if (result != null) {
      return Scaffold(
        title: l.mintyxDeployTitle,
        body: _buildResultBody(context, result),
      );
    }
    final partial = _partialResult;
    final steps = _steps;
    final error = _error;
    return Scaffold(
      title: l.mintyxDeployTitle,
      body: WidthBuilder(
        builder: (context, width) => ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(
            20,
            context.contentTopPadding,
            20,
            20 + context.bottomInset,
          ),
          children: [
            Text(
              l.mintyxDeploySubtitle,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colors.inkMuted),
            ),
            const SizedBox(height: 14),
            _SshConnectionSection(
              controllers: _ssh,
              width: width,
              busy: _busy,
              autofocusHost: true,
              onChanged: _clearFeedback,
              onAuthModeChanged: (mode) => setState(() {
                _ssh.authMode = mode;
                _error = null;
              }),
              onSubmit: _submit,
            ),
            const SizedBox(height: 10),
            PressSurface(
              fill: colors.well,
              shape: AppShape.lg,
              look: PressLook.ink,
              foreground: colors.ink,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onPressed: _busy ? null : _pickRegion,
              child: Row(
                spacing: 8,
                children: [
                  Text(
                    l.panelSettingsRegion,
                    style: AppTextStyle.callout
                        .of(context)
                        .copyWith(color: colors.ink),
                  ),
                  Expanded(
                    child: Text(
                      panelRegionLabel(l, _region),
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.callout
                          .of(context)
                          .copyWith(color: colors.inkMuted),
                    ),
                  ),
                  GlyphIcon(
                    AppGlyphs.chevronDown,
                    size: 16,
                    color: colors.inkMuted,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _skyTextField(
              context,
              controller: _serverName,
              hint: l.mintyxServerNameHint,
              enabled: !_busy,
              onChanged: (_) => _clearFeedback(),
            ),
            const SizedBox(height: 10),
            _skyTextField(
              context,
              controller: _domain,
              hint: l.mintyxDomainHint,
              enabled: !_busy,
              keyboardType: TextInputType.url,
              onChanged: (_) => _clearFeedback(),
            ),
            const SizedBox(height: 6),
            Text(
              l.mintyxDomainTip,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colors.inkMuted),
            ),
            const SizedBox(height: 8),
            PressSurface(
              fill: const Color(0x00000000),
              shape: AppShape.lg,
              look: PressLook.tint,
              foreground: colors.inkMuted,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              onPressed: _busy
                  ? null
                  : () => setState(() => _showAdvanced = !_showAdvanced),
              child: Row(
                spacing: 6,
                children: [
                  Expanded(
                    child: Text(
                      l.mintyxAdvancedOptions,
                      style: AppTextStyle.footnote
                          .of(context, emphasized: true)
                          .copyWith(color: colors.inkMuted),
                    ),
                  ),
                  GlyphIcon(
                    _showAdvanced ? AppGlyphs.chevronUp : AppGlyphs.chevronDown,
                    size: 16,
                    color: colors.inkMuted,
                  ),
                ],
              ),
            ),
            if (_showAdvanced) ...[
              const SizedBox(height: 6),
              _skyToggleWell(
                context,
                title: l.mintyxSkipFirstLine,
                subtitle: l.mintyxSkipFirstLineTip,
                value: _skipFirstLine,
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _skipFirstLine = value),
              ),
            ],
            if (steps != null) ...[
              const SizedBox(height: 14),
              _buildStepList(context, steps),
            ],
            if (partial != null && partial.adminPassword.isNotEmpty) ...[
              const SizedBox(height: 14),
              _AdminCredentialsCard(
                adminUser: partial.adminUser,
                adminPassword: partial.adminPassword,
              ),
            ],
            if (error != null) ...[
              const SizedBox(height: 12),
              _skyNote(
                context,
                glyph: AppGlyphs.error,
                text: error,
                color: colors.danger,
              ),
            ],
            const SizedBox(height: 20),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SkyButton(
                label: l.mintyxDeployAction,
                loading: _busy,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RepairPanelServerSheet extends ConsumerStatefulWidget {
  const RepairPanelServerSheet({super.key, required this.server});

  final PanelServer server;

  @override
  ConsumerState<RepairPanelServerSheet> createState() =>
      _RepairPanelServerSheetState();
}

class _RepairPanelServerSheetState
    extends ConsumerState<RepairPanelServerSheet> {
  late final _ssh = _SshInputControllers(
    initialHost:
        normalizeSshHost(widget.server.sshHost) ?? widget.server.sshHost,
    initialPort: widget.server.sshPort,
  );
  late final _serverName = TextEditingController(text: widget.server.name);
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _ssh.dispose();
    _serverName.dispose();
    super.dispose();
  }

  void _clearFeedback() {
    if (_error != null) {
      setState(() => _error = null);
    }
  }

  Future<void> _submit() async {
    if (_busy) {
      return;
    }
    final l = context.appLocalizations;
    final (:value, :error) = _ssh.validate(l);
    if (value == null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final previous = await _previousCredentialsFor(
        ref,
        host: value.host,
        port: value.port,
        preferredServerId: widget.server.id,
      );
      final name = _serverName.text.trim();
      final request = MintyxRepairRequest(
        host: value.host,
        port: value.port,
        user: value.user,
        auth: value.auth,
        serverName: name.isEmpty ? value.host : name,
        previousTokenSha256: previous.tokenSha256,
        previousPublicKey: previous.publicKey,
      );
      await ref
          .read(mintyxDeployRunnerProvider)
          .repairPairing(
            request,
            onHostKeyChanged: confirmMintyxHostKeyChange,
            onPair: _pairingHandlerOf(ref),
          );
      if (!mounted) {
        return;
      }
      dialogs.showBanner(l.mintyxRepairSuccess, level: BannerLevel.success);
      Navigator.of(context).pop(true);
    } catch (e) {
      commonPrint.log(
        'repair panel server failed: ${compactError(e)}',
        logLevel: LogLevel.warning,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _error = mintyxDeployErrorMessage(e, l);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final colors = SkyColors.of(context);
    final error = _error;
    return Scaffold(
      title: l.panelRepairServer,
      body: WidthBuilder(
        builder: (context, width) => ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(
            20,
            context.contentTopPadding,
            20,
            20 + context.bottomInset,
          ),
          children: [
            Text(
              l.mintyxRepairSubtitle,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colors.inkMuted),
            ),
            const SizedBox(height: 14),
            _SshConnectionSection(
              controllers: _ssh,
              width: width,
              busy: _busy,
              autofocusHost: false,
              onChanged: _clearFeedback,
              onAuthModeChanged: (mode) => setState(() {
                _ssh.authMode = mode;
                _error = null;
              }),
              onSubmit: _submit,
            ),
            const SizedBox(height: 10),
            _skyTextField(
              context,
              controller: _serverName,
              hint: l.mintyxServerNameHint,
              enabled: !_busy,
              onChanged: (_) => _clearFeedback(),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              _skyNote(
                context,
                glyph: AppGlyphs.error,
                text: error,
                color: colors.danger,
              ),
            ],
            const SizedBox(height: 20),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SkyButton(
                label: l.mintyxRepairAction,
                loading: _busy,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UpgradePanelServerSheet extends ConsumerStatefulWidget {
  const UpgradePanelServerSheet({super.key, required this.server});

  final PanelServer server;

  @override
  ConsumerState<UpgradePanelServerSheet> createState() =>
      _UpgradePanelServerSheetState();
}

class _UpgradePanelServerSheetState
    extends ConsumerState<UpgradePanelServerSheet> {
  late final _ssh = _SshInputControllers(
    initialHost:
        normalizeSshHost(widget.server.sshHost) ?? widget.server.sshHost,
    initialPort: widget.server.sshPort,
  );
  var _updateGeo = false;
  var _busy = false;
  String? _error;
  MintyxUpgradeResult? _result;

  @override
  void dispose() {
    _ssh.dispose();
    super.dispose();
  }

  void _clearFeedback() {
    if (_error != null) {
      setState(() => _error = null);
    }
  }

  Future<void> _submit() async {
    if (_busy) {
      return;
    }
    final l = context.appLocalizations;
    final (:value, :error) = _ssh.validate(l);
    if (value == null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(mintyxDeployRunnerProvider)
          .upgradeServer(
            MintyxUpgradeRequest(
              host: value.host,
              port: value.port,
              user: value.user,
              auth: value.auth,
              updateGeo: _updateGeo,
            ),
            onHostKeyChanged: confirmMintyxHostKeyChange,
          );
      ref
        ..invalidate(panelOverviewProvider(widget.server.id))
        ..invalidate(panelSettingsProvider(widget.server.id));
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _result = result;
      });
    } catch (e) {
      commonPrint.log(
        'upgrade panel server failed: ${compactError(e)}',
        logLevel: LogLevel.warning,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _error = mintyxDeployErrorMessage(e, l);
      });
    }
  }

  Widget _detailRow(
    BuildContext context, {
    required String label,
    required String detail,
    required SkyColors colors,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Text(
          label,
          style: AppTextStyle.footnote
              .of(context, emphasized: true)
              .copyWith(color: colors.ink),
        ),
        Expanded(
          child: Text(
            detail,
            textAlign: TextAlign.end,
            style: AppTextStyle.footnote
                .of(context)
                .copyWith(color: colors.inkMuted),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final colors = SkyColors.of(context);
    final result = _result;
    if (result != null) {
      return Scaffold(
        title: l.mintyxUpgradeTitle,
        body: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(
            20,
            context.contentTopPadding,
            20,
            20 + context.bottomInset,
          ),
          children: [
            Row(
              spacing: 8,
              children: [
                GlyphIcon(
                  AppGlyphs.checkCircle,
                  size: 20,
                  color: context.colorScheme.success,
                ),
                Expanded(
                  child: Text(
                    '${l.mintyxUpgradeDoneTitle} (${result.arch})',
                    style: AppTextStyle.headline
                        .of(context)
                        .copyWith(color: colors.ink),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.well,
                shape: AppShape.lg,
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  spacing: 10,
                  children: [
                    _detailRow(
                      context,
                      label: l.mintyxPanel,
                      detail: result.panelDetail,
                      colors: colors,
                    ),
                    _detailRow(
                      context,
                      label: 'Xray',
                      detail: result.xrayDetail,
                      colors: colors,
                    ),
                    _detailRow(
                      context,
                      label: l.mintyxComponentCaddy,
                      detail: result.caddyDetail,
                      colors: colors,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SkyButton(
                label: l.done,
                onPressed: () => Navigator.of(context).pop(result),
              ),
            ),
          ],
        ),
      );
    }
    final error = _error;
    return Scaffold(
      title: l.mintyxUpgradeTitle,
      body: WidthBuilder(
        builder: (context, width) => ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(
            20,
            context.contentTopPadding,
            20,
            20 + context.bottomInset,
          ),
          children: [
            Text(
              l.mintyxUpgradeSubtitle,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colors.inkMuted),
            ),
            const SizedBox(height: 14),
            _SshConnectionSection(
              controllers: _ssh,
              width: width,
              busy: _busy,
              autofocusHost: false,
              onChanged: _clearFeedback,
              onAuthModeChanged: (mode) => setState(() {
                _ssh.authMode = mode;
                _error = null;
              }),
              onSubmit: _submit,
            ),
            const SizedBox(height: 10),
            _skyToggleWell(
              context,
              title: l.mintyxUpgradeUpdateGeo,
              value: _updateGeo,
              onChanged: _busy
                  ? null
                  : (value) => setState(() => _updateGeo = value),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              _skyNote(
                context,
                glyph: AppGlyphs.error,
                text: error,
                color: colors.danger,
              ),
            ],
            const SizedBox(height: 20),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SkyButton(
                label: l.mintyxUpgradeAction,
                loading: _busy,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ResetPanelPasswordSheet extends ConsumerStatefulWidget {
  const ResetPanelPasswordSheet({super.key, required this.server});

  final PanelServer server;

  @override
  ConsumerState<ResetPanelPasswordSheet> createState() =>
      _ResetPanelPasswordSheetState();
}

class _ResetPanelPasswordSheetState
    extends ConsumerState<ResetPanelPasswordSheet> {
  late final _ssh = _SshInputControllers(
    initialHost:
        normalizeSshHost(widget.server.sshHost) ?? widget.server.sshHost,
    initialPort: widget.server.sshPort,
  );
  var _disableTotp = false;
  var _busy = false;
  String? _error;
  MintyxResetPasswordResult? _result;

  @override
  void dispose() {
    _ssh.dispose();
    super.dispose();
  }

  void _clearFeedback() {
    if (_error != null) {
      setState(() => _error = null);
    }
  }

  Future<void> _submit() async {
    if (_busy) {
      return;
    }
    final l = context.appLocalizations;
    final (:value, :error) = _ssh.validate(l);
    if (value == null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(mintyxDeployRunnerProvider)
          .resetPassword(
            host: value.host,
            port: value.port,
            user: value.user,
            auth: value.auth,
            disableTotp: _disableTotp,
            onHostKeyChanged: confirmMintyxHostKeyChange,
          );
      if (result.totpDisabled) {
        ref.invalidate(panelTotpEnabledProvider(widget.server.id));
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _result = result;
      });
    } catch (e) {
      commonPrint.log(
        'reset panel password failed: ${compactError(e)}',
        logLevel: LogLevel.warning,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _error = mintyxDeployErrorMessage(e, l);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final colors = SkyColors.of(context);
    final result = _result;
    if (result != null) {
      return Scaffold(
        title: l.mintyxResetPasswordTitle,
        body: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(
            20,
            context.contentTopPadding,
            20,
            20 + context.bottomInset,
          ),
          children: [
            Row(
              spacing: 8,
              children: [
                GlyphIcon(
                  AppGlyphs.checkCircle,
                  size: 20,
                  color: context.colorScheme.success,
                ),
                Expanded(
                  child: Text(
                    l.mintyxResetPasswordDoneTitle,
                    style: AppTextStyle.headline
                        .of(context)
                        .copyWith(color: colors.ink),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _AdminCredentialsCard(
              adminUser: result.adminUser,
              adminPassword: result.adminPassword,
            ),
            if (result.totpDisabled) ...[
              const SizedBox(height: 12),
              _skyNote(
                context,
                glyph: AppGlyphs.lockOpen,
                text: l.mintyxResetTotpDisabledDone,
                color: context.colorScheme.success,
              ),
            ],
            const SizedBox(height: 20),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SkyButton(
                label: l.done,
                onPressed: () => Navigator.of(context).pop(result),
              ),
            ),
          ],
        ),
      );
    }
    final error = _error;
    return Scaffold(
      title: l.mintyxResetPasswordTitle,
      body: WidthBuilder(
        builder: (context, width) => ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(
            20,
            context.contentTopPadding,
            20,
            20 + context.bottomInset,
          ),
          children: [
            Text(
              l.mintyxResetPasswordSubtitle,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colors.inkMuted),
            ),
            const SizedBox(height: 14),
            _SshConnectionSection(
              controllers: _ssh,
              width: width,
              busy: _busy,
              autofocusHost: false,
              onChanged: _clearFeedback,
              onAuthModeChanged: (mode) => setState(() {
                _ssh.authMode = mode;
                _error = null;
              }),
              onSubmit: _submit,
            ),
            const SizedBox(height: 10),
            _skyToggleWell(
              context,
              title: l.mintyxResetDisableTotp,
              subtitle: l.mintyxResetDisableTotpTip,
              value: _disableTotp,
              onChanged: _busy
                  ? null
                  : (value) => setState(() => _disableTotp = value),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              _skyNote(
                context,
                glyph: AppGlyphs.error,
                text: error,
                color: colors.danger,
              ),
            ],
            const SizedBox(height: 20),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SkyButton(
                label: l.mintyxResetPasswordAction,
                loading: _busy,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
