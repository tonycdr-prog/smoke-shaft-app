import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase configuration
///
/// To set up:
/// 1. Create a Supabase project at https://supabase.com
/// 2. Select "London" (eu-west-2) region for UK data residency
/// 3. Copy your project URL and anon key
/// 4. Create .env file with SUPABASE_URL and SUPABASE_ANON_KEY
/// 5. Run the migrations in supabase/migrations/
class SupabaseConfig {
  /// Supabase project URL
  /// Set via environment variable or .env file
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  /// Supabase anonymous key (safe to expose in client)
  /// Set via environment variable or .env file
  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  /// Whether Supabase is configured
  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  /// Initialize Supabase
  static Future<void> initialize() async {
    if (!isConfigured) {
      // Skip initialization if not configured (development/testing)
      return;
    }

    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
      realtimeClientOptions: const RealtimeClientOptions(
        logLevel: RealtimeLogLevel.info,
      ),
    );
  }
}

/// Supabase client provider
final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  if (!SupabaseConfig.isConfigured) {
    return null;
  }
  return Supabase.instance.client;
});

/// Current user provider
final currentUserProvider = StreamProvider<User?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return Stream.value(null);
  }
  return client.auth.onAuthStateChange.map((event) => event.session?.user);
});

/// Auth state provider
final authStateProvider = StreamProvider<AuthState>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return Stream.value(AuthState(AuthChangeEvent.signedOut, null));
  }
  return client.auth.onAuthStateChange;
});
