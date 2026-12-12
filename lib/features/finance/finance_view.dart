import 'package:flutter/material.dart';
import '../../core/responsive/responsive_layout.dart';
import '../../core/state/app_ui_controller.dart';
import '../../core/widgets/light_island_card.dart';

/// Preview of the Integrated Finance & Double-Entry Accounting module.
class FinanceView extends StatelessWidget {
  const FinanceView({super.key, required this.controller});

  final AppUiController controller;

  @override
  Widget build(BuildContext context) {
    final isId = controller.language.name == 'id';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LightIslandCard(
          highContrast: controller.highContrastBorders,
          child: Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isId
                        ? 'Keuangan & Auto-Jurnal Berimbang (PSAK/IFRS)'
                        : 'Finance & Balanced Double-Entry Ledger',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isId
                        ? 'Integrasi mutasi Bank Syariah Indonesia (BSI), Bank Aceh Syariah, QRIS, dan umur piutang outlet.'
                        : 'Integrated reconciliation for BSI, Bank Aceh Syariah, QRIS, and outlet AR aging.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              StatusPill(
                label: isId ? 'Debet == Kredit (100%)' : 'Debit == Credit (100%)',
                tone: StatusTone.success,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ResponsiveIslandGrid(
          maxColumns: 3,
          children: [
            KpiIslandCard(
              title: 'Rekening Operasional BSI',
              value: 'Rp 182.450.000',
              subtitle: isId ? 'Mutasi terverifikasi' : 'Verified statement',
              icon: Icons.account_balance_rounded,
              tone: StatusTone.success,
              badgeLabel: isId ? 'Rekon Selesai' : 'Reconciled',
              highContrast: controller.highContrastBorders,
            ),
            KpiIslandCard(
              title: 'Bank Aceh Syariah',
              value: 'Rp 66.300.000',
              subtitle: isId ? 'Setoran agen wilayah' : 'Regional agent deposits',
              icon: Icons.payments_rounded,
              tone: StatusTone.info,
              badgeLabel: isId ? 'Aktif' : 'Active',
              highContrast: controller.highContrastBorders,
            ),
            KpiIslandCard(
              title: isId ? 'HPP & Margin Kotor' : 'COGS & Gross Margin',
              value: '21.8%',
              subtitle: isId ? 'Periode berjalan WIB' : 'Current WIB period',
              icon: Icons.analytics_rounded,
              tone: StatusTone.success,
              badgeLabel: 'PSAK Compliant',
              highContrast: controller.highContrastBorders,
            ),
          ],
        ),
      ],
    );
  }
}
