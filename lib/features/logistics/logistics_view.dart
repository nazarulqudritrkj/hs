import 'package:flutter/material.dart';
import '../../app/l10n/app_strings.dart';
import '../../app/theme/light_island_theme.dart';
import '../../core/responsive/responsive_layout.dart';
import '../../core/services/supabase_service.dart';
import '../../core/state/app_ui_controller.dart';
import '../../core/widgets/accessible_data_table.dart';
import '../../core/widgets/light_island_card.dart';
import '../../core/widgets/liquid_glass_kit.dart';

/// Fase 4 Full Logistics, Multi-Warehouse (WMS), FEFO Excise Batch Tracking,
/// Delivery Order (DO), Digital Proof of Delivery (POD), & Fleet Expenses UI.
class LogisticsView extends StatefulWidget {
  const LogisticsView({super.key, required this.controller});

  final AppUiController controller;

  @override
  State<LogisticsView> createState() => _LogisticsViewState();
}

class _LogisticsViewState extends State<LogisticsView> {
  int _activeTab = 0;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final isId = controller.language == AppLanguage.id;
    final unit = controller.preferredUnit;
    final fefoBatches = controller.fefoSortedBatches;

    final tabs = isId
        ? const [
            'Batch Pita Cukai (FEFO)',
            'Surat Jalan & Verifikasi POD',
            'Biaya Armada',
          ]
        : const [
            'Excise Batches (FEFO)',
            'Delivery Orders & POD',
            'Fleet Expenses',
          ];

    final bp = ResponsiveLayout.of(context);
    final pad = ResponsiveLayout.pagePadding(bp);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad.left, 10, pad.right, pad.bottom),
          sliver: SliverToBoxAdapter(
            child: CenteredConstrainedContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header & Quick WMS Actions
                  LightIslandCard(
                    highContrast: controller.highContrastBorders,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            HighTechLivePulse(
                              animate: controller.ambientAnimationsEnabled &&
                                  !controller.effectiveReducedMotion(context),
                              label: controller.supabaseDataSynced
                                  ? 'WMS SUPABASE LIVE'
                                  : 'WMS & LOGISTIK LHOKSEUMAWE',
                            ),
                            StatusPill(
                              label: isId
                                  ? 'Metode Keluar: FEFO'
                                  : 'Dispatch: FEFO',
                              tone: StatusTone.success,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isId
                              ? 'Manajemen Gudang, Pita Cukai & Armada'
                              : 'Warehouse, Excise Batch & Fleet Operations',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isId
                              ? 'Kelola stok multi-gudang, alokasi batch cukai FEFO ke mobil kanvas, penerbitan Surat Jalan (DO), serta verifikasi Proof of Delivery (POD) digital.'
                              : 'Manage multi-warehouse inventory, FEFO excise transfers to fleet vans, Delivery Orders, and digital Proof of Delivery verification.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: () => _openReceiveBatchDialog(context),
                              icon: const Icon(Icons.add_box_rounded),
                              label: Text(
                                isId
                                    ? 'Terima Batch Cukai'
                                    : 'Receive Excise Batch',
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _openTransferFefoDialog(context),
                              icon: const Icon(Icons.swap_horiz_rounded),
                              label: Text(
                                isId
                                    ? 'Mutasi FEFO → Armada'
                                    : 'FEFO Transfer → Fleet',
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _openIssueDoDialog(context),
                              icon: const Icon(Icons.assignment_add),
                              label: Text(
                                isId
                                    ? 'Terbitkan Surat Jalan'
                                    : 'Issue Delivery Order',
                              ),
                            ),
                            if (controller.currentUser?.isSupabaseLive ?? false)
                              OutlinedButton.icon(
                                onPressed: controller.isLogisticsBusy
                                    ? null
                                    : controller.refreshOperationalData,
                                icon: const Icon(Icons.sync_rounded),
                                label: Text(isId ? 'Sinkronkan' : 'Sync'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Warehouses & Van Stock Summary
                  ResponsiveIslandGrid(
                    maxColumns: 3,
                    children: [
                      for (final w in controller.warehouses)
                        LightIslandCard(
                          highContrast: controller.highContrastBorders,
                          interactiveHover: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                w.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${unit.fromPacks(w.totalPacks).toStringAsFixed(1)} ${unit.label(controller.language)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      color: LightIslandColors.brandCrimson,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${w.code} • ${w.totalPacks} ${isId ? 'bungkus' : 'packs'}',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                              ),
                              const SizedBox(height: 12),
                              StatusPill(
                                label: w.statusLabel,
                                tone: w.warehouseType == 'main'
                                    ? StatusTone.success
                                    : (w.warehouseType == 'van_stock'
                                        ? StatusTone.info
                                        : StatusTone.warning),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // WMS Operational Tabs
                  LightIslandCard(
                    padding: const EdgeInsets.all(14),
                    highContrast: controller.highContrastBorders,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (int i = 0; i < tabs.length; i++) ...[
                            ChoiceChip(
                              label: Text(tabs[i]),
                              selected: _activeTab == i,
                              onSelected: (_) =>
                                  setState(() => _activeTab = i),
                            ),
                            if (i < tabs.length - 1) const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  if (_activeTab == 0)
                    _buildFefoBatchesSection(context, fefoBatches, unit, isId)
                  else if (_activeTab == 1)
                    _buildDeliveryOrdersPodSection(
                      context,
                      controller,
                      unit,
                      isId,
                    )
                  else
                    _buildFleetExpensesSection(context, controller, isId),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFefoBatchesSection(
    BuildContext context,
    List<InventoryBatchRecord> batches,
    PackagingUnit unit,
    bool isId,
  ) {
    final controller = widget.controller;
    final firstMainIdx = batches.indexWhere(
      (b) => b.warehouseCode == 'WH-LSM-MAIN' && b.qtyPacks > 0,
    );

    return ResponsiveIslandGrid(
      maxColumns: 2,
      children: [
        for (int i = 0; i < batches.length; i++)
          LightIslandCard(
            highContrast: controller.highContrastBorders,
            interactiveHover: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusPill(
                      label: i == firstMainIdx
                          ? (isId ? 'Prioritas Keluar FEFO' : 'FEFO Next Out')
                          : '${batches[i].warehouseCode} • Cukai ${batches[i].exciseStampYear}',
                      tone: i == firstMainIdx
                          ? StatusTone.warning
                          : StatusTone.info,
                    ),
                    Text(
                      batches[i].receivedAt,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${batches[i].batchCode} (${batches[i].productSku})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${unit.fromPacks(batches[i].qtyPacks).toStringAsFixed(1)} ${unit.label(controller.language)} • ${batches[i].qtyPacks} ${isId ? 'bks' : 'pks'}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: LightIslandColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${isId ? 'Lokasi' : 'Location'}: ${batches[i].warehouseCode}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDeliveryOrdersPodSection(
    BuildContext context,
    AppUiController controller,
    PackagingUnit unit,
    bool isId,
  ) {
    return AccessibleDataCollection<DeliveryOrderRecord>(
      items: controller.shipments,
      highContrast: controller.highContrastBorders,
      cardTitleBuilder: (item) => '${item.code} • ${item.outletName}',
      cardTrailingBuilder: (context, item) => StatusPill(
        label: item.statusLabel,
        tone: item.isDelivered ? StatusTone.success : StatusTone.info,
      ),
      columns: [
        ResponsiveColumn<DeliveryOrderRecord>(
          header: isId ? 'Surat Jalan' : 'Delivery Order',
          isPrimary: true,
          cellBuilder: (context, item) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.code,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                '${item.fleetPlate} • ${item.batchCode}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        ResponsiveColumn<DeliveryOrderRecord>(
          header: isId ? 'Outlet & Wilayah' : 'Outlet & District',
          cellBuilder: (context, item) =>
              Text('${item.outletName} (${item.district})'),
        ),
        ResponsiveColumn<DeliveryOrderRecord>(
          header: unit.label(controller.language),
          numeric: true,
          cellBuilder: (context, item) => Text(
            unit.fromPacks(item.qtyPacks).toStringAsFixed(1),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        ResponsiveColumn<DeliveryOrderRecord>(
          header: 'Status & POD',
          cellBuilder: (context, item) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(
                label: item.statusLabel,
                tone: item.isDelivered ? StatusTone.success : StatusTone.warning,
              ),
              if (item.podReceiverName != null) ...[
                const SizedBox(height: 4),
                Text(
                  'POD: ${item.podReceiverName} (${item.podGpsCoords ?? '-'})',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        ResponsiveColumn<DeliveryOrderRecord>(
          header: isId ? 'Aksi' : 'Action',
          cellBuilder: (context, item) => item.isDelivered
              ? StatusPill(
                  label: isId ? 'POD Selesai' : 'POD Verified',
                  tone: StatusTone.success,
                )
              : FilledButton.icon(
                  onPressed: () => _openVerifyPodDialog(context, item),
                  icon: const Icon(Icons.verified_rounded, size: 18),
                  label: Text(isId ? 'Verifikasi POD' : 'Verify POD'),
                ),
        ),
      ],
    );
  }

  Widget _buildFleetExpensesSection(
    BuildContext context,
    AppUiController controller,
    bool isId,
  ) {
    final totalExpense = controller.fleetExpenses.fold<double>(
      0,
      (sum, e) => sum + e.amountIdr,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LightIslandCard(
          highContrast: controller.highContrastBorders,
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isId
                        ? 'Total Biaya Operasional Armada'
                        : 'Total Fleet Operating Expenses',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    formatRupiah(totalExpense),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: () => _openFleetExpenseDialog(context),
                icon: const Icon(Icons.add_card_rounded),
                label: Text(
                  isId ? 'Catat Biaya Armada' : 'Record Fleet Expense',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ResponsiveIslandGrid(
          maxColumns: 3,
          children: [
            for (final e in controller.fleetExpenses)
              LightIslandCard(
                highContrast: controller.highContrastBorders,
                interactiveHover: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusPill(
                      label: '${e.fleetPlate} • ${e.category}',
                      tone: StatusTone.info,
                      icon: Icons.local_gas_station_rounded,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      e.formattedIdr,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      e.district,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      e.notes,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _openReceiveBatchDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => _ReceiveBatchDialog(controller: widget.controller),
    );
  }

  Future<void> _openTransferFefoDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => _TransferFefoDialog(controller: widget.controller),
    );
  }

  Future<void> _openIssueDoDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => _IssueDoDialog(controller: widget.controller),
    );
  }

  Future<void> _openVerifyPodDialog(
    BuildContext context,
    DeliveryOrderRecord order,
  ) {
    return showDialog<void>(
      context: context,
      builder: (_) => _VerifyPodDialog(
        controller: widget.controller,
        order: order,
      ),
    );
  }

  Future<void> _openFleetExpenseDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => _FleetExpenseDialog(controller: widget.controller),
    );
  }
}

class _ReceiveBatchDialog extends StatefulWidget {
  const _ReceiveBatchDialog({required this.controller});

  final AppUiController controller;

  @override
  State<_ReceiveBatchDialog> createState() => _ReceiveBatchDialogState();
}

class _ReceiveBatchDialogState extends State<_ReceiveBatchDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _sku = widget.controller.products.first.sku;
  String _warehouseCode = 'WH-LSM-MAIN';
  late final TextEditingController _batchCtrl = TextEditingController(
    text: 'BKC-2026-B2-${widget.controller.batches.length + 1}',
  );
  final TextEditingController _qtyCtrl = TextEditingController(text: '2000');

  @override
  void dispose() {
    _batchCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isId = widget.controller.language == AppLanguage.id;
    return AlertDialog(
      backgroundColor: LightIslandColors.islandSurface,
      title: Text(isId ? 'Terima Batch Pita Cukai' : 'Receive Excise Batch'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _sku,
                decoration: const InputDecoration(labelText: 'Produk SKU'),
                items: widget.controller.products
                    .map(
                      (p) => DropdownMenuItem(
                        value: p.sku,
                        child: Text('${p.sku} (${p.name})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) _sku = v;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _warehouseCode,
                decoration: InputDecoration(
                  labelText: isId ? 'Gudang Tujuan' : 'Target Warehouse',
                ),
                items: widget.controller.warehouses
                    .map(
                      (w) => DropdownMenuItem(
                        value: w.code,
                        child: Text(w.name),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) _warehouseCode = v;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _batchCtrl,
                decoration: InputDecoration(
                  labelText: isId ? 'Kode Batch Cukai' : 'Excise Batch Code',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? (isId ? 'Kode batch wajib diisi' : 'Batch required')
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: isId ? 'Jumlah (Bungkus)' : 'Quantity (Packs)',
                ),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n <= 0) {
                    return isId
                        ? 'Masukkan jumlah bungkus > 0'
                        : 'Enter packs > 0';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(isId ? 'Batal' : 'Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            if (_formKey.currentState?.validate() ?? false) {
              final batch = _batchCtrl.text.trim();
              final qty = int.parse(_qtyCtrl.text.trim());
              Navigator.of(context).pop();
              await widget.controller.receiveExciseBatch(
                warehouseCode: _warehouseCode,
                productSku: _sku,
                batchCode: batch,
                exciseStampYear: 2026,
                qtyPacks: qty,
              );
            }
          },
          child: Text(isId ? 'Simpan Batch' : 'Save Batch'),
        ),
      ],
    );
  }
}

class _TransferFefoDialog extends StatefulWidget {
  const _TransferFefoDialog({required this.controller});

  final AppUiController controller;

  @override
  State<_TransferFefoDialog> createState() => _TransferFefoDialogState();
}

class _TransferFefoDialogState extends State<_TransferFefoDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _sku = widget.controller.products.first.sku;
  final TextEditingController _qtyCtrl = TextEditingController(text: '800');

  @override
  void dispose() {
    _qtyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isId = widget.controller.language == AppLanguage.id;
    return AlertDialog(
      backgroundColor: LightIslandColors.islandSurface,
      title: Text(
        isId
            ? 'Mutasi Gudang Induk → Armada (FEFO)'
            : 'Main Warehouse → Fleet Transfer (FEFO)',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _sku,
                decoration: const InputDecoration(labelText: 'Produk SKU'),
                items: widget.controller.products
                    .map(
                      (p) => DropdownMenuItem(
                        value: p.sku,
                        child: Text('${p.sku} (${p.name})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) _sku = v;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: isId
                      ? 'Jumlah Muat ke Armada (Bungkus)'
                      : 'Load Quantity (Packs)',
                ),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n <= 0) {
                    return isId ? 'Jumlah harus > 0' : 'Must be > 0';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(isId ? 'Batal' : 'Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            if (_formKey.currentState?.validate() ?? false) {
              final qty = int.parse(_qtyCtrl.text.trim());
              Navigator.of(context).pop();
              await widget.controller.transferBatchToVan(
                productSku: _sku,
                qtyPacks: qty,
              );
            }
          },
          child: Text(isId ? 'Proses Mutasi FEFO' : 'Transfer FEFO'),
        ),
      ],
    );
  }
}

class _IssueDoDialog extends StatefulWidget {
  const _IssueDoDialog({required this.controller});

  final AppUiController controller;

  @override
  State<_IssueDoDialog> createState() => _IssueDoDialogState();
}

class _IssueDoDialogState extends State<_IssueDoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _outletCtrl = TextEditingController(text: 'UD Berkah Pase');
  final _qtyCtrl = TextEditingController(text: '1000');
  String _district = 'Banda Sakti';
  late String _sku = widget.controller.products.first.sku;
  String _fleetPlate = 'BL-8821-HS';

  @override
  void dispose() {
    _outletCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isId = widget.controller.language == AppLanguage.id;
    return AlertDialog(
      backgroundColor: LightIslandColors.islandSurface,
      title: Text(isId ? 'Terbitkan Surat Jalan (DO)' : 'Issue Delivery Order'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _outletCtrl,
                decoration: InputDecoration(
                  labelText: isId ? 'Nama Outlet Tujuan' : 'Outlet Name',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? (isId ? 'Nama outlet wajib diisi' : 'Outlet required')
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _district,
                decoration: InputDecoration(
                  labelText: isId ? 'Kecamatan' : 'District',
                ),
                items: const [
                  'Banda Sakti',
                  'Muara Dua',
                  'Muara Satu',
                  'Blang Mangat',
                ]
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) _district = v;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _sku,
                decoration: const InputDecoration(labelText: 'SKU Produk'),
                items: widget.controller.products
                    .map(
                      (p) => DropdownMenuItem(
                        value: p.sku,
                        child: Text(p.name),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) _sku = v;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _fleetPlate,
                decoration: InputDecoration(
                  labelText: isId ? 'Armada Pengirim' : 'Fleet Vehicle',
                ),
                items: const ['BL-8821-HS', 'BL-8822-HS']
                    .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) _fleetPlate = v;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: isId ? 'Jumlah (Bungkus)' : 'Quantity (Packs)',
                ),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n <= 0) {
                    return isId ? 'Jumlah harus > 0' : 'Must be > 0';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(isId ? 'Batal' : 'Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            if (_formKey.currentState?.validate() ?? false) {
              final outlet = _outletCtrl.text;
              final qty = int.parse(_qtyCtrl.text.trim());
              Navigator.of(context).pop();
              await widget.controller.issueDeliveryOrder(
                outletName: outlet,
                district: _district,
                productSku: _sku,
                qtyPacks: qty,
                fleetPlate: _fleetPlate,
              );
            }
          },
          child: Text(isId ? 'Terbitkan DO' : 'Issue DO'),
        ),
      ],
    );
  }
}

class _VerifyPodDialog extends StatefulWidget {
  const _VerifyPodDialog({
    required this.controller,
    required this.order,
  });

  final AppUiController controller;
  final DeliveryOrderRecord order;

  @override
  State<_VerifyPodDialog> createState() => _VerifyPodDialogState();
}

class _VerifyPodDialogState extends State<_VerifyPodDialog> {
  final _formKey = GlobalKey<FormState>();
  final _receiverCtrl = TextEditingController();
  final _gpsCtrl = TextEditingController(text: '5.1801, 97.1507');
  final _notesCtrl = TextEditingController(
    text: 'Diterima lengkap, segel pita cukai utuh',
  );

  @override
  void dispose() {
    _receiverCtrl.dispose();
    _gpsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isId = widget.controller.language == AppLanguage.id;
    return AlertDialog(
      backgroundColor: LightIslandColors.islandSurface,
      title: Text(
        isId
            ? 'Verifikasi Proof of Delivery (${widget.order.code})'
            : 'Verify Proof of Delivery (${widget.order.code})',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _receiverCtrl,
                decoration: InputDecoration(
                  labelText: isId
                      ? 'Nama Penerima di Outlet'
                      : 'Outlet Receiver Name',
                  hintText: 'Contoh: Pak Hendra',
                ),
                validator: (v) => (v == null || v.trim().length < 2)
                    ? (isId
                        ? 'Nama penerima wajib diisi'
                        : 'Receiver name required')
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _gpsCtrl,
                decoration: InputDecoration(
                  labelText: isId ? 'Koordinat GPS' : 'GPS Coordinates',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesCtrl,
                decoration: InputDecoration(
                  labelText: isId ? 'Catatan Serah Terima' : 'Delivery Notes',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(isId ? 'Batal' : 'Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            if (_formKey.currentState?.validate() ?? false) {
              final receiver = _receiverCtrl.text;
              final gps = _gpsCtrl.text;
              final notes = _notesCtrl.text;
              Navigator.of(context).pop();
              await widget.controller.verifyDeliveryPod(
                orderCode: widget.order.code,
                receiverName: receiver,
                gpsCoords: gps,
                notes: notes,
              );
            }
          },
          child: Text(isId ? 'Konfirmasi POD' : 'Confirm POD'),
        ),
      ],
    );
  }
}

class _FleetExpenseDialog extends StatefulWidget {
  const _FleetExpenseDialog({required this.controller});

  final AppUiController controller;

  @override
  State<_FleetExpenseDialog> createState() => _FleetExpenseDialogState();
}

class _FleetExpenseDialogState extends State<_FleetExpenseDialog> {
  final _formKey = GlobalKey<FormState>();
  String _fleetPlate = 'BL-8821-HS';
  String _category = 'BBM';
  String _district = 'Muara Dua';
  final _amountCtrl = TextEditingController(text: '250000');
  final _notesCtrl = TextEditingController(
    text: 'Pengisian bahan bakar pengantaran rute siang',
  );

  @override
  void dispose() {
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isId = widget.controller.language == AppLanguage.id;
    return AlertDialog(
      backgroundColor: LightIslandColors.islandSurface,
      title: Text(
        isId ? 'Catat Biaya Operasional Armada' : 'Record Fleet Expense',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _fleetPlate,
                decoration: const InputDecoration(labelText: 'Armada'),
                items: const ['BL-8821-HS', 'BL-8822-HS']
                    .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) _fleetPlate = v;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: InputDecoration(
                  labelText: isId ? 'Kategori Biaya' : 'Expense Category',
                ),
                items: const ['BBM', 'Uang Jalan', 'Servis Armada', 'Retribusi']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) _category = v;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _district,
                decoration: InputDecoration(
                  labelText: isId ? 'Kecamatan' : 'District',
                ),
                items: const [
                  'Banda Sakti',
                  'Muara Dua',
                  'Muara Satu',
                  'Blang Mangat',
                ]
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) _district = v;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: isId ? 'Nominal (IDR)' : 'Amount (IDR)',
                ),
                validator: (v) {
                  final n = double.tryParse(v ?? '');
                  if (n == null || n <= 0) {
                    return isId ? 'Nominal harus > 0' : 'Amount must be > 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesCtrl,
                decoration: InputDecoration(
                  labelText: isId ? 'Keterangan' : 'Notes',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(isId ? 'Batal' : 'Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            if (_formKey.currentState?.validate() ?? false) {
              final amount = double.parse(_amountCtrl.text.trim());
              final notes = _notesCtrl.text;
              Navigator.of(context).pop();
              await widget.controller.recordFleetExpense(
                fleetPlate: _fleetPlate,
                category: _category,
                district: _district,
                amountIdr: amount,
                notes: notes,
              );
            }
          },
          child: Text(isId ? 'Simpan Biaya' : 'Save Expense'),
        ),
      ],
    );
  }
}
