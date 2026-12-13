import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'app/erp_shell_entry.dart' deferred as erp_entry;
import 'app/theme/light_island_theme.dart';
import 'core/state/app_ui_controller.dart';
import 'core/widgets/loading_skeleton.dart';
import 'features/auth/auth_page.dart' deferred as auth_feature;
import 'features/landing/landing_portal_page.dart';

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
  Future<void>? _authLoadFuture;
  Future<void>? _erpLoadFuture;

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
                    : const Duration(milliseconds: 260),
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
      _authLoadFuture ??= auth_feature.loadLibrary();
      return FutureBuilder<void>(
        future: _authLoadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return DeferredRouteSplash(
              message: _controller.strings.isId
                  ? 'Memuat portal autentikasi...'
                  : 'Loading authentication portal...',
            );
          }
          return auth_feature.AuthPage(controller: _controller);
        },
      );
    }

    if (!_controller.isAuthenticated || _controller.viewingPublicLanding) {
      return LandingPortalPage(controller: _controller);
    }

    _erpLoadFuture ??= erp_entry.loadLibrary();
    return FutureBuilder<void>(
      future: _erpLoadFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return DeferredRouteSplash(
            message: _controller.strings.isId
                ? 'Menyiapkan workspace operasional Rokok HS...'
                : 'Preparing Rokok HS operational workspace...',
          );
        }
        return erp_entry.ErpShellEntry(controller: _controller);
      },
    );
  }
}
