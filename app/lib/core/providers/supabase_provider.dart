import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/config/local_view.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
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
  // S116 — in LOCAL_VIEW a null user meant "0 coins" on ~6 surfaces (HUD,
  // chips, prediction sheet, shops), which reads as a broken account rather
  // than a demo. Serve the demo wallet instead.
  if (userId == null) {
    return Stream.value(kLocalView ? DemoFixtures.coinsBalance : 0);
  }

  return ref
      .watch(supabaseClientProvider)
      .from('profiles')
      .stream(primaryKey: ['id'])
      .eq('id', userId)
      .map((rows) {
        if (rows.isEmpty) return 0;
        final profile = rows.first;
        return ((profile['coins_balance'] as num?) ?? 0).toInt();
      });
});

final watchCoinBalanceProvider = coinBalanceProvider;

/// Cached last-known coin balance.
///
/// Why: when the user backgrounds the app, kills it, or briefly loses
/// connectivity, [coinBalanceProvider] returns AsyncLoading. UI surfaces that
/// always show the chip (HUD, FAB, predict sheet) would flicker to 0 or hide.
///
/// Strategy: every time the stream emits a value, it is persisted to
/// SharedPreferences under [_kCachedBalanceKey] and exposed through
/// [cachedCoinBalanceProvider]. The chip widget reads cached as fallback
/// while [coinBalanceProvider] is in loading state. On first cold start
/// without a session, returns 0.
const String _kCachedBalanceKey = 'rivala.cached_coin_balance';
const String _kCachedBalanceUserKey = 'rivala.cached_coin_balance.user';

/// Reads the last persisted balance synchronously (UI-friendly, no flicker).
/// Returns 0 when no cache exists or the cache belongs to a different user.
final cachedCoinBalanceProvider = Provider<int>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final userId = ref.watch(currentUserIdProvider);
  final cachedUser = prefs.getString(_kCachedBalanceUserKey);
  if (userId == null || cachedUser != userId) return 0;
  return prefs.getInt(_kCachedBalanceKey) ?? 0;
});

/// Resolved coin balance with cache fallback. Always returns a non-null int.
///
/// - During AsyncLoading : returns last cached value
/// - During AsyncError   : returns last cached value
/// - During AsyncData    : returns fresh stream value AND persists it
final resolvedCoinBalanceProvider = Provider<int>((ref) {
  final asyncBalance = ref.watch(coinBalanceProvider);
  final cached = ref.watch(cachedCoinBalanceProvider);

  return asyncBalance.when(
    data: (value) {
      // Persist on every fresh emission, fire-and-forget.
      final prefs = ref.read(sharedPreferencesProvider);
      final userId = ref.read(currentUserIdProvider);
      if (userId != null) {
        // ignore: discarded_futures
        prefs.setInt(_kCachedBalanceKey, value);
        // ignore: discarded_futures
        prefs.setString(_kCachedBalanceUserKey, userId);
      }
      return value;
    },
    loading: () => cached,
    error: (_, __) => cached,
  );
});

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
  final since =
      DateTime.now().subtract(const Duration(hours: 24)).toIso8601String();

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

  // S116 — three providers `await` a flag before they can render (wheel
  // segments, wheel screen, shootout). Without a demo answer they hang on a
  // skeleton no matter what else is wired, so this guard unblocks all three.
  if (kLocalView && supabase.auth.currentSession == null) {
    return DemoFixtures.featureFlags[key];
  }

  try {
    final response = await supabase
        .from('feature_flags')
        .select('value')
        .eq('key', key)
        .maybeSingle();
    return response?['value']?.toString();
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
  // S116 — a null profile cascades: my_club_card, prediction history and the
  // whole premium/ad-free state derive from it.
  if (userId == null) {
    return Stream.value(kLocalView ? DemoFixtures.profileRow : null);
  }

  return ref
      .watch(supabaseClientProvider)
      .from('profiles')
      .stream(primaryKey: ['id'])
      .eq('id', userId)
      .map((rows) => rows.isNotEmpty ? rows.first : null);
});

DateTime _parseSupabaseDate(Object? rawValue) {
  if (rawValue is String) {
    return DateTime.tryParse(rawValue) ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }
  return DateTime.fromMillisecondsSinceEpoch(0);
}

/// v18.3.47 — the signed-in user's profiles.role ('user', 'verified_tipster',
/// 'sponsor', 'founder'...). Used to gate the lounge composer (S104 C07-C08:
/// the composer was hidden for EVERYONE, verified included — write-dead).
final myRoleProvider = FutureProvider.autoDispose<String?>((ref) async {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return null;
  final row = await ref
      .watch(supabaseClientProvider)
      .from('profiles')
      .select('role')
      .eq('id', uid)
      .maybeSingle();
  return row?['role'] as String?;
});
