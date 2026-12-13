import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'app/router/app_route_config.dart';
import 'app/router/hs_router_delegate.dart';
import 'app/router/url_strategy.dart';
import 'app/theme/light_island_theme.dart';
import 'core/state/app_ui_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureUrlStrategy();
  // Enable accessibility semantics tree upfront for web screen readers (WCAG 2.2).
  SemanticsBinding.instance.ensureSemantics();
  runApp(const SistemKeuanganHsApp());
}

class SistemKeuanganHsApp extends StatefulWidget {
  const SistemKeuanganHsApp({
    super.key,
    this.controller,
    this.initialRoutePath,
  });

  final AppUiController? controller;
  final HsRoutePath? initialRoutePath;

  @override
  State<SistemKeuanganHsApp> createState() => _SistemKeuanganHsAppState();
}

class _SistemKeuanganHsAppState extends State<SistemKeuanganHsApp> {
  late final AppUiController _controller;
  late final bool _ownsController;
  late final HsRouterDelegate _routerDelegate;
  late final HsRouteInformationParser _routeParser;
  PlatformRouteInformationProvider? _routeInformationProvider;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AppUiController();
    _routerDelegate = HsRouterDelegate(controller: _controller);
    _routeParser = const HsRouteInformationParser();
    if (widget.initialRoutePath != null) {
      _routeInformationProvider = PlatformRouteInformationProvider(
        initialRouteInformation: RouteInformation(
          uri: widget.initialRoutePath!.toUri(),
        ),
      );
    }
  }

  @override
  void dispose() {
    _routerDelegate.dispose();
    _routeInformationProvider?.dispose();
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
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: _controller.strings.appTitle,
          // Strict Light Mode enforced: no darkTheme or ThemeMode.dark.
          themeMode: ThemeMode.light,
          theme: LightIslandTheme.build(
            highContrast: _controller.highContrastBorders,
          ),
          routeInformationParser: _routeParser,
          routerDelegate: _routerDelegate,
          routeInformationProvider: _routeInformationProvider,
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
        );
      },
    );
  }
}
