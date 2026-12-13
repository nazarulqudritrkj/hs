import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/supabase_config.dart';

/// Shared IDR currency formatter (ISO 4217).
String formatRupiah(double amount) {
  final intVal = amount.round().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < intVal.length; i++) {
    final revIndex = intVal.length - i;
    buffer.write(intVal[i]);
    if (revIndex > 1 && revIndex % 3 == 1) {
      buffer.write('.');
    }
  }
  return 'Rp $buffer';
}

class SupabaseException implements Exception {
  const SupabaseException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class SupabaseAuthSession {
  const SupabaseAuthSession({
    required this.userId,
    required this.email,
    required this.accessToken,
    required this.fullName,
    required this.roleTitle,
    required this.district,
    required this.businessName,
    this.requiresEmailConfirmation = false,
  });

  final String userId;
  final String email;
  final String accessToken;
  final String fullName;
  final String roleTitle;
  final String district;
  final String businessName;
  final bool requiresEmailConfirmation;
}

class ProductRecord {
  const ProductRecord({
    required this.sku,
    required this.name,
    required this.category,
    required this.wholesalePricePerPackIdr,
    required this.exciseYear,
  });

  factory ProductRecord.fromJson(Map<String, dynamic> json) {
    return ProductRecord(
      sku: (json['sku'] as String?) ?? '-',
      name: (json['name'] as String?) ?? '-',
      category: (json['category'] as String?) ?? '-',
      wholesalePricePerPackIdr:
          (json['wholesale_price_per_pack_idr'] as num?)?.toDouble() ?? 24000,
      exciseYear: (json['excise_year'] as num?)?.toInt() ?? 2026,
    );
  }

  final String sku;
  final String name;
  final String category;
  final double wholesalePricePerPackIdr;
  final int exciseYear;
}

class WarehouseRecord {
  const WarehouseRecord({
    required this.code,
    required this.name,
    required this.warehouseType,
    required this.district,
    required this.totalPacks,
    required this.statusLabel,
  });

  factory WarehouseRecord.fromJson(Map<String, dynamic> json) {
    return WarehouseRecord(
      code: (json['code'] as String?) ?? '-',
      name: (json['name'] as String?) ?? '-',
      warehouseType: (json['warehouse_type'] as String?) ?? 'main',
      district: (json['district'] as String?) ?? 'Banda Sakti',
      totalPacks: (json['total_packs'] as num?)?.toInt() ?? 0,
      statusLabel: (json['status_label'] as String?) ?? 'Aktif',
    );
  }

  final String code;
  final String name;
  final String warehouseType;
  final String district;
  final int totalPacks;
  final String statusLabel;

  WarehouseRecord copyWith({
    int? totalPacks,
    String? statusLabel,
  }) {
    return WarehouseRecord(
      code: code,
      name: name,
      warehouseType: warehouseType,
      district: district,
      totalPacks: totalPacks ?? this.totalPacks,
      statusLabel: statusLabel ?? this.statusLabel,
    );
  }
}

class InventoryBatchRecord {
  const InventoryBatchRecord({
    required this.id,
    required this.warehouseCode,
    required this.productSku,
    required this.batchCode,
    required this.exciseStampYear,
    required this.qtyPacks,
    required this.receivedAt,
  });

  factory InventoryBatchRecord.fromJson(Map<String, dynamic> json) {
    return InventoryBatchRecord(
      id: (json['id']?.toString()) ?? '',
      warehouseCode: (json['warehouse_code'] as String?) ?? 'WH-LSM-MAIN',
      productSku: (json['product_sku'] as String?) ?? 'HS-FB-16',
      batchCode: (json['batch_code'] as String?) ?? '-',
      exciseStampYear: (json['excise_stamp_year'] as num?)?.toInt() ?? 2026,
      qtyPacks: (json['qty_packs'] as num?)?.toInt() ?? 0,
      receivedAt: (json['received_at'] as String?) ?? '2026-12-01',
    );
  }

  final String id;
  final String warehouseCode;
  final String productSku;
  final String batchCode;
  final int exciseStampYear;
  final int qtyPacks;
  final String receivedAt;

  InventoryBatchRecord copyWith({
    String? warehouseCode,
    int? qtyPacks,
  }) {
    return InventoryBatchRecord(
      id: id,
      warehouseCode: warehouseCode ?? this.warehouseCode,
      productSku: productSku,
      batchCode: batchCode,
      exciseStampYear: exciseStampYear,
      qtyPacks: qtyPacks ?? this.qtyPacks,
      receivedAt: receivedAt,
    );
  }
}

class FleetExpenseRecord {
  const FleetExpenseRecord({
    required this.id,
    required this.fleetPlate,
    required this.category,
    required this.district,
    required this.amountIdr,
    required this.notes,
    required this.recordedAt,
  });

  factory FleetExpenseRecord.fromJson(Map<String, dynamic> json) {
    return FleetExpenseRecord(
      id: (json['id']?.toString()) ?? '',
      fleetPlate: (json['fleet_plate'] as String?) ?? 'BL-8821-HS',
      category: (json['category'] as String?) ?? 'BBM',
      district: (json['district'] as String?) ?? 'Muara Dua',
      amountIdr: (json['amount_idr'] as num?)?.toDouble() ?? 0,
      notes: (json['notes'] as String?) ?? '-',
      recordedAt: (json['recorded_at'] as String?) ?? '',
    );
  }

  final String id;
  final String fleetPlate;
  final String category;
  final String district;
  final double amountIdr;
  final String notes;
  final String recordedAt;

  String get formattedIdr => formatRupiah(amountIdr);
}

class DeliveryOrderRecord {
  const DeliveryOrderRecord({
    required this.code,
    required this.outletName,
    required this.district,
    required this.qtyPacks,
    required this.amountIdr,
    required this.statusCode,
    required this.statusLabel,
    this.productSku = 'HS-FB-16',
    this.fleetPlate = 'BL-8821-HS',
    this.batchCode = 'BKC-2026-B1-01',
    this.podReceiverName,
    this.podGpsCoords,
    this.podNotes,
    this.podVerifiedAt,
  });

  factory DeliveryOrderRecord.fromJson(Map<String, dynamic> json) {
    final amount = (json['amount_idr'] as num?)?.toDouble() ?? 0.0;
    return DeliveryOrderRecord(
      code: (json['code'] as String?) ?? '-',
      outletName: (json['outlet_name'] as String?) ?? '-',
      district: (json['district'] as String?) ?? 'Banda Sakti',
      qtyPacks: (json['qty_packs'] as num?)?.toInt() ?? 0,
      amountIdr: amount,
      statusCode: (json['status_code'] as String?) ?? 'in_transit',
      statusLabel: (json['status_label'] as String?) ?? 'Dalam Proses',
      productSku: (json['product_sku'] as String?) ?? 'HS-FB-16',
      fleetPlate: (json['fleet_plate'] as String?) ?? 'BL-8821-HS',
      batchCode: (json['batch_code'] as String?) ?? 'BKC-2026-B1-01',
      podReceiverName: json['pod_receiver_name'] as String?,
      podGpsCoords: json['pod_gps_coords'] as String?,
      podNotes: json['pod_notes'] as String?,
      podVerifiedAt: json['pod_verified_at'] as String?,
    );
  }

  final String code;
  final String outletName;
  final String district;
  final int qtyPacks;
  final double amountIdr;
  final String statusCode;
  final String statusLabel;
  final String productSku;
  final String fleetPlate;
  final String batchCode;
  final String? podReceiverName;
  final String? podGpsCoords;
  final String? podNotes;
  final String? podVerifiedAt;

  String get formattedIdr => formatRupiah(amountIdr);

  bool get isDelivered => statusCode == 'delivered_posted';

  DeliveryOrderRecord copyWith({
    String? statusCode,
    String? statusLabel,
    String? podReceiverName,
    String? podGpsCoords,
    String? podNotes,
    String? podVerifiedAt,
  }) {
    return DeliveryOrderRecord(
      code: code,
      outletName: outletName,
      district: district,
      qtyPacks: qtyPacks,
      amountIdr: amountIdr,
      statusCode: statusCode ?? this.statusCode,
      statusLabel: statusLabel ?? this.statusLabel,
      productSku: productSku,
      fleetPlate: fleetPlate,
      batchCode: batchCode,
      podReceiverName: podReceiverName ?? this.podReceiverName,
      podGpsCoords: podGpsCoords ?? this.podGpsCoords,
      podNotes: podNotes ?? this.podNotes,
      podVerifiedAt: podVerifiedAt ?? this.podVerifiedAt,
    );
  }
}

class LogisticsSnapshot {
  const LogisticsSnapshot({
    required this.products,
    required this.warehouses,
    required this.batches,
    required this.deliveryOrders,
    required this.fleetExpenses,
  });

  final List<ProductRecord> products;
  final List<WarehouseRecord> warehouses;
  final List<InventoryBatchRecord> batches;
  final List<DeliveryOrderRecord> deliveryOrders;
  final List<FleetExpenseRecord> fleetExpenses;
}

class OutletRecord {
  const OutletRecord({
    required this.code,
    required this.name,
    required this.tier,
    required this.district,
    required this.phone,
    required this.creditLimitIdr,
    required this.receivableBalanceIdr,
    this.agingBucket = '0-7 Hari',
  });

  factory OutletRecord.fromJson(Map<String, dynamic> json) {
    return OutletRecord(
      code: (json['code'] as String?) ?? '-',
      name: (json['name'] as String?) ?? '-',
      tier: (json['tier'] as String?) ?? 'Toko Ritel',
      district: (json['district'] as String?) ?? 'Banda Sakti',
      phone: (json['phone'] as String?) ?? '-',
      creditLimitIdr: (json['credit_limit_idr'] as num?)?.toDouble() ?? 25000000,
      receivableBalanceIdr:
          (json['receivable_balance_idr'] as num?)?.toDouble() ?? 0,
      agingBucket: (json['aging_bucket'] as String?) ?? '0-7 Hari',
    );
  }

  final String code;
  final String name;
  final String tier;
  final String district;
  final String phone;
  final double creditLimitIdr;
  final double receivableBalanceIdr;
  final String agingBucket;

  double get creditUtilization => creditLimitIdr <= 0
      ? 0.0
      : (receivableBalanceIdr / creditLimitIdr).clamp(0.0, 1.0);

  OutletRecord copyWith({
    double? receivableBalanceIdr,
    String? agingBucket,
  }) {
    return OutletRecord(
      code: code,
      name: name,
      tier: tier,
      district: district,
      phone: phone,
      creditLimitIdr: creditLimitIdr,
      receivableBalanceIdr: receivableBalanceIdr ?? this.receivableBalanceIdr,
      agingBucket: agingBucket ?? this.agingBucket,
    );
  }
}

class SalesOrderRecord {
  const SalesOrderRecord({
    required this.code,
    required this.outletCode,
    required this.outletName,
    required this.district,
    required this.productSku,
    required this.qtyPacks,
    required this.bonusPacks,
    required this.totalAmountIdr,
    required this.paymentMethod,
    required this.approvalStatus,
  });

  factory SalesOrderRecord.fromJson(Map<String, dynamic> json) {
    return SalesOrderRecord(
      code: (json['code'] as String?) ?? '-',
      outletCode: (json['outlet_code'] as String?) ?? '',
      outletName: (json['outlet_name'] as String?) ?? '-',
      district: (json['district'] as String?) ?? 'Banda Sakti',
      productSku: (json['product_sku'] as String?) ?? 'HS-FB-16',
      qtyPacks: (json['qty_packs'] as num?)?.toInt() ?? 0,
      bonusPacks: (json['bonus_packs'] as num?)?.toInt() ?? 0,
      totalAmountIdr: (json['total_amount_idr'] as num?)?.toDouble() ?? 0,
      paymentMethod: (json['payment_method'] as String?) ?? 'Kredit Tempo',
      approvalStatus: (json['approval_status'] as String?) ?? 'approved',
    );
  }

  final String code;
  final String outletCode;
  final String outletName;
  final String district;
  final String productSku;
  final int qtyPacks;
  final int bonusPacks;
  final double totalAmountIdr;
  final String paymentMethod;
  final String approvalStatus;

  String get formattedIdr => formatRupiah(totalAmountIdr);
}

class SalesReturnRecord {
  const SalesReturnRecord({
    required this.returnCode,
    required this.outletName,
    required this.district,
    required this.productSku,
    required this.qtyPacks,
    required this.creditNoteIdr,
    required this.reason,
  });

  factory SalesReturnRecord.fromJson(Map<String, dynamic> json) {
    return SalesReturnRecord(
      returnCode: (json['return_code'] as String?) ?? '-',
      outletName: (json['outlet_name'] as String?) ?? '-',
      district: (json['district'] as String?) ?? 'Banda Sakti',
      productSku: (json['product_sku'] as String?) ?? 'HS-FB-16',
      qtyPacks: (json['qty_packs'] as num?)?.toInt() ?? 0,
      creditNoteIdr: (json['credit_note_idr'] as num?)?.toDouble() ?? 0,
      reason: (json['reason'] as String?) ?? '-',
    );
  }

  final String returnCode;
  final String outletName;
  final String district;
  final String productSku;
  final int qtyPacks;
  final double creditNoteIdr;
  final String reason;

  String get formattedIdr => formatRupiah(creditNoteIdr);
}

class LedgerAccountRecord {
  const LedgerAccountRecord({
    required this.accountCode,
    required this.accountName,
    required this.accountType,
    required this.institutionHint,
    required this.currentBalanceIdr,
  });

  factory LedgerAccountRecord.fromJson(Map<String, dynamic> json) {
    return LedgerAccountRecord(
      accountCode: (json['account_code'] as String?) ?? '-',
      accountName: (json['account_name'] as String?) ?? '-',
      accountType: (json['account_type'] as String?) ?? 'asset',
      institutionHint: (json['institution_hint'] as String?) ?? '-',
      currentBalanceIdr:
          (json['current_balance_idr'] as num?)?.toDouble() ?? 0,
    );
  }

  final String accountCode;
  final String accountName;
  final String accountType;
  final String institutionHint;
  final double currentBalanceIdr;

  String get formattedIdr => formatRupiah(currentBalanceIdr);

  LedgerAccountRecord copyWith({double? currentBalanceIdr}) {
    return LedgerAccountRecord(
      accountCode: accountCode,
      accountName: accountName,
      accountType: accountType,
      institutionHint: institutionHint,
      currentBalanceIdr: currentBalanceIdr ?? this.currentBalanceIdr,
    );
  }
}

class JournalLineRecord {
  const JournalLineRecord({
    required this.accountCode,
    required this.accountName,
    required this.debitIdr,
    required this.creditIdr,
  });

  final String accountCode;
  final String accountName;
  final double debitIdr;
  final double creditIdr;
}

class JournalEntryRecord {
  const JournalEntryRecord({
    required this.referenceNo,
    required this.entryDate,
    required this.description,
    required this.sourceModule,
    required this.lines,
  });

  final String referenceNo;
  final String entryDate;
  final String description;
  final String sourceModule;
  final List<JournalLineRecord> lines;

  double get totalDebit =>
      lines.fold<double>(0, (sum, line) => sum + line.debitIdr);

  double get totalCredit =>
      lines.fold<double>(0, (sum, line) => sum + line.creditIdr);

  bool get isBalanced => (totalDebit - totalCredit).abs() < 0.01;
}

class DistributionFinanceSnapshot {
  const DistributionFinanceSnapshot({
    required this.outlets,
    required this.salesOrders,
    required this.salesReturns,
    required this.ledgerAccounts,
    required this.journalEntries,
  });

  final List<OutletRecord> outlets;
  final List<SalesOrderRecord> salesOrders;
  final List<SalesReturnRecord> salesReturns;
  final List<LedgerAccountRecord> ledgerAccounts;
  final List<JournalEntryRecord> journalEntries;
}

/// Lightweight Supabase Auth + PostgREST client for Rokok HS Lhokseumawe.
class SupabaseService {
  SupabaseService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  String get _restRoot => SupabaseConfig.restBaseUrl.endsWith('/')
      ? SupabaseConfig.restBaseUrl
      : '${SupabaseConfig.restBaseUrl}/';

  Map<String, String> _baseHeaders({
    String? accessToken,
    bool preferReturn = false,
  }) {
    return {
      'apikey': SupabaseConfig.publishableKey,
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
      if (preferReturn) 'Prefer': 'return=representation',
    };
  }

  Future<SupabaseAuthSession> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse(
      '${SupabaseConfig.authBaseUrl}/token?grant_type=password',
    );
    final res = await _client
        .post(
          uri,
          headers: _baseHeaders(),
          body: jsonEncode({'email': email.trim(), 'password': password}),
        )
        .timeout(const Duration(seconds: 12));

    final body = _decodeJsonMap(res.body);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        _extractError(body, 'Login Supabase gagal (${res.statusCode})'),
        statusCode: res.statusCode,
      );
    }

    final token = (body['access_token'] as String?) ?? '';
    final user = (body['user'] as Map<String, dynamic>?) ?? {};
    final userId = (user['id'] as String?) ?? '';
    final userEmail = (user['email'] as String?) ?? email.trim();
    final meta = (user['user_metadata'] as Map<String, dynamic>?) ?? {};

    Map<String, dynamic>? profile;
    if (userId.isNotEmpty && token.isNotEmpty) {
      profile = await _fetchProfile(userId: userId, accessToken: token);
    }

    return SupabaseAuthSession(
      userId: userId,
      email: userEmail,
      accessToken: token,
      fullName: (profile?['full_name'] as String?) ??
          (meta['full_name'] as String?) ??
          userEmail.split('@').first,
      roleTitle: (profile?['role_title'] as String?) ??
          (meta['role_title'] as String?) ??
          'Mitra Operasional',
      district: (profile?['district'] as String?) ??
          (meta['district'] as String?) ??
          'Banda Sakti',
      businessName: (profile?['business_name'] as String?) ??
          (meta['business_name'] as String?) ??
          'Cabang Rokok HS Lhokseumawe',
    );
  }

  Future<SupabaseAuthSession> signUp({
    required String email,
    required String password,
    required String fullName,
    required String businessName,
    required String district,
    required String roleTitle,
    required String roleCode,
    String? phone,
  }) async {
    final uri = Uri.parse('${SupabaseConfig.authBaseUrl}/signup');
    final res = await _client
        .post(
          uri,
          headers: _baseHeaders(),
          body: jsonEncode({
            'email': email.trim(),
            'password': password,
            'data': {
              'full_name': fullName.trim(),
              'business_name': businessName.trim(),
              'role_code': roleCode,
              'role_title': roleTitle,
              'district': district,
              'phone': phone?.trim(),
            },
          }),
        )
        .timeout(const Duration(seconds: 12));

    final body = _decodeJsonMap(res.body);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        _extractError(body, 'Registrasi Supabase gagal (${res.statusCode})'),
        statusCode: res.statusCode,
      );
    }

    final token = (body['access_token'] as String?) ?? '';
    final user = (body['user'] as Map<String, dynamic>?) ?? {};
    final userId = (user['id'] as String?) ?? '';

    return SupabaseAuthSession(
      userId: userId,
      email: email.trim(),
      accessToken: token,
      fullName: fullName.trim(),
      roleTitle: roleTitle,
      district: district,
      businessName: businessName.trim(),
      requiresEmailConfirmation: token.isEmpty,
    );
  }

  Future<List<DeliveryOrderRecord>> fetchDeliveryOrders({
    required String accessToken,
  }) async {
    final rows = await _getList(
      'delivery_orders?select=*&order=created_at.desc',
      accessToken: accessToken,
    );
    return rows.map(DeliveryOrderRecord.fromJson).toList();
  }

  Future<LogisticsSnapshot> fetchLogisticsSnapshot({
    required String accessToken,
  }) async {
    final results = await Future.wait([
      _getList('products?select=*&is_active=eq.true', accessToken: accessToken),
      _getList('warehouses?select=*&order=code.asc', accessToken: accessToken),
      _getList(
        'inventory_batches?select=*&order=received_at.asc',
        accessToken: accessToken,
      ),
      _getList(
        'delivery_orders?select=*&order=created_at.desc',
        accessToken: accessToken,
      ),
      _getList(
        'fleet_expenses?select=*&order=recorded_at.desc',
        accessToken: accessToken,
      ),
    ]);

    return LogisticsSnapshot(
      products: results[0].map(ProductRecord.fromJson).toList(),
      warehouses: results[1].map(WarehouseRecord.fromJson).toList(),
      batches: results[2].map(InventoryBatchRecord.fromJson).toList(),
      deliveryOrders: results[3].map(DeliveryOrderRecord.fromJson).toList(),
      fleetExpenses: results[4].map(FleetExpenseRecord.fromJson).toList(),
    );
  }

  Future<InventoryBatchRecord> createExciseBatch({
    required String accessToken,
    required String warehouseCode,
    required String productSku,
    required String batchCode,
    required int exciseStampYear,
    required int qtyPacks,
    required int newWarehouseTotalPacks,
  }) async {
    final uri = Uri.parse('${_restRoot}inventory_batches');
    final res = await _client
        .post(
          uri,
          headers: _baseHeaders(accessToken: accessToken, preferReturn: true),
          body: jsonEncode({
            'warehouse_code': warehouseCode,
            'product_sku': productSku,
            'batch_code': batchCode,
            'excise_stamp_year': exciseStampYear,
            'qty_packs': qtyPacks,
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        'Gagal menyimpan batch cukai (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }

    await updateWarehouseTotalPacks(
      accessToken: accessToken,
      warehouseCode: warehouseCode,
      totalPacks: newWarehouseTotalPacks,
      statusLabel: 'Batch $batchCode aktif ($exciseStampYear)',
    );

    final decoded = jsonDecode(res.body);
    if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
      return InventoryBatchRecord.fromJson(
        Map<String, dynamic>.from(decoded.first as Map),
      );
    }
    return InventoryBatchRecord(
      id: batchCode,
      warehouseCode: warehouseCode,
      productSku: productSku,
      batchCode: batchCode,
      exciseStampYear: exciseStampYear,
      qtyPacks: qtyPacks,
      receivedAt: DateTime.now().toIso8601String().split('T').first,
    );
  }

  Future<void> updateWarehouseTotalPacks({
    required String accessToken,
    required String warehouseCode,
    required int totalPacks,
    String? statusLabel,
  }) async {
    final uri = Uri.parse('${_restRoot}warehouses?code=eq.$warehouseCode');
    final res = await _client
        .patch(
          uri,
          headers: _baseHeaders(accessToken: accessToken),
          body: jsonEncode({
            'total_packs': totalPacks,
            'status_label': ?statusLabel,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          }),
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        'Gagal memperbarui stok gudang (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }
  }

  Future<void> updateBatchQty({
    required String accessToken,
    required String batchId,
    required int qtyPacks,
  }) async {
    final uri = Uri.parse('${_restRoot}inventory_batches?id=eq.$batchId');
    final res = await _client
        .patch(
          uri,
          headers: _baseHeaders(accessToken: accessToken),
          body: jsonEncode({'qty_packs': qtyPacks}),
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        'Gagal memperbarui batch FEFO (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }
  }

  Future<DeliveryOrderRecord> createDeliveryOrder({
    required String accessToken,
    required DeliveryOrderRecord order,
  }) async {
    final uri = Uri.parse('${_restRoot}delivery_orders');
    final res = await _client
        .post(
          uri,
          headers: _baseHeaders(accessToken: accessToken, preferReturn: true),
          body: jsonEncode({
            'code': order.code,
            'outlet_name': order.outletName,
            'district': order.district,
            'product_sku': order.productSku,
            'qty_packs': order.qtyPacks,
            'amount_idr': order.amountIdr,
            'fleet_plate': order.fleetPlate,
            'batch_code': order.batchCode,
            'status_code': order.statusCode,
            'status_label': order.statusLabel,
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        'Gagal menerbitkan Surat Jalan (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }

    final decoded = jsonDecode(res.body);
    if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
      return DeliveryOrderRecord.fromJson(
        Map<String, dynamic>.from(decoded.first as Map),
      );
    }
    return order;
  }

  Future<DeliveryOrderRecord> verifyDeliveryPod({
    required String accessToken,
    required String orderCode,
    required String receiverName,
    required String gpsCoords,
    String? notes,
  }) async {
    final verifiedAt = DateTime.now().toUtc().toIso8601String();
    final uri = Uri.parse('${_restRoot}delivery_orders?code=eq.$orderCode');
    final res = await _client
        .patch(
          uri,
          headers: _baseHeaders(accessToken: accessToken, preferReturn: true),
          body: jsonEncode({
            'status_code': 'delivered_posted',
            'status_label': 'Terkirim & Terjurnal',
            'pod_receiver_name': receiverName.trim(),
            'pod_gps_coords': gpsCoords.trim(),
            'pod_notes': notes?.trim(),
            'pod_verified_at': verifiedAt,
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        'Gagal verifikasi POD (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }

    final decoded = jsonDecode(res.body);
    if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
      return DeliveryOrderRecord.fromJson(
        Map<String, dynamic>.from(decoded.first as Map),
      );
    }
    return DeliveryOrderRecord(
      code: orderCode,
      outletName: '-',
      district: 'Banda Sakti',
      qtyPacks: 0,
      amountIdr: 0,
      statusCode: 'delivered_posted',
      statusLabel: 'Terkirim & Terjurnal',
      podReceiverName: receiverName.trim(),
      podGpsCoords: gpsCoords.trim(),
      podNotes: notes?.trim(),
      podVerifiedAt: verifiedAt,
    );
  }

  Future<FleetExpenseRecord> createFleetExpense({
    required String accessToken,
    required String fleetPlate,
    required String category,
    required String district,
    required double amountIdr,
    required String notes,
  }) async {
    final uri = Uri.parse('${_restRoot}fleet_expenses');
    final res = await _client
        .post(
          uri,
          headers: _baseHeaders(accessToken: accessToken, preferReturn: true),
          body: jsonEncode({
            'fleet_plate': fleetPlate,
            'category': category,
            'district': district,
            'amount_idr': amountIdr,
            'notes': notes.trim(),
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        'Gagal menyimpan biaya armada (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }

    final decoded = jsonDecode(res.body);
    if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
      return FleetExpenseRecord.fromJson(
        Map<String, dynamic>.from(decoded.first as Map),
      );
    }
    return FleetExpenseRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fleetPlate: fleetPlate,
      category: category,
      district: district,
      amountIdr: amountIdr,
      notes: notes.trim(),
      recordedAt: DateTime.now().toUtc().toIso8601String(),
    );
  }

  Future<DistributionFinanceSnapshot> fetchDistributionAndFinanceSnapshot({
    required String accessToken,
  }) async {
    final results = await Future.wait([
      _getList('outlets?select=*&order=code.asc', accessToken: accessToken),
      _getList(
        'sales_orders?select=*&order=created_at.desc',
        accessToken: accessToken,
      ),
      _getList(
        'sales_returns?select=*&order=created_at.desc',
        accessToken: accessToken,
      ),
      _getList(
        'ledger_accounts?select=*&order=account_code.asc',
        accessToken: accessToken,
      ),
      _getList(
        'journal_entries?select=*,journal_lines(*)&order=created_at.desc&limit=25',
        accessToken: accessToken,
      ),
    ]);

    final accounts = results[3].map(LedgerAccountRecord.fromJson).toList();
    final accountNameMap = {
      for (final a in accounts) a.accountCode: a.accountName,
    };

    final journals = results[4].map((j) {
      final rawLines = (j['journal_lines'] as List<dynamic>?) ?? const [];
      final lines = rawLines.whereType<Map<dynamic, dynamic>>().map((l) {
        final code = (l['account_code'] as String?) ?? '-';
        return JournalLineRecord(
          accountCode: code,
          accountName: accountNameMap[code] ?? code,
          debitIdr: (l['debit_idr'] as num?)?.toDouble() ?? 0,
          creditIdr: (l['credit_idr'] as num?)?.toDouble() ?? 0,
        );
      }).toList();

      return JournalEntryRecord(
        referenceNo: (j['reference_no'] as String?) ?? '-',
        entryDate: (j['entry_date'] as String?) ?? '',
        description: (j['description'] as String?) ?? '-',
        sourceModule: (j['source_module'] as String?) ?? 'finance',
        lines: lines,
      );
    }).toList();

    return DistributionFinanceSnapshot(
      outlets: results[0].map(OutletRecord.fromJson).toList(),
      salesOrders: results[1].map(SalesOrderRecord.fromJson).toList(),
      salesReturns: results[2].map(SalesReturnRecord.fromJson).toList(),
      ledgerAccounts: accounts,
      journalEntries: journals,
    );
  }

  Future<void> createSalesOrder({
    required String accessToken,
    required SalesOrderRecord order,
  }) async {
    final uri = Uri.parse('${_restRoot}sales_orders');
    final res = await _client
        .post(
          uri,
          headers: _baseHeaders(accessToken: accessToken),
          body: jsonEncode({
            'code': order.code,
            'outlet_code': order.outletCode.isEmpty ? null : order.outletCode,
            'outlet_name': order.outletName,
            'district': order.district,
            'product_sku': order.productSku,
            'qty_packs': order.qtyPacks,
            'bonus_packs': order.bonusPacks,
            'total_amount_idr': order.totalAmountIdr,
            'payment_method': order.paymentMethod,
            'approval_status': order.approvalStatus,
          }),
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        'Gagal menyimpan Sales Order (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }
  }

  Future<void> updateOutletReceivable({
    required String accessToken,
    required String outletCode,
    required double newReceivableIdr,
  }) async {
    final uri = Uri.parse('${_restRoot}outlets?code=eq.$outletCode');
    final res = await _client
        .patch(
          uri,
          headers: _baseHeaders(accessToken: accessToken),
          body: jsonEncode({
            'receivable_balance_idr': newReceivableIdr,
            'aging_bucket': newReceivableIdr <= 0 ? '0-7 Hari' : '0-7 Hari',
          }),
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        'Gagal memperbarui piutang outlet (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }
  }

  Future<void> createSalesReturn({
    required String accessToken,
    required SalesReturnRecord ret,
  }) async {
    final uri = Uri.parse('${_restRoot}sales_returns');
    final res = await _client
        .post(
          uri,
          headers: _baseHeaders(accessToken: accessToken),
          body: jsonEncode({
            'return_code': ret.returnCode,
            'outlet_name': ret.outletName,
            'district': ret.district,
            'product_sku': ret.productSku,
            'qty_packs': ret.qtyPacks,
            'credit_note_idr': ret.creditNoteIdr,
            'reason': ret.reason,
          }),
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        'Gagal menyimpan retur (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }
  }

  Future<void> updateLedgerAccountBalance({
    required String accessToken,
    required String accountCode,
    required double newBalanceIdr,
  }) async {
    final uri =
        Uri.parse('${_restRoot}ledger_accounts?account_code=eq.$accountCode');
    final res = await _client
        .patch(
          uri,
          headers: _baseHeaders(accessToken: accessToken),
          body: jsonEncode({'current_balance_idr': newBalanceIdr}),
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        'Gagal memperbarui saldo akun $accountCode (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }
  }

  Future<void> postBalancedJournal({
    required String accessToken,
    required JournalEntryRecord entry,
  }) async {
    if (!entry.isBalanced) {
      throw const SupabaseException('Jurnal tidak seimbang: Debet != Kredit');
    }
    final uri = Uri.parse('${_restRoot}journal_entries');
    final res = await _client
        .post(
          uri,
          headers: _baseHeaders(accessToken: accessToken, preferReturn: true),
          body: jsonEncode({
            'reference_no': entry.referenceNo,
            'entry_date': entry.entryDate,
            'description': entry.description,
            'source_module': entry.sourceModule,
          }),
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        'Gagal mencatat jurnal (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }

    final decoded = jsonDecode(res.body);
    if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
      final journalId = (decoded.first as Map)['id']?.toString();
      if (journalId != null && journalId.isNotEmpty) {
        final linesUri = Uri.parse('${_restRoot}journal_lines');
        await _client
            .post(
              linesUri,
              headers: _baseHeaders(accessToken: accessToken),
              body: jsonEncode([
                for (final l in entry.lines)
                  {
                    'journal_id': journalId,
                    'account_code': l.accountCode,
                    'debit_idr': l.debitIdr,
                    'credit_idr': l.creditIdr,
                  },
              ]),
            )
            .timeout(const Duration(seconds: 10));
      }
    }
  }

  Future<void> submitPartnerApplication({
    required String storeName,
    required String phone,
    required String district,
    String? picName,
  }) async {
    final uri = Uri.parse('${_restRoot}partner_applications');
    final res = await _client
        .post(
          uri,
          headers: _baseHeaders(),
          body: jsonEncode({
            'store_name': storeName.trim(),
            'pic_name': ?picName?.trim(),
            'phone': phone.trim(),
            'district': district,
          }),
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        'Gagal mengirim pengajuan mitra (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }
  }

  Future<List<Map<String, dynamic>>> _getList(
    String pathAndQuery, {
    required String accessToken,
  }) async {
    final uri = Uri.parse('$_restRoot$pathAndQuery');
    final res = await _client
        .get(uri, headers: _baseHeaders(accessToken: accessToken))
        .timeout(const Duration(seconds: 10));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        'Gagal memuat $pathAndQuery (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }

    final decoded = jsonDecode(res.body);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<dynamic, dynamic>>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }

  Future<Map<String, dynamic>?> _fetchProfile({
    required String userId,
    required String accessToken,
  }) async {
    try {
      final rows = await _getList(
        'profiles?id=eq.$userId&select=*&limit=1',
        accessToken: accessToken,
      );
      if (rows.isNotEmpty) return rows.first;
    } catch (_) {
      // Gracefully fall back to JWT user_metadata if profiles table is missing.
    }
    return null;
  }

  Map<String, dynamic> _decodeJsonMap(String source) {
    if (source.trim().isEmpty) return {};
    try {
      final parsed = jsonDecode(source);
      if (parsed is Map<String, dynamic>) return parsed;
    } catch (_) {}
    return {};
  }

  String _extractError(Map<String, dynamic> body, String fallback) {
    final msg = body['error_description'] ?? body['msg'] ?? body['message'];
    if (msg is String && msg.trim().isNotEmpty) return msg;
    return fallback;
  }
}
