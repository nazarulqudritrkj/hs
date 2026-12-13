import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../core/state/app_ui_controller.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../features/auth/auth_page.dart' deferred as auth_feature;
import '../../features/landing/landing_portal_page.dart';
import '../erp_shell_entry.dart' deferred as erp_entry;
import '../theme/light_island_theme.dart';
import 'app_route_config.dart';
import 'not_found_view.dart';

/// Parses browser path URLs into typed [HsRoutePath] instances and vice-versa.
class HsRouteInformationParser extends RouteInformationParser<HsRoutePath> {
  const HsRouteInformationParser();

  @override
  Future<HsRoutePath> parseRouteInformation(
    RouteInformation routeInformation,
  ) {
    return SynchronousFuture<HsRoutePath>(
      HsRoutePath.parse(routeInformation.uri),
    );
  }

  @override
  RouteInformation restoreRouteInformation(HsRoutePath configuration) {
    return RouteInformation(uri: configuration.toUri());
  }
}

/// Synchronizes [AppUiController] navigation state with the browser URL bar,
/// back/forward history, Auth Guard redirects, and deferred chunk loading.
class HsRouterDelegate extends RouterDelegate<HsRoutePath>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<HsRoutePath> {
  HsRouterDelegate({required this.controller})
      : _lastReportedRoute = controller.currentRoutePath {
    controller.addListener(_handleControllerChanged);
  }

  final AppUiController controller;

  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  HsRoutePath _lastReportedRoute;
  bool _hasHandledInitialRoute = false;
  bool _isUpdatingFromRouter = false;
  Future<void>? _authLoadFuture;
  Future<void>? _erpLoadFuture;

  void _handleControllerChanged() {
    if (_isUpdatingFromRouter) return;
    final nextRoute = controller.currentRoutePath;
    if (nextRoute != _lastReportedRoute) {
      _lastReportedRoute = nextRoute;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    controller.removeListener(_handleControllerChanged);
    super.dispose();
  }

  @override
  HsRoutePath get currentConfiguration => controller.currentRoutePath;

  @override
  Future<void> setNewRoutePath(HsRoutePath configuration) {
    final isFirstRoute = !_hasHandledInitialRoute;
    _hasHandledInitialRoute = true;

    // Preserve pre-authenticated state when tests or restored sessions mount
    // with an active workspace while the platform initial path is `/`.
    final isRootHero = configuration.kind == HsRouteKind.landing &&
        configuration.landingSection == HsPublicSection.hero;
    if (isFirstRoute &&
        isRootHero &&
        controller.isAuthenticated &&
        !controller.viewingPublicLanding &&
        controller.authViewMode == AuthViewMode.none) {
      _lastReportedRoute = controller.currentRoutePath;
      return SynchronousFuture<void>(null);
    }

    final canNotifyNow = !isFirstRoute &&
        SchedulerBinding.instance.schedulerPhase !=
            SchedulerPhase.persistentCallbacks;
    _isUpdatingFromRouter = true;
    try {
      controller.applyRoutePath(configuration, notify: canNotifyNow);
      _lastReportedRoute = controller.currentRoutePath;
    } finally {
      _isUpdatingFromRouter = false;
    }
    return SynchronousFuture<void>(null);
  }

  @override
  Future<bool> popRoute() async {
    if (controller.unknownRoutePath != null) {
      controller.openLandingSection(HsPublicSection.hero);
      return true;
    }
    if (controller.authViewMode != AuthViewMode.none) {
      controller.closeAuth();
      return true;
    }
    if (controller.isAuthenticated && controller.viewingPublicLanding) {
      controller.showPublicLanding(false);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final routePath = controller.currentRoutePath;
        final reducedMotion = controller.effectiveReducedMotion(context);

        return Title(
          color: LightIslandColors.brandCrimson,
          title: routePath.pageTitle(controller.strings),
          child: Navigator(
            key: navigatorKey,
            pages: [
              MaterialPage<void>(
                key: ValueKey('hs_root_${_screenGroupKey(routePath)}'),
                child: AnimatedSwitcher(
                  duration: reducedMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: KeyedSubtree(
                    key: ValueKey(_screenGroupKey(routePath)),
                    child: _buildActiveScreen(routePath),
                  ),
                ),
              ),
            ],
            onDidRemovePage: (page) {},
          ),
        );
      },
    );
  }

  String _screenGroupKey(HsRoutePath routePath) {
    return switch (routePath.kind) {
      HsRouteKind.notFound => 'not_found',
      HsRouteKind.login => 'auth_login',
      HsRouteKind.register => 'auth_register',
      HsRouteKind.landing => 'landing',
      HsRouteKind.erpModule => 'erp',
    };
  }

  Widget _buildActiveScreen(HsRoutePath routePath) {
    switch (routePath.kind) {
      case HsRouteKind.notFound:
        return NotFoundRouteView(controller: controller);
      case HsRouteKind.login:
      case HsRouteKind.register:
        _authLoadFuture ??= auth_feature.loadLibrary();
        return FutureBuilder<void>(
          future: _authLoadFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return DeferredRouteSplash(
                message: controller.strings.isId
                    ? 'Memuat portal autentikasi...'
                    : 'Loading authentication portal...',
              );
            }
            return auth_feature.AuthPage(controller: controller);
          },
        );
      case HsRouteKind.landing:
        return LandingPortalPage(controller: controller);
      case HsRouteKind.erpModule:
        _erpLoadFuture ??= erp_entry.loadLibrary();
        return FutureBuilder<void>(
          future: _erpLoadFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return DeferredRouteSplash(
                message: controller.strings.isId
                    ? 'Menyiapkan workspace operasional Rokok HS...'
                    : 'Preparing Rokok HS operational workspace...',
              );
            }
            return erp_entry.ErpShellEntry(controller: controller);
          },
        );
    }
  }
}
