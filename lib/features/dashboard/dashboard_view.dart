import 'package:flutter/material.dart';
import '../../app/l10n/app_strings.dart';
import '../../app/theme/light_island_theme.dart';
import '../../core/responsive/responsive_layout.dart';
import '../../core/services/supabase_service.dart';
import '../../core/state/app_ui_controller.dart';
import '../../core/widgets/accessible_data_table.dart';
import '../../core/widgets/hs_brand_logo.dart';
import '../../core/widgets/light_island_card.dart';
import '../../core/widgets/liquid_glass_kit.dart';
import '../../core/widgets/loading_skeleton.dart';

/// Executive Command Center built with [CustomScrollView] + slivers for 60 FPS
/// scrolling, precomputed controller metrics, and tabular numeric alignment.
class DashboardView extends StatelessWidget {
  const DashboardView({super.key, required this.controller});

  final AppUiController controller;

  StatusTone _toneForStatus(String statusCode) => switch (statusCode) {
    'delivered_posted' => StatusTone.success,
    'in_transit' => StatusTone.info,
    'awaiting_settlement' => StatusTone.warning,
    _ => StatusTone.danger,
  };

  @override
  Widget build(BuildContext context) {
    final strings = controller.strings;
    final unit = controller.preferredUnit;
    final bp = ResponsiveLayout.of(context);
    final pad = ResponsiveLayout.pagePadding(bp);
    final filtered = controller.filteredShipments;
    final totalPacks = controller.totalFilteredPacks;
    final convertedTotal = unit.fromPacks(totalPacks).toStringAsFixed(1);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad.left, 10, pad.right, 0),
          sliver: SliverToBoxAdapter(
            child: CenteredConstrainedContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LightIslandCard(
                    highContrast: controller.highContrastBorders,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const HsBrandLogo(size: 32, borderRadius: 9),
                            HighTechLivePulse(
                              animate: controller.ambientAnimationsEnabled &&
                                  !controller.effectiveReducedMotion(context),
                              label: controller.supabaseDataSynced
                                  ? 'SUPABASE LIVE • LHOKSEUMAWE'
                                  : 'OPERASIONAL LIVE • LHOKSEUMAWE',
                            ),
                            StatusPill(
                              label: strings.isId
                                  ? 'Provinsi Aceh • Kota Lhokseumawe'
                                  : 'Aceh Province • Lhokseumawe City',
                              tone: StatusTone.info,
                              icon: Icons.location_on_rounded,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          strings.isId
                              ? 'Pusat Kendali Terintegrasi Rokok HS'
                              : 'Rokok HS Integrated Command Center',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          strings.isId
                              ? 'Pantau distribusi outlet, armada logistik pita cukai, dan buku besar keuangan secara real-time di seluruh kecamatan Kota Lhokseumawe.'
                              : 'Monitor outlet distribution, excise-tracked logistics fleets, and double-entry finance in real time across Lhokseumawe districts.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final district
                                  in AppUiController.lhoDistricts) ...[
                                ChoiceChip(
                                  label: Text(
                                    district == 'Semua Kecamatan'
                                        ? strings.allDistricts
                                        : district,
                                  ),
                                  selected:
                                      controller.selectedDistrict == district,
                                  onSelected: (_) =>
                                      controller.setDistrict(district),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SubIslandTile(
                          child: Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            alignment: WrapAlignment.spaceBetween,
                            children: [
                              Text(
                                strings.isId
                                    ? 'Satuan Fleksibel (Multi-Unit):'
                                    : 'Flexible Packaging Unit:',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: LightIslandColors.textPrimary,
                                ),
                              ),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final u in PackagingUnit.values)
                                    ChoiceChip(
                                      label: Text(u.label(controller.language)),
                                      selected: controller.preferredUnit == u,
                                      onSelected: (_) =>
                                          controller.setPreferredUnit(u),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (controller.isLogisticsBusy)
                    const LightIslandCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LightSkeletonBox(height: 18, width: 220),
                          SizedBox(height: 10),
                          LightSkeletonBox(height: 14),
                        ],
                      ),
                    )
                  else
                    ResponsiveIslandGrid(
                      children: [
                        KpiIslandCard(
                          title: strings.isId
                              ? 'Volume Distribusi'
                              : 'Distribution Volume',
                          value:
                              '$convertedTotal ${unit.label(controller.language)}',
                          subtitle: strings.isId
                              ? '$totalPacks bks total'
                              : '$totalPacks packs total',
                          icon: Icons.inventory_2_rounded,
                          tone: StatusTone.success,
                          badgeLabel:
                              strings.isId ? '+14.2% Pekan Ini' : '+14.2% Weekly',
                          highContrast: controller.highContrastBorders,
                        ),
                        KpiIslandCard(
                          title: strings.isId
                              ? 'Armada Logistik Aktif'
                              : 'Active Logistics Fleet',
                          value: '4 / 5 Unit',
                          subtitle: strings.isId
                              ? 'Rute Lhokseumawe & Aceh Utara'
                              : 'Lhokseumawe & N. Aceh routes',
                          icon: Icons.local_shipping_rounded,
                          tone: StatusTone.info,
                          badgeLabel:
                              strings.isId ? 'OTIF 97.4%' : '97.4% OTIF',
                          highContrast: controller.highContrastBorders,
                        ),
                        KpiIslandCard(
                          title: strings.isId
                              ? 'Kas & Bank Syariah (BSI)'
                              : 'Cash & Sharia Bank (BSI)',
                          value: formatRupiah(controller.bsiBalanceIdr),
                          subtitle: strings.isId
                              ? 'Terrekonsiliasi otomatis'
                              : 'Auto-reconciled',
                          icon: Icons.account_balance_rounded,
                          tone: StatusTone.success,
                          badgeLabel:
                              strings.isId ? 'Buku Seimbang' : 'Ledger Balanced',
                          highContrast: controller.highContrastBorders,
                        ),
                        KpiIslandCard(
                          title: strings.isId
                              ? 'Total Piutang Mitra'
                              : 'Partner Receivables',
                          value: formatRupiah(controller.totalReceivableIdr),
                          subtitle: strings.isId
                              ? '${controller.outletsWithReceivable.length} outlet aktif'
                              : '${controller.outletsWithReceivable.length} active outlets',
                          icon: Icons.receipt_long_rounded,
                          tone: StatusTone.warning,
                          badgeLabel:
                              strings.isId ? 'Aging 8–14 Hari' : '8–14 Days Aging',
                          highContrast: controller.highContrastBorders,
                        ),
                      ],
                    ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        strings.isId
                            ? 'Transaksi Terintegrasi (Distribusi ↔ Logistik ↔ Jurnal)'
                            : 'Integrated Transactions (Sales ↔ Logistics ↔ Ledger)',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      FilledButton.icon(
                        onPressed: () {
                          controller.triggerFeedback(
                            strings.isId
                                ? 'Surat Jalan baru diterbitkan dan diteruskan ke armada'
                                : 'New Delivery Order issued and dispatched to fleet',
                          );
                        },
                        icon: const Icon(Icons.add_task_rounded),
                        label: Text(
                          strings.isId
                              ? 'Terbitkan Surat Jalan'
                              : 'Issue Delivery Order',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad.left, 0, pad.right, pad.bottom),
          sliver: AccessibleDataCollection<DeliveryOrderRecord>(
            items: filtered,
            highContrast: controller.highContrastBorders,
            cardTitleBuilder: (item) => '${item.code} • ${item.outletName}',
            cardTrailingBuilder: (context, item) => StatusPill(
              label: item.statusLabel,
              tone: _toneForStatus(item.statusCode),
            ),
            columns: [
              ResponsiveColumn<DeliveryOrderRecord>(
                header: strings.isId ? 'Kode DO' : 'DO Code',
                isPrimary: true,
                cellBuilder: (context, item) => Text(
                  item.code,
                  style: LightIslandTheme.tabularNumeric(),
                ),
              ),
              ResponsiveColumn<DeliveryOrderRecord>(
                header: strings.isId ? 'Outlet / Mitra' : 'Outlet / Partner',
                cellBuilder: (context, item) => Text(item.outletName),
              ),
              ResponsiveColumn<DeliveryOrderRecord>(
                header: strings.isId ? 'Kecamatan' : 'District',
                cellBuilder: (context, item) => Text(item.district),
              ),
              ResponsiveColumn<DeliveryOrderRecord>(
                header: unit.label(controller.language),
                numeric: true,
                cellBuilder: (context, item) => Text(
                  unit.fromPacks(item.qtyPacks).toStringAsFixed(1),
                  style: LightIslandTheme.tabularNumeric(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ResponsiveColumn<DeliveryOrderRecord>(
                header: strings.isId ? 'Nilai Faktur' : 'Invoice Value',
                numeric: true,
                cellBuilder: (context, item) => Text(
                  item.formattedIdr,
                  style: LightIslandTheme.tabularNumeric(),
                ),
              ),
              ResponsiveColumn<DeliveryOrderRecord>(
                header: 'Status',
                cellBuilder: (context, item) => StatusPill(
                  label: item.statusLabel,
                  tone: _toneForStatus(item.statusCode),
                ),
              ),
            ],
          ).buildSliver(context),
        ),
      ],
    );
  }
}
