import 'package:flutter/material.dart';
import '../../app/theme/light_island_theme.dart';

/// Standard breakpoints matching the SDLC Implementation Plan:
/// - Compact (< 600px): Mobile (Sales Kanvas & Driver)
/// - Medium (600px - 1023px): Tablet (Warehouse & Checker)
/// - Expanded (1024px - 1440px): Desktop (Finance & Distribution Admin)
/// - Wide (> 1440px): Executive Wide Monitor (centered max 1440px container)
enum DeviceBreakpoint { compact, medium, expanded, wide }

class ResponsiveLayout {
  const ResponsiveLayout._();

  static DeviceBreakpoint ofWidth(double width) {
    if (width < 600) return DeviceBreakpoint.compact;
    if (width < 1024) return DeviceBreakpoint.medium;
    if (width <= 1440) return DeviceBreakpoint.expanded;
    return DeviceBreakpoint.wide;
  }

  static DeviceBreakpoint of(BuildContext context) {
    return ofWidth(MediaQuery.sizeOf(context).width);
  }

  static int columnsFor(DeviceBreakpoint bp, {int maxColumns = 4}) {
    final target = switch (bp) {
      DeviceBreakpoint.compact => 1,
      DeviceBreakpoint.medium => 2,
      DeviceBreakpoint.expanded => 3,
      DeviceBreakpoint.wide => 4,
    };
    return target.clamp(1, maxColumns);
  }

  static EdgeInsets pagePadding(DeviceBreakpoint bp) {
    return switch (bp) {
      DeviceBreakpoint.compact => const EdgeInsets.fromLTRB(14, 12, 14, 24),
      DeviceBreakpoint.medium => const EdgeInsets.fromLTRB(20, 16, 20, 28),
      DeviceBreakpoint.expanded => const EdgeInsets.fromLTRB(28, 20, 28, 32),
      DeviceBreakpoint.wide => const EdgeInsets.fromLTRB(32, 24, 32, 36),
    };
  }
}

/// Centers content inside [LightIslandMetrics.maxContentWidth] on wide monitors.
class CenteredConstrainedContainer extends StatelessWidget {
  const CenteredConstrainedContainer({
    super.key,
    required this.child,
    this.maxWidth = LightIslandMetrics.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Responsive wrapping grid for Light Island cards that safely avoids
/// fixed-height [GridView] overflows even at 150%–200% text scaling.
class ResponsiveIslandGrid extends StatelessWidget {
  const ResponsiveIslandGrid({
    super.key,
    required this.children,
    this.spacing = 16,
    this.maxColumns = 4,
  });

  final List<Widget> children;
  final double spacing;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bp = ResponsiveLayout.ofWidth(constraints.maxWidth);
        // If text scaling is large on compact/medium, gracefully reduce columns
        // to preserve readability without horizontal cramping.
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);
        int cols = ResponsiveLayout.columnsFor(bp, maxColumns: maxColumns);
        if (textScale >= 1.3 && cols > 2) {
          cols = 2;
        }
        if (cols == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1) SizedBox(height: spacing),
              ],
            ],
          );
        }

        final totalGap = spacing * (cols - 1);
        final itemWidth = (constraints.maxWidth - totalGap) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children)
              SizedBox(width: itemWidth, child: child),
          ],
        );
      },
    );
  }
}
