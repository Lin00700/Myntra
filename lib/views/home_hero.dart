import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/server_places.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/home_protection.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _paintDuration = Duration(milliseconds: 350);

/// The one big button that connects, with where it connects to under it.
class HomeHero extends ConsumerWidget {
  const HomeHero({super.key, required this.status, required this.width});

  final ValueListenable<GuardStatus?> status;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder<GuardStatus?>(
      valueListenable: status,
      builder: (context, status, _) => Consumer(
        builder: (context, ref, _) {
          final protection = HomeProtection.read(
            ref.watch,
            context.appLocalizations,
            status,
          );
          final ring = math
              .min(MediaQuery.sizeOf(context).height * 0.4, width * 0.72)
              .clamp(180.0, 300.0);
          return Column(
            children: [
              _PowerRing(protection: protection, size: ring),
              SizedBox(height: ring * _PowerRing.badgeOverhang + 12),
              const _PlaceName(),
              if (protection.note case final note?) _Note(note),
              _SideActions(protection: protection),
            ],
          );
        },
      ),
    );
  }
}

class _PowerRing extends StatelessWidget {
  const _PowerRing({required this.protection, required this.size});

  static const badgeOverhang = 0.09;
  static const _button = 0.707;
  static const _glyph = 0.31;
  static const _badge = 0.213;

  /// The indicator keeps its ring within 20 of 24.
  static const _arc = 1.09;

  final HomeProtection protection;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    final arc = size * _arc;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.card,
                shape: AppShape.circle.copyWith(
                  side: BorderSide(color: colors.cardEdge),
                ),
                shadows: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 32,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
            ),
          ),
          if (protection.tone == ProtectionTone.busy)
            Positioned(
              left: (size - arc) / 2,
              top: (size - arc) / 2,
              child: IgnorePointer(
                child: ActivityIndicator(size: arc, color: colors.accent),
              ),
            ),
          SizedBox.square(
            dimension: size * _button,
            child: PowerButton(
              protection: protection,
              glyphSize: size * _glyph,
            ),
          ),
          Positioned(
            bottom: -size * badgeOverhang,
            child: _StateBadge(protection: protection, size: size * _badge),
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
                blurRadius: 40,
                offset: const Offset(0, 14),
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

class _StateBadge extends StatelessWidget {
  const _StateBadge({required this.protection, required this.size});

  final HomeProtection protection;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    final color = protection.badgeAlerts
        ? colors.danger
        : switch (protection.tone) {
            ProtectionTone.on => colors.accent,
            ProtectionTone.danger => colors.danger,
            ProtectionTone.idle || ProtectionTone.busy => colors.inkMuted,
          };
    return Tooltip(
      message: protection.spoken,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        liveRegion: true,
        label: protection.spoken,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: colors.paper,
            shape: AppShape.circle,
            shadows: [
              BoxShadow(
                color: colors.shadow.withValues(alpha: colors.shadow.a * 2),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: GlyphIcon(protection.badge, size: size * 0.54, color: color),
        ),
      ),
    );
  }
}

class _PlaceName extends ConsumerWidget {
  const _PlaceName();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedPlaceProvider);
    if (selected == null) return const SizedBox.shrink();
    final warning = selected.node.warning;
    return Column(
      spacing: 4,
      children: [
        Text(
          selected.place.label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.largeTitle
              .of(context, emphasized: true)
              .copyWith(color: SkyColors.of(context).ink),
        ),
        if (warning.isNotEmpty)
          Tooltip(
            message: context.appLocalizations.nodeWarningHint(warning),
            child: NodeWarningTag(warning: warning),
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

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTextStyle.subheadline
              .of(context)
              .copyWith(color: SkyColors.of(context).inkMuted),
        ),
      ),
    );
  }
}

/// What else the state allows besides the big button.
class _SideActions extends ConsumerWidget {
  const _SideActions({required this.protection});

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
    if (actions.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 12,
        children: actions,
      ),
    );
  }
}
