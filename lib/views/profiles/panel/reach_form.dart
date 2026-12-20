import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/panel/common.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _minInterval = 10;
const _maxInterval = 1440;
const _maxConfirmRounds = 10;
const _maxPort = 65535;
const _localHosts = {'localhost', '127.0.0.1', '::1', '[::1]'};

/// The panel refuses to sign in over an unencrypted connection to anything
/// but its own machine; an empty host turns mail off.
bool _plainSignIn(PanelSmtp smtp) {
  return smtp.host.isNotEmpty &&
      smtp.security == 'none' &&
      smtp.username.isNotEmpty &&
      !_localHosts.contains(smtp.host);
}

/// The panel keeps a stored password only for the server and account it was
/// saved with.
bool _needsPasswordAgain(PanelSmtp saved, PanelSmtp next) {
  return saved.passwordSet &&
      next.username.isNotEmpty &&
      next.password.isEmpty &&
      (next.host != saved.host || next.username != saved.username);
}

enum _ReachField {
  interval,
  confirm,
  host,
  security,
  port,
  username,
  password,
  from,
  to,
}

_ReachField? _fieldOf(String field) {
  return switch (field) {
    'intervalMinutes' => _ReachField.interval,
    'confirmRounds' => _ReachField.confirm,
    'smtp.host' => _ReachField.host,
    'smtp.security' => _ReachField.security,
    'smtp.port' => _ReachField.port,
    'smtp.username' => _ReachField.username,
    'smtp.password' => _ReachField.password,
    'smtp.from' => _ReachField.from,
    'smtp.to' => _ReachField.to,
    _ => null,
  };
}

typedef _ReachIssue = ({_ReachField? field, String message});

class PanelReachForm extends ConsumerStatefulWidget {
  const PanelReachForm({
    super.key,
    required this.serverId,
    required this.config,
  });

  final String serverId;
  final PanelReachConfig config;

  @override
  ConsumerState<PanelReachForm> createState() => _PanelReachFormState();
}

class _PanelReachFormState extends ConsumerState<PanelReachForm> {
  late final _interval = TextEditingController(
    text: '${widget.config.intervalMinutes}',
  );
  late final _confirm = TextEditingController(
    text: '${widget.config.confirmRounds}',
  );
  late final _host = TextEditingController(text: widget.config.smtp.host);
  late final _port = TextEditingController(text: '${widget.config.smtp.port}');
  late final _username = TextEditingController(
    text: widget.config.smtp.username,
  );
  final _password = TextEditingController();
  late final _from = TextEditingController(text: widget.config.smtp.from);
  late final _to = TextEditingController(text: widget.config.smtp.to);
  late var _enabled = widget.config.enabled;
  late var _hostAlerts = widget.config.hostAlerts;
  late var _security = widget.config.smtp.security;

  /// Which check the last refused attempt ran: the test asks less of the
  /// schedule and more of the mail server than a save.
  bool? _attemptedTest;
  var _saving = false;
  var _testing = false;
  _ReachIssue? _failure;

  @override
  void dispose() {
    _interval.dispose();
    _confirm.dispose();
    _host.dispose();
    _port.dispose();
    _username.dispose();
    _password.dispose();
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  int? _numberOf(TextEditingController controller) =>
      int.tryParse(controller.text.trim());

  PanelSmtp get _smtp => PanelSmtp(
    host: _host.text.trim(),
    port: _numberOf(_port) ?? widget.config.smtp.port,
    security: _security,
    username: _username.text.trim(),
    password: _password.text,
    from: _from.text.trim(),
    to: _to.text.trim(),
  );

  _ReachIssue? _rangeIssue(
    _ReachField field,
    String label,
    TextEditingController controller,
    int min,
    int max,
  ) {
    final appLocalizations = context.appLocalizations;
    final value = _numberOf(controller);
    if (value == null) {
      return (field: field, message: appLocalizations.emptyTip(label));
    }
    if (value < min || value > max) {
      return (
        field: field,
        message: appLocalizations.panelReachRange(label, min, max),
      );
    }
    return null;
  }

  _ReachIssue? _issue({required bool test}) {
    final appLocalizations = context.appLocalizations;
    if (!test) {
      final schedule =
          _rangeIssue(
            _ReachField.interval,
            appLocalizations.panelReachInterval,
            _interval,
            _minInterval,
            _maxInterval,
          ) ??
          _rangeIssue(
            _ReachField.confirm,
            appLocalizations.panelReachConfirm,
            _confirm,
            1,
            _maxConfirmRounds,
          );
      if (schedule != null) {
        return schedule;
      }
    }
    final smtp = _smtp;
    if (test && smtp.host.isEmpty) {
      return (
        field: _ReachField.host,
        message: appLocalizations.emptyTip(appLocalizations.panelReachSmtpHost),
      );
    }
    final port = _rangeIssue(
      _ReachField.port,
      appLocalizations.port,
      _port,
      1,
      _maxPort,
    );
    if (port != null) {
      return port;
    }
    if (_plainSignIn(smtp)) {
      return (
        field: _ReachField.security,
        message: appLocalizations.panelReachNoneSignIn,
      );
    }
    if (_needsPasswordAgain(widget.config.smtp, smtp)) {
      return (
        field: _ReachField.password,
        message: appLocalizations.panelReachPasswordAgain,
      );
    }
    return null;
  }

  _ReachIssue _failureOf(Object error) => (
    field: _fieldOf(panelErrorField(error)),
    message: panelErrorMessage(error),
  );

  void _handleChanged([Object? _]) {
    if (_attemptedTest != null || _failure != null) {
      setState(() {
        _failure = null;
      });
    }
  }

  void _setEnabled(bool enabled) {
    setState(() {
      _enabled = enabled;
      _failure = null;
    });
  }

  void _setHostAlerts(bool on) {
    setState(() {
      _hostAlerts = on;
      _failure = null;
    });
  }

  void _setSecurity(String security) {
    setState(() {
      _security = security;
      _failure = null;
    });
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    if (_issue(test: false) != null) {
      setState(() {
        _attemptedTest = false;
        _failure = null;
      });
      return;
    }
    final config = PanelReachConfig(
      enabled: _enabled,
      intervalMinutes: _numberOf(_interval)!,
      confirmRounds: _numberOf(_confirm)!,
      smtp: _smtp,
      hostAlerts: _hostAlerts,
    );
    setState(() {
      _saving = true;
      _failure = null;
    });
    final error = await panelFormChange(
      () => ref
          .read(panelAdminProvider.notifier)
          .updateReachConfig(widget.serverId, config),
    );
    if (!mounted) {
      return;
    }
    if (error == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _saving = false;
      _attemptedTest = false;
      _failure = _failureOf(error);
    });
  }

  Future<void> _test() async {
    if (_testing) {
      return;
    }
    final appLocalizations = context.appLocalizations;
    if (_issue(test: true) != null) {
      setState(() {
        _attemptedTest = true;
        _failure = null;
      });
      return;
    }
    setState(() {
      _testing = true;
      _failure = null;
    });
    PanelTestEmail? result;
    final error = await panelFormChange(() async {
      result = await ref
          .read(panelAdminProvider.notifier)
          .sendReachTestEmail(widget.serverId, _smtp);
    });
    if (!mounted) {
      return;
    }
    final answer = result;
    setState(() {
      _testing = false;
      if (error != null) {
        _failure = _failureOf(error);
      } else if (answer != null && !answer.sent) {
        _failure = (
          field: null,
          message: appLocalizations.panelReachTestFailed(answer.error),
        );
      }
    });
    if (error == null && answer != null && answer.sent) {
      dialogs.showBanner(
        appLocalizations.panelReachTestSent,
        level: BannerLevel.success,
      );
    }
  }

  String _securityLabel(String security) {
    final appLocalizations = context.appLocalizations;
    return switch (security) {
      'starttls' => appLocalizations.panelReachSecurityStarttls,
      'tls' => appLocalizations.panelReachSecurityTls,
      'none' => appLocalizations.panelReachSecurityNone,
      _ => security,
    };
  }

  Widget _numberRow({
    required String title,
    required bool invalid,
    required TextEditingController controller,
    required int maxLength,
  }) {
    return FormRow(
      title: title,
      invalid: invalid,
      trailing: FormRowTextField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: TextInputLimits.digitsOnly(maxLength),
        onChanged: _handleChanged,
      ),
    );
  }

  Widget _textRow({
    required String title,
    required bool invalid,
    required TextEditingController controller,
    String? hintText,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return FormRow(
      title: title,
      invalid: invalid,
      trailing: FormRowTextField(
        controller: controller,
        hintText: hintText,
        keyboardType: keyboardType,
        autocorrect: false,
        inputFormatters: inputFormatters,
        onChanged: _handleChanged,
      ),
    );
  }

  Widget _securityRow({required bool invalid}) {
    PopupOpen? openMenu;
    return FormRow(
      title: context.appLocalizations.panelReachSecurity,
      invalid: invalid,
      onPressed: () => openMenu?.call(),
      trailing: PopupAnchor(
        targetBuilder: (open) {
          openMenu = open;
          return Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Flexible(
                child: PopupValueText(
                  _securityLabel(_security),
                  alignment: AlignmentDirectional.centerEnd,
                ),
              ),
              const GlyphIcon(AppGlyphs.picker),
            ],
          );
        },
        popupBuilder: (_) => PopupMenu(
          items: [
            for (final security in panelSmtpSecurities)
              PopupMenuItem(
                label: _securityLabel(security),
                checked: security == _security,
                onPressed: () => _setSecurity(security),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final attemptedTest = _attemptedTest;
    final issue =
        (attemptedTest == null ? null : _issue(test: attemptedTest)) ??
        _failure;
    bool invalid(_ReachField field) => issue?.field == field;
    return FormPage(
      title: appLocalizations.panelReachSettings,
      onSave: _save,
      saving: _saving,
      error: issue?.message,
      actions: [
        IconButtonData(
          glyph: AppGlyphs.send,
          tooltip: appLocalizations.panelReachTest,
          isLoading: _testing,
          onPressed: _saving ? null : _test,
        ),
      ],
      children: [
        generateSection(
          items: [
            FormRow(
              title: appLocalizations.panelReachEnabled,
              onPressed: () => _setEnabled(!_enabled),
              trailing: Switch(value: _enabled, onChanged: _setEnabled),
            ),
          ],
          footer: appLocalizations.panelReachDisclosure,
        ),
        generateSection(
          items: [
            _numberRow(
              title: appLocalizations.panelReachInterval,
              invalid: invalid(_ReachField.interval),
              controller: _interval,
              maxLength: '$_maxInterval'.length,
            ),
          ],
          footer: appLocalizations.panelReachIntervalHelp,
        ),
        generateSection(
          items: [
            _numberRow(
              title: appLocalizations.panelReachConfirm,
              invalid: invalid(_ReachField.confirm),
              controller: _confirm,
              maxLength: '$_maxConfirmRounds'.length,
            ),
          ],
          footer: appLocalizations.panelReachConfirmHelp,
        ),
        generateSection(
          items: [
            FormRow(
              title: appLocalizations.panelReachHostAlerts,
              onPressed: () => _setHostAlerts(!_hostAlerts),
              trailing: Switch(value: _hostAlerts, onChanged: _setHostAlerts),
            ),
          ],
          footer: appLocalizations.panelReachHostAlertsHelp,
        ),
        generateSection(
          title: appLocalizations.panelReachMail,
          items: [
            _textRow(
              title: appLocalizations.panelReachSmtpHost,
              invalid: invalid(_ReachField.host),
              controller: _host,
              hintText: 'smtp.example.com',
              keyboardType: TextInputType.url,
              inputFormatters: TextInputLimits.limit(TextInputLimits.hostValue),
            ),
            _securityRow(invalid: invalid(_ReachField.security)),
            _numberRow(
              title: appLocalizations.port,
              invalid: invalid(_ReachField.port),
              controller: _port,
              maxLength: TextInputLimits.port,
            ),
            _textRow(
              title: appLocalizations.panelReachUsername,
              invalid: invalid(_ReachField.username),
              controller: _username,
              keyboardType: TextInputType.emailAddress,
              inputFormatters: TextInputLimits.limit(TextInputLimits.userName),
            ),
            FormRow(
              title: appLocalizations.panelReachPassword,
              invalid: invalid(_ReachField.password),
              trailing: FormRowSecretTextField(
                controller: _password,
                hintText: widget.config.smtp.passwordSet
                    ? appLocalizations.panelReachPasswordKeep
                    : null,
                inputFormatters: TextInputLimits.limit(
                  TextInputLimits.password,
                ),
                onChanged: _handleChanged,
              ),
            ),
            _textRow(
              title: appLocalizations.panelReachFrom,
              invalid: invalid(_ReachField.from),
              controller: _from,
              hintText: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
              inputFormatters: TextInputLimits.limit(TextInputLimits.domain),
            ),
            _textRow(
              title: appLocalizations.panelReachTo,
              invalid: invalid(_ReachField.to),
              controller: _to,
              hintText: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
              inputFormatters: TextInputLimits.limit(TextInputLimits.url),
            ),
          ],
          footer: appLocalizations.panelReachMailHelp,
          last: true,
        ),
      ],
    );
  }
}
