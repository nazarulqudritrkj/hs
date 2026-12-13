import 'package:flutter/material.dart';
import '../../app/theme/light_island_theme.dart';
import 'liquid_glass_kit.dart';

/// Primary elevated Light Island container optimized for 60 FPS scrolling.
class LightIslandCard extends StatelessWidget {
  const LightIslandCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = LightIslandMetrics.islandRadius,
    this.backgroundColor,
    this.highContrast = false,
    this.interactiveHover = false,
    this.useBackdropBlur = false,
    this.tintColor,
    this.semanticsLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? backgroundColor;
  final bool highContrast;
  final bool interactiveHover;
  final bool useBackdropBlur;
  final Color? tintColor;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return LiquidGlassSurface(
      padding: padding,
      borderRadius: borderRadius,
      highContrast: highContrast,
      interactiveHover: interactiveHover,
      useBackdropBlur: useBackdropBlur,
      reducedMotion: reducedMotion,
      tintColor: tintColor ?? backgroundColor,
      semanticsLabel: semanticsLabel,
      child: child,
    );
  }
}

/// Nested sub-island tile for summary data inside a [LightIslandCard].
class SubIslandTile extends StatelessWidget {
  const SubIslandTile({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.backgroundColor = const Color(0xCCF1F5F9),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(LightIslandMetrics.subIslandRadius),
        border: Border.all(color: LightIslandColors.border),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

enum StatusTone { success, warning, danger, info, neutral }

/// Accessible status pill that ALWAYS pairs color with an icon and text label
/// (WCAG 2.2 Use of Color compliance).
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (fg, bg, defaultIcon) = switch (tone) {
      StatusTone.success => (
        LightIslandColors.success,
        LightIslandColors.successSoft,
        Icons.check_circle_rounded,
      ),
      StatusTone.warning => (
        LightIslandColors.warning,
        LightIslandColors.warningSoft,
        Icons.schedule_rounded,
      ),
      StatusTone.danger => (
        LightIslandColors.danger,
        LightIslandColors.dangerSoft,
        Icons.warning_amber_rounded,
      ),
      StatusTone.info => (
        LightIslandColors.info,
        LightIslandColors.infoSoft,
        Icons.info_rounded,
      ),
      StatusTone.neutral => (
        LightIslandColors.textSecondary,
        LightIslandColors.subIslandSurface,
        Icons.circle_outlined,
      ),
    };

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(LightIslandMetrics.pillRadius),
          border: Border.all(color: fg.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? defaultIcon, size: 14.5, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Standardized KPI island card with tabular figures and accessible hierarchy.
class KpiIslandCard extends StatelessWidget {
  const KpiIslandCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.tone,
    required this.badgeLabel,
    this.highContrast = false,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final StatusTone tone;
  final String badgeLabel;
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return LightIslandCard(
      highContrast: highContrast,
      interactiveHover: true,
      semanticsLabel: '$title: $value, $badgeLabel. $subtitle',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      LightIslandColors.brandCrimsonSoft,
                      LightIslandColors.techCyanSoft,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: LightIslandColors.border),
                ),
                child: Icon(
                  icon,
                  color: LightIslandColors.brandCrimson,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: LightIslandColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: LightIslandColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusPill(label: badgeLabel, tone: tone),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: LightIslandColors.textMuted,
                  fontWeight: FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
