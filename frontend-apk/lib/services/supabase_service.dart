import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_service.dart';

/// Safe Supabase integration helper for Namma AI.
/// Uses ONLY the public Supabase URL and Publishable Key (never secret keys).
/// Passes Firebase Auth ID tokens via [accessToken] for Supabase Third-Party Auth RLS.
class NammaSupabaseService {
  static const String supabaseUrl = 'https://vyhiyloqkzoxputwtdcg.supabase.co';
  static const String supabasePublishableKey =
      'sb_publishable_XW2rV9ajkz4VuuDGTFJQAA_Hy0LYwwv';

  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  /// Initializes Supabase safely. Never throws so offline mode stays intact.
  static Future<bool> initialize() async {
    if (_initialized) return true;
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabasePublishableKey,
        accessToken: () async => await NammaAuthService.getIdToken(),
      );
      _initialized = true;
      return true;
    } catch (e) {
      debugPrint('Supabase init skipped/offline: $e');
      return false;
    }
  }

  /// Returns the active [SupabaseClient] if initialized, otherwise null.
  static SupabaseClient? get clientOrNull {
    if (!_initialized) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  /// Safe database connection test.
  /// Returns a status map `{ok, initialized, message}` without throwing.
  static Future<Map<String, dynamic>> testConnection({
    String tableName = 'schemes',
  }) async {
    if (!_initialized) {
      final ok = await initialize();
      if (!ok) {
        return {
          'ok': false,
          'initialized': false,
          'message': 'Supabase not initialized (offline or test environment).',
        };
      }
    }

    final client = clientOrNull;
    if (client == null) {
      return {
        'ok': false,
        'initialized': false,
        'message': 'Supabase client unavailable.',
      };
    }

    try {
      await client.from(tableName).select().limit(1);
      return {
        'ok': true,
        'initialized': true,
        'message': 'Connected to Supabase ($tableName reachable).',
      };
    } on PostgrestException catch (e) {
      return {
        'ok': true,
        'initialized': true,
        'message':
            'Supabase reachable (PostgREST response: ${e.code ?? e.message}).',
      };
    } catch (e) {
      return {
        'ok': false,
        'initialized': true,
        'message': 'Connection check failed: $e',
      };
    }
  }
}
