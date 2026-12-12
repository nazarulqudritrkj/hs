import 'package:flutter/material.dart';
import '../../app/theme/light_island_theme.dart';
import '../../core/responsive/responsive_layout.dart';
import '../../core/state/app_ui_controller.dart';
import '../../core/widgets/light_island_card.dart';

/// Preview of the Logistics, Multi-Warehouse & Excise Batch (WMS) module.
class LogisticsView extends StatelessWidget {
  const LogisticsView({super.key, required this.controller});

  final AppUiController controller;

  @override
  Widget build(BuildContext context) {
    final isId = controller.language.name == 'id';
    final unit = controller.preferredUnit;

    final warehouses = [
      (
        'Gudang Induk Lhokseumawe',
        38400,
        'Batch Cukai 2026-B1 • FEFO Aktif',
        StatusTone.success,
      ),
      (
        'Stok Berjalan Armada BL-8821-HS',
        4800,
        'Dalam pengiriman ke Muara Dua',
        StatusTone.info,
      ),
      (
        'Gudang Karantina / Retur',
        320,
        'Menunggu verifikasi nota kredit',
        StatusTone.warning,
      ),
    ];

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
                        ? 'Logistik, Gudang & Pelacakan Pita Cukai'
                        : 'Logistics, Warehouse & Excise Tracking',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isId
                        ? 'Konversi otomatis Bungkus ↔ Slop ↔ Bal ↔ Karton dengan Proof of Delivery digital.'
                        : 'Automatic Pack ↔ Slop ↔ Bale ↔ Carton conversion with digital Proof of Delivery.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: () {
                  controller.triggerFeedback(
                    isId
                        ? 'POD Digital & GPS diverifikasi di Muara Dua'
                        : 'Digital POD & GPS verified at Muara Dua',
                  );
                },
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: Text(
                  isId ? 'Verifikasi POD Digital' : 'Verify Digital POD',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ResponsiveIslandGrid(
          maxColumns: 3,
          children: [
            for (final w in warehouses)
              LightIslandCard(
                highContrast: controller.highContrastBorders,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(w.$1, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 10),
                    Text(
                      '${unit.fromPacks(w.$2).toStringAsFixed(1)} ${unit.label(controller.language)}',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: LightIslandColors.brandCrimson,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '(${w.$2} ${isId ? 'bungkus' : 'packs'})',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    StatusPill(label: w.$3, tone: w.$4),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
