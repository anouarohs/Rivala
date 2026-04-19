import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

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
