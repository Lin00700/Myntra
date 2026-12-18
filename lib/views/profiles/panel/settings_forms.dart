import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/panel/common.dart';
import 'package:fl_clash/views/profiles/panel/settings_time_zones.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _maxDnsServers = 8;
const _minConnIdle = 10;
const _maxConnIdle = 86400;
const _maxHandshake = 60;
const _dnsSchemes = {'https', 'https+local', 'tcp', 'tcp+local', 'quic+local'};
final _hostLabel = RegExp(r'^[A-Za-z0-9-]{1,63}$');
final _digits = RegExp(r'^[0-9]+$');

typedef _Issue = ({String field, String message});

bool _validHostname(String host) {
  if (host.isEmpty || host.length > 253 || host.endsWith('.')) {
    return false;
  }
  final labels = host.split('.');
  return labels.every(
        (label) =>
            _hostLabel.hasMatch(label) &&
            !label.startsWith('-') &&
            !label.endsWith('-'),
      ) &&
      !_digits.hasMatch(labels.last);
}

bool _validIp(String value) =>
    !value.contains('%') && InternetAddress.tryParse(value) != null;

bool _validDialHost(String host) {
  if (host.startsWith('[') && host.endsWith(']')) {
    return _validIp(host.substring(1, host.length - 1));
  }
  return _validIp(host) || _validHostname(host);
}

bool _validSubscriptionBase(String value) {
  final uri = Uri.tryParse(value);
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty &&
      uri.userInfo.isEmpty &&
      !value.contains('?') &&
      !value.contains('#');
}

bool _validDnsServer(String value) {
  if (value == 'localhost' || _validIp(value)) {
    return true;
  }
  final uri = Uri.tryParse(value);
  return uri != null &&
      _dnsSchemes.contains(uri.scheme) &&
      uri.host.isNotEmpty &&
      uri.userInfo.isEmpty &&
      !value.contains('?') &&
      !value.contains('#') &&
      _validDialHost(uri.host);
}

/// Saves through [change], keeping the panel's refusal for the row it names.
mixin _PanelSettingsForm<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  var _attempted = false;
  var _saving = false;
  Object? _serverError;

  String get serverId;

  _Issue? issue();

  /// This form's own words for a field the panel refused.
  String? fieldMessage(String field);

  Future<void> change(PanelAdmin admin);

  _Issue? get _shown {
    final own = _attempted ? issue() : null;
    if (own != null) {
      return own;
    }
    final error = _serverError;
    if (error == null) {
      return null;
    }
    final field = panelErrorField(error);
    final invalid = error is PanelException && error.code == 'invalid';
    return (
      field: field,
      message:
          (invalid ? fieldMessage(field) : null) ?? panelErrorMessage(error),
    );
  }

  void edited() {
    if (_attempted || _serverError != null) {
      setState(() => _serverError = null);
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

class PanelGeneralSettingsForm extends ConsumerStatefulWidget {
  const PanelGeneralSettingsForm({
    super.key,
    required this.serverId,
    required this.settings,
  });

  final String serverId;
  final PanelSettings settings;

  @override
  ConsumerState<PanelGeneralSettingsForm> createState() =>
      _PanelGeneralSettingsFormState();
}

class _PanelGeneralSettingsFormState
    extends ConsumerState<PanelGeneralSettingsForm>
    with _PanelSettingsForm<PanelGeneralSettingsForm> {
  late final _publicHost = TextEditingController(
    text: widget.settings.publicHost,
  );
  late final _subscriptionBaseUrl = TextEditingController(
    text: widget.settings.subscriptionBaseUrl,
  );
  late var _timeZone = widget.settings.timeZone;
  late var _region = widget.settings.serverRegion;

  @override
  String get serverId => widget.serverId;

  @override
  void dispose() {
    _publicHost.dispose();
    _subscriptionBaseUrl.dispose();
    super.dispose();
  }

  PanelSettings get _draft => PanelSettings(
    publicHost: _publicHost.text.trim(),
    subscriptionBaseUrl: _subscriptionBaseUrl.text.trim().replaceFirst(
      RegExp(r'/+$'),
      '',
    ),
    timeZone: _timeZone,
    serverRegion: _region,
  );

  @override
  String? fieldMessage(String field) {
    final l = context.appLocalizations;
    return switch (field) {
      'publicHost' => l.panelSettingsPublicHostInvalid,
      'subscriptionBaseUrl' => l.panelSettingsSubscriptionBaseUrlInvalid,
      'timeZone' => l.panelSettingsTimeZoneInvalid,
      _ => null,
    };
  }

  @override
  _Issue? issue() {
    final PanelSettings(:publicHost, :subscriptionBaseUrl, :timeZone) = _draft;
    final String field;
    if (publicHost.isNotEmpty && !_validDialHost(publicHost)) {
      field = 'publicHost';
    } else if (subscriptionBaseUrl.isNotEmpty &&
        !_validSubscriptionBase(subscriptionBaseUrl)) {
      field = 'subscriptionBaseUrl';
    } else if (timeZone.isEmpty || timeZone == 'Local') {
      field = 'timeZone';
    } else {
      return null;
    }
    return (field: field, message: fieldMessage(field)!);
  }

  @override
  Future<void> change(PanelAdmin admin) =>
      admin.updateSettings(serverId, _draft);

  Future<void> _pickTimeZone() async {
    final current = _timeZone;
    final zones = [
      if (current.isNotEmpty && !panelTimeZones.contains(current)) current,
      ...panelTimeZones,
    ];
    final picked = await showNestedSheet<String>(
      context,
      builder: (context) => SelectionSheet<String>(
        title: context.appLocalizations.panelSettingsTimeZone,
        sections: [SelectionSection(items: zones)],
        labelBuilder: (zone) => zone,
        selectedOf: (_) => current,
        onSelected: (zone) => Navigator.of(context).pop(zone),
      ),
    );
    if (picked == null || picked == current || !mounted) {
      return;
    }
    setState(() => _timeZone = picked);
    edited();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final shown = _shown;
    Widget field(
      String name,
      String title,
      TextEditingController controller,
      String hint, {
      TextInputType? keyboardType,
    }) {
      return FormRow(
        title: title,
        invalid: shown?.field == name,
        trailing: FormRowTextField(
          controller: controller,
          hintText: hint,
          keyboardType: keyboardType,
          autocorrect: false,
          inputFormatters: TextInputLimits.limit(TextInputLimits.uri),
          onChanged: (_) => edited(),
          onFieldSubmitted: (_) => save(),
        ),
      );
    }

    return FormPage(
      title: l.panelSettingsGeneral,
      onSave: save,
      saving: _saving,
      error: shown?.message,
      children: [
        generateSection(
          items: [
            field(
              'publicHost',
              l.panelSettingsPublicHost,
              _publicHost,
              'example.com',
              keyboardType: TextInputType.url,
            ),
          ],
          footer: l.panelSettingsPublicHostTip,
        ),
        generateSection(
          items: [
            field(
              'subscriptionBaseUrl',
              l.panelSettingsSubscriptionBaseUrl,
              _subscriptionBaseUrl,
              'https://example.com:8443',
              keyboardType: TextInputType.url,
            ),
          ],
          footer: l.panelSettingsSubscriptionBaseUrlTip,
        ),
        generateSection(
          items: [
            ListItem<String>.options(
              title: Text(l.panelSettingsRegion),
              options: [
                '',
                ...panelRegions,
                if (!panelRegions.contains(_region) && _region.isNotEmpty)
                  _region,
              ],
              value: _region,
              textBuilder: (region) => panelRegionLabel(l, region),
              onChanged: (region) {
                setState(() => _region = region);
                edited();
              },
            ),
          ],
          footer: l.panelSettingsRegionTip,
        ),
        generateSection(
          items: [
            FormRow(
              title: l.panelSettingsTimeZone,
              invalid: shown?.field == 'timeZone',
              onPressed: _pickTimeZone,
              trailing: Row(
                spacing: 4,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      _timeZone.isEmpty ? l.panelSettingsNotSet : _timeZone,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.listTitleStyle.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const GlyphIcon(AppGlyphs.chevronForward),
                ],
              ),
            ),
          ],
          footer: l.panelSettingsTimeZoneTip,
          last: true,
        ),
      ],
    );
  }
}

class PanelTrafficPolicyForm extends ConsumerStatefulWidget {
  const PanelTrafficPolicyForm({
    super.key,
    required this.serverId,
    required this.policy,
  });

  final String serverId;
  final PanelTrafficPolicy policy;

  @override
  ConsumerState<PanelTrafficPolicyForm> createState() =>
      _PanelTrafficPolicyFormState();
}

class _PanelTrafficPolicyFormState extends ConsumerState<PanelTrafficPolicyForm>
    with _PanelSettingsForm<PanelTrafficPolicyForm> {
  late var _policy = widget.policy;
  late final _dnsServers = TextEditingController(
    text: widget.policy.dnsServers.join('\n'),
  );

  @override
  String get serverId => widget.serverId;

  @override
  void dispose() {
    _dnsServers.dispose();
    super.dispose();
  }

  List<String> get _servers => [
    for (final line in _dnsServers.text.split('\n'))
      if (line.trim() case final server when server.isNotEmpty) server,
  ];

  @override
  String? fieldMessage(String field) => null;

  @override
  _Issue? issue() {
    final l = context.appLocalizations;
    final servers = _servers;
    final seen = <String>{};
    for (final server in servers) {
      if (!_validDnsServer(server)) {
        return (
          field: 'dnsServers',
          message: l.panelSettingsDnsInvalid(server),
        );
      }
      if (!seen.add(server)) {
        return (
          field: 'dnsServers',
          message: l.panelSettingsDnsDuplicate(server),
        );
      }
    }
    if (servers.length > _maxDnsServers) {
      return (field: 'dnsServers', message: l.panelSettingsDnsTooMany);
    }
    if (_policy.ipv4Only && servers.isEmpty) {
      return (field: 'dnsServers', message: l.panelSettingsDnsRequired);
    }
    return null;
  }

  @override
  Future<void> change(PanelAdmin admin) => admin.updateTrafficPolicy(
    serverId,
    _policy.copyWith(dnsServers: _servers),
  );

  void _set(PanelTrafficPolicy policy) {
    setState(() => _policy = policy);
    edited();
  }

  Widget _switch(
    String title,
    String tip,
    bool value,
    PanelTrafficPolicy Function(bool value) next,
  ) {
    return generateSection(
      items: [
        FormRow(
          title: title,
          onPressed: () => _set(next(!value)),
          trailing: Switch(value: value, onChanged: (on) => _set(next(on))),
        ),
      ],
      footer: tip,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final shown = _shown;
    final defaults = widget.policy.defaultDnsServers.join('\n');
    return FormPage(
      title: l.panelSettingsTraffic,
      onSave: save,
      saving: _saving,
      error: shown?.message,
      children: [
        _switch(
          l.panelSettingsBlockChina,
          l.panelSettingsBlockChinaTip,
          _policy.blockChina,
          (on) => _policy.copyWith(blockChina: on),
        ),
        _switch(
          l.panelSettingsBlockBitTorrent,
          l.panelSettingsBlockBitTorrentTip,
          _policy.blockBitTorrent,
          (on) => _policy.copyWith(blockBitTorrent: on),
        ),
        _switch(
          l.panelSettingsBlockIpv6,
          l.panelSettingsBlockIpv6Tip,
          _policy.blockIPv6,
          (on) => _policy.copyWith(blockIPv6: on),
        ),
        _switch(
          l.panelSettingsIpv4Only,
          l.panelSettingsIpv4OnlyTip,
          _policy.ipv4Only,
          (on) => _policy.copyWith(ipv4Only: on),
        ),
        if (_policy.ipv4Only)
          generateSection(
            title: l.panelSettingsDnsServers,
            actions: [
              if (defaults.isNotEmpty)
                IconButtonData(
                  glyph: AppGlyphs.reset,
                  tooltip: l.panelSettingsDnsDefault,
                  onPressed: () {
                    _dnsServers.text = defaults;
                    edited();
                  },
                ),
            ],
            items: [
              DecorationListItem(
                invalid: shown?.field == 'dnsServers',
                title: TextField(
                  controller: _dnsServers,
                  minLines: 3,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  autocorrect: false,
                  style: AppTextStyle.footnote.of(context).toJetBrainsMono,
                  onChanged: (_) => edited(),
                  decoration: InputDecoration.collapsed(
                    hintText: defaults,
                    hintMaxLines: _maxDnsServers,
                  ),
                ),
              ),
            ],
            footer: l.panelSettingsDnsServersTip,
            last: true,
          ),
      ],
    );
  }
}

class PanelConnectionPolicyForm extends ConsumerStatefulWidget {
  const PanelConnectionPolicyForm({
    super.key,
    required this.serverId,
    required this.policy,
  });

  final String serverId;
  final PanelConnectionPolicy policy;

  @override
  ConsumerState<PanelConnectionPolicyForm> createState() =>
      _PanelConnectionPolicyFormState();
}

class _PanelConnectionPolicyFormState
    extends ConsumerState<PanelConnectionPolicyForm>
    with _PanelSettingsForm<PanelConnectionPolicyForm> {
  late final _connIdle = TextEditingController(
    text: _shownSeconds(widget.policy.connIdle),
  );
  late final _handshake = TextEditingController(
    text: _shownSeconds(widget.policy.handshake),
  );

  @override
  String get serverId => widget.serverId;

  @override
  void dispose() {
    _connIdle.dispose();
    _handshake.dispose();
    super.dispose();
  }

  static String _shownSeconds(int seconds) => seconds == 0 ? '' : '$seconds';

  static int? _seconds(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? 0 : int.tryParse(text);
  }

  @override
  String? fieldMessage(String field) {
    final l = context.appLocalizations;
    return switch (field) {
      'connIdle' => l.panelSettingsConnIdleRange,
      'handshake' => l.panelSettingsHandshakeRange,
      _ => null,
    };
  }

  @override
  _Issue? issue() {
    final connIdle = _seconds(_connIdle);
    final handshake = _seconds(_handshake);
    final field = switch ((connIdle, handshake)) {
      (null, _) => 'connIdle',
      (final idle?, _)
          when idle != 0 && (idle < _minConnIdle || idle > _maxConnIdle) =>
        'connIdle',
      (_, null) => 'handshake',
      (_, final limit?) when limit > _maxHandshake => 'handshake',
      _ => null,
    };
    return field == null ? null : (field: field, message: fieldMessage(field)!);
  }

  @override
  Future<void> change(PanelAdmin admin) => admin.updateConnectionPolicy(
    serverId,
    widget.policy.copyWith(
      connIdle: _seconds(_connIdle)!,
      handshake: _seconds(_handshake)!,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final shown = _shown;
    Widget field(
      String name,
      String title,
      TextEditingController controller,
      int fallback,
      String tip, {
      bool last = false,
    }) {
      return generateSection(
        items: [
          FormRow(
            title: title,
            invalid: shown?.field == name,
            trailing: FormRowTextField(
              controller: controller,
              hintText: '$fallback',
              keyboardType: TextInputType.number,
              inputFormatters: TextInputLimits.digitsOnly(TextInputLimits.port),
              onChanged: (_) => edited(),
              onFieldSubmitted: (_) => save(),
            ),
          ),
        ],
        footer: tip,
        last: last,
      );
    }

    return FormPage(
      title: l.panelSettingsConnection,
      onSave: save,
      saving: _saving,
      error: shown?.message,
      children: [
        field(
          'connIdle',
          l.panelSettingsConnIdle,
          _connIdle,
          widget.policy.defaultConnIdle,
          l.panelSettingsConnIdleTip(widget.policy.defaultConnIdle),
        ),
        field(
          'handshake',
          l.panelSettingsHandshake,
          _handshake,
          widget.policy.defaultHandshake,
          l.panelSettingsHandshakeTip(widget.policy.defaultHandshake),
          last: true,
        ),
      ],
    );
  }
}
