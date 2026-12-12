import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/supabase_config.dart';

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

class DeliveryOrderRecord {
  const DeliveryOrderRecord({
    required this.code,
    required this.outletName,
    required this.district,
    required this.qtyPacks,
    required this.amountIdr,
    required this.statusCode,
    required this.statusLabel,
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
    );
  }

  final String code;
  final String outletName;
  final String district;
  final int qtyPacks;
  final double amountIdr;
  final String statusCode;
  final String statusLabel;

  String get formattedIdr {
    final intVal = amountIdr.round().toString();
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
}

/// Lightweight Supabase Auth + PostgREST client for Rokok HS Lhokseumawe.
class SupabaseService {
  SupabaseService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Map<String, String> _baseHeaders({String? accessToken}) {
    return {
      'apikey': SupabaseConfig.publishableKey,
      'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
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

    // Attempt to hydrate richer profile from public.profiles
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
    final base = SupabaseConfig.restBaseUrl.endsWith('/')
        ? SupabaseConfig.restBaseUrl
        : '${SupabaseConfig.restBaseUrl}/';
    final uri = Uri.parse(
      '${base}delivery_orders?select=code,outlet_name,district,qty_packs,amount_idr,status_code,status_label&order=created_at.desc',
    );
    final res = await _client
        .get(uri, headers: _baseHeaders(accessToken: accessToken))
        .timeout(const Duration(seconds: 10));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseException(
        'Gagal mengambil data pengiriman (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }

    final decoded = jsonDecode(res.body);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(DeliveryOrderRecord.fromJson)
        .toList();
  }

  Future<Map<String, dynamic>?> _fetchProfile({
    required String userId,
    required String accessToken,
  }) async {
    try {
      final base = SupabaseConfig.restBaseUrl.endsWith('/')
          ? SupabaseConfig.restBaseUrl
          : '${SupabaseConfig.restBaseUrl}/';
      final uri = Uri.parse('${base}profiles?id=eq.$userId&select=*&limit=1');
      final res = await _client
          .get(uri, headers: _baseHeaders(accessToken: accessToken))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final decoded = jsonDecode(res.body);
        if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
          return Map<String, dynamic>.from(decoded.first as Map);
        }
      }
    } catch (_) {
      // Gracefully fall back to JWT user_metadata if profiles table is not migrated yet.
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
