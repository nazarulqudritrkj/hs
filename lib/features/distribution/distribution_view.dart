import 'package:flutter/material.dart';
import '../../app/l10n/app_strings.dart';
import '../../app/theme/light_island_theme.dart';
import '../../core/responsive/responsive_layout.dart';
import '../../core/services/supabase_service.dart';
import '../../core/state/app_ui_controller.dart';
import '../../core/widgets/accessible_data_table.dart';
import '../../core/widgets/light_island_card.dart';
import '../../core/widgets/liquid_glass_kit.dart';

/// Full Distribution, Sales Order (SO), Credit Limit Guard, & Sales Return View.
class DistributionView extends StatefulWidget {
  const DistributionView({super.key, required this.controller});

  final AppUiController controller;

  @override
  State<DistributionView> createState() => _DistributionViewState();
}

class _DistributionViewState extends State<DistributionView> {
  int _activeTab = 0;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final isId = controller.language == AppLanguage.id;
    final unit = controller.preferredUnit;

    final tabs = isId
        ? const [
            'Jaringan Outlet & Batas Kredit',
            'Daftar Sales Order (SO)',
            'Retur & Nota Kredit',
          ]
        : const [
            'Outlets & Credit Limits',
            'Sales Orders (SO)',
            'Returns & Credit Notes',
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
                  LightIslandCard(
                    highContrast: controller.highContrastBorders,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            HighTechLivePulse(
                              animate: controller.ambientAnimationsEnabled &&
                                  !controller.effectiveReducedMotion(context),
                              label: controller.supabaseDataSynced
                                  ? 'DISTRIBUSI SUPABASE LIVE'
                                  : 'DISTRIBUSI KOTA LHOKSEUMAWE',
                            ),
                            StatusPill(
                              label: isId
                                  ? 'Promo: +1 Slop / 1.000 Bks'
                                  : 'Promo: +1 Slop / 1,000 Pks',
                              tone: StatusTone.info,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isId
                              ? 'Distribusi, Sales Kanvas & Kontrol Kredit'
                              : 'Distribution, Canvas Sales & Credit Control',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isId
                              ? 'Kelola hierarki Agen Resmi, Grosir & Ritel Lhokseumawe, validasi batas kredit otomatis, serta pengelolaan retur barang.'
                              : 'Manage Lhokseumawe Authorized Agents, Wholesalers & Retail tiers, automated credit limits, and product returns.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: () => _openCreateSoDialog(context),
                              icon:
                                  const Icon(Icons.add_shopping_cart_rounded),
                              label: Text(
                                isId
                                    ? 'Buat Sales Order'
                                    : 'Create Sales Order',
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _openReturnDialog(context),
                              icon:
                                  const Icon(Icons.assignment_return_rounded),
                              label: Text(
                                isId ? 'Catat Retur Barang' : 'Record Return',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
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
                    _buildOutletsGrid(context, controller, isId)
                  else if (_activeTab == 1)
                    _buildSalesOrdersTable(context, controller, unit, isId)
                  else
                    _buildReturnsSection(context, controller, unit, isId),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOutletsGrid(
    BuildContext context,
    AppUiController controller,
    bool isId,
  ) {
    return ResponsiveIslandGrid(
      maxColumns: 2,
      children: [
        for (final outlet in controller.outlets)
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
                      label: '${outlet.tier} • ${outlet.district}',
                      tone: outlet.creditUtilization >= 0.85
                          ? StatusTone.danger
                          : (outlet.creditUtilization >= 0.6
                              ? StatusTone.warning
                              : StatusTone.success),
                    ),
                    Text(
                      outlet.code,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  outlet.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${isId ? 'Piutang Berjalan' : 'Receivable'}: ${formatRupiah(outlet.receivableBalanceIdr)} / ${formatRupiah(outlet.creditLimitIdr)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: outlet.creditUtilization,
                    minHeight: 8,
                    backgroundColor: LightIslandColors.subIslandSurface,
                    color: outlet.creditUtilization >= 0.85
                        ? LightIslandColors.danger
                        : (outlet.creditUtilization >= 0.6
                            ? LightIslandColors.warning
                            : LightIslandColors.success),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSalesOrdersTable(
    BuildContext context,
    AppUiController controller,
    PackagingUnit unit,
    bool isId,
  ) {
    return AccessibleDataCollection<SalesOrderRecord>(
      items: controller.salesOrders,
      highContrast: controller.highContrastBorders,
      cardTitleBuilder: (item) => '${item.code} • ${item.outletName}',
      cardTrailingBuilder: (context, item) => StatusPill(
        label: item.approvalStatus == 'credit_hold'
            ? (isId ? 'Tertahan Kredit' : 'Credit Hold')
            : (item.approvalStatus == 'fulfilled'
                ? (isId ? 'Selesai' : 'Fulfilled')
                : (isId ? 'Disetujui' : 'Approved')),
        tone: item.approvalStatus == 'credit_hold'
            ? StatusTone.danger
            : StatusTone.success,
      ),
      columns: [
        ResponsiveColumn<SalesOrderRecord>(
          header: 'Sales Order',
          isPrimary: true,
          cellBuilder: (context, item) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.code,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                '${item.productSku} • ${item.paymentMethod}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        ResponsiveColumn<SalesOrderRecord>(
          header: isId ? 'Outlet & Wilayah' : 'Outlet & District',
          cellBuilder: (context, item) =>
              Text('${item.outletName} (${item.district})'),
        ),
        ResponsiveColumn<SalesOrderRecord>(
          header: unit.label(controller.language),
          numeric: true,
          cellBuilder: (context, item) => Text(
            '${unit.fromPacks(item.qtyPacks).toStringAsFixed(1)} (+${item.bonusPacks} bks)',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        ResponsiveColumn<SalesOrderRecord>(
          header: isId ? 'Total Nilai' : 'Total Value',
          numeric: true,
          cellBuilder: (context, item) => Text(
            item.formattedIdr,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        ResponsiveColumn<SalesOrderRecord>(
          header: 'Status',
          cellBuilder: (context, item) => StatusPill(
            label: item.approvalStatus == 'credit_hold'
                ? (isId ? 'Tertahan Kredit' : 'Credit Hold')
                : (item.approvalStatus == 'fulfilled'
                    ? (isId ? 'Selesai' : 'Fulfilled')
                    : (isId ? 'Disetujui' : 'Approved')),
            tone: item.approvalStatus == 'credit_hold'
                ? StatusTone.danger
                : StatusTone.success,
          ),
        ),
      ],
    );
  }

  Widget _buildReturnsSection(
    BuildContext context,
    AppUiController controller,
    PackagingUnit unit,
    bool isId,
  ) {
    if (controller.salesReturns.isEmpty) {
      return LightIslandCard(
        highContrast: controller.highContrastBorders,
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              isId
                  ? 'Belum ada retur barang pada periode aktif. Klik "Catat Retur Barang" untuk menerbitkan Nota Kredit.'
                  : 'No returns recorded in the active period.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            OutlinedButton.icon(
              onPressed: () => _openReturnDialog(context),
              icon: const Icon(Icons.assignment_return_rounded),
              label: Text(isId ? 'Catat Retur' : 'Record Return'),
            ),
          ],
        ),
      );
    }

    return ResponsiveIslandGrid(
      maxColumns: 2,
      children: [
        for (final r in controller.salesReturns)
          LightIslandCard(
            highContrast: controller.highContrastBorders,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusPill(
                  label: '${r.returnCode} • Nota Kredit ${r.formattedIdr}',
                  tone: StatusTone.warning,
                ),
                const SizedBox(height: 10),
                Text(
                  '${r.outletName} (${r.district})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${r.productSku}: ${unit.fromPacks(r.qtyPacks).toStringAsFixed(1)} ${unit.label(controller.language)} • ${r.reason}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _openCreateSoDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => _CreateSoDialog(controller: widget.controller),
    );
  }

  Future<void> _openReturnDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => _RecordReturnDialog(controller: widget.controller),
    );
  }
}

class _CreateSoDialog extends StatefulWidget {
  const _CreateSoDialog({required this.controller});

  final AppUiController controller;

  @override
  State<_CreateSoDialog> createState() => _CreateSoDialogState();
}

class _CreateSoDialogState extends State<_CreateSoDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _outletCode = widget.controller.outlets.first.code;
  late String _sku = widget.controller.products.first.sku;
  String _paymentMethod = 'Transfer BSI';
  final _qtyCtrl = TextEditingController(text: '1000');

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
      title: Text(isId ? 'Buat Sales Order (SO)' : 'Create Sales Order'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _outletCode,
                decoration: InputDecoration(
                  labelText: isId ? 'Outlet Mitra' : 'Partner Outlet',
                ),
                items: widget.controller.outlets
                    .map(
                      (o) => DropdownMenuItem(
                        value: o.code,
                        child: Text('${o.name} (${o.district})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) _outletCode = v;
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
                initialValue: _paymentMethod,
                decoration: InputDecoration(
                  labelText: isId ? 'Metode Pembayaran' : 'Payment Method',
                ),
                items: const [
                  'Transfer BSI',
                  'Bank Aceh Syariah',
                  'Tunai',
                  'Kredit Tempo',
                ]
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) _paymentMethod = v;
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
              final qty = int.parse(_qtyCtrl.text.trim());
              Navigator.of(context).pop();
              await widget.controller.createSalesOrder(
                outletCode: _outletCode,
                productSku: _sku,
                qtyPacks: qty,
                paymentMethod: _paymentMethod,
              );
            }
          },
          child: Text(isId ? 'Simpan SO' : 'Submit SO'),
        ),
      ],
    );
  }
}

class _RecordReturnDialog extends StatefulWidget {
  const _RecordReturnDialog({required this.controller});

  final AppUiController controller;

  @override
  State<_RecordReturnDialog> createState() => _RecordReturnDialogState();
}

class _RecordReturnDialogState extends State<_RecordReturnDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _outletCode = widget.controller.outlets.last.code;
  late String _sku = widget.controller.products.first.sku;
  final _qtyCtrl = TextEditingController(text: '40');
  final _reasonCtrl = TextEditingController(
    text: 'Rusak segel pita cukai saat transit',
  );

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isId = widget.controller.language == AppLanguage.id;
    return AlertDialog(
      backgroundColor: LightIslandColors.islandSurface,
      title: Text(isId ? 'Catat Retur Barang' : 'Record Sales Return'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _outletCode,
                decoration: InputDecoration(
                  labelText: isId ? 'Outlet Asal' : 'Source Outlet',
                ),
                items: widget.controller.outlets
                    .map(
                      (o) => DropdownMenuItem(
                        value: o.code,
                        child: Text(o.name),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) _outletCode = v;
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
              TextFormField(
                controller: _qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: isId ? 'Jumlah Retur (Bungkus)' : 'Qty (Packs)',
                ),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n <= 0) {
                    return isId ? 'Jumlah harus > 0' : 'Must be > 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _reasonCtrl,
                decoration: InputDecoration(
                  labelText: isId ? 'Alasan Retur' : 'Return Reason',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? (isId ? 'Alasan wajib diisi' : 'Reason required')
                    : null,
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
              final reason = _reasonCtrl.text;
              Navigator.of(context).pop();
              await widget.controller.recordSalesReturn(
                outletCode: _outletCode,
                productSku: _sku,
                qtyPacks: qty,
                reason: reason,
              );
            }
          },
          child: Text(isId ? 'Simpan Retur' : 'Save Return'),
        ),
      ],
    );
  }
}
