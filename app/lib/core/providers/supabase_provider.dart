import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  final client = Supabase.instance.client;

  if (kDebugMode) {
    debugPrint('🌐 [RIVALA SYNC] Global Sync Engine Initialized');
  }

  return client;
});

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override in ProviderScope');
});

final supabaseSessionProvider = StreamProvider<Session?>((ref) {
  return ref
      .watch(supabaseClientProvider)
      .auth
      .onAuthStateChange
      .map((data) => data.session);
});

final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseClientProvider).auth.onAuthStateChange;
});

final isGlobalSyncActiveProvider = Provider<bool>((ref) {
  return ref.watch(supabaseSessionProvider).valueOrNull != null;
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(supabaseClientProvider).auth.currentUser;
});

final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(currentUserProvider)?.id;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider) != null;
});

final coinBalanceProvider = StreamProvider<int>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(0);

  return ref
      .watch(supabaseClientProvider)
      .from('profiles')
      .stream(primaryKey: ['id'])
      .eq('id', userId)
      .map((rows) {
        if (rows.isEmpty) return 0;
        final profile = rows.first;
        return ((profile['coins'] ?? profile['coins_balance']) as num? ?? 0)
            .toInt();
      });
});

final watchCoinBalanceProvider = coinBalanceProvider;

final notificationsStreamProvider =
    StreamProvider<List<Map<String, dynamic>>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const <Map<String, dynamic>>[]);

  return ref
      .watch(supabaseClientProvider)
      .from('notifications')
      .stream(primaryKey: ['id'])
      .eq('user_id', userId)
      .map((rows) {
        final notifications = rows.map(Map<String, dynamic>.from).toList();

        notifications.sort((a, b) {
          final aDate = _parseSupabaseDate(a['created_at']);
          final bDate = _parseSupabaseDate(b['created_at']);
          return bDate.compareTo(aDate);
        });

        return notifications;
      });
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsStreamProvider).valueOrNull ??
      const <Map<String, dynamic>>[];
  return notifications.where((row) => row['is_read'] != true).length;
});

final livePicksCountProvider = FutureProvider<int>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final since = DateTime.now()
      .subtract(const Duration(hours: 24))
      .toIso8601String();

  try {
    final response = await supabase
        .from('predictions')
        .select('id')
        .eq('status', 'pending')
        .gt('created_at', since)
        .count(CountOption.exact);

    return response.count;
  } on Object catch (error) {
    if (kDebugMode) {
      debugPrint('⚠️ [HUD] Error fetching picks count: $error');
    }
    return 0;
  }
});

final featureFlagProvider =
    FutureProvider.family<String?, String>((ref, key) async {
  final supabase = ref.watch(supabaseClientProvider);

  try {
    final response = await supabase
        .from('feature_flags')
        .select('value')
        .eq('key', key)
        .maybeSingle();
    return response?['value'] as String?;
  } on Object catch (error) {
    if (kDebugMode) {
      debugPrint('⚠️ [FLAGS] Error fetching flag $key: $error');
    }
    return null;
  }
});

final currentProfileStreamProvider =
    StreamProvider<Map<String, dynamic>?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(null);

  return ref
      .watch(supabaseClientProvider)
      .from('profiles')
      .stream(primaryKey: ['id'])
      .eq('id', userId)
      .map((rows) => rows.isNotEmpty ? rows.first : null);
});

DateTime _parseSupabaseDate(Object? rawValue) {
  if (rawValue is String) {
    return DateTime.tryParse(rawValue) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }
  return DateTime.fromMillisecondsSinceEpoch(0);
}

