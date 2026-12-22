import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/node_exits.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/providers/server_places.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/home_protection.dart';
import 'package:fl_clash/views/home_route.dart';
import 'package:fl_clash/views/home_servers.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _paintDuration = Duration(milliseconds: 350);

/// Digits of one width, so a rate does not shift as it changes.
const _figures = [FontFeature.tabularFigures()];

/// The card under the map: where the traffic goes and leaves, the one button
/// that connects, how fast it runs, and the [controls].
class HomeDock extends StatelessWidget {
  const HomeDock({
    super.key,
    required this.status,
    required this.compact,
    required this.controls,
  });

  final ValueListenable<GuardStatus?> status;
  final bool compact;
  final Widget controls;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<GuardStatus?>(
      valueListenable: status,
      builder: (context, status, _) => Consumer(
        builder: (context, ref, _) {
          final protection = HomeProtection.read(
            ref.watch,
            context.appLocalizations,
            status,
          );
          return SkyCard(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 18 : 26,
              vertical: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                compact ? _narrow(protection) : _wide(protection),
                _Footnote(protection: protection),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _wide(HomeProtection protection) => Row(
    spacing: 20,
    children: [
      Expanded(child: _Destination(running: protection.running)),
      _Power(protection: protection, size: 92),
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 10,
          children: [if (protection.running) const _Speeds(), controls],
        ),
      ),
    ],
  );

  Widget _narrow(HomeProtection protection) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 14,
    children: [
      Row(
        spacing: 14,
        children: [
          Expanded(child: _Destination(running: protection.running)),
          _Power(protection: protection, size: 76),
        ],
      ),
      if (protection.running) const _Speeds(),
      controls,
    ],
  );
}

class _Power extends StatelessWidget {
  const _Power({required this.protection, required this.size});

  /// The indicator keeps its ring within 20 of 24.
  static const _arc = 1.36;

  final HomeProtection protection;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (protection.tone == ProtectionTone.busy)
            Positioned(
              left: size * (1 - _arc) / 2,
              top: size * (1 - _arc) / 2,
              child: IgnorePointer(
                child: ActivityIndicator(
                  size: size * _arc,
                  color: SkyColors.of(context).accent,
                ),
              ),
            ),
          Positioned.fill(
            child: PowerButton(protection: protection, glyphSize: size * 0.46),
          ),
        ],
      ),
    );
  }
}

class PowerButton extends ConsumerWidget {
  const PowerButton({
    super.key,
    required this.protection,
    required this.glyphSize,
  });

  final HomeProtection protection;
  final double glyphSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colors = SkyColors.of(context);
    final enabled =
        protection.running ||
        ref.watch(profilesProvider.select((state) => state.isNotEmpty));
    final busy = protection.tone == ProtectionTone.busy;
    final fill = !enabled
        ? colors.well
        : switch (protection.tone) {
            ProtectionTone.idle => colors.primary,
            ProtectionTone.busy => colors.inkMuted,
            ProtectionTone.on => colors.accent,
            ProtectionTone.danger => colors.danger,
          };
    final glow = switch (protection.tone) {
      ProtectionTone.on || ProtectionTone.danger => fill.withValues(alpha: 0.4),
      ProtectionTone.idle || ProtectionTone.busy => colors.shadow,
    };
    final (glyph, label) = switch (protection) {
      HomeProtection(repairs: true) => (
        AppGlyphs.wrench,
        appLocalizations.reauthorizeCore,
      ),
      HomeProtection(starting: true) => (
        AppGlyphs.stop,
        appLocalizations.cancel,
      ),
      HomeProtection(running: true) => (
        busy ? AppGlyphs.stop : AppGlyphs.power,
        appLocalizations.disconnect,
      ),
      _ => (AppGlyphs.power, appLocalizations.connect),
    };
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: label,
        excludeSemantics: true,
        child: AnimatedContainer(
          duration: context.motionDuration(_paintDuration),
          decoration: ShapeDecoration(
            shape: AppShape.circle,
            shadows: [
              BoxShadow(
                color: glow,
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: PressSurface(
            fill: fill,
            shape: AppShape.circle,
            look: PressLook.tint,
            foreground: enabled ? colors.onPrimary : colors.inkMuted,
            iconSize: glyphSize,
            onPressed: enabled ? () => _press(ref) : null,
            child: Center(child: GlyphIcon(glyph)),
          ),
        ),
      ),
    );
  }

  void _press(WidgetRef ref) {
    if (protection.repairs) {
      ref.read(setupActionProvider.notifier).reauthorizeCore();
    } else if (protection.starting) {
      ref.read(setupActionProvider.notifier).setRunning(false);
    } else {
      ref.read(commonActionProvider.notifier).toggleRunning();
    }
  }
}

/// The place in use, whose flag offers its protocols, over where the traffic
/// leaves.
class _Destination extends ConsumerWidget {
  const _Destination({required this.running});

  static const _flag = 56.0;

  final bool running;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = SkyColors.of(context);
    final selected = ref.watch(selectedPlaceProvider);
    final place = selected?.place;
    final warning = selected?.node.warning ?? '';
    return Row(
      spacing: 14,
      children: [
        if (place != null)
          SizedBox.square(
            dimension: _flag,
            child: Tooltip(
              message: place.protocolLabel(selected!.node),
              excludeFromSemantics: true,
              child: Semantics(
                button: true,
                label: place.protocolLabel(selected.node),
                excludeSemantics: true,
                child: Builder(
                  builder: (context) => PressSurface(
                    fill: const Color(0x00000000),
                    shape: AppShape.circle,
                    look: PressLook.tint,
                    onPressed: () => pressPlace(context, ref, place),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        FlagDisc(
                          country: ref.watch(
                            nodeExitsProvider.select(
                              (exits) => placeCountry(place, exits),
                            ),
                          ),
                          size: _flag,
                        ),
                        if (place.nodes.length > 1)
                          PositionedDirectional(
                            end: -4,
                            bottom: -4,
                            child: CornerMark(
                              glyph: ProtocolGlyphs.of(selected.node.type),
                              color: running ? colors.accent : colors.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: [
              if (place != null)
                Text(
                  place.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.title2
                      .of(context, emphasized: true)
                      .copyWith(color: colors.ink),
                ),
              if (warning.isNotEmpty)
                Tooltip(
                  message: context.appLocalizations.nodeWarningHint(warning),
                  child: NodeWarningTag(warning: warning),
                ),
              if (running) const _ExitLine(),
            ],
          ),
        ),
      ],
    );
  }
}

/// The address the world sees; a press copies it.
class _ExitLine extends ConsumerWidget {
  const _ExitLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colors = SkyColors.of(context);
    final exit = ref.watch(
      outboundIpProbeProvider.select((state) => state.entryOf(routedOutbound)),
    );
    final info = exit.value;
    final failed = info == null && exit.phase == ProbePhase.failed;
    final spoken = info != null
        ? appLocalizations.exitAddress('${info.ip} · ${info.countryCode}')
        : failed
        ? appLocalizations.exitUnavailable
        : appLocalizations.exitChecking;
    // Shrunk to fit, an IPv6 address would be too small to read.
    final address = Text(
      info?.ip ?? '',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyle.subheadline
          .of(context)
          .copyWith(color: colors.ink, fontFeatures: _figures),
    );
    return Tooltip(
      message: spoken,
      excludeFromSemantics: true,
      child: Semantics(
        button: info != null,
        label: spoken,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: info == null ? null : () => unawaited(dialogs.copy(info.ip)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              GlyphIcon(
                AppGlyphs.openExternal,
                size: 17,
                color: failed ? colors.danger : colors.inkMuted,
              ),
              if (info != null) ...[
                Flexible(
                  child: info.ip.contains(':')
                      ? address
                      : FittedBox(fit: BoxFit.scaleDown, child: address),
                ),
                RoundFlag(country: info.countryCode, size: 16),
              ] else if (failed)
                GlyphIcon(AppGlyphs.close, size: 14, color: colors.danger)
              else
                ActivityIndicator(size: 14, color: colors.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the place in use carries right now, down first.
class _Speeds extends ConsumerWidget {
  const _Speeds();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final place = ref.watch(
      selectedPlaceProvider.select((selected) => selected?.place),
    );
    final (down, up) = ref.watch(
      nodeSpeedsProvider.select((speeds) {
        var down = 0;
        var up = 0;
        for (final node in place?.nodes ?? const <Proxy>[]) {
          if (speeds[node.name] case final speed?) {
            down += speed.down.toInt();
            up += speed.up.toInt();
          }
        }
        return (down, up);
      }),
    );
    return RepaintBoundary(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          _rate(context, AppGlyphs.arrowDown, down),
          _rate(context, AppGlyphs.arrowUp, up),
        ],
      ),
    );
  }

  static Widget _rate(BuildContext context, Glyph glyph, int bytes) {
    final colors = SkyColors.of(context);
    final show = bytes.traffic;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        GlyphIcon(
          glyph,
          size: 17,
          color: bytes > 0 ? colors.accent : colors.inkMuted,
        ),
        Text(
          '${show.value} ${show.unit}/s',
          maxLines: 1,
          style: AppTextStyle.subheadline
              .of(context, emphasized: true)
              .copyWith(color: colors.ink, fontFeatures: _figures),
        ),
      ],
    );
  }
}

/// A red mark after a node's name: an exclamation and the service, in text.
class NodeWarningTag extends StatelessWidget {
  const NodeWarningTag({super.key, required this.warning});

  final String warning;

  @override
  Widget build(BuildContext context) {
    final danger = SkyColors.of(context).danger;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: danger.withValues(alpha: 0.12),
        shape: AppShape.full,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        child: Text(
          '! $warning',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.caption1
              .of(context, emphasized: true)
              .copyWith(color: danger),
        ),
      ),
    );
  }
}

/// The one line a state needs spelled out, and what else it allows besides the
/// big button.
class _Footnote extends ConsumerWidget {
  const _Footnote({required this.protection});

  final HomeProtection protection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final actions = [
      if (protection.repairs)
        SkyIconButton(
          glyph: AppGlyphs.power,
          label: appLocalizations.disconnect,
          onPressed: ref.read(commonActionProvider.notifier).toggleRunning,
        )
      else if (protection.canReauthorize)
        SkyIconButton(
          glyph: AppGlyphs.wrench,
          label: appLocalizations.reauthorizeCore,
          onPressed: ref.read(setupActionProvider.notifier).reauthorizeCore,
        ),
      if (protection.canAllowDirect)
        SkyIconButton(
          glyph: AppGlyphs.lockOpen,
          label: appLocalizations.allowDirect,
          onPressed: ref.read(commonActionProvider.notifier).allowDirect,
        ),
    ];
    final note = protection.note;
    if (actions.isEmpty && note == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 12,
        children: [
          if (note != null)
            Flexible(
              child: Text(
                note,
                textAlign: TextAlign.center,
                style: AppTextStyle.subheadline
                    .of(context)
                    .copyWith(color: SkyColors.of(context).inkMuted),
              ),
            ),
          ...actions,
        ],
      ),
    );
  }
}
