import 'package:flutter/material.dart';
import '../../app/theme/light_island_theme.dart';
import 'hs_brand_logo.dart';

/// Lightweight skeleton placeholder block for loading states (zero BackdropFilter).
class LightSkeletonBox extends StatelessWidget {
  const LightSkeletonBox({
    super.key,
    this.height = 16,
    this.width = double.infinity,
    this.borderRadius = 10,
  });

  final double height;
  final double width;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: LightIslandColors.subIslandSurface,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// Smooth loading state shown while deferred routes (`loadLibrary()`) or async
/// Supabase queries initialize.
class DeferredRouteSplash extends StatelessWidget {
  const DeferredRouteSplash({
    super.key,
    this.message = 'Menyiapkan modul operasional...',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LightIslandColors.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: LightIslandColors.islandSurface,
                  borderRadius:
                      BorderRadius.circular(LightIslandMetrics.islandRadius),
                  border: Border.all(color: LightIslandColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: LightIslandColors.ambientShadow,
                      blurRadius: 20,
                      offset: Offset(0, 8),
                      spreadRadius: -6,
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const HsBrandLogo(size: 52, borderRadius: 16),
                      const SizedBox(height: 16),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 14),
                      const LinearProgressIndicator(
                        minHeight: 4,
                        borderRadius: BorderRadius.all(Radius.circular(999)),
                      ),
                      const SizedBox(height: 16),
                      const LightSkeletonBox(height: 14),
                      const SizedBox(height: 8),
                      const LightSkeletonBox(height: 14, width: 220),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Clean empty-state card with optional action button.
class EmptyStateIsland extends StatelessWidget {
  const EmptyStateIsland({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.inbox_rounded,
    this.action,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LightIslandColors.islandSurface,
        borderRadius: BorderRadius.circular(LightIslandMetrics.islandRadius),
        border: Border.all(color: LightIslandColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 36, color: LightIslandColors.textMuted),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (action != null) ...[
              const SizedBox(height: 14),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
