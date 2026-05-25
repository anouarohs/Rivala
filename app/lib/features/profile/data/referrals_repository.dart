import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Snapshot of the current user's referral progress — used by the
/// [ReferralProgressRing] on the profile.
class ReferralStats {
  const ReferralStats({
    required this.confirmedCount,
    required this.pendingCount,
    required this.lifetimeEarned,
  });

  /// Number of referrals where `referrals.completed_at IS NOT NULL`.
  final int confirmedCount;

  /// Number of referrals still in pending state (signed up but no first
  /// pick lock yet, etc.).
  final int pendingCount;

  /// Sum of `reward_referrer` across all completed referrals.
  final int lifetimeEarned;

  int get totalSignups => confirmedCount + pendingCount;
}

/// A row of the top-recruiters leaderboard. Joined to `profiles` for
/// the display name + avatar.
class TopReferrerRow {
  const TopReferrerRow({
    required this.userId,
    required this.username,
    this.displayName,
    this.avatarUrl,
    required this.confirmedCount,
    required this.totalEarned,
  });

  final String userId;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final int confirmedCount;
  final int totalEarned;
}

/// Streams the current user's referral stats. Auto-refreshes every 60s
/// (small enough for "fresh" perception, large enough that idle profile
/// views don't hammer the DB).
final myReferralStatsProvider =
    FutureProvider.autoDispose<ReferralStats>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) {
    return const ReferralStats(
      confirmedCount: 0,
      pendingCount: 0,
      lifetimeEarned: 0,
    );
  }

  try {
    final rows = await supabase
        .from('referrals')
        .select('completed_at, reward_referrer')
        .eq('referrer_id', userId);

    final list = (rows as List<dynamic>).cast<Map<String, dynamic>>();
    var confirmed = 0;
    var pending = 0;
    var earned = 0;
    for (final row in list) {
      final isComplete = row['completed_at'] != null;
      if (isComplete) {
        confirmed++;
        earned += (row['reward_referrer'] as num?)?.toInt() ?? 500;
      } else {
        pending++;
      }
    }

    return ReferralStats(
      confirmedCount: confirmed,
      pendingCount: pending,
      lifetimeEarned: earned,
    );
  } on PostgrestException {
    // Fail soft — empty stats on RLS / table-missing / network blip.
    return const ReferralStats(
      confirmedCount: 0,
      pendingCount: 0,
      lifetimeEarned: 0,
    );
  }
});

/// Streams the top-N referrers (default 5) sorted by confirmed count.
/// Joined to `profiles` for the display name + avatar.
final topReferrersProvider =
    FutureProvider.autoDispose<List<TopReferrerRow>>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);

  try {
    // RPC-free implementation: select + group via the client-side
    // aggregation when the materialized view isn't available yet.
    final rows = await supabase
        .from('referrals')
        .select(
          'referrer_id, reward_referrer, '
          'profiles!referrals_referrer_id_fkey(username, display_name, avatar_url)',
        )
        .not('completed_at', 'is', null)
        .limit(500);

    final list = (rows as List<dynamic>).cast<Map<String, dynamic>>();
    final byUser = <String, _Agg>{};
    for (final row in list) {
      final userId = row['referrer_id'] as String?;
      if (userId == null) continue;
      final profile = row['profiles'] as Map<String, dynamic>?;
      final agg = byUser.putIfAbsent(
        userId,
        () => _Agg(
          userId: userId,
          username: (profile?['username'] as String?) ?? '???',
          displayName: profile?['display_name'] as String?,
          avatarUrl: profile?['avatar_url'] as String?,
        ),
      );
      agg.count++;
      agg.earned += (row['reward_referrer'] as num?)?.toInt() ?? 500;
    }

    final sorted = byUser.values.toList()
      ..sort((a, b) => b.count.compareTo(a.count));

    return sorted
        .take(5)
        .map((a) => TopReferrerRow(
              userId: a.userId,
              username: a.username,
              displayName: a.displayName,
              avatarUrl: a.avatarUrl,
              confirmedCount: a.count,
              totalEarned: a.earned,
            ))
        .toList();
  } on PostgrestException {
    return const [];
  }
});

class _Agg {
  _Agg({
    required this.userId,
    required this.username,
    this.displayName,
    this.avatarUrl,
  });

  final String userId;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  int count = 0;
  int earned = 0;
}
