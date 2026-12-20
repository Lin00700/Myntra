import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel_pairing_issue.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/deploy_panel_server.dart';
import 'package:fl_clash/views/profiles/panel/common.dart';
import 'package:fl_clash/views/profiles/panel/destinations.dart';
import 'package:fl_clash/views/profiles/panel/settings_forms.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PanelSettingsView extends ConsumerWidget {
  const PanelSettingsView({super.key, required this.serverId, this.onOpenPage});

  final String serverId;

  /// Opens a page in its own window on the desktop; null pushes it here.
  final ValueChanged<PanelManagePage>? onOpenPage;

  static const _morePages = [
    PanelManagePage.account,
    PanelManagePage.reach,
    PanelManagePage.attacks,
  ];

  void _refresh(WidgetRef ref) => ref
    ..invalidate(panelSettingsProvider(serverId))
    ..invalidate(panelTrafficPolicyProvider(serverId))
    ..invalidate(panelConnectionPolicyProvider(serverId));

  void _open(BuildContext context, Widget form) {
    unawaited(
      showFormSheet<void>(
        context: context,
        props: SheetProps(backgroundColor: SkyColors.of(context).paper),
        builder: (_) => form,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.appLocalizations;
    final server = ref.watch(panelServerProvider(serverId));
    final hasSshMaintenance =
        server != null &&
        ref.watch(secretStoreProvider) != null &&
        canRepairPanelServerOverSsh(server);
    final settings = ref.watch(panelSettingsProvider(serverId));
    final traffic = ref.watch(panelTrafficPolicyProvider(serverId));
    final connection = ref.watch(panelConnectionPolicyProvider(serverId));
    return PanelBackdrop(
      child: Scaffold(
        backgroundColor: SkyColors.of(context).clear,
        title: l.panelSettingsTitle,
        iconActions: [
          IconButtonData(
            glyph: AppGlyphs.refresh,
            tooltip: l.refresh,
            isLoading:
                settings.isLoading || traffic.isLoading || connection.isLoading,
            onPressed: () => _refresh(ref),
          ),
        ],
        body: PanelAsyncBody(
          value: settings,
          onRetry: () => _refresh(ref),
          builder: (settings) => ListView(
            padding: context.listInsets.page().copyWith(
              top: context.sectionsTopPadding,
              bottom: 16 + context.bottomInset,
            ),
            children: [
              _general(context, l, settings),
              _traffic(context, l, traffic),
              _connection(context, l, connection),
              if (hasSshMaintenance) _maintenance(context, l, server),
              _more(context, l),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String title, String value, VoidCallback onPressed) {
    return DecorationListItem(
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const DisclosureIndicator(),
      onPressed: onPressed,
    );
  }

  IconButtonData _edit(AppLocalizations l, VoidCallback onPressed) =>
      IconButtonData(
        glyph: AppGlyphs.edit,
        tooltip: l.edit,
        onPressed: onPressed,
      );

  Widget _general(
    BuildContext context,
    AppLocalizations l,
    PanelSettings settings,
  ) {
    void open() => _open(
      context,
      PanelGeneralSettingsForm(serverId: serverId, settings: settings),
    );
    String orNotSet(String value) =>
        value.isEmpty ? l.panelSettingsNotSet : value;
    return generateSection(
      title: l.panelSettingsGeneral,
      atTop: true,
      actions: [_edit(l, open)],
      items: [
        _row(l.panelSettingsPublicHost, orNotSet(settings.publicHost), open),
        _row(
          l.panelSettingsSubscriptionBaseUrl,
          orNotSet(settings.subscriptionBaseUrl),
          open,
        ),
        _row(
          l.panelSettingsRegion,
          panelRegionLabel(l, settings.serverRegion),
          open,
        ),
        _row(l.panelSettingsTimeZone, orNotSet(settings.timeZone), open),
      ],
    );
  }

  Widget _traffic(
    BuildContext context,
    AppLocalizations l,
    AsyncValue<PanelTrafficPolicy> value,
  ) {
    final policy = value.value;
    if (policy == null) {
      return generateSection(
        title: l.panelSettingsTraffic,
        items: [panelSectionNote(context, error: value.error)],
      );
    }
    void open() => _open(
      context,
      PanelTrafficPolicyForm(serverId: serverId, policy: policy),
    );
    String onOff(bool on) => on ? l.enabled : l.disabled;
    return generateSection(
      title: l.panelSettingsTraffic,
      actions: [_edit(l, open)],
      items: [
        _row(l.panelSettingsBlockChina, onOff(policy.blockChina), open),
        _row(
          l.panelSettingsBlockBitTorrent,
          onOff(policy.blockBitTorrent),
          open,
        ),
        _row(l.panelSettingsBlockIpv6, onOff(policy.blockIPv6), open),
        _row(l.panelSettingsIpv4Only, onOff(policy.ipv4Only), open),
        if (policy.ipv4Only)
          _row(
            l.panelSettingsDnsServers,
            l.panelSettingsDnsCount(policy.dnsServers.length),
            open,
          ),
      ],
      footer: l.panelSettingsTrafficTip,
    );
  }

  Widget _connection(
    BuildContext context,
    AppLocalizations l,
    AsyncValue<PanelConnectionPolicy> value,
  ) {
    final policy = value.value;
    if (policy == null) {
      return generateSection(
        title: l.panelSettingsConnection,
        items: [panelSectionNote(context, error: value.error)],
      );
    }
    void open() => _open(
      context,
      PanelConnectionPolicyForm(serverId: serverId, policy: policy),
    );
    String seconds(int value, int fallback) => value == 0
        ? l.panelSettingsDefaultValue(l.secondsCount(fallback))
        : l.secondsCount(value);
    return generateSection(
      title: l.panelSettingsConnection,
      actions: [_edit(l, open)],
      items: [
        _row(
          l.panelSettingsConnIdle,
          seconds(policy.connIdle, policy.defaultConnIdle),
          open,
        ),
        _row(
          l.panelSettingsHandshake,
          seconds(policy.handshake, policy.defaultHandshake),
          open,
        ),
      ],
      footer: l.panelSettingsConnectionTip,
    );
  }

  Widget _maintenance(
    BuildContext context,
    AppLocalizations l,
    PanelServer server,
  ) {
    return generateSection(
      title: l.panelSettingsMaintenance,
      items: [
        DecorationListItem(
          leading: const GlyphIcon(AppGlyphs.upload),
          title: Text(l.mintyxUpgradeTitle),
          trailing: const DisclosureIndicator(),
          onPressed: () => showUpgradePanelServerSheet(context, server),
        ),
        DecorationListItem(
          leading: const GlyphIcon(AppGlyphs.password),
          title: Text(l.mintyxResetPasswordTitle),
          trailing: const DisclosureIndicator(),
          onPressed: () => showResetPanelPasswordSheet(context, server),
        ),
      ],
      footer: l.panelSettingsMaintenanceTip,
    );
  }

  Widget _more(BuildContext context, AppLocalizations l) {
    void open(PanelManagePage page) {
      if (onOpenPage case final opener?) {
        opener(page);
        return;
      }
      unawaited(BaseNavigator.push(context, page.page(serverId)));
    }

    return generateSection(
      title: l.panelSettingsMore,
      items: [
        for (final page in _morePages)
          DecorationListItem(
            leading: GlyphIcon(page.glyph),
            title: Text(page.label(l)),
            trailing: const DisclosureIndicator(),
            onPressed: () => open(page),
          ),
      ],
      footer: l.panelSettingsMoreTip,
      last: true,
    );
  }
}
