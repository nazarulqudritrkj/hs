import 'package:flutter/material.dart';

/// Supported languages for international readiness (ISO 639-1).
enum AppLanguage { id, en }

/// Packaging units for Rokok HS inventory & distribution conversion.
enum PackagingUnit {
  bungkus(factorInPacks: 1, idLabel: 'Bungkus', enLabel: 'Packs'),
  slop(factorInPacks: 10, idLabel: 'Slop (10 Bks)', enLabel: 'Slops (10 Pks)'),
  bal(factorInPacks: 200, idLabel: 'Bal (20 Slop)', enLabel: 'Bales (20 Slops)'),
  karton(
    factorInPacks: 800,
    idLabel: 'Karton (4 Bal)',
    enLabel: 'Cartons (4 Bales)',
  );

  const PackagingUnit({
    required this.factorInPacks,
    required this.idLabel,
    required this.enLabel,
  });

  final int factorInPacks;
  final String idLabel;
  final String enLabel;

  String label(AppLanguage lang) =>
      lang == AppLanguage.id ? idLabel : enLabel;

  /// Converts a quantity expressed in packs ([bungkus]) into this unit.
  double fromPacks(int packs) => packs / factorInPacks;
}

/// Primary workspace modules.
enum AppModule {
  dashboard,
  distribution,
  logistics,
  finance,
  branding,
  settings,
}

/// Bilingual dictionary with concise, executive corporate copy.
class AppStrings {
  const AppStrings(this.lang);

  final AppLanguage lang;

  bool get isId => lang == AppLanguage.id;

  String get appTitle => isId
      ? 'Rokok HS Lhokseumawe • Sistem Terintegrasi'
      : 'Rokok HS Lhokseumawe • Integrated Enterprise';

  String get brandRegionSubtitle => isId
      ? 'Provinsi Aceh • Kota Lhokseumawe'
      : 'Aceh Province • Lhokseumawe City';

  String moduleTitle(AppModule module) => switch (module) {
    AppModule.dashboard => isId ? 'Ringkasan Eksekutif' : 'Executive Overview',
    AppModule.distribution =>
      isId ? 'Distribusi & Penjualan' : 'Distribution & Sales',
    AppModule.logistics => isId ? 'Logistik & Gudang' : 'Logistics & Supply',
    AppModule.finance => isId ? 'Keuangan & Akuntansi' : 'Finance & Ledger',
    AppModule.branding => isId ? 'Profil & Kemitraan' : 'Brand & Partnership',
    AppModule.settings => isId ? 'Preferensi Sistem' : 'System Preferences',
  };

  String moduleShort(AppModule module) => switch (module) {
    AppModule.dashboard => isId ? 'Beranda' : 'Overview',
    AppModule.distribution => isId ? 'Distribusi' : 'Sales',
    AppModule.logistics => isId ? 'Logistik' : 'Logistics',
    AppModule.finance => isId ? 'Keuangan' : 'Finance',
    AppModule.branding => isId ? 'Kemitraan' : 'Partners',
    AppModule.settings => isId ? 'Preferensi' : 'Settings',
  };

  IconData moduleIcon(AppModule module) => switch (module) {
    AppModule.dashboard => Icons.space_dashboard_rounded,
    AppModule.distribution => Icons.storefront_rounded,
    AppModule.logistics => Icons.local_shipping_rounded,
    AppModule.finance => Icons.account_balance_wallet_rounded,
    AppModule.branding => Icons.verified_rounded,
    AppModule.settings => Icons.tune_rounded,
  };

  String get quickCommandHint =>
      isId ? 'Pencarian Cepat (Ctrl+K)' : 'Quick Search (Ctrl+K)';
  String get onlineStatus => isId ? 'Terhubung' : 'Connected';
  String get offlineQueueStatus =>
      isId ? 'Offline (3 Antrean)' : 'Offline (3 Queued)';
  String get allDistricts => isId ? 'Semua Kecamatan' : 'All Districts';
  String get searchPlaceholder => isId
      ? 'Cari modul, wilayah Lhokseumawe, atau aksi...'
      : 'Search modules, Lhokseumawe districts, or actions...';

  String get loginLabel => isId ? 'Masuk' : 'Sign In';
  String get registerLabel => isId ? 'Daftar' : 'Register';
  String get logoutLabel => isId ? 'Keluar' : 'Sign Out';
  String get backToLanding =>
      isId ? 'Beranda Perusahaan' : 'Corporate Home';
  String get openWorkspace =>
      isId ? 'Buka Sistem Kerja' : 'Open Workspace';
  String get historyNav => isId ? 'Sejarah' : 'History';
  String get visionNav => isId ? 'Visi & Misi' : 'Vision & Mission';
  String get productsNav => isId ? 'Produk' : 'Products';
  String get faqNav => 'FAQ';
}
