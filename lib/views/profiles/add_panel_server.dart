import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/add_server.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showAddPanelServerSheet(
  BuildContext context, {
  PanelPairing? pairing,
}) {
  return showFormSheet<void>(
    context: context,
    props: SheetProps(backgroundColor: SkyColors.of(context).paper),
    builder: (_) => AddPanelServerForm(pairing: pairing),
  );
}

/// A `myntra://panel` link from outside opens the sheet filled in, so the
/// panel is added only once the user confirms it there.
void openPanelLink(BuildContext context, String link) {
  final appLocalizations = currentAppLocalizations;
  final PanelPairing pairing;
  try {
    pairing = PanelPairing.parse(link);
  } on PanelLinkException catch (e) {
    dialogs.showBanner(
      panelLinkIssueMessage(e.issue, appLocalizations),
      level: BannerLevel.error,
    );
    return;
  }
  showAddPanelServerSheet(context, pairing: pairing);
}

String panelLinkIssueMessage(
  PanelLinkIssue issue,
  AppLocalizations appLocalizations,
) => switch (issue) {
  PanelLinkIssue.notPanelLink => appLocalizations.panelLinkNotPanel,
  PanelLinkIssue.url => appLocalizations.panelLinkInvalidUrl,
  PanelLinkIssue.token => appLocalizations.panelLinkInvalidToken,
  PanelLinkIssue.fingerprint => appLocalizations.panelLinkInvalidFingerprint,
};

class AddPanelServerForm extends ConsumerStatefulWidget {
  const AddPanelServerForm({super.key, this.pairing});

  final PanelPairing? pairing;

  @override
  ConsumerState<AddPanelServerForm> createState() => _AddPanelServerFormState();
}

class _AddPanelServerFormState extends ConsumerState<AddPanelServerForm> {
  final _name = TextEditingController();
  final _url = TextEditingController();
  final _token = TextEditingController();
  var _fingerprint = '';
  var _fingerprintUrl = '';
  String? _error;
  var _busy = false;
  late var _showManual = widget.pairing != null;

  @override
  void initState() {
    super.initState();
    final pairing = widget.pairing;
    if (pairing != null) {
      _apply(pairing);
    }
    _url.addListener(_handleUrlChanged);
  }

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    _token.dispose();
    super.dispose();
  }

  String get _pinned =>
      normalizePanelUrl(_url.text) == _fingerprintUrl ? _fingerprint : '';

  bool get _isPlainHttp => isPlainHttpUrl(_url.text);

  void _apply(PanelPairing pairing) {
    _name.text = pairing.name;
    _url.text = pairing.url;
    _token.text = pairing.token;
    _fingerprint = pairing.fingerprint;
    _fingerprintUrl = pairing.url;
    _error = null;
  }

  void _handleUrlChanged() {
    final text = _url.text.trim();
    if (PanelPairing.isPanelLink(text)) {
      _fill(text);
      return;
    }
    setState(() {});
  }

  void _fill(String text) {
    if (PanelPairing.isPanelLink(text)) {
      try {
        _apply(PanelPairing.parse(text));
        setState(() {});
      } on PanelLinkException catch (e) {
        setState(() {
          _error = panelLinkIssueMessage(e.issue, context.appLocalizations);
        });
      }
    } else if (isPanelToken(text)) {
      _token.text = text;
    } else {
      _url.text = text;
    }
  }

  Future<void> _paste() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim();
    if (text == null || text.isEmpty || !mounted) {
      return;
    }
    _fill(text);
  }

  Future<bool> _trust(String host, String fingerprint) async {
    final appLocalizations = currentAppLocalizations;
    final trusted = await dialogs.showMessage(
      title: appLocalizations.panelTrustCertificate,
      message: TextSpan(
        text: appLocalizations.panelTrustCertificateDesc(
          host,
          formatFingerprint(fingerprint),
        ),
      ),
      confirmText: appLocalizations.trust,
    );
    return trusted == true;
  }

  Future<bool> _replace(PanelServer server, String fingerprint) async {
    final appLocalizations = currentAppLocalizations;
    String shown(String pin) => pin.isEmpty
        ? appLocalizations.panelSystemTrust
        : formatFingerprint(pin);
    final replaced = await dialogs.showMessage(
      title: appLocalizations.panelReplaceCertificate,
      message: TextSpan(
        text: appLocalizations.panelReplaceCertificateDesc(
          server.name,
          shown(server.fingerprint),
          shown(fingerprint),
        ),
      ),
      confirmText: appLocalizations.replace,
      destructive: true,
    );
    return replaced == true;
  }

  Future<void> _submit() async {
    final appLocalizations = context.appLocalizations;
    final PanelPairing pairing;
    try {
      pairing = PanelPairing.fromFields(
        url: _url.text,
        token: _token.text,
        name: _name.text,
        fingerprint: _pinned,
      );
    } on PanelLinkException catch (e) {
      setState(() => _error = panelLinkIssueMessage(e.issue, appLocalizations));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final server = await ref
          .read(panelActionsProvider.notifier)
          .pair(
            pairing,
            trustCertificate: (fingerprint) =>
                _trust(Uri.parse(pairing.url).host, fingerprint),
            replaceCertificate: _replace,
          );
      if (!mounted) {
        return;
      }
      if (server == null) {
        setState(() => _busy = false);
        return;
      }
      Navigator.of(context).pop();
    } catch (e) {
      commonPrint.log(
        'pair panel failed: ${compactError(e)}',
        logLevel: LogLevel.warning,
      );
      if (mounted) {
        setState(() {
          _busy = false;
          _error = userFacingErrorMessage(e, appLocalizations);
        });
      }
    }
  }

  Widget _field(
    TextEditingController controller, {
    required String hint,
    bool obscure = false,
    TextInputType? keyboardType,
  }) {
    final colors = SkyColors.of(context);
    return FilledInputTheme(
      borderRadius: AppRadius.lg,
      fillColor: colors.well,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: TextField(
        controller: controller,
        autocorrect: false,
        enableSuggestions: !obscure,
        enableIMEPersonalizedLearning: !obscure,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: AppTextStyle.callout.of(context).copyWith(color: colors.ink),
        decoration: InputDecoration(hintText: hint),
      ),
    );
  }

  Widget _note(Glyph glyph, String text, Color color) {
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

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colors = SkyColors.of(context);
    final pinned = _pinned;
    final error = _error;
    final supportsPanels = ref.watch(secretStoreProvider) != null;
    final showManual = _showManual || !supportsPanels;
    return Scaffold(
      title: appLocalizations.addPanelServer,
      body: ListView(
        shrinkWrap: true,
        padding: EdgeInsets.fromLTRB(
          20,
          context.contentTopPadding,
          20,
          20 + context.bottomInset,
        ),
        children: [
          if (supportsPanels) ...[
            const MintyxDeployNote(),
            const SizedBox(height: 12),
            PressSurface(
              fill: const Color(0x00000000),
              shape: AppShape.lg,
              look: PressLook.tint,
              foreground: colors.inkMuted,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              onPressed: _busy
                  ? null
                  : () => setState(() => _showManual = !_showManual),
              child: Row(
                spacing: 6,
                children: [
                  Expanded(
                    child: Text(
                      appLocalizations.panelManualConnect,
                      style: AppTextStyle.footnote
                          .of(context, emphasized: true)
                          .copyWith(color: colors.inkMuted),
                    ),
                  ),
                  GlyphIcon(
                    showManual ? AppGlyphs.chevronUp : AppGlyphs.chevronDown,
                    size: 16,
                    color: colors.inkMuted,
                  ),
                ],
              ),
            ),
          ],
          if (showManual) ...[
            const SizedBox(height: 8),
            Text(
              appLocalizations.addPanelServerHint,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colors.inkMuted),
            ),
            const SizedBox(height: 12),
            _field(_name, hint: appLocalizations.panelNameHint),
            const SizedBox(height: 10),
            _field(
              _url,
              hint: appLocalizations.panelAddressHint,
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 10),
            _field(
              _token,
              hint: appLocalizations.panelTokenHint,
              obscure: true,
            ),
            if (pinned.isNotEmpty) ...[
              const SizedBox(height: 10),
              _note(
                AppGlyphs.lock,
                appLocalizations.panelPinnedCertificate(
                  formatFingerprint(pinned),
                ),
                colors.inkMuted,
              ),
            ],
            if (_isPlainHttp) ...[
              const SizedBox(height: 10),
              _note(
                AppGlyphs.warning,
                appLocalizations.panelPlainHttpWarning,
                colors.danger,
              ),
            ],
            if (error != null) ...[
              const SizedBox(height: 10),
              _note(AppGlyphs.error, error, colors.danger),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                SizedBox(
                  height: 34,
                  child: PressSurface(
                    fill: colors.well,
                    shape: AppShape.full,
                    look: PressLook.tint,
                    foreground: colors.ink,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    onPressed: _busy ? null : _paste,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        GlyphIcon(AppGlyphs.paste, size: 16, color: colors.ink),
                        Text(
                          appLocalizations.paste,
                          style: AppTextStyle.footnote
                              .of(context)
                              .copyWith(color: colors.ink),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                SkyButton(
                  label: appLocalizations.add,
                  loading: _busy,
                  onPressed: _submit,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
