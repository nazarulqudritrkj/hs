import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/l10n/app_strings.dart';
import '../../app/theme/light_island_theme.dart';
import '../../core/responsive/responsive_layout.dart';
import '../../core/services/supabase_service.dart';
import '../../core/state/app_ui_controller.dart';
import '../../core/widgets/light_island_card.dart';
import '../../core/widgets/liquid_glass_kit.dart';

/// Full Integrated Finance, Double-Entry Ledger, AR Aging & Sharia Bank
/// Reconciliation View (PSAK / IFRS compliant).
class FinanceView extends StatefulWidget {
  const FinanceView({super.key, required this.controller});

  final AppUiController controller;

  @override
  State<FinanceView> createState() => _FinanceViewState();
}

class _FinanceViewState extends State<FinanceView> {
  int _activeTab = 0;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final isId = controller.language == AppLanguage.id;
    final bp = ResponsiveLayout.of(context);
    final pad = ResponsiveLayout.pagePadding(bp);

    final tabs = isId
        ? const [
            'Buku Besar & Auto-Jurnal',
            'Piutang (Aging AR) & Setoran',
            'Laba Rugi & Neraca (PSAK)',
          ]
        : const [
            'General Ledger & Journals',
            'AR Aging & Settlements',
            'P&L & Balance Sheet',
          ];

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
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            HighTechLivePulse(
                              animate: controller.ambientAnimationsEnabled &&
                                  !controller.effectiveReducedMotion(context),
                              label: controller.supabaseDataSynced
                                  ? 'LEDGER SUPABASE LIVE'
                                  : 'PEMBUKUAN BERIMBANG • PSAK/IFRS',
                            ),
                            StatusPill(
                              label: isId
                                  ? 'Debet == Kredit (100%)'
                                  : 'Debit == Credit (100%)',
                              tone: StatusTone.success,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isId
                              ? 'Keuangan, Rekonsiliasi Syariah & Auto-Jurnal'
                              : 'Finance, Sharia Bank Reconciliation & Auto-Ledger',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isId
                              ? 'Integrasi mutasi Bank Syariah Indonesia (BSI), Bank Aceh Syariah, pelunasan piutang outlet, serta laporan keuangan berstandar PSAK/IFRS.'
                              : 'Integrated BSI & Bank Aceh Syariah reconciliation, outlet AR settlements, and PSAK/IFRS financial statements.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: () => _openSettlementDialog(context),
                              icon: const Icon(Icons.payments_rounded),
                              label: Text(
                                isId
                                    ? 'Terima Setoran / Pelunasan'
                                    : 'Record Settlement',
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _exportCsv(context, isId),
                              icon: const Icon(Icons.download_rounded),
                              label: Text(
                                isId
                                    ? 'Ekspor Laporan CSV'
                                    : 'Export Report CSV',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ResponsiveIslandGrid(
                    maxColumns: 3,
                    children: [
                      KpiIslandCard(
                        title: 'Bank Syariah Indonesia (BSI)',
                        value: formatRupiah(controller.bsiBalanceIdr),
                        subtitle:
                            isId ? 'Rekening operasional' : 'Operating account',
                        icon: Icons.account_balance_rounded,
                        tone: StatusTone.success,
                        badgeLabel: isId ? 'Rekon Selesai' : 'Reconciled',
                        highContrast: controller.highContrastBorders,
                      ),
                      KpiIslandCard(
                        title: 'Bank Aceh Syariah',
                        value: formatRupiah(controller.bankAcehBalanceIdr),
                        subtitle: isId
                            ? 'Setoran agen wilayah'
                            : 'Regional agent deposits',
                        icon: Icons.account_balance_wallet_rounded,
                        tone: StatusTone.info,
                        badgeLabel: isId ? 'Aktif' : 'Active',
                        highContrast: controller.highContrastBorders,
                      ),
                      KpiIslandCard(
                        title: isId
                            ? 'Margin Kotor Berjalan'
                            : 'Current Gross Margin',
                        value:
                            '${controller.grossMarginPct.toStringAsFixed(1)}%',
                        subtitle: isId ? 'Pendapatan vs HPP' : 'Revenue vs COGS',
                        icon: Icons.analytics_rounded,
                        tone: StatusTone.success,
                        badgeLabel: 'PSAK / IFRS',
                        highContrast: controller.highContrastBorders,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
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
                    _buildJournalsSection(context, controller, isId)
                  else if (_activeTab == 1)
                    _buildAgingArSection(context, controller, isId)
                  else
                    _buildStatementsSection(context, controller, isId),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildJournalsSection(
    BuildContext context,
    AppUiController controller,
    bool isId,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in controller.journalEntries) ...[
          LightIslandCard(
            highContrast: controller.highContrastBorders,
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
                      label:
                          '${entry.referenceNo} • ${entry.isBalanced ? (isId ? "Seimbang" : "Balanced") : "Unbalanced"}',
                      tone: entry.isBalanced
                          ? StatusTone.success
                          : StatusTone.danger,
                    ),
                    Text(
                      '${entry.entryDate} • ${entry.sourceModule.toUpperCase()}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  entry.description,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                for (final line in entry.lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: SubIslandTile(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Text(
                            '${line.accountCode} • ${line.accountName}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            line.debitIdr > 0
                                ? 'Debet: ${formatRupiah(line.debitIdr)}'
                                : 'Kredit: ${formatRupiah(line.creditIdr)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: line.debitIdr > 0
                                  ? LightIslandColors.info
                                  : LightIslandColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildAgingArSection(
    BuildContext context,
    AppUiController controller,
    bool isId,
  ) {
    final outletsWithAr = controller.outletsWithReceivable;

    if (outletsWithAr.isEmpty) {
      return LightIslandCard(
        highContrast: controller.highContrastBorders,
        child: Text(
          isId
              ? 'Seluruh piutang outlet telah lunas.'
              : 'All outlet receivables are settled.',
        ),
      );
    }

    return ResponsiveIslandGrid(
      maxColumns: 2,
      children: [
        for (final outlet in outletsWithAr)
          LightIslandCard(
            highContrast: controller.highContrastBorders,
            interactiveHover: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusPill(
                  label: '${outlet.agingBucket} • ${outlet.district}',
                  tone: outlet.agingBucket.contains('15')
                      ? StatusTone.danger
                      : StatusTone.warning,
                ),
                const SizedBox(height: 10),
                Text(
                  outlet.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(outlet.receivableBalanceIdr),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: LightIslandColors.brandCrimson,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: () =>
                      _openSettlementDialog(context, presetOutlet: outlet.code),
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: Text(isId ? 'Catat Pelunasan' : 'Settle Receivable'),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildStatementsSection(
    BuildContext context,
    AppUiController controller,
    bool isId,
  ) {
    final revenue = controller.revenueIdr;
    final cogs = controller.cogsIdr;
    final fleetCost = controller.totalFleetExpenseIdr;
    final netIncome = controller.netOperatingIncomeIdr;

    return ResponsiveIslandGrid(
      maxColumns: 2,
      children: [
        LightIslandCard(
          highContrast: controller.highContrastBorders,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(
                label: isId ? 'Laporan Laba Rugi (PSAK)' : 'Profit & Loss (IFRS)',
                tone: StatusTone.info,
              ),
              const SizedBox(height: 12),
              _StatementLine(
                label: isId ? 'Pendapatan Distribusi' : 'Distribution Revenue',
                value: formatRupiah(revenue),
              ),
              _StatementLine(
                label: isId ? 'Harga Pokok Penjualan (HPP)' : 'Cost of Goods Sold',
                value: '- ${formatRupiah(cogs)}',
              ),
              _StatementLine(
                label: isId ? 'Beban Operasional Armada' : 'Fleet Operating Expense',
                value: '- ${formatRupiah(fleetCost)}',
              ),
              const Divider(),
              const SizedBox(height: 8),
              _StatementLine(
                label: isId ? 'Laba Operasional Bersih' : 'Net Operating Income',
                value: formatRupiah(netIncome),
                bold: true,
              ),
            ],
          ),
        ),
        LightIslandCard(
          highContrast: controller.highContrastBorders,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(
                label: isId ? 'Ringkasan Neraca Akun' : 'Chart of Accounts Summary',
                tone: StatusTone.success,
              ),
              const SizedBox(height: 12),
              for (final acc in controller.ledgerAccounts.take(6))
                _StatementLine(
                  label: '${acc.accountCode} • ${acc.accountName}',
                  value: acc.formattedIdr,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _exportCsv(BuildContext context, bool isId) async {
    final csv = widget.controller.exportFinancialSummaryCsv();
    await Clipboard.setData(ClipboardData(text: csv));
    widget.controller.triggerFeedback(
      isId
          ? 'Ringkasan Laporan Keuangan (CSV) disalin ke clipboard'
          : 'Financial Summary CSV copied to clipboard',
    );
  }

  Future<void> _openSettlementDialog(
    BuildContext context, {
    String? presetOutlet,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => _ArSettlementDialog(
        controller: widget.controller,
        presetOutletCode: presetOutlet,
      ),
    );
  }
}

class _StatementLine extends StatelessWidget {
  const _StatementLine({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                fontSize: bold ? 14.5 : 13.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
              fontSize: bold ? 15 : 13.5,
              color: bold
                  ? LightIslandColors.brandCrimson
                  : LightIslandColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArSettlementDialog extends StatefulWidget {
  const _ArSettlementDialog({
    required this.controller,
    this.presetOutletCode,
  });

  final AppUiController controller;
  final String? presetOutletCode;

  @override
  State<_ArSettlementDialog> createState() => _ArSettlementDialogState();
}

class _ArSettlementDialogState extends State<_ArSettlementDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _outletCode;
  String _bankAccount = '1102';
  late final TextEditingController _amountCtrl;

  @override
  void initState() {
    super.initState();
    final withAr = widget.controller.outlets
        .where((o) => o.receivableBalanceIdr > 0)
        .toList();
    _outletCode = widget.presetOutletCode ??
        (withAr.isNotEmpty
            ? withAr.first.code
            : widget.controller.outlets.first.code);
    final selected = widget.controller.outlets.firstWhere(
      (o) => o.code == _outletCode,
      orElse: () => widget.controller.outlets.first,
    );
    final suggested = selected.receivableBalanceIdr > 0
        ? selected.receivableBalanceIdr.round()
        : 5000000;
    _amountCtrl = TextEditingController(text: suggested.toString());
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isId = widget.controller.language == AppLanguage.id;
    return AlertDialog(
      backgroundColor: LightIslandColors.islandSurface,
      title: Text(
        isId ? 'Catat Setoran & Pelunasan Piutang' : 'Record AR Settlement',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _outletCode,
                decoration: InputDecoration(
                  labelText: isId ? 'Outlet Penyetor' : 'Outlet',
                ),
                items: widget.controller.outlets
                    .map(
                      (o) => DropdownMenuItem(
                        value: o.code,
                        child: Text(
                          '${o.name} (${formatRupiah(o.receivableBalanceIdr)})',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) _outletCode = v;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _bankAccount,
                decoration: InputDecoration(
                  labelText: isId ? 'Rekening Tujuan' : 'Destination Account',
                ),
                items: const [
                  DropdownMenuItem(
                    value: '1102',
                    child: Text('1102 • Bank Syariah Indonesia (BSI)'),
                  ),
                  DropdownMenuItem(
                    value: '1103',
                    child: Text('1103 • Bank Aceh Syariah'),
                  ),
                  DropdownMenuItem(
                    value: '1101',
                    child: Text('1101 • Kas Operasional Lhokseumawe'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) _bankAccount = v;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: isId ? 'Nominal Setoran (IDR)' : 'Amount (IDR)',
                ),
                validator: (v) {
                  final n = double.tryParse(v ?? '');
                  if (n == null || n <= 0) {
                    return isId ? 'Nominal harus > 0' : 'Amount must be > 0';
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
              final amount = double.parse(_amountCtrl.text.trim());
              Navigator.of(context).pop();
              await widget.controller.recordArSettlement(
                outletCode: _outletCode,
                targetAccountCode: _bankAccount,
                amountIdr: amount,
              );
            }
          },
          child: Text(isId ? 'Simpan & Jurnal' : 'Post Settlement'),
        ),
      ],
    );
  }
}
