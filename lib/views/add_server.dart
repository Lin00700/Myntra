import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/mintyx.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/deploy_panel_server.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showAddServerSheet(BuildContext context) {
  return showFormSheet<void>(
    context: context,
    props: SheetProps(backgroundColor: SkyColors.of(context).paper),
    builder: (_) => const AddServerForm(),
  );
}

/// What the pasted text holds, one link a line.
@immutable
class AddServerLines {
  const AddServerLines._({
    required this.shareLinks,
    required this.subscriptions,
    required this.unreadable,
  });

  factory AddServerLines.parse(String text) {
    final shareLinks = <String>{};
    final subscriptions = <String>{};
    var unreadable = 0;
    for (final raw in text.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) {
        continue;
      }
      if (line.isShareLink) {
        shareLinks.add(line);
      } else if (line.isUrl) {
        subscriptions.add(line);
      } else {
        unreadable++;
      }
    }
    return AddServerLines._(
      shareLinks: shareLinks.toList(),
      subscriptions: subscriptions.toList(),
      unreadable: unreadable,
    );
  }

  static const empty = AddServerLines._(
    shareLinks: [],
    subscriptions: [],
    unreadable: 0,
  );

  final List<String> shareLinks;
  final List<String> subscriptions;
  final int unreadable;

  bool get isEmpty => !hasLinks && unreadable == 0;

  bool get hasLinks => shareLinks.isNotEmpty || subscriptions.isNotEmpty;

  bool get canAdd => hasLinks && unreadable == 0;

  bool sameCounts(AddServerLines other) =>
      shareLinks.length == other.shareLinks.length &&
      subscriptions.length == other.subscriptions.length &&
      unreadable == other.unreadable;
}

class AddServerForm extends ConsumerStatefulWidget {
  const AddServerForm({super.key});

  @override
  ConsumerState<AddServerForm> createState() => _AddServerFormState();
}

class _AddServerFormState extends ConsumerState<AddServerForm> {
  final _controller = TextEditingController();
  var _lines = AddServerLines.empty;
  var _tried = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleChanged);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleChanged() {
    final lines = AddServerLines.parse(_controller.text);
    if (lines.sameCounts(_lines)) {
      _lines = lines;
      return;
    }
    setState(() {
      _lines = lines;
      _tried = false;
    });
  }

  Future<void> _paste() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim();
    if (text == null || text.isEmpty || !mounted) {
      return;
    }
    final current = _controller.text.trimRight();
    _controller.value = TextEditingValue(
      text: current.isEmpty ? text : '$current\n$text',
      selection: TextSelection.collapsed(
        offset: current.isEmpty
            ? text.length
            : current.length + text.length + 1,
      ),
    );
  }

  Future<void> _submit() async {
    final lines = _lines;
    if (!lines.canAdd) {
      setState(() => _tried = true);
      return;
    }
    final profilesAction = ref.read(profilesActionProvider.notifier);
    final existing = {
      for (final profile in ref.read(profilesProvider))
        if (profile.url.isNotEmpty) profile.url,
    };
    final urls = [
      for (final url in lines.subscriptions)
        if (!existing.contains(url)) url,
    ];
    Navigator.of(context).pop();
    if (lines.shareLinks.isNotEmpty) {
      await profilesAction.addShareLinks(lines.shareLinks);
    }
    switch (urls) {
      case []:
        break;
      case [final single]:
        await profilesAction.addProfileFromLink(single, navigate: false);
      default:
        await profilesAction.addProfilesFromLinks(urls, navigate: false);
    }
  }

  String? _summary(AppLocalizations appLocalizations) {
    final lines = _lines;
    if (lines.isEmpty) {
      return _tried ? appLocalizations.addServerEmpty : null;
    }
    return [
      if (lines.shareLinks.isNotEmpty)
        appLocalizations.serverLinksCount(lines.shareLinks.length),
      if (lines.subscriptions.isNotEmpty)
        appLocalizations.subscriptionUrlsCount(lines.subscriptions.length),
      if (lines.unreadable > 0)
        appLocalizations.unreadableLinesCount(lines.unreadable),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colors = SkyColors.of(context);
    final summary = _summary(appLocalizations);
    final failing = _lines.unreadable > 0 || (_tried && _lines.isEmpty);
    final caption = AppTextStyle.footnote.of(context);
    return Scaffold(
      title: appLocalizations.addServer,
      body: ListView(
        shrinkWrap: true,
        padding: EdgeInsets.fromLTRB(
          20,
          context.contentTopPadding,
          20,
          20 + context.bottomInset,
        ),
        children: [
          FilledInputTheme(
            borderRadius: AppRadius.lg,
            fillColor: colors.well,
            contentPadding: const EdgeInsets.all(14),
            child: TextField(
              controller: _controller,
              autofocus: true,
              autocorrect: false,
              keyboardType: TextInputType.multiline,
              minLines: 4,
              maxLines: 8,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colors.ink),
              decoration: InputDecoration(
                hintText: appLocalizations.addServerHint,
                hintMaxLines: 4,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            spacing: 12,
            children: [
              SizedBox(
                height: 34,
                child: PressSurface(
                  fill: colors.well,
                  shape: AppShape.full,
                  look: PressLook.tint,
                  foreground: colors.ink,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  onPressed: _paste,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      GlyphIcon(AppGlyphs.paste, size: 16, color: colors.ink),
                      Text(
                        appLocalizations.paste,
                        style: caption.copyWith(color: colors.ink),
                      ),
                    ],
                  ),
                ),
              ),
              if (summary != null)
                Expanded(
                  child: Text(
                    summary,
                    style: caption.copyWith(
                      color: failing ? colors.danger : colors.inkMuted,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: SkyButton(label: appLocalizations.add, onPressed: _submit),
          ),
          if (ref.watch(secretStoreProvider) != null) ...[
            const SizedBox(height: 24),
            const MintyxDeployNote(),
          ],
        ],
      ),
    );
  }
}

/// The way to a first server: Mintyx deploys one and pairs it with this
/// computer, so it belongs only where panels can be added.
class MintyxDeployNote extends ConsumerWidget {
  const MintyxDeployNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colors = SkyColors.of(context);
    final style = AppTextStyle.footnote.of(context);
    final canDeployInApp = ref.watch(secretStoreProvider) != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Text(
          appLocalizations.mintyxDeployHint,
          style: style.copyWith(color: colors.inkMuted),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              height: 34,
              child: PressSurface(
                fill: colors.well,
                shape: AppShape.full,
                look: PressLook.tint,
                foreground: colors.ink,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                onPressed: canDeployInApp
                    ? () => showDeployPanelServerSheet(
                        context,
                        closeCallerOnSuccess: true,
                      )
                    : () => openMintyxQuickStart(appLocalizations.localeName),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    GlyphIcon(
                      canDeployInApp
                          ? AppGlyphs.sparkle
                          : AppGlyphs.openExternal,
                      size: 16,
                      color: colors.ink,
                    ),
                    Text(
                      appLocalizations.mintyxDeploy,
                      style: style.copyWith(color: colors.ink),
                    ),
                  ],
                ),
              ),
            ),
            if (canDeployInApp)
              SizedBox(
                height: 34,
                child: PressSurface(
                  fill: const Color(0x00000000),
                  shape: AppShape.full,
                  look: PressLook.tint,
                  foreground: colors.inkMuted,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  onPressed: () =>
                      openMintyxQuickStart(appLocalizations.localeName),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 5,
                    children: [
                      GlyphIcon(
                        AppGlyphs.openExternal,
                        size: 15,
                        color: colors.inkMuted,
                      ),
                      Text(
                        appLocalizations.mintyxDeployGuide,
                        style: style.copyWith(color: colors.inkMuted),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
