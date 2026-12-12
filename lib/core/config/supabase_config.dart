import 'package:flutter/foundation.dart';

/// Client-safe Supabase configuration for Rokok HS Lhokseumawe.
///
/// SECURITY NOTE: Only the public/publishable key is embedded in the client.
/// Never place the `sb_secret_...` key inside frontend (`lib/`) source code.
@immutable
class SupabaseConfig {
  const SupabaseConfig._();

  static const String projectUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://vliiessqhibopoxhweff.supabase.co',
  );

  static const String restBaseUrl = String.fromEnvironment(
    'SUPABASE_REST_URL',
    defaultValue: 'https://vliiessqhibopoxhweff.supabase.co/rest/v1/',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_9MneDXdG0stTkTraJaL2sQ_8uNC5yW3',
  );

  static String get authBaseUrl => '$projectUrl/auth/v1';
}
