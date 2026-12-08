import    'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://wboegwvdszoozsdwdfii.supabase.co');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: 'sb_publishable_0IpteK72FnceHjlb37xjJA_ZrnJ2qoM');

  static bool _isInitialized = false;

  static bool get isInitialized => _isInitialized;

  static SupabaseClient get client {
    if (_isInitialized) {
      return Supabase.instance.client;
    }
    throw Exception('Supabase client not initialized or running in demo mode');
  }

  static Future<void> initialize() async {
    try {
      if (supabaseUrl.contains('xyzcompany') || supabaseAnonKey.contains('dummykey')) {
        debugPrint('Supabase running in local mock/demo mode (add real SUPABASE_URL and SUPABASE_ANON_KEY for live database)');
        _isInitialized = false;
        return;
      }

      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );
      _isInitialized = true;
      debugPrint('Supabase initialized successfully!');
    } catch (e) {
      debugPrint('Supabase initialization warning: $e. Falling back to local state management.');
      _isInitialized = false;
    }
  }
}
