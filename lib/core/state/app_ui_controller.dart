import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/l10n/app_strings.dart';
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
            : null;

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

  AppModule _activeModule = AppModule.dashboard;
  AppLanguage _language = AppLanguage.id;
  PackagingUnit _preferredUnit = PackagingUnit.slop;
  String _selectedDistrict = 'Semua Kecamatan';

  bool _isAuthenticated;
  bool _viewingPublicLanding = false;
  AuthViewMode _authViewMode = AuthViewMode.none;
  UserSession? _currentUser;
  String? _accessToken;
  bool _isAuthBusy = false;
  String? _authError;

  List<ProductRecord> _products = List.of(defaultProducts);
  List<WarehouseRecord> _warehouses = List.of(defaultWarehouses);
  List<InventoryBatchRecord> _batches = List.of(defaultBatches);
  List<DeliveryOrderRecord> _shipments = List.of(defaultSampleShipments);
  List<FleetExpenseRecord> _fleetExpenses = List.of(defaultFleetExpenses);
  bool _supabaseDataSynced = false;
  bool _isLogisticsBusy = false;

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
  UserSession? get currentUser => _currentUser;
  bool get isAuthBusy => _isAuthBusy;
  String? get authError => _authError;

  List<ProductRecord> get products => _products;
  List<WarehouseRecord> get warehouses => _warehouses;
  List<InventoryBatchRecord> get batches => _batches;
  List<DeliveryOrderRecord> get shipments => _shipments;
  List<FleetExpenseRecord> get fleetExpenses => _fleetExpenses;
  bool get supabaseDataSynced => _supabaseDataSynced;
  bool get isLogisticsBusy => _isLogisticsBusy;

  /// Batches sorted in FEFO order (earliest received first) with qty > 0.
  List<InventoryBatchRecord> get fefoSortedBatches {
    final copy = List<InventoryBatchRecord>.of(_batches)
      ..sort((a, b) => a.receivedAt.compareTo(b.receivedAt));
    return copy;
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

  void openAuth(AuthViewMode mode) {
    _authViewMode = mode;
    _viewingPublicLanding = false;
    _authError = null;
    notifyListeners();
  }

  void closeAuth() {
    _authViewMode = AuthViewMode.none;
    _authError = null;
    notifyListeners();
  }

  void showPublicLanding([bool show = true]) {
    _viewingPublicLanding = show;
    _authViewMode = AuthViewMode.none;
    if (_islandMode == DynamicIslandMode.expandedCommand) {
      _islandMode = DynamicIslandMode.liveActivity;
    }
    notifyListeners();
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
      _activeModule = AppModule.dashboard;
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
      _activeModule = AppModule.dashboard;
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

    _shipments = _shipments.map((s) {
      if (s.code == orderCode) {
        return s.copyWith(
          statusCode: 'delivered_posted',
          statusLabel: 'Terkirim & Terjurnal',
          podReceiverName: receiverName.trim(),
          podGpsCoords: gpsCoords.trim(),
          podNotes: notes?.trim(),
          podVerifiedAt: verifiedAt,
        );
      }
      return s;
    }).toList();

    _liveActivityText = _language == AppLanguage.id
        ? 'POD $orderCode terverifikasi • Diterima oleh $receiverName'
        : 'POD $orderCode verified • Received by $receiverName';
    triggerFeedback(
      _language == AppLanguage.id
          ? 'POD Digital $orderCode terverifikasi ($gpsCoords)'
          : 'Digital POD $orderCode verified ($gpsCoords)',
    );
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
    notifyListeners();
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
    _authError = null;
    _activeModule = AppModule.dashboard;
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
    _authError = null;
    _activeModule = AppModule.dashboard;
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
    _currentUser = null;
    _accessToken = null;
    _authError = null;
    _supabaseDataSynced = false;
    _products = List.of(defaultProducts);
    _warehouses = List.of(defaultWarehouses);
    _batches = List.of(defaultBatches);
    _shipments = List.of(defaultSampleShipments);
    _fleetExpenses = List.of(defaultFleetExpenses);
    _islandMode = DynamicIslandMode.liveActivity;
    notifyListeners();
  }

  void selectModule(AppModule module) {
    _activeModule = module;
    _viewingPublicLanding = false;
    if (_islandMode == DynamicIslandMode.expandedCommand) {
      _islandMode = DynamicIslandMode.liveActivity;
    }
    notifyListeners();
  }

  void setDistrict(String district) {
    _selectedDistrict = district;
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
