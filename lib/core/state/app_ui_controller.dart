import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/l10n/app_strings.dart';
import '../../app/router/app_route_config.dart';
import '../services/supabase_service.dart';

/// Operational states for the top Dynamic Island navigation & activity capsule.
enum DynamicIslandMode {
  compactIdle,
  liveActivity,
  expandedCommand,
  feedbackToast,
}

/// Active authentication sub-screen when browsing unauthenticated.
enum AuthViewMode { none, login, register }

/// Signed-in user identity & role profile for RBAC display.
@immutable
class UserSession {
  const UserSession({
    required this.fullName,
    required this.email,
    required this.roleTitle,
    required this.district,
    this.businessName = '',
    this.isSupabaseLive = false,
  });

  final String fullName;
  final String email;
  final String roleTitle;
  final String district;
  final String businessName;
  final bool isSupabaseLive;
}

/// Manages global UI state: Landing/Auth flow, Supabase integration,
/// Fase 4 Logistics WMS/FEFO/POD operations, Dynamic Island morphing, and A11y.
class AppUiController extends ChangeNotifier {
  AppUiController({
    bool initialAuthenticated = false,
    this.ambientAnimationsEnabled = true,
    SupabaseService? supabaseService,
  })  : _isAuthenticated = initialAuthenticated,
        _supabaseService = supabaseService ?? SupabaseService(),
        _currentUser = initialAuthenticated
            ? const UserSession(
                fullName: 'Teuku Faisal',
                email: 'owner@rokokhs-aceh.id',
                roleTitle: 'Owner / Direktur',
                district: 'Banda Sakti',
                businessName: 'Kantor Cabang Utama Rokok HS',
              )
            : null {
    _recomputeDerivedMetrics();
  }

  final bool ambientAnimationsEnabled;
  final SupabaseService _supabaseService;

  static const List<ProductRecord> defaultProducts = [
    ProductRecord(
      sku: 'HS-FB-16',
      name: 'HS Filter Bold 16',
      category: 'SKM Full Flavor',
      wholesalePricePerPackIdr: 24000,
      exciseYear: 2026,
    ),
    ProductRecord(
      sku: 'HS-KK-12',
      name: 'HS Kretek Klasik 12',
      category: 'SKT Klasik',
      wholesalePricePerPackIdr: 18500,
      exciseYear: 2026,
    ),
    ProductRecord(
      sku: 'HS-ML-16',
      name: 'HS Mild Light 16',
      category: 'SKM Low Tar',
      wholesalePricePerPackIdr: 25500,
      exciseYear: 2026,
    ),
  ];

  static const List<WarehouseRecord> defaultWarehouses = [
    WarehouseRecord(
      code: 'WH-LSM-MAIN',
      name: 'Gudang Induk Lhokseumawe',
      warehouseType: 'main',
      district: 'Banda Sakti',
      totalPacks: 38400,
      statusLabel: 'Batch Cukai 2026-B1 • FEFO Aktif',
    ),
    WarehouseRecord(
      code: 'VAN-BL8821',
      name: 'Stok Berjalan Armada BL-8821-HS',
      warehouseType: 'van_stock',
      district: 'Muara Dua',
      totalPacks: 4800,
      statusLabel: 'Dalam pengiriman ke Muara Dua',
    ),
    WarehouseRecord(
      code: 'WH-LSM-RET',
      name: 'Gudang Karantina / Retur',
      warehouseType: 'quarantine',
      district: 'Banda Sakti',
      totalPacks: 320,
      statusLabel: 'Menunggu verifikasi nota kredit',
    ),
  ];

  static const List<InventoryBatchRecord> defaultBatches = [
    InventoryBatchRecord(
      id: 'batch-1',
      warehouseCode: 'WH-LSM-MAIN',
      productSku: 'HS-FB-16',
      batchCode: 'BKC-2026-B1-01',
      exciseStampYear: 2026,
      qtyPacks: 22400,
      receivedAt: '2026-12-01',
    ),
    InventoryBatchRecord(
      id: 'batch-2',
      warehouseCode: 'WH-LSM-MAIN',
      productSku: 'HS-KK-12',
      batchCode: 'BKC-2026-B1-02',
      exciseStampYear: 2026,
      qtyPacks: 16000,
      receivedAt: '2026-12-04',
    ),
    InventoryBatchRecord(
      id: 'batch-3',
      warehouseCode: 'VAN-BL8821',
      productSku: 'HS-FB-16',
      batchCode: 'BKC-2026-B1-01',
      exciseStampYear: 2026,
      qtyPacks: 4800,
      receivedAt: '2026-12-05',
    ),
  ];

  static const List<FleetExpenseRecord> defaultFleetExpenses = [
    FleetExpenseRecord(
      id: 'exp-1',
      fleetPlate: 'BL-8821-HS',
      category: 'BBM',
      district: 'Muara Dua',
      amountIdr: 350000,
      notes: 'Pengisian Solar rute Banda Sakti - Cunda - Muara Dua',
      recordedAt: '2026-12-12T08:30:00Z',
    ),
    FleetExpenseRecord(
      id: 'exp-2',
      fleetPlate: 'BL-8821-HS',
      category: 'Uang Jalan',
      district: 'Muara Dua',
      amountIdr: 150000,
      notes: 'Uang jalan harian driver & helper armada',
      recordedAt: '2026-12-12T08:00:00Z',
    ),
    FleetExpenseRecord(
      id: 'exp-3',
      fleetPlate: 'BL-8822-HS',
      category: 'Servis Armada',
      district: 'Banda Sakti',
      amountIdr: 480000,
      notes: 'Ganti oli dan pengecekan rem berkala',
      recordedAt: '2026-12-11T14:20:00Z',
    ),
  ];

  static const List<DeliveryOrderRecord> defaultSampleShipments = [
    DeliveryOrderRecord(
      code: 'DO-LSM-2601',
      outletName: 'UD Sejahtera Mandiri',
      district: 'Banda Sakti',
      qtyPacks: 1600,
      amountIdr: 38400000,
      statusCode: 'delivered_posted',
      statusLabel: 'Terkirim & Terjurnal',
      productSku: 'HS-FB-16',
      fleetPlate: 'BL-8821-HS',
      batchCode: 'BKC-2026-B1-01',
      podReceiverName: 'H. Sulaiman',
      podGpsCoords: '5.1801, 97.1507',
      podVerifiedAt: '2026-12-12T09:15:00Z',
    ),
    DeliveryOrderRecord(
      code: 'DO-LSM-2602',
      outletName: 'Toko Grosir Makmur',
      district: 'Muara Dua',
      qtyPacks: 2400,
      amountIdr: 57600000,
      statusCode: 'in_transit',
      statusLabel: 'Dalam Armada (68%)',
      productSku: 'HS-FB-16',
      fleetPlate: 'BL-8821-HS',
      batchCode: 'BKC-2026-B1-01',
    ),
    DeliveryOrderRecord(
      code: 'DO-LSM-2603',
      outletName: 'Agen Pase Jaya',
      district: 'Muara Satu',
      qtyPacks: 800,
      amountIdr: 19200000,
      statusCode: 'awaiting_settlement',
      statusLabel: 'Menunggu Setoran BSI',
      productSku: 'HS-FB-16',
      fleetPlate: 'BL-8822-HS',
      batchCode: 'BKC-2026-B1-01',
    ),
    DeliveryOrderRecord(
      code: 'DO-LSM-2604',
      outletName: 'Kios Simpang Blang',
      district: 'Blang Mangat',
      qtyPacks: 400,
      amountIdr: 9600000,
      statusCode: 'credit_review',
      statusLabel: 'Perlu Review Kredit',
      productSku: 'HS-FB-16',
      fleetPlate: 'BL-8822-HS',
      batchCode: 'BKC-2026-B1-02',
    ),
  ];

  static const List<OutletRecord> defaultOutlets = [
    OutletRecord(
      code: 'OUT-BS-01',
      name: 'UD Sejahtera Mandiri',
      tier: 'Agen Resmi',
      district: 'Banda Sakti',
      phone: '081265110001',
      creditLimitIdr: 75000000,
      receivableBalanceIdr: 0,
      agingBucket: '0-7 Hari',
    ),
    OutletRecord(
      code: 'OUT-MD-02',
      name: 'Toko Grosir Makmur',
      tier: 'Grosir',
      district: 'Muara Dua',
      phone: '081265110002',
      creditLimitIdr: 80000000,
      receivableBalanceIdr: 57600000,
      agingBucket: '8-14 Hari',
    ),
    OutletRecord(
      code: 'OUT-MS-03',
      name: 'Agen Pase Jaya',
      tier: 'Agen Resmi',
      district: 'Muara Satu',
      phone: '081265110003',
      creditLimitIdr: 60000000,
      receivableBalanceIdr: 19200000,
      agingBucket: '0-7 Hari',
    ),
    OutletRecord(
      code: 'OUT-BM-04',
      name: 'Kios Simpang Blang',
      tier: 'Toko Ritel',
      district: 'Blang Mangat',
      phone: '081265110004',
      creditLimitIdr: 15000000,
      receivableBalanceIdr: 12600000,
      agingBucket: '15-30 Hari',
    ),
  ];

  static const List<SalesOrderRecord> defaultSalesOrders = [
    SalesOrderRecord(
      code: 'SO-LSM-2601',
      outletCode: 'OUT-BS-01',
      outletName: 'UD Sejahtera Mandiri',
      district: 'Banda Sakti',
      productSku: 'HS-FB-16',
      qtyPacks: 1600,
      bonusPacks: 20,
      totalAmountIdr: 38400000,
      paymentMethod: 'Transfer BSI',
      approvalStatus: 'fulfilled',
    ),
    SalesOrderRecord(
      code: 'SO-LSM-2602',
      outletCode: 'OUT-MD-02',
      outletName: 'Toko Grosir Makmur',
      district: 'Muara Dua',
      productSku: 'HS-FB-16',
      qtyPacks: 2400,
      bonusPacks: 30,
      totalAmountIdr: 57600000,
      paymentMethod: 'Kredit Tempo',
      approvalStatus: 'approved',
    ),
    SalesOrderRecord(
      code: 'SO-LSM-2603',
      outletCode: 'OUT-MS-03',
      outletName: 'Agen Pase Jaya',
      district: 'Muara Satu',
      productSku: 'HS-FB-16',
      qtyPacks: 800,
      bonusPacks: 10,
      totalAmountIdr: 19200000,
      paymentMethod: 'Transfer BSI',
      approvalStatus: 'approved',
    ),
  ];

  static const List<LedgerAccountRecord> defaultLedgerAccounts = [
    LedgerAccountRecord(
      accountCode: '1101',
      accountName: 'Kas Operasional Lhokseumawe',
      accountType: 'asset',
      institutionHint: 'Kas Tunai',
      currentBalanceIdr: 28500000,
    ),
    LedgerAccountRecord(
      accountCode: '1102',
      accountName: 'Bank Syariah Indonesia (BSI)',
      accountType: 'asset',
      institutionHint: 'BSI Cabang Lhokseumawe',
      currentBalanceIdr: 182450000,
    ),
    LedgerAccountRecord(
      accountCode: '1103',
      accountName: 'Bank Aceh Syariah',
      accountType: 'asset',
      institutionHint: 'Bank Aceh Syariah',
      currentBalanceIdr: 66300000,
    ),
    LedgerAccountRecord(
      accountCode: '1201',
      accountName: 'Piutang Usaha Mitra',
      accountType: 'asset',
      institutionHint: 'Piutang Dagang',
      currentBalanceIdr: 89400000,
    ),
    LedgerAccountRecord(
      accountCode: '1301',
      accountName: 'Persediaan Rokok HS (Cukai)',
      accountType: 'asset',
      institutionHint: 'Gudang Lhokseumawe',
      currentBalanceIdr: 921600000,
    ),
    LedgerAccountRecord(
      accountCode: '2101',
      accountName: 'Utang Dagang Pabrik',
      accountType: 'liability',
      institutionHint: 'Pabrik Pusat',
      currentBalanceIdr: 410000000,
    ),
    LedgerAccountRecord(
      accountCode: '4101',
      accountName: 'Pendapatan Distribusi HS',
      accountType: 'revenue',
      institutionHint: 'Penjualan Bruto',
      currentBalanceIdr: 524800000,
    ),
    LedgerAccountRecord(
      accountCode: '5101',
      accountName: 'Harga Pokok Penjualan (HPP)',
      accountType: 'expense',
      institutionHint: 'COGS Cukai & Produk',
      currentBalanceIdr: 410400000,
    ),
  ];

  static const List<JournalEntryRecord> defaultJournalEntries = [
    JournalEntryRecord(
      referenceNo: 'JRN-2026-0001',
      entryDate: '2026-12-12',
      description:
          'Penjualan & Serah Terima DO-LSM-2601 UD Sejahtera Mandiri (Pelunasan BSI)',
      sourceModule: 'finance',
      lines: [
        JournalLineRecord(
          accountCode: '1102',
          accountName: 'Bank Syariah Indonesia (BSI)',
          debitIdr: 38400000,
          creditIdr: 0,
        ),
        JournalLineRecord(
          accountCode: '4101',
          accountName: 'Pendapatan Distribusi HS',
          debitIdr: 0,
          creditIdr: 38400000,
        ),
      ],
    ),
    JournalEntryRecord(
      referenceNo: 'JRN-2026-0002',
      entryDate: '2026-12-12',
      description:
          'Pengiriman Kredit DO-LSM-2602 Toko Grosir Makmur (Muara Dua)',
      sourceModule: 'distribution',
      lines: [
        JournalLineRecord(
          accountCode: '1201',
          accountName: 'Piutang Usaha Mitra',
          debitIdr: 57600000,
          creditIdr: 0,
        ),
        JournalLineRecord(
          accountCode: '4101',
          accountName: 'Pendapatan Distribusi HS',
          debitIdr: 0,
          creditIdr: 57600000,
        ),
      ],
    ),
  ];

  AppModule _activeModule = AppModule.dashboard;
  AppLanguage _language = AppLanguage.id;
  PackagingUnit _preferredUnit = PackagingUnit.slop;
  String _selectedDistrict = 'Semua Kecamatan';

  bool _isAuthenticated;
  bool _viewingPublicLanding = false;
  AuthViewMode _authViewMode = AuthViewMode.none;
  HsPublicSection _publicSection = HsPublicSection.hero;
  int _scrollSectionNonce = 0;
  String? _pendingRedirectPath;
  String? _unknownRoutePath;
  UserSession? _currentUser;
  String? _accessToken;
  bool _isAuthBusy = false;
  String? _authError;

  List<ProductRecord> _products = List.of(defaultProducts);
  List<WarehouseRecord> _warehouses = List.of(defaultWarehouses);
  List<InventoryBatchRecord> _batches = List.of(defaultBatches);
  List<DeliveryOrderRecord> _shipments = List.of(defaultSampleShipments);
  List<FleetExpenseRecord> _fleetExpenses = List.of(defaultFleetExpenses);
  List<OutletRecord> _outlets = List.of(defaultOutlets);
  List<SalesOrderRecord> _salesOrders = List.of(defaultSalesOrders);
  List<SalesReturnRecord> _salesReturns = const [];
  List<LedgerAccountRecord> _ledgerAccounts = List.of(defaultLedgerAccounts);
  List<JournalEntryRecord> _journalEntries = List.of(defaultJournalEntries);
  bool _supabaseDataSynced = false;
  bool _isLogisticsBusy = false;

  // Precomputed/memoized UI metrics (updated outside build())
  List<DeliveryOrderRecord> _filteredShipments = const [];
  int _totalFilteredPacks = 0;
  List<InventoryBatchRecord> _fefoSortedBatches = const [];
  double _totalFleetExpenseIdr = 0;
  List<OutletRecord> _outletsWithReceivable = const [];
  double _bsiBalanceIdr = 0;
  double _bankAcehBalanceIdr = 0;
  double _totalReceivableIdr = 0;
  double _revenueIdr = 0;
  double _cogsIdr = 0;
  double _grossMarginPct = 0;
  double _netOperatingIncomeIdr = 0;

  DynamicIslandMode _islandMode = DynamicIslandMode.liveActivity;
  String _liveActivityText =
      'Armada BL-8821-HS • Muara Dua (68% rute selesai)';
  String _feedbackText = '';
  bool _feedbackIsWarning = false;

  double _textScaleFactor = 1.0;
  bool _highContrastBorders = false;
  bool? _reducedMotionOverride;
  bool _offlineSimulation = false;
  bool _ageVerified = true;

  Timer? _feedbackTimer;

  static const List<String> lhoDistricts = <String>[
    'Semua Kecamatan',
    'Banda Sakti',
    'Muara Dua',
    'Muara Satu',
    'Blang Mangat',
  ];

  AppModule get activeModule => _activeModule;
  AppLanguage get language => _language;
  AppStrings get strings => AppStrings(_language);
  PackagingUnit get preferredUnit => _preferredUnit;
  String get selectedDistrict => _selectedDistrict;

  bool get isAuthenticated => _isAuthenticated;
  bool get viewingPublicLanding => _viewingPublicLanding;
  AuthViewMode get authViewMode => _authViewMode;
  HsPublicSection get publicSection => _publicSection;
  int get scrollSectionNonce => _scrollSectionNonce;
  String? get pendingRedirectPath => _pendingRedirectPath;
  String? get unknownRoutePath => _unknownRoutePath;
  UserSession? get currentUser => _currentUser;

  /// Canonical URL route corresponding to the current UI state.
  HsRoutePath get currentRoutePath {
    if (_unknownRoutePath != null) {
      return HsRoutePath.notFound(_unknownRoutePath!);
    }
    if (_authViewMode == AuthViewMode.login) {
      return HsRoutePath.login(redirectPath: _pendingRedirectPath);
    }
    if (_authViewMode == AuthViewMode.register) {
      return HsRoutePath.register(redirectPath: _pendingRedirectPath);
    }
    if (!_isAuthenticated || _viewingPublicLanding) {
      return HsRoutePath.landing(_publicSection);
    }
    return HsRoutePath.erp(_activeModule);
  }
  bool get isAuthBusy => _isAuthBusy;
  String? get authError => _authError;

  List<ProductRecord> get products => _products;
  List<WarehouseRecord> get warehouses => _warehouses;
  List<InventoryBatchRecord> get batches => _batches;
  List<DeliveryOrderRecord> get shipments => _shipments;
  List<FleetExpenseRecord> get fleetExpenses => _fleetExpenses;
  List<OutletRecord> get outlets => _outlets;
  List<SalesOrderRecord> get salesOrders => _salesOrders;
  List<SalesReturnRecord> get salesReturns => _salesReturns;
  List<LedgerAccountRecord> get ledgerAccounts => _ledgerAccounts;
  List<JournalEntryRecord> get journalEntries => _journalEntries;
  bool get supabaseDataSynced => _supabaseDataSynced;
  bool get isLogisticsBusy => _isLogisticsBusy;

  // Precomputed getters (O(1) inside build)
  List<DeliveryOrderRecord> get filteredShipments => _filteredShipments;
  int get totalFilteredPacks => _totalFilteredPacks;
  List<InventoryBatchRecord> get fefoSortedBatches => _fefoSortedBatches;
  double get totalFleetExpenseIdr => _totalFleetExpenseIdr;
  List<OutletRecord> get outletsWithReceivable => _outletsWithReceivable;
  double get bsiBalanceIdr => _bsiBalanceIdr;
  double get bankAcehBalanceIdr => _bankAcehBalanceIdr;
  double get totalReceivableIdr => _totalReceivableIdr;
  double get revenueIdr => _revenueIdr;
  double get cogsIdr => _cogsIdr;
  double get grossMarginPct => _grossMarginPct;
  double get netOperatingIncomeIdr => _netOperatingIncomeIdr;

  void _recomputeDerivedMetrics() {
    _filteredShipments = _selectedDistrict == 'Semua Kecamatan'
        ? List.unmodifiable(_shipments)
        : List.unmodifiable(
            _shipments.where((s) => s.district == _selectedDistrict),
          );
    _totalFilteredPacks = _filteredShipments.fold<int>(
      0,
      (sum, item) => sum + item.qtyPacks,
    );
    final sortedBatches = List<InventoryBatchRecord>.of(_batches)
      ..sort((a, b) => a.receivedAt.compareTo(b.receivedAt));
    _fefoSortedBatches = List.unmodifiable(sortedBatches);
    _totalFleetExpenseIdr = _fleetExpenses.fold<double>(
      0,
      (sum, e) => sum + e.amountIdr,
    );
    _outletsWithReceivable = List.unmodifiable(
      _outlets.where((o) => o.receivableBalanceIdr > 0),
    );

    double balanceOf(String code) {
      for (final a in _ledgerAccounts) {
        if (a.accountCode == code) return a.currentBalanceIdr;
      }
      return 0;
    }

    _bsiBalanceIdr = balanceOf('1102');
    _bankAcehBalanceIdr = balanceOf('1103');
    _totalReceivableIdr = balanceOf('1201');
    _revenueIdr = balanceOf('4101');
    _cogsIdr = balanceOf('5101');
    _grossMarginPct = _revenueIdr <= 0
        ? 0.0
        : ((_revenueIdr - _cogsIdr) / _revenueIdr * 100.0);
    _netOperatingIncomeIdr = _revenueIdr - _cogsIdr - _totalFleetExpenseIdr;
  }

  DynamicIslandMode get islandMode => _islandMode;
  String get liveActivityText => _liveActivityText;
  String get feedbackText => _feedbackText;
  bool get feedbackIsWarning => _feedbackIsWarning;

  double get textScaleFactor => _textScaleFactor;
  bool get highContrastBorders => _highContrastBorders;
  bool? get reducedMotionOverride => _reducedMotionOverride;
  bool get offlineSimulation => _offlineSimulation;
  bool get ageVerified => _ageVerified;

  bool effectiveReducedMotion(BuildContext context) {
    return _reducedMotionOverride ?? MediaQuery.disableAnimationsOf(context);
  }

  void openAuth(AuthViewMode mode, {String? redirectPath}) {
    _authViewMode = mode;
    _viewingPublicLanding = false;
    _unknownRoutePath = null;
    if (redirectPath != null) {
      _pendingRedirectPath = redirectPath;
    }
    _authError = null;
    notifyListeners();
  }

  void closeAuth() {
    _authViewMode = AuthViewMode.none;
    _unknownRoutePath = null;
    _authError = null;
    notifyListeners();
  }

  void openLandingSection(HsPublicSection section) {
    _publicSection = section;
    _scrollSectionNonce++;
    _viewingPublicLanding = true;
    _authViewMode = AuthViewMode.none;
    _unknownRoutePath = null;
    if (_islandMode == DynamicIslandMode.expandedCommand) {
      _islandMode = DynamicIslandMode.liveActivity;
    }
    notifyListeners();
  }

  void showPublicLanding([bool show = true]) {
    _viewingPublicLanding = show;
    _authViewMode = AuthViewMode.none;
    _unknownRoutePath = null;
    if (show) {
      _publicSection = HsPublicSection.hero;
      _scrollSectionNonce++;
    }
    if (_islandMode == DynamicIslandMode.expandedCommand) {
      _islandMode = DynamicIslandMode.liveActivity;
    }
    notifyListeners();
  }

  /// Synchronizes controller state from an incoming browser/deep-link [path].
  ///
  /// When [notify] is `false` (for example during initial router mounting in
  /// `setInitialRoutePath`), updates fields cleanly without triggering
  /// `notifyListeners()` mid-build.
  void applyRoutePath(HsRoutePath path, {bool notify = true}) {
    if (path.requiresAuth && !_isAuthenticated) {
      _pendingRedirectPath = path.toUri().path;
      _authViewMode = AuthViewMode.login;
      _viewingPublicLanding = false;
      _unknownRoutePath = null;
      _authError = null;
      if (notify) notifyListeners();
      return;
    }

    if (path.isAuthRoute && _isAuthenticated) {
      _activeModule = _consumeRedirectModule(fallback: _activeModule);
      _authViewMode = AuthViewMode.none;
      _viewingPublicLanding = false;
      _unknownRoutePath = null;
      _authError = null;
      if (notify) notifyListeners();
      return;
    }

    switch (path.kind) {
      case HsRouteKind.landing:
        _publicSection = path.landingSection;
        _scrollSectionNonce++;
        _viewingPublicLanding = _isAuthenticated;
        _authViewMode = AuthViewMode.none;
        _unknownRoutePath = null;
        break;
      case HsRouteKind.login:
        _authViewMode = AuthViewMode.login;
        _pendingRedirectPath = path.redirectPath;
        _viewingPublicLanding = false;
        _unknownRoutePath = null;
        _authError = null;
        break;
      case HsRouteKind.register:
        _authViewMode = AuthViewMode.register;
        _pendingRedirectPath = path.redirectPath;
        _viewingPublicLanding = false;
        _unknownRoutePath = null;
        _authError = null;
        break;
      case HsRouteKind.erpModule:
        _activeModule = path.module ?? AppModule.dashboard;
        _viewingPublicLanding = false;
        _authViewMode = AuthViewMode.none;
        _unknownRoutePath = null;
        break;
      case HsRouteKind.notFound:
        _unknownRoutePath = path.unknownPath ?? '/404';
        _authViewMode = AuthViewMode.none;
        _viewingPublicLanding = false;
        break;
    }
    if (_islandMode == DynamicIslandMode.expandedCommand) {
      _islandMode = DynamicIslandMode.liveActivity;
    }
    if (notify) notifyListeners();
  }

  AppModule _consumeRedirectModule({AppModule fallback = AppModule.dashboard}) {
    final target = _pendingRedirectPath;
    _pendingRedirectPath = null;
    if (target != null && target.isNotEmpty) {
      final parsed = HsRoutePath.parse(Uri(path: target));
      if (parsed.requiresAuth && parsed.module != null) {
        return parsed.module!;
      }
    }
    return fallback;
  }

  Future<bool> loginWithSupabase({
    required String email,
    required String password,
  }) async {
    _isAuthBusy = true;
    _authError = null;
    notifyListeners();

    try {
      final session = await _supabaseService.signInWithPassword(
        email: email,
        password: password,
      );
      _accessToken = session.accessToken;
      _currentUser = UserSession(
        fullName: session.fullName,
        email: session.email,
        roleTitle: session.roleTitle,
        district: session.district,
        businessName: session.businessName,
        isSupabaseLive: true,
      );
      _isAuthenticated = true;
      _viewingPublicLanding = false;
      _authViewMode = AuthViewMode.none;
      _unknownRoutePath = null;
      _activeModule = _consumeRedirectModule();
      _isAuthBusy = false;

      await refreshOperationalData();

      triggerFeedback(
        _language == AppLanguage.id
            ? 'Terhubung ke Supabase • Selamat datang, ${session.fullName}'
            : 'Supabase Connected • Welcome, ${session.fullName}',
      );
      notifyListeners();
      return true;
    } catch (e) {
      _isAuthBusy = false;
      _authError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> registerWithSupabase({
    required String fullName,
    required String businessName,
    required String district,
    required String email,
    required String password,
    required String roleTitle,
    String? phone,
  }) async {
    _isAuthBusy = true;
    _authError = null;
    notifyListeners();

    final roleCode = switch (roleTitle) {
      'Agen Resmi' => 'mitra_agen',
      'Grosir / Toko Ritel' => 'mitra_agen',
      'Sales Kanvas' => 'sales_kanvas',
      'Admin Gudang / Keuangan' => 'admin_gudang',
      _ => 'mitra_agen',
    };

    try {
      final session = await _supabaseService.signUp(
        email: email,
        password: password,
        fullName: fullName,
        businessName: businessName,
        district: district,
        roleTitle: roleTitle,
        roleCode: roleCode,
        phone: phone,
      );

      if (session.requiresEmailConfirmation) {
        _isAuthBusy = false;
        _authViewMode = AuthViewMode.login;
        _authError = _language == AppLanguage.id
            ? 'Registrasi berhasil di Supabase! Silakan cek email verifikasi atau aktifkan auto-confirm di Supabase Auth sebelum masuk.'
            : 'Registered in Supabase! Please check email confirmation before signing in.';
        notifyListeners();
        return false;
      }

      _accessToken = session.accessToken;
      _currentUser = UserSession(
        fullName: session.fullName,
        email: session.email,
        roleTitle: session.roleTitle,
        district: session.district,
        businessName: session.businessName,
        isSupabaseLive: true,
      );
      _isAuthenticated = true;
      _viewingPublicLanding = false;
      _authViewMode = AuthViewMode.none;
      _unknownRoutePath = null;
      _activeModule = _consumeRedirectModule();
      _isAuthBusy = false;

      await refreshOperationalData();

      triggerFeedback(
        _language == AppLanguage.id
            ? 'Akun $businessName terdaftar di Supabase ($district)'
            : 'Account $businessName registered in Supabase ($district)',
      );
      notifyListeners();
      return true;
    } catch (e) {
      _isAuthBusy = false;
      _authError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshOperationalData() async {
    final token = _accessToken;
    if (token == null || token.isEmpty) return;
    _isLogisticsBusy = true;
    notifyListeners();
    try {
      final snap = await _supabaseService.fetchLogisticsSnapshot(
        accessToken: token,
      );
      if (snap.products.isNotEmpty) _products = snap.products;
      if (snap.warehouses.isNotEmpty) _warehouses = snap.warehouses;
      if (snap.batches.isNotEmpty) _batches = snap.batches;
      if (snap.deliveryOrders.isNotEmpty) _shipments = snap.deliveryOrders;
      if (snap.fleetExpenses.isNotEmpty) _fleetExpenses = snap.fleetExpenses;

      final dfSnap =
          await _supabaseService.fetchDistributionAndFinanceSnapshot(
        accessToken: token,
      );
      if (dfSnap.outlets.isNotEmpty) _outlets = dfSnap.outlets;
      if (dfSnap.salesOrders.isNotEmpty) _salesOrders = dfSnap.salesOrders;
      if (dfSnap.salesReturns.isNotEmpty) _salesReturns = dfSnap.salesReturns;
      if (dfSnap.ledgerAccounts.isNotEmpty) {
        _ledgerAccounts = dfSnap.ledgerAccounts;
      }
      if (dfSnap.journalEntries.isNotEmpty) {
        _journalEntries = dfSnap.journalEntries;
      }
      _supabaseDataSynced = true;
    } catch (_) {
      // Fallback gracefully to partial delivery_orders fetch if Fase 4 migration isn't run yet.
      try {
        final rows = await _supabaseService.fetchDeliveryOrders(
          accessToken: token,
        );
        if (rows.isNotEmpty) {
          _shipments = rows;
          _supabaseDataSynced = true;
        }
      } catch (_) {
        _supabaseDataSynced = false;
      }
    } finally {
      _isLogisticsBusy = false;
      _recomputeDerivedMetrics();
      notifyListeners();
    }
  }

  /// Fase 4 WMS: Receive new factory stock with excise batch tracking.
  Future<void> receiveExciseBatch({
    required String warehouseCode,
    required String productSku,
    required String batchCode,
    required int exciseStampYear,
    required int qtyPacks,
  }) async {
    _isLogisticsBusy = true;
    notifyListeners();

    final targetIndex = _warehouses.indexWhere((w) => w.code == warehouseCode);
    final currentPacks =
        targetIndex >= 0 ? _warehouses[targetIndex].totalPacks : 0;
    final updatedTotal = currentPacks + qtyPacks;

    InventoryBatchRecord created = InventoryBatchRecord(
      id: 'local-${DateTime.now().millisecondsSinceEpoch}',
      warehouseCode: warehouseCode,
      productSku: productSku,
      batchCode: batchCode,
      exciseStampYear: exciseStampYear,
      qtyPacks: qtyPacks,
      receivedAt: DateTime.now().toIso8601String().split('T').first,
    );

    final token = _accessToken;
    if (token != null && token.isNotEmpty && !_offlineSimulation) {
      try {
        created = await _supabaseService.createExciseBatch(
          accessToken: token,
          warehouseCode: warehouseCode,
          productSku: productSku,
          batchCode: batchCode,
          exciseStampYear: exciseStampYear,
          qtyPacks: qtyPacks,
          newWarehouseTotalPacks: updatedTotal,
        );
      } catch (_) {
        // Keep local optimistic update if offline/unmigrated
      }
    }

    _batches = [..._batches, created];
    if (targetIndex >= 0) {
      _warehouses[targetIndex] = _warehouses[targetIndex].copyWith(
        totalPacks: updatedTotal,
        statusLabel: 'Batch $batchCode aktif ($exciseStampYear)',
      );
    }

    _isLogisticsBusy = false;
    _liveActivityText = _language == AppLanguage.id
        ? 'Batch $batchCode (+$qtyPacks bks) masuk ke $warehouseCode'
        : 'Batch $batchCode (+$qtyPacks packs) received at $warehouseCode';
    triggerFeedback(
      _language == AppLanguage.id
          ? 'Stok pita cukai $batchCode berhasil dicatat'
          : 'Excise batch $batchCode recorded',
    );
    _recomputeDerivedMetrics();
    notifyListeners();
  }

  /// Fase 4 WMS: Transfer stock from Main Warehouse to Fleet Van using FEFO.
  Future<bool> transferBatchToVan({
    required String productSku,
    required int qtyPacks,
  }) async {
    final candidates = fefoSortedBatches
        .where(
          (b) =>
              b.warehouseCode == 'WH-LSM-MAIN' &&
              b.productSku == productSku &&
              b.qtyPacks >= qtyPacks,
        )
        .toList();

    if (candidates.isEmpty) {
      triggerFeedback(
        _language == AppLanguage.id
            ? 'Stok batch FEFO $productSku di Gudang Induk tidak mencukupi'
            : 'Insufficient FEFO batch stock for $productSku in Main Warehouse',
        isWarning: true,
      );
      return false;
    }

    final sourceBatch = candidates.first;
    final newSourceBatchQty = sourceBatch.qtyPacks - qtyPacks;

    final mainIdx = _warehouses.indexWhere((w) => w.code == 'WH-LSM-MAIN');
    final vanIdx = _warehouses.indexWhere((w) => w.code == 'VAN-BL8821');
    final newMainTotal =
        (mainIdx >= 0 ? _warehouses[mainIdx].totalPacks : qtyPacks) - qtyPacks;
    final newVanTotal =
        (vanIdx >= 0 ? _warehouses[vanIdx].totalPacks : 0) + qtyPacks;

    final token = _accessToken;
    if (token != null && token.isNotEmpty && !_offlineSimulation) {
      try {
        await _supabaseService.updateBatchQty(
          accessToken: token,
          batchId: sourceBatch.id,
          qtyPacks: newSourceBatchQty,
        );
        await _supabaseService.updateWarehouseTotalPacks(
          accessToken: token,
          warehouseCode: 'WH-LSM-MAIN',
          totalPacks: newMainTotal,
        );
        await _supabaseService.updateWarehouseTotalPacks(
          accessToken: token,
          warehouseCode: 'VAN-BL8821',
          totalPacks: newVanTotal,
          statusLabel: 'Muatan FEFO ${sourceBatch.batchCode} siap antar',
        );
      } catch (_) {}
    }

    _batches = _batches.map((b) {
      if (b.id == sourceBatch.id) {
        return b.copyWith(qtyPacks: newSourceBatchQty);
      }
      return b;
    }).toList();

    _batches.add(
      InventoryBatchRecord(
        id: 'van-${DateTime.now().millisecondsSinceEpoch}',
        warehouseCode: 'VAN-BL8821',
        productSku: productSku,
        batchCode: sourceBatch.batchCode,
        exciseStampYear: sourceBatch.exciseStampYear,
        qtyPacks: qtyPacks,
        receivedAt: sourceBatch.receivedAt,
      ),
    );

    if (mainIdx >= 0) {
      _warehouses[mainIdx] =
          _warehouses[mainIdx].copyWith(totalPacks: newMainTotal);
    }
    if (vanIdx >= 0) {
      _warehouses[vanIdx] = _warehouses[vanIdx].copyWith(
        totalPacks: newVanTotal,
        statusLabel: 'Muatan FEFO ${sourceBatch.batchCode} siap antar',
      );
    }

    _liveActivityText = _language == AppLanguage.id
        ? 'Mutasi FEFO $qtyPacks bks (${sourceBatch.batchCode}) ke Armada BL-8821-HS'
        : 'FEFO transfer $qtyPacks packs (${sourceBatch.batchCode}) to Fleet';
    triggerFeedback(
      _language == AppLanguage.id
          ? 'Mutasi FEFO ke Armada BL-8821-HS berhasil'
          : 'FEFO transfer to Fleet BL-8821-HS succeeded',
    );
    _recomputeDerivedMetrics();
    notifyListeners();
    return true;
  }

  /// Fase 4 WMS: Issue a new Delivery Order (Surat Jalan).
  Future<void> issueDeliveryOrder({
    required String outletName,
    required String district,
    required String productSku,
    required int qtyPacks,
    required String fleetPlate,
  }) async {
    final product = _products.firstWhere(
      (p) => p.sku == productSku,
      orElse: () => defaultProducts.first,
    );
    final fefoBatch = fefoSortedBatches.firstWhere(
      (b) => b.productSku == productSku && b.qtyPacks > 0,
      orElse: () => defaultBatches.first,
    );

    final nextNum = 2605 + _shipments.length;
    final newOrder = DeliveryOrderRecord(
      code: 'DO-LSM-$nextNum',
      outletName: outletName.trim(),
      district: district,
      qtyPacks: qtyPacks,
      amountIdr: qtyPacks * product.wholesalePricePerPackIdr,
      statusCode: 'in_transit',
      statusLabel: 'Dalam Armada ($fleetPlate)',
      productSku: productSku,
      fleetPlate: fleetPlate,
      batchCode: fefoBatch.batchCode,
    );

    DeliveryOrderRecord persisted = newOrder;
    final token = _accessToken;
    if (token != null && token.isNotEmpty && !_offlineSimulation) {
      try {
        persisted = await _supabaseService.createDeliveryOrder(
          accessToken: token,
          order: newOrder,
        );
      } catch (_) {}
    }

    _shipments = [persisted, ..._shipments];
    _liveActivityText = _language == AppLanguage.id
        ? 'Surat Jalan ${persisted.code} ($fleetPlate) menuju $district'
        : 'Delivery Order ${persisted.code} ($fleetPlate) en route to $district';
    triggerFeedback(
      _language == AppLanguage.id
          ? 'Surat Jalan ${persisted.code} diterbitkan'
          : 'Delivery Order ${persisted.code} issued',
    );
    _recomputeDerivedMetrics();
    notifyListeners();
  }

  /// Fase 4 WMS: Verify Proof of Delivery (POD) with receiver & GPS stamp.
  Future<void> verifyDeliveryPod({
    required String orderCode,
    required String receiverName,
    required String gpsCoords,
    String? notes,
  }) async {
    final token = _accessToken;
    String verifiedAt = DateTime.now().toUtc().toIso8601String();

    if (token != null && token.isNotEmpty && !_offlineSimulation) {
      try {
        final updated = await _supabaseService.verifyDeliveryPod(
          accessToken: token,
          orderCode: orderCode,
          receiverName: receiverName,
          gpsCoords: gpsCoords,
          notes: notes,
        );
        verifiedAt = updated.podVerifiedAt ?? verifiedAt;
      } catch (_) {}
    }

    DeliveryOrderRecord? deliveredOrder;
    _shipments = _shipments.map((s) {
      if (s.code == orderCode) {
        deliveredOrder = s.copyWith(
          statusCode: 'delivered_posted',
          statusLabel: 'Terkirim & Terjurnal',
          podReceiverName: receiverName.trim(),
          podGpsCoords: gpsCoords.trim(),
          podNotes: notes?.trim(),
          podVerifiedAt: verifiedAt,
        );
        return deliveredOrder!;
      }
      return s;
    }).toList();

    if (deliveredOrder != null && deliveredOrder!.amountIdr > 0) {
      await _postAutoJournal(
        description:
            'Pengiriman Terverifikasi POD ${deliveredOrder!.code} (${deliveredOrder!.outletName})',
        sourceModule: 'logistics',
        debitCode: '1201',
        creditCode: '4101',
        amountIdr: deliveredOrder!.amountIdr,
      );
    }

    _liveActivityText = _language == AppLanguage.id
        ? 'POD $orderCode terverifikasi • Diterima oleh $receiverName'
        : 'POD $orderCode verified • Received by $receiverName';
    triggerFeedback(
      _language == AppLanguage.id
          ? 'POD Digital $orderCode terverifikasi ($gpsCoords)'
          : 'Digital POD $orderCode verified ($gpsCoords)',
    );
    _recomputeDerivedMetrics();
    notifyListeners();
  }

  /// Fase 4 WMS: Record fleet operational expense (BBM, Uang Jalan, Servis).
  Future<void> recordFleetExpense({
    required String fleetPlate,
    required String category,
    required String district,
    required double amountIdr,
    required String notes,
  }) async {
    FleetExpenseRecord record = FleetExpenseRecord(
      id: 'exp-${DateTime.now().millisecondsSinceEpoch}',
      fleetPlate: fleetPlate,
      category: category,
      district: district,
      amountIdr: amountIdr,
      notes: notes.trim(),
      recordedAt: DateTime.now().toUtc().toIso8601String(),
    );

    final token = _accessToken;
    if (token != null && token.isNotEmpty && !_offlineSimulation) {
      try {
        record = await _supabaseService.createFleetExpense(
          accessToken: token,
          fleetPlate: fleetPlate,
          category: category,
          district: district,
          amountIdr: amountIdr,
          notes: notes,
        );
      } catch (_) {}
    }

    _fleetExpenses = [record, ..._fleetExpenses];
    triggerFeedback(
      _language == AppLanguage.id
          ? 'Biaya $category ($fleetPlate) dicatat: ${record.formattedIdr}'
          : '$category expense ($fleetPlate) recorded: ${record.formattedIdr}',
    );
    _recomputeDerivedMetrics();
    notifyListeners();
  }

  /// Fase 5 Distribution: Create Sales Order with automatic Credit Limit guard
  /// and auto-generated Delivery Order when approved.
  Future<bool> createSalesOrder({
    required String outletCode,
    required String productSku,
    required int qtyPacks,
    required String paymentMethod,
  }) async {
    final outletIdx = _outlets.indexWhere((o) => o.code == outletCode);
    if (outletIdx < 0) return false;
    final outlet = _outlets[outletIdx];

    final product = _products.firstWhere(
      (p) => p.sku == productSku,
      orElse: () => defaultProducts.first,
    );
    final totalAmount = qtyPacks * product.wholesalePricePerPackIdr;
    // Promo: 1 slop (10 packs) bonus for every 1000 packs ordered
    final bonusPacks = (qtyPacks ~/ 1000) * 10;

    final exceedsCredit = paymentMethod == 'Kredit Tempo' &&
        (outlet.receivableBalanceIdr + totalAmount > outlet.creditLimitIdr);
    final approvalStatus = exceedsCredit ? 'credit_hold' : 'approved';
    final soCode = 'SO-LSM-${2604 + _salesOrders.length}';

    final order = SalesOrderRecord(
      code: soCode,
      outletCode: outlet.code,
      outletName: outlet.name,
      district: outlet.district,
      productSku: productSku,
      qtyPacks: qtyPacks,
      bonusPacks: bonusPacks,
      totalAmountIdr: totalAmount,
      paymentMethod: paymentMethod,
      approvalStatus: approvalStatus,
    );

    final token = _accessToken;
    if (token != null && token.isNotEmpty && !_offlineSimulation) {
      try {
        await _supabaseService.createSalesOrder(
          accessToken: token,
          order: order,
        );
      } catch (_) {}
    }

    _salesOrders = [order, ..._salesOrders];

    if (exceedsCredit) {
      triggerFeedback(
        _language == AppLanguage.id
            ? '$soCode ditahan: melebihi batas kredit ${outlet.name}'
            : '$soCode on hold: exceeds credit limit for ${outlet.name}',
        isWarning: true,
      );
      notifyListeners();
      return false;
    }

    if (paymentMethod == 'Kredit Tempo') {
      final updatedReceivable = outlet.receivableBalanceIdr + totalAmount;
      _outlets[outletIdx] = outlet.copyWith(
        receivableBalanceIdr: updatedReceivable,
      );
      if (token != null && token.isNotEmpty && !_offlineSimulation) {
        try {
          await _supabaseService.updateOutletReceivable(
            accessToken: token,
            outletCode: outlet.code,
            newReceivableIdr: updatedReceivable,
          );
        } catch (_) {}
      }
    }

    await issueDeliveryOrder(
      outletName: outlet.name,
      district: outlet.district,
      productSku: productSku,
      qtyPacks: qtyPacks,
      fleetPlate: 'BL-8821-HS',
    );
    return true;
  }

  /// Fase 5 Distribution & Finance: Record product return (bad stock / damaged
  /// excise), move to Quarantine warehouse, and post Credit Note Auto-Journal.
  Future<void> recordSalesReturn({
    required String outletCode,
    required String productSku,
    required int qtyPacks,
    required String reason,
  }) async {
    final outletIdx = _outlets.indexWhere((o) => o.code == outletCode);
    final outlet = outletIdx >= 0 ? _outlets[outletIdx] : defaultOutlets.first;
    final product = _products.firstWhere(
      (p) => p.sku == productSku,
      orElse: () => defaultProducts.first,
    );
    final creditNote = qtyPacks * product.wholesalePricePerPackIdr;
    final ret = SalesReturnRecord(
      returnCode: 'RET-LSM-${101 + _salesReturns.length}',
      outletName: outlet.name,
      district: outlet.district,
      productSku: productSku,
      qtyPacks: qtyPacks,
      creditNoteIdr: creditNote,
      reason: reason.trim(),
    );

    final token = _accessToken;
    if (token != null && token.isNotEmpty && !_offlineSimulation) {
      try {
        await _supabaseService.createSalesReturn(accessToken: token, ret: ret);
      } catch (_) {}
    }

    _salesReturns = [ret, ..._salesReturns];

    // Increment Quarantine Warehouse stock
    final qIdx = _warehouses.indexWhere((w) => w.code == 'WH-LSM-RET');
    if (qIdx >= 0) {
      final newTotal = _warehouses[qIdx].totalPacks + qtyPacks;
      _warehouses[qIdx] = _warehouses[qIdx].copyWith(
        totalPacks: newTotal,
        statusLabel: 'Retur ${ret.returnCode} ($qtyPacks bks)',
      );
    }

    if (outletIdx >= 0 && outlet.receivableBalanceIdr > 0) {
      final nextRec =
          (outlet.receivableBalanceIdr - creditNote).clamp(0.0, double.infinity);
      _outlets[outletIdx] = outlet.copyWith(receivableBalanceIdr: nextRec);
    }

    await _postAutoJournal(
      description: 'Nota Kredit Retur ${ret.returnCode} (${outlet.name})',
      sourceModule: 'distribution',
      debitCode: '4101',
      creditCode: '1201',
      amountIdr: creditNote,
    );

    triggerFeedback(
      _language == AppLanguage.id
          ? 'Retur ${ret.returnCode} & Nota Kredit ${ret.formattedIdr} tercatat'
          : 'Return ${ret.returnCode} & Credit Note ${ret.formattedIdr} posted',
    );
    _recomputeDerivedMetrics();
    notifyListeners();
  }

  /// Fase 5 Finance: Record AR payment via Kas / BSI / Bank Aceh Syariah and
  /// automatically post a balanced Double-Entry Journal.
  Future<void> recordArSettlement({
    required String outletCode,
    required String targetAccountCode,
    required double amountIdr,
  }) async {
    final outletIdx = _outlets.indexWhere((o) => o.code == outletCode);
    if (outletIdx < 0) return;
    final outlet = _outlets[outletIdx];
    final applied = amountIdr.clamp(0.0, outlet.receivableBalanceIdr);
    if (applied <= 0) return;

    final nextReceivable = outlet.receivableBalanceIdr - applied;
    _outlets[outletIdx] = outlet.copyWith(
      receivableBalanceIdr: nextReceivable,
    );

    final token = _accessToken;
    if (token != null && token.isNotEmpty && !_offlineSimulation) {
      try {
        await _supabaseService.updateOutletReceivable(
          accessToken: token,
          outletCode: outlet.code,
          newReceivableIdr: nextReceivable,
        );
      } catch (_) {}
    }

    await _postAutoJournal(
      description: 'Pelunasan Piutang ${outlet.name} via $targetAccountCode',
      sourceModule: 'finance',
      debitCode: targetAccountCode,
      creditCode: '1201',
      amountIdr: applied,
    );

    triggerFeedback(
      _language == AppLanguage.id
          ? 'Setoran ${formatRupiah(applied)} dari ${outlet.name} terjurnal'
          : 'Settlement ${formatRupiah(applied)} from ${outlet.name} posted',
    );
    _recomputeDerivedMetrics();
    notifyListeners();
  }

  /// Submits public partner registration inquiry to Supabase `partner_applications`.
  Future<void> submitPartnerInquiry({
    required String storeName,
    required String phone,
    required String district,
    String? picName,
  }) async {
    if (!_offlineSimulation) {
      try {
        await _supabaseService.submitPartnerApplication(
          storeName: storeName,
          phone: phone,
          district: district,
          picName: picName,
        );
      } catch (_) {}
    }
    triggerFeedback(
      _language == AppLanguage.id
          ? 'Pengajuan mitra $storeName ($district) terkirim'
          : 'Partner application for $storeName ($district) submitted',
    );
  }

  String exportFinancialSummaryCsv() {
    final buf = StringBuffer()
      ..writeln('Kode Akun,Nama Akun,Tipe,Institusi,Saldo (IDR)');
    for (final a in _ledgerAccounts) {
      buf.writeln(
        '${a.accountCode},"${a.accountName}",${a.accountType},"${a.institutionHint}",${a.currentBalanceIdr.round()}',
      );
    }
    return buf.toString();
  }

  Future<void> _postAutoJournal({
    required String description,
    required String sourceModule,
    required String debitCode,
    required String creditCode,
    required double amountIdr,
  }) async {
    String nameOf(String code) => _ledgerAccounts
        .firstWhere(
          (a) => a.accountCode == code,
          orElse: () => LedgerAccountRecord(
            accountCode: code,
            accountName: code,
            accountType: 'asset',
            institutionHint: '-',
            currentBalanceIdr: 0,
          ),
        )
        .accountName;

    final entry = JournalEntryRecord(
      referenceNo: 'JRN-2026-${(100 + _journalEntries.length).toString()}',
      entryDate: DateTime.now().toIso8601String().split('T').first,
      description: description,
      sourceModule: sourceModule,
      lines: [
        JournalLineRecord(
          accountCode: debitCode,
          accountName: nameOf(debitCode),
          debitIdr: amountIdr,
          creditIdr: 0,
        ),
        JournalLineRecord(
          accountCode: creditCode,
          accountName: nameOf(creditCode),
          debitIdr: 0,
          creditIdr: amountIdr,
        ),
      ],
    );

    // Update local balances & optionally persist to Supabase
    _ledgerAccounts = _ledgerAccounts.map((acc) {
      if (acc.accountCode == debitCode) {
        final delta =
            (acc.accountType == 'asset' || acc.accountType == 'expense')
                ? amountIdr
                : -amountIdr;
        return acc.copyWith(currentBalanceIdr: acc.currentBalanceIdr + delta);
      }
      if (acc.accountCode == creditCode) {
        final delta =
            (acc.accountType == 'asset' || acc.accountType == 'expense')
                ? -amountIdr
                : amountIdr;
        return acc.copyWith(currentBalanceIdr: acc.currentBalanceIdr + delta);
      }
      return acc;
    }).toList();

    _journalEntries = [entry, ..._journalEntries];
    _recomputeDerivedMetrics();

    final token = _accessToken;
    if (token != null && token.isNotEmpty && !_offlineSimulation) {
      try {
        await _supabaseService.postBalancedJournal(
          accessToken: token,
          entry: entry,
        );
      } catch (_) {}
    }
  }

  void login({
    required String emailOrPhone,
    required String roleTitle,
    String? displayName,
    String district = 'Banda Sakti',
  }) {
    final resolvedName = (displayName != null && displayName.trim().isNotEmpty)
        ? displayName.trim()
        : emailOrPhone.split('@').first;
    _currentUser = UserSession(
      fullName: resolvedName,
      email: emailOrPhone.trim(),
      roleTitle: roleTitle,
      district: district,
      businessName: 'Cabang Rokok HS Lhokseumawe',
      isSupabaseLive: false,
    );
    _isAuthenticated = true;
    _viewingPublicLanding = false;
    _authViewMode = AuthViewMode.none;
    _unknownRoutePath = null;
    _authError = null;
    _activeModule = _consumeRedirectModule();
    triggerFeedback(
      _language == AppLanguage.id
          ? 'Mode Preview Lokal: Selamat datang, $resolvedName'
          : 'Local Preview Mode: Welcome, $resolvedName',
    );
    notifyListeners();
  }

  void register({
    required String fullName,
    required String businessName,
    required String district,
    required String email,
    required String roleTitle,
  }) {
    _currentUser = UserSession(
      fullName: fullName.trim(),
      email: email.trim(),
      roleTitle: roleTitle,
      district: district,
      businessName: businessName.trim(),
      isSupabaseLive: false,
    );
    _isAuthenticated = true;
    _viewingPublicLanding = false;
    _authViewMode = AuthViewMode.none;
    _unknownRoutePath = null;
    _authError = null;
    _activeModule = _consumeRedirectModule();
    triggerFeedback(
      _language == AppLanguage.id
          ? 'Registrasi Lokal berhasil! Akun $businessName aktif di $district'
          : 'Local Registration complete! $businessName is active in $district',
    );
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    _viewingPublicLanding = false;
    _authViewMode = AuthViewMode.none;
    _publicSection = HsPublicSection.hero;
    _pendingRedirectPath = null;
    _unknownRoutePath = null;
    _currentUser = null;
    _accessToken = null;
    _authError = null;
    _supabaseDataSynced = false;
    _products = List.of(defaultProducts);
    _warehouses = List.of(defaultWarehouses);
    _batches = List.of(defaultBatches);
    _shipments = List.of(defaultSampleShipments);
    _fleetExpenses = List.of(defaultFleetExpenses);
    _outlets = List.of(defaultOutlets);
    _salesOrders = List.of(defaultSalesOrders);
    _salesReturns = const [];
    _ledgerAccounts = List.of(defaultLedgerAccounts);
    _journalEntries = List.of(defaultJournalEntries);
    _islandMode = DynamicIslandMode.liveActivity;
    _recomputeDerivedMetrics();
    notifyListeners();
  }

  void selectModule(AppModule module) {
    _activeModule = module;
    _viewingPublicLanding = false;
    _authViewMode = AuthViewMode.none;
    _unknownRoutePath = null;
    if (_islandMode == DynamicIslandMode.expandedCommand) {
      _islandMode = DynamicIslandMode.liveActivity;
    }
    notifyListeners();
  }

  void setDistrict(String district) {
    _selectedDistrict = district;
    _recomputeDerivedMetrics();
    triggerFeedback(
      _language == AppLanguage.id
          ? 'Filter wilayah aktif: $district'
          : 'Active district filter: $district',
    );
    notifyListeners();
  }

  void setLanguage(AppLanguage language) {
    _language = language;
    _liveActivityText = language == AppLanguage.id
        ? 'Armada BL-8821-HS • Muara Dua (68% rute selesai)'
        : 'Fleet BL-8821-HS • Muara Dua (68% route done)';
    notifyListeners();
  }

  void setPreferredUnit(PackagingUnit unit) {
    _preferredUnit = unit;
    triggerFeedback(
      _language == AppLanguage.id
          ? 'Konversi satuan diubah ke ${unit.label(_language)}'
          : 'Unit display switched to ${unit.label(_language)}',
    );
    notifyListeners();
  }

  void setTextScaleFactor(double scale) {
    _textScaleFactor = scale.clamp(1.0, 1.5);
    notifyListeners();
  }

  void setHighContrastBorders(bool enabled) {
    _highContrastBorders = enabled;
    notifyListeners();
  }

  void setReducedMotionOverride(bool? override) {
    _reducedMotionOverride = override;
    notifyListeners();
  }

  void setOfflineSimulation(bool offline) {
    _offlineSimulation = offline;
    if (offline) {
      _liveActivityText = _language == AppLanguage.id
          ? '3 draf SO & POD tersimpan aman di antrean lokal'
          : '3 SO & POD drafts safely queued locally';
      triggerFeedback(
        _language == AppLanguage.id
            ? 'Mode Offline aktif: data lapangan diantrekan lokal'
            : 'Offline Mode active: field data queued locally',
        isWarning: true,
      );
    } else {
      _liveActivityText = _language == AppLanguage.id
          ? 'Armada BL-8821-HS • Muara Dua (68% rute selesai)'
          : 'Fleet BL-8821-HS • Muara Dua (68% route done)';
      triggerFeedback(
        _language == AppLanguage.id
            ? 'Koneksi pulih: 3 antrean tersinkronisasi ke pusat'
            : 'Connection restored: 3 queued items synced',
      );
    }
    notifyListeners();
  }

  void setAgeVerified(bool verified) {
    _ageVerified = verified;
    notifyListeners();
  }

  void toggleCommandDrawer() {
    _feedbackTimer?.cancel();
    if (_islandMode == DynamicIslandMode.expandedCommand) {
      _islandMode = DynamicIslandMode.liveActivity;
    } else {
      _islandMode = DynamicIslandMode.expandedCommand;
    }
    notifyListeners();
  }

  void closeCommandDrawer() {
    if (_islandMode == DynamicIslandMode.expandedCommand) {
      _islandMode = DynamicIslandMode.liveActivity;
      notifyListeners();
    }
  }

  void setIslandCompactIdle() {
    _feedbackTimer?.cancel();
    _islandMode = DynamicIslandMode.compactIdle;
    notifyListeners();
  }

  void setIslandLiveActivity([String? message]) {
    _feedbackTimer?.cancel();
    if (message != null) {
      _liveActivityText = message;
    }
    _islandMode = DynamicIslandMode.liveActivity;
    notifyListeners();
  }

  void triggerFeedback(String message, {bool isWarning = false}) {
    _feedbackTimer?.cancel();
    _feedbackText = message;
    _feedbackIsWarning = isWarning;
    _islandMode = DynamicIslandMode.feedbackToast;
    notifyListeners();

    _feedbackTimer = Timer(const Duration(seconds: 3), () {
      if (_islandMode == DynamicIslandMode.feedbackToast) {
        _islandMode = DynamicIslandMode.liveActivity;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    super.dispose();
  }
}
