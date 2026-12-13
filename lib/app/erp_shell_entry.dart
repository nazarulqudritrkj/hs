import 'package:flutter/material.dart';
import '../app/l10n/app_strings.dart';
import '../core/state/app_ui_controller.dart';
import '../core/widgets/adaptive_shell.dart';
import '../features/branding_portal/branding_portal_view.dart';
import '../features/dashboard/dashboard_view.dart';
import '../features/distribution/distribution_view.dart';
import '../features/finance/finance_view.dart';
import '../features/logistics/logistics_view.dart';
import '../features/settings/accessibility_flexibility_view.dart';

/// Deferred entry point for the authenticated ERP Workspace so the public
/// Landing Page stays lightweight on initial browser load.
class ErpShellEntry extends StatelessWidget {
  const ErpShellEntry({super.key, required this.controller});

  final AppUiController controller;

  @override
  Widget build(BuildContext context) {
    return AdaptiveShell(
      controller: controller,
      body: _buildActiveModule(controller.activeModule),
    );
  }

  Widget _buildActiveModule(AppModule module) {
    return switch (module) {
      AppModule.dashboard => DashboardView(controller: controller),
      AppModule.distribution => DistributionView(controller: controller),
      AppModule.logistics => LogisticsView(controller: controller),
      AppModule.finance => FinanceView(controller: controller),
      AppModule.branding => BrandingPortalView(controller: controller),
      AppModule.settings =>
        AccessibilityFlexibilityView(controller: controller),
    };
  }
}
