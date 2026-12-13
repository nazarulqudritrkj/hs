import 'package:flutter/material.dart';
import '../../app/l10n/app_strings.dart';
import '../../core/responsive/responsive_layout.dart';
import '../../core/state/app_ui_controller.dart';
import '../../core/widgets/light_island_card.dart';

/// System Preferences view for display comfort, readability, language, and
/// field synchronization controls in clean enterprise wording.
class AccessibilityFlexibilityView extends StatelessWidget {
  const AccessibilityFlexibilityView({super.key, required this.controller});

  final AppUiController controller;

  @override
  Widget build(BuildContext context) {
    final isId = controller.language == AppLanguage.id;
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
              StatusPill(
                label: isId
                    ? 'Pengaturan Kerja & Kenyamanan Visual'
                    : 'Workspace & Visual Comfort Settings',
                tone: StatusTone.info,
                icon: Icons.tune_rounded,
              ),
              const SizedBox(height: 12),
              Text(
                isId
                    ? 'Preferensi Sistem & Operasional'
                    : 'System & Operational Preferences',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                isId
                    ? 'Sesuaikan ukuran teks, ketajaman kontras lapangan, animasi tampilan, bahasa, serta sinkronisasi jaringan.'
                    : 'Customize text scale, outdoor contrast, motion intensity, language, and field network sync.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ResponsiveIslandGrid(
          maxColumns: 2,
          children: [
            LightIslandCard(
              highContrast: controller.highContrastBorders,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isId ? '1. Ukuran Teks Tampilan' : '1. Display Text Scale',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isId
                        ? 'Perbesar huruf agar nyaman dibaca pada perangkat desktop maupun lapangan.'
                        : 'Enlarge typography for comfortable reading on office and field devices.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final scale in const [1.0, 1.15, 1.30, 1.50])
                        ChoiceChip(
                          label: Text('${(scale * 100).round()}%'),
                          selected:
                              (controller.textScaleFactor - scale).abs() < 0.01,
                          onSelected: (_) => controller.setTextScaleFactor(scale),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            LightIslandCard(
              highContrast: controller.highContrastBorders,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isId
                        ? '2. Kontras Lapangan & Animasi'
                        : '2. Outdoor Contrast & Motion',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      isId
                          ? 'Mode Kontras Tinggi (Luar Ruangan)'
                          : 'High Contrast Mode (Outdoor)',
                    ),
                    subtitle: Text(
                      isId
                          ? 'Mempertegas batas kartu agar jelas di bawah cahaya matahari.'
                          : 'Sharpens panel outlines under direct sunlight.',
                    ),
                    value: controller.highContrastBorders,
                    onChanged: controller.setHighContrastBorders,
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      isId
                          ? 'Kurangi Efek Gerak & Transisi'
                          : 'Reduce Motion & Transitions',
                    ),
                    subtitle: Text(
                      isId
                          ? 'Menampilkan perpindahan antar layar secara instan.'
                          : 'Switches interface transitions to instant mode.',
                    ),
                    value: controller.reducedMotionOverride ?? false,
                    onChanged: (v) => controller.setReducedMotionOverride(v),
                  ),
                ],
              ),
            ),
            LightIslandCard(
              highContrast: controller.highContrastBorders,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isId ? '3. Bahasa Antarmuka' : '3. Interface Language',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ChoiceChip(
                        label: const Text('Bahasa Indonesia (ID)'),
                        selected: controller.language == AppLanguage.id,
                        onSelected: (_) =>
                            controller.setLanguage(AppLanguage.id),
                      ),
                      ChoiceChip(
                        label: const Text('English (EN)'),
                        selected: controller.language == AppLanguage.en,
                        onSelected: (_) =>
                            controller.setLanguage(AppLanguage.en),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            LightIslandCard(
              highContrast: controller.highContrastBorders,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isId ? '4. Sinkronisasi Lapangan' : '4. Field Network Sync',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      isId
                          ? 'Mode Antrean Offline'
                          : 'Offline Queue Mode',
                    ),
                    subtitle: Text(
                      isId
                          ? 'Menyimpan transaksi sementara saat berada di area sinyal lemah.'
                          : 'Queues field transactions locally in low-signal areas.',
                    ),
                    value: controller.offlineSimulation,
                    onChanged: controller.setOfflineSimulation,
                  ),
                ],
              ),
            ),
          ],
        ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
