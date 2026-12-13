import 'package:flutter/foundation.dart';
import '../l10n/app_strings.dart';

/// Public landing scroll sections addressable directly via clean URLs.
enum HsPublicSection { hero, history, vision, products, faq }

/// Top-level route category handled by [HsRouterDelegate].
enum HsRouteKind { landing, login, register, erpModule, notFound }

/// Immutable route configuration synchronized 1:1 with the browser URL bar.
///
/// With `<base href="/hs/">` on GitHub Pages and `PathUrlStrategy`, internal
/// paths such as `/beranda` automatically render in the browser bar as
/// `https://nazarulqudritrkj.github.io/hs/beranda`.
@immutable
class HsRoutePath {
  const HsRoutePath._({
    required this.kind,
    this.landingSection = HsPublicSection.hero,
    this.module,
    this.redirectPath,
    this.unknownPath,
  });

  const HsRoutePath.landing([HsPublicSection section = HsPublicSection.hero])
      : this._(
          kind: HsRouteKind.landing,
          landingSection: section,
        );

  const HsRoutePath.login({String? redirectPath})
      : this._(
          kind: HsRouteKind.login,
          redirectPath: redirectPath,
        );

  const HsRoutePath.register({String? redirectPath})
      : this._(
          kind: HsRouteKind.register,
          redirectPath: redirectPath,
        );

  const HsRoutePath.erp(AppModule module)
      : this._(
          kind: HsRouteKind.erpModule,
          module: module,
        );

  const HsRoutePath.notFound([String unknownPath = '/404'])
      : this._(
          kind: HsRouteKind.notFound,
          unknownPath: unknownPath,
        );

  final HsRouteKind kind;
  final HsPublicSection landingSection;
  final AppModule? module;
  final String? redirectPath;
  final String? unknownPath;

  bool get requiresAuth => kind == HsRouteKind.erpModule;
  bool get isAuthRoute =>
      kind == HsRouteKind.login || kind == HsRouteKind.register;

  /// Parses an incoming browser or deep-link [Uri] into a canonical [HsRoutePath].
  factory HsRoutePath.parse(Uri uri) {
    final normalized = _normalizeInternalPath(uri.path);
    final sanitizedRedirect = _sanitizeRedirect(uri.queryParameters['redirect']);

    switch (normalized) {
      case '':
      case '/':
      case '/beranda':
        return const HsRoutePath.landing(HsPublicSection.hero);
      case '/sejarah':
        return const HsRoutePath.landing(HsPublicSection.history);
      case '/visi-misi':
        return const HsRoutePath.landing(HsPublicSection.vision);
      case '/produk':
        return const HsRoutePath.landing(HsPublicSection.products);
      case '/faq':
        return const HsRoutePath.landing(HsPublicSection.faq);
      case '/masuk':
        return HsRoutePath.login(redirectPath: sanitizedRedirect);
      case '/daftar':
        return HsRoutePath.register(redirectPath: sanitizedRedirect);
      case '/ringkasan':
        return const HsRoutePath.erp(AppModule.dashboard);
      case '/distribusi':
        return const HsRoutePath.erp(AppModule.distribution);
      case '/logistik':
        return const HsRoutePath.erp(AppModule.logistics);
      case '/keuangan':
        return const HsRoutePath.erp(AppModule.finance);
      case '/portal':
        return const HsRoutePath.erp(AppModule.branding);
      case '/pengaturan':
        return const HsRoutePath.erp(AppModule.settings);
      default:
        return HsRoutePath.notFound(normalized);
    }
  }

  /// Converts a public section enum to its canonical route path.
  static String pathForSection(HsPublicSection section) {
    return switch (section) {
      HsPublicSection.hero => '/beranda',
      HsPublicSection.history => '/sejarah',
      HsPublicSection.vision => '/visi-misi',
      HsPublicSection.products => '/produk',
      HsPublicSection.faq => '/faq',
    };
  }

  /// Converts an authenticated [AppModule] to its canonical route path.
  static String pathForModule(AppModule module) {
    return switch (module) {
      AppModule.dashboard => '/ringkasan',
      AppModule.distribution => '/distribusi',
      AppModule.logistics => '/logistik',
      AppModule.finance => '/keuangan',
      AppModule.branding => '/portal',
      AppModule.settings => '/pengaturan',
    };
  }

  /// Converts this route configuration back to a canonical internal [Uri].
  Uri toUri() {
    switch (kind) {
      case HsRouteKind.landing:
        return Uri(path: pathForSection(landingSection));
      case HsRouteKind.login:
        return Uri(
          path: '/masuk',
          queryParameters: redirectPath != null && redirectPath!.isNotEmpty
              ? {'redirect': redirectPath!}
              : null,
        );
      case HsRouteKind.register:
        return Uri(
          path: '/daftar',
          queryParameters: redirectPath != null && redirectPath!.isNotEmpty
              ? {'redirect': redirectPath!}
              : null,
        );
      case HsRouteKind.erpModule:
        return Uri(path: pathForModule(module ?? AppModule.dashboard));
      case HsRouteKind.notFound:
        final raw = unknownPath;
        return Uri(path: (raw == null || raw.isEmpty) ? '/404' : raw);
    }
  }

  /// Browser tab title synchronized with the active route.
  String pageTitle(AppStrings strings) {
    final isId = strings.isId;
    switch (kind) {
      case HsRouteKind.landing:
        return switch (landingSection) {
          HsPublicSection.hero => isId
              ? 'Beranda • Rokok HS Lhokseumawe'
              : 'Home • Rokok HS Lhokseumawe',
          HsPublicSection.history => isId
              ? 'Sejarah Kami • Rokok HS Lhokseumawe'
              : 'Our Heritage • Rokok HS Lhokseumawe',
          HsPublicSection.vision => isId
              ? 'Visi & Misi • Rokok HS Lhokseumawe'
              : 'Vision & Mission • Rokok HS Lhokseumawe',
          HsPublicSection.products => isId
              ? 'Produk Resmi • Rokok HS Lhokseumawe'
              : 'Official Products • Rokok HS Lhokseumawe',
          HsPublicSection.faq => isId
              ? 'FAQ & Kepatuhan • Rokok HS Lhokseumawe'
              : 'FAQ & Compliance • Rokok HS Lhokseumawe',
        };
      case HsRouteKind.login:
        return isId
            ? 'Masuk Portal • Rokok HS Lhokseumawe'
            : 'Portal Sign In • Rokok HS Lhokseumawe';
      case HsRouteKind.register:
        return isId
            ? 'Daftar Mitra • Rokok HS Lhokseumawe'
            : 'Partner Registration • Rokok HS Lhokseumawe';
      case HsRouteKind.erpModule:
        final modTitle = switch (module ?? AppModule.dashboard) {
          AppModule.dashboard => isId ? 'Ringkasan' : 'Dashboard',
          AppModule.distribution => isId ? 'Distribusi' : 'Distribution',
          AppModule.logistics => isId ? 'Logistik & WMS' : 'Logistics & WMS',
          AppModule.finance => isId ? 'Keuangan & PSAK' : 'Finance & Ledger',
          AppModule.branding => isId ? 'Portal Brand' : 'Brand Portal',
          AppModule.settings => isId ? 'Pengaturan' : 'Settings',
        };
        return '$modTitle • Rokok HS ERP';
      case HsRouteKind.notFound:
        return isId
            ? 'Halaman Tidak Ditemukan • Rokok HS'
            : 'Page Not Found • Rokok HS';
    }
  }

  static String _normalizeInternalPath(String rawPath) {
    var path = rawPath.trim().toLowerCase();
    if (path == '/hs' || path == '/hs/') {
      return '/';
    }
    if (path.startsWith('/hs/')) {
      path = path.substring(3);
    }
    if (path.length > 1 && path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    return path.isEmpty ? '/' : path;
  }

  static String? _sanitizeRedirect(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final trimmed = raw.trim();
    if (!trimmed.startsWith('/') || trimmed.startsWith('//')) return null;
    final parsed = HsRoutePath.parse(Uri(path: trimmed));
    if (!parsed.requiresAuth) return null;
    return parsed.toUri().path;
  }

  @override
  bool operator ==(Object other) {
    return other is HsRoutePath &&
        other.kind == kind &&
        other.landingSection == landingSection &&
        other.module == module &&
        other.redirectPath == redirectPath &&
        other.unknownPath == unknownPath;
  }

  @override
  int get hashCode =>
      Object.hash(kind, landingSection, module, redirectPath, unknownPath);

  @override
  String toString() => 'HsRoutePath(${toUri()})';
}
