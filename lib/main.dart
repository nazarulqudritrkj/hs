import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'app/l10n/app_strings.dart';
import 'app/theme/light_island_theme.dart';
import 'core/state/app_ui_controller.dart';
import 'core/widgets/adaptive_shell.dart';
import 'features/auth/auth_page.dart';
import 'features/branding_portal/branding_portal_view.dart';
import 'features/dashboard/dashboard_view.dart';
import 'features/distribution/distribution_view.dart';
import 'features/finance/finance_view.dart';
import 'features/landing/landing_portal_page.dart';
import 'features/logistics/logistics_view.dart';
import 'features/settings/accessibility_flexibility_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Enable accessibility semantics tree upfront for web screen readers (WCAG 2.2).
  SemanticsBinding.instance.ensureSemantics();
  runApp(const SistemKeuanganHsApp());
}

class SistemKeuanganHsApp extends StatefulWidget {
  const SistemKeuanganHsApp({super.key, this.controller});

  final AppUiController? controller;

  @override
  State<SistemKeuanganHsApp> createState() => _SistemKeuanganHsAppState();
}

class _SistemKeuanganHsAppState extends State<SistemKeuanganHsApp> {
  late final AppUiController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AppUiController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: _controller.strings.appTitle,
          // Strict Light Mode enforced: no darkTheme or ThemeMode.dark.
          themeMode: ThemeMode.light,
          theme: LightIslandTheme.build(
            highContrast: _controller.highContrastBorders,
          ),
          builder: (context, child) {
            final media = MediaQuery.of(context);
            final effectiveScale =
                (media.textScaler.scale(1.0) * _controller.textScaleFactor)
                    .clamp(1.0, 2.0);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(effectiveScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: Builder(
            builder: (context) {
              final reducedMotion = _controller.effectiveReducedMotion(context);
              return AnimatedSwitcher(
                duration: reducedMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 300),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: KeyedSubtree(
                  key: ValueKey(_rootRouteKey()),
                  child: _buildRootScreen(),
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _rootRouteKey() {
    if (_controller.authViewMode != AuthViewMode.none) {
      return 'auth_${_controller.authViewMode.name}';
    }
    if (!_controller.isAuthenticated || _controller.viewingPublicLanding) {
      return 'landing';
    }
    return 'erp';
  }

  Widget _buildRootScreen() {
    if (_controller.authViewMode != AuthViewMode.none) {
      return AuthPage(controller: _controller);
    }
    if (!_controller.isAuthenticated || _controller.viewingPublicLanding) {
      return LandingPortalPage(controller: _controller);
    }
    return AdaptiveShell(
      controller: _controller,
      body: _buildActiveModule(_controller.activeModule),
    );
  }

  Widget _buildActiveModule(AppModule module) {
    return switch (module) {
      AppModule.dashboard => DashboardView(controller: _controller),
      AppModule.distribution => DistributionView(controller: _controller),
      AppModule.logistics => LogisticsView(controller: _controller),
      AppModule.finance => FinanceView(controller: _controller),
      AppModule.branding => BrandingPortalView(controller: _controller),
      AppModule.settings =>
        AccessibilityFlexibilityView(controller: _controller),
    };
  }
}
