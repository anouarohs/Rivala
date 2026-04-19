import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:rivala/features/auth/data/auth_notifier.dart'; // To help authState if needed

/// Provider for the Supabase client instance.
/// Optimized for P30 Global Scale with enhanced resilience.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  final client = Supabase.instance.client;
  
  if (kDebugMode) {
    print('🌐 [RIVALA SYNC] Global Sync Engine Initialized');
  }

  // Monitor connectivity/session changes
  client.auth.onAuthStateChange.listen((data) {
    final AuthChangeEvent event = data.event;
    final Session? session = data.session;
    
    if (kDebugMode) {
      print('🔄 [RIVALA SYNC] Auth Event: ${event.name} | Session: ${session?.user.email ?? "NONE"}');
    }
  });

  return client;
});

/// Stream provider for catching current user's session safely.
final supabaseSessionProvider = StreamProvider<Session?>((ref) {
  return ref.watch(supabaseClientProvider).auth.onAuthStateChange.map((data) => data.session);
});

/// World Cup 2026 Core: Auth state alias used by the router
final authStateProvider = Provider<AuthStep>((ref) {
  final session = ref.watch(supabaseSessionProvider).valueOrNull;
  if (session == null) return AuthStep.idle;
  return AuthStep.success;
});

/// Helper provider to check if the global sync is active.
final isGlobalSyncActiveProvider = Provider<bool>((ref) {
  final session = ref.watch(supabaseSessionProvider).value;
  return session != null;
});

/// Convenience: current user (null if not authenticated)
final currentUserProvider = Provider<User?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.currentUser;
});

/// True if user is signed in
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider) != null;
});

/// World Cup 2026 Ready: Real-time counter for pending predictions
/// Implements Bug #3 fix for Ground Truth Reset (P62)
final livePicksCountProvider = FutureProvider<int>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  
  // We count pending predictions from the last 24 hours to ensure the HUD is alive
  // even in low-traffic periods during Beta. 
  final oneDayAgo = DateTime.now().subtract(const Duration(hours: 24)).toIso8601String();
  
  try {
    final response = await supabase
        .from('predictions')
        .select('id')
        .eq('status', 'pending')
        .gt('created_at', oneDayAgo)
        .count(CountOption.exact);
        
    return response.count;
  } catch (e) {
    if (kDebugMode) print('⚠️ [HUD] Error fetching picks count: $e');
    return 0;
  }
});

/// World Cup 2026 Core: Generic Feature Flag Provider
/// Allows dynamic control of UI blocks (Voice, real AI, etc.) 
final featureFlagProvider = FutureProvider.family<String?, String>((ref, key) async {
  final supabase = ref.watch(supabaseClientProvider);
  try {
    final response = await supabase
        .from('feature_flags')
        .select('value')
        .eq('key', key)
        .maybeSingle();
    return response?['value'] as String?;
  } catch (e) {
    if (kDebugMode) print('⚠️ [FLAGS] Error fetching flag $key: $e');
    return null;
  }
});

/// World Cup 2026 Core: Watch current user's coin balance in real-time
final watchCoinBalanceProvider = StreamProvider<int>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(0);
  
  return supabase
      .from('profiles')
      .stream(primaryKey: ['id'])
      .eq('id', user.id)
      .map((data) => data.isEmpty ? 0 : (data.first['coins'] as num? ?? 0).toInt());
});
