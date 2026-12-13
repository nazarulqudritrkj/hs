import 'package:flutter/material.dart';
import '../../app/theme/light_island_theme.dart';
import '../responsive/responsive_layout.dart';
import 'light_island_card.dart';
import 'loading_skeleton.dart';

/// Column definition for [AccessibleDataCollection].
class ResponsiveColumn<T> {
  const ResponsiveColumn({
    required this.header,
    required this.cellBuilder,
    this.isPrimary = false,
    this.numeric = false,
  });

  final String header;
  final Widget Function(BuildContext context, T item) cellBuilder;
  final bool isPrimary;
  final bool numeric;
}

/// Adaptive data collection:
/// - Desktop & Wide (>= 1024px): Renders a crisp Light Island table.
/// - Mobile & Tablet (< 1024px): Uses lazy stacked Light Island cards.
class AccessibleDataCollection<T> extends StatelessWidget {
  const AccessibleDataCollection({
    super.key,
    required this.items,
    required this.columns,
    required this.cardTitleBuilder,
    this.cardTrailingBuilder,
    this.highContrast = false,
    this.emptyText = 'Tidak ada data transaksi pada filter ini.',
  });

  final List<T> items;
  final List<ResponsiveColumn<T>> columns;
  final String Function(T item) cardTitleBuilder;
  final Widget Function(BuildContext context, T item)? cardTrailingBuilder;
  final bool highContrast;
  final String emptyText;

  /// Builds a sliver-native collection so parent [CustomScrollView] avoids
  /// eager `Column` builds and `shrinkWrap: true` overhead at 60 FPS.
  Widget buildSliver(BuildContext context) {
    if (items.isEmpty) {
      return SliverToBoxAdapter(
        child: EmptyStateIsland(
          title: 'Belum Ada Data',
          subtitle: emptyText,
        ),
      );
    }

    final bp = ResponsiveLayout.of(context);
    if (bp == DeviceBreakpoint.compact || bp == DeviceBreakpoint.medium) {
      return SliverList.separated(
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _buildSingleCard(context, items[index]),
      );
    }

    return SliverToBoxAdapter(child: _buildDesktopTable(context));
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return EmptyStateIsland(
        title: 'Belum Ada Data',
        subtitle: emptyText,
      );
    }

    final bp = ResponsiveLayout.of(context);
    if (bp == DeviceBreakpoint.compact || bp == DeviceBreakpoint.medium) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _buildSingleCard(context, items[i]),
            if (i < items.length - 1) const SizedBox(height: 12),
          ],
        ],
      );
    }
    return _buildDesktopTable(context);
  }

  Widget _buildSingleCard(BuildContext context, T item) {
    return LightIslandCard(
      padding: const EdgeInsets.all(16),
      highContrast: highContrast,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  cardTitleBuilder(item),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (cardTrailingBuilder != null)
                cardTrailingBuilder!(context, item),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 10),
          for (final col in columns.where((c) => !c.isPrimary))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 112,
                    child: Text(
                      col.header,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: LightIslandColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: col.cellBuilder(context, item),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDesktopTable(BuildContext context) {
    final borderColor = highContrast
        ? LightIslandColors.borderHighContrast
        : LightIslandColors.border;

    return LightIslandCard(
      padding: EdgeInsets.zero,
      highContrast: highContrast,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(LightIslandMetrics.islandRadius),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 720),
            child: Table(
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              columnWidths: {
                for (int i = 0; i < columns.length; i++)
                  i: const IntrinsicColumnWidth(flex: 1),
              },
              border: TableBorder(
                horizontalInside: BorderSide(color: borderColor),
              ),
              children: [
                TableRow(
                  decoration: const BoxDecoration(
                    color: LightIslandColors.subIslandSurface,
                  ),
                  children: [
                    for (final col in columns)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        child: Text(
                          col.header,
                          textAlign:
                              col.numeric ? TextAlign.right : TextAlign.left,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: LightIslandColors.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
                for (final item in items)
                  TableRow(
                    children: [
                      for (final col in columns)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          child: Align(
                            alignment: col.numeric
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: col.cellBuilder(context, item),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
