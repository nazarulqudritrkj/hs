import 'package:flutter/material.dart';
import '../../core/responsive/responsive_layout.dart';
import '../../core/state/app_ui_controller.dart';
import '../../core/widgets/light_island_card.dart';

/// Preview of the Distribution & Sales Canvas module for Kota Lhokseumawe.
class DistributionView extends StatelessWidget {
  const DistributionView({super.key, required this.controller});

  final AppUiController controller;

  @override
  Widget build(BuildContext context) {
    final isId = controller.language.name == 'id';
    final routes = [
      (
        'Rute A • Banda Sakti (Pusat Kota)',
        '18 Outlet Terjadwal • 14 Selesai',
        'Limit Kredit Aman',
        StatusTone.success,
      ),
      (
        'Rute B • Muara Dua & Cunda',
        '15 Outlet Terjadwal • 10 Selesai',
        '2 Faktur Mendekati Limit',
        StatusTone.warning,
      ),
      (
        'Rute C • Muara Satu (Kawasan Industri)',
        '12 Outlet Terjadwal • 9 Selesai',
        'Promo Bonus 1 Slop Aktif',
        StatusTone.info,
      ),
      (
        'Rute D • Blang Mangat (Lintas Selatan)',
        '11 Outlet Terjadwal • 5 Selesai',
        '1 Retur Rusak Pita Cukai',
        StatusTone.danger,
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
                        ? 'Distribusi & Rute Sales Kanvas'
                        : 'Distribution & Canvas Sales Routes',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isId
                        ? 'Hierarki Agen, Grosir, dan Toko Ritel dengan kontrol batas kredit otomatis.'
                        : 'Agent, Wholesaler, and Retail tiers with automated credit limit enforcement.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: () {
                  controller.triggerFeedback(
                    isId
                        ? 'Draft Sales Order (SO) baru disiapkan untuk outlet Banda Sakti'
                        : 'New Sales Order (SO) draft prepared for Banda Sakti',
                  );
                },
                icon: const Icon(Icons.add_shopping_cart_rounded),
                label: Text(isId ? 'Buat Sales Order' : 'Create Sales Order'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ResponsiveIslandGrid(
          maxColumns: 2,
          children: [
            for (final r in routes)
              LightIslandCard(
                highContrast: controller.highContrastBorders,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.$1,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      r.$2,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusPill(label: r.$3, tone: r.$4),
                        OutlinedButton(
                          onPressed: () {
                            controller.triggerFeedback(
                              isId ? 'Membuka detail ${r.$1}' : 'Opening ${r.$1}',
                            );
                          },
                          child: Text(isId ? 'Lihat Outlet' : 'View Outlets'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
