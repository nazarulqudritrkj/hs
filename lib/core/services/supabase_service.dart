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
