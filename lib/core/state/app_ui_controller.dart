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
/// Navigation, Dynamic Island morphing, and accessibility preferences.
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

  static const List<DeliveryOrderRecord> defaultSampleShipments = [
    DeliveryOrderRecord(
      code: 'DO-LSM-2601',
      outletName: 'UD Sejahtera Mandiri',
      district: 'Banda Sakti',
      qtyPacks: 1600,
      amountIdr: 38400000,
      statusCode: 'delivered_posted',
      statusLabel: 'Terkirim & Terjurnal',
    ),
    DeliveryOrderRecord(
      code: 'DO-LSM-2602',
      outletName: 'Toko Grosir Makmur',
      district: 'Muara Dua',
      qtyPacks: 2400,
      amountIdr: 57600000,
      statusCode: 'in_transit',
      statusLabel: 'Dalam Armada (68%)',
    ),
    DeliveryOrderRecord(
      code: 'DO-LSM-2603',
      outletName: 'Agen Pase Jaya',
      district: 'Muara Satu',
      qtyPacks: 800,
      amountIdr: 19200000,
      statusCode: 'awaiting_settlement',
      statusLabel: 'Menunggu Setoran BSI',
    ),
    DeliveryOrderRecord(
      code: 'DO-LSM-2604',
      outletName: 'Kios Simpang Blang',
      district: 'Blang Mangat',
      qtyPacks: 400,
      amountIdr: 9600000,
      statusCode: 'credit_review',
      statusLabel: 'Perlu Review Kredit',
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
  List<DeliveryOrderRecord> _shipments = defaultSampleShipments;
  bool _supabaseDataSynced = false;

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
  List<DeliveryOrderRecord> get shipments => _shipments;
  bool get supabaseDataSynced => _supabaseDataSynced;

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

      await refreshShipmentsFromSupabase();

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

      await refreshShipmentsFromSupabase();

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

  Future<void> refreshShipmentsFromSupabase() async {
    final token = _accessToken;
    if (token == null || token.isEmpty) return;
    try {
      final rows = await _supabaseService.fetchDeliveryOrders(
        accessToken: token,
      );
      if (rows.isNotEmpty) {
        _shipments = rows;
        _supabaseDataSynced = true;
      }
    } catch (_) {
      // Keep default operational preview rows if table has not been seeded yet.
      _supabaseDataSynced = false;
    }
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
    _shipments = defaultSampleShipments;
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
