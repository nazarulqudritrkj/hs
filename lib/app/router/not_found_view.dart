import 'package:flutter/material.dart';
import '../../core/state/app_ui_controller.dart';
import '../../core/widgets/hs_brand_logo.dart';
import '../../core/widgets/light_island_card.dart';
import '../theme/light_island_theme.dart';
import 'app_route_config.dart';

/// Strict Light Island 404 recovery view shown when a user visits an unknown path.
class NotFoundRouteView extends StatelessWidget {
  const NotFoundRouteView({super.key, required this.controller});

  final AppUiController controller;

  @override
  Widget build(BuildContext context) {
    final isId = controller.strings.isId;
    final unknownPath = controller.unknownRoutePath ?? '/404';

    return Scaffold(
      backgroundColor: LightIslandColors.canvas,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: LightIslandCard(
                padding: const EdgeInsets.all(28),
                highContrast: controller.highContrastBorders,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const HsBrandLogo(size: 56, borderRadius: 14),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: LightIslandColors.brandCrimsonSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        '404 • ROUTE NOT FOUND',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: LightIslandColors.brandCrimson,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isId
                          ? 'Halaman Tidak Ditemukan'
                          : 'Requested Route Not Found',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isId
                          ? 'Jalur "$unknownPath" tidak tersedia di portal Rokok HS Lhokseumawe. Silakan kembali ke beranda atau workspace Anda.'
                          : 'The path "$unknownPath" does not exist in the Rokok HS Lhokseumawe portal.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: LightIslandColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        FilledButton.icon(
                          onPressed: () => controller
                              .openLandingSection(HsPublicSection.hero),
                          icon: const Icon(Icons.home_rounded),
                          label: Text(
                            isId ? 'Kembali ke Beranda' : 'Back to Home',
                          ),
                        ),
                        if (controller.isAuthenticated)
                          OutlinedButton.icon(
                            onPressed: () => controller
                                .selectModule(controller.activeModule),
                            icon: const Icon(Icons.dashboard_rounded),
                            label: Text(
                              isId ? 'Buka Workspace ERP' : 'Open ERP Workspace',
                            ),
                          )
                        else
                          OutlinedButton.icon(
                            onPressed: () =>
                                controller.openAuth(AuthViewMode.login),
                            icon: const Icon(Icons.login_rounded),
                            label: Text(isId ? 'Masuk Portal' : 'Sign In'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
