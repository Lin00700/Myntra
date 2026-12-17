import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/views/config/filters.dart';
import 'package:fl_clash/views/config/icon_sets.dart';
import 'package:fl_clash/views/config/mitm.dart';
import 'package:fl_clash/views/config/mitm_modules.dart';
import 'package:fl_clash/views/config/providers.dart';
import 'package:fl_clash/views/config/scripts.dart';
import 'package:fl_clash/views/profiles/custom/custom_proxies.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'rules.dart';

class AdvancedConfigView extends ConsumerWidget {
  const AdvancedConfigView({super.key, this.isAndroid});

  final bool? isAndroid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final isAndroid = this.isAndroid ?? system.isAndroid;
    final concord = ref.watch(coreHandlerProvider).isConcord;
    final unsupported = concord
        ? Text(appLocalizations.editorUnavailable)
        : null;
    final items = [
      ListItem.open(
        title: Text(appLocalizations.addedRules),
        leading: const GlyphIcon(AppGlyphs.rules),
        widget: const AddedRulesView(),
      ),
      ListItem.open(
        title: Text(appLocalizations.script),
        subtitle: unsupported,
        enabled: !concord,
        leading: const GlyphIcon(AppGlyphs.code),
        widget: const ScriptsView(),
      ),
    ];
    final customItems = [
      ListItem.open(
        title: Text(appLocalizations.proxies),
        subtitle: unsupported,
        enabled: !concord,
        leading: const GlyphIcon(AppGlyphs.proxies),
        widget: const CustomProxiesView(),
      ),
      ListItem.open(
        title: Text(appLocalizations.ruleProviders),
        subtitle: unsupported,
        enabled: !concord,
        leading: const GlyphIcon(AppGlyphs.resources),
        widget: const ClashProvidersView(),
      ),
      ListItem.open(
        title: Text(appLocalizations.filters),
        leading: const GlyphIcon(AppGlyphs.filter),
        widget: const FiltersView(),
      ),
      ListItem.open(
        title: Text(appLocalizations.iconSets),
        leading: const GlyphIcon(AppGlyphs.photos),
        widget: const IconSetsView(),
      ),
    ];
    return Scaffold(
      title: appLocalizations.advancedConfig,
      isLoading: ref.watch(loadingProvider(LoadingTag.mitm)),
      body: ListView(
        padding: context.listInsets.page().copyWith(
          top: context.sectionsTopPadding,
          bottom: 16 + context.bottomInset,
        ),
        children: [
          generateSection(items: items),
          generateSection(
            title: appLocalizations.customResources,
            items: customItems,
          ),
          if (rsFeature)
            generateSection(
              title: appLocalizations.mitm,
              footer: isAndroid ? appLocalizations.mitmAndroidRootDesc : null,
              last: true,
              items: [
                const MitmEnableItem(),
                const MitmModulesItem(),
                const MitmHostnameItem(),
                ListItem.open(
                  title: Text(appLocalizations.options),
                  leading: const GlyphIcon(AppGlyphs.sliders),
                  widget: MitmOptionsView(isAndroid: isAndroid),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
