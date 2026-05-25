import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// v18.2.0 — Mining ledger repository.
///
/// Reads the Proof-of-Engagement chain from `mining_blocks` (migration 0115)
/// and the aggregate view `v_user_mining_stats`. RLS is own-only on the
/// underlying table; the view inherits that filter for the signed-in user.
///
/// Surface:
///   • [MiningStats]            — aggregate counts (lifetime, 24h, 7d)
///   • [MiningBlock]            — one row in the ledger (1 emission event)
///   • [myMiningStatsProvider]  — FutureProvider for the dashboard chip
///   • [myMiningBlocksProvider] — FutureProvider for the ledger list view
///
/// Why a separate repo (vs economy_repository): the ledger has its own
/// shape (block_hash, halving_epoch, action_type) that doesn't belong
/// in the coin-transactions model. Keeping it isolated avoids leaking
/// crypto-adjacent terminology into the rest of the app.
class MiningStats {
  const MiningStats({
    required this.totalBlocksMined,
    required this.totalCoinsMined,
    required this.blocksLast24h,
    required this.blocksLast7d,
    this.lastMinedAt,
  });

  /// Lifetime block count — drives the global leaderboard position later.
  final int totalBlocksMined;

  /// Lifetime mined coins (engagement-earned only, IAP excluded by design).
  final int totalCoinsMined;

  /// Trailing 24h block count — used as the daily "you mined N blocks today"
  /// stat on the home companion card.
  final int blocksLast24h;

  /// Trailing 7d block count — used in the streak/momentum copy.
  final int blocksLast7d;

  /// Timestamp of the most recent mined block, or null for new users.
  final DateTime? lastMinedAt;

  /// Zero-state for the loading / unauth fall-through.
  static const empty = MiningStats(
    totalBlocksMined: 0,
    totalCoinsMined: 0,
    blocksLast24h: 0,
    blocksLast7d: 0,
  );
}

/// One row from the `mining_blocks` table. The block_hash + prev_block_hash
/// fields are exposed as opaque strings — the UI shows the first 8 chars
/// as a "block id" badge for transparency without leaking the chain math.
class MiningBlock {
  const MiningBlock({
    required this.blockHeight,
    required this.blockHash,
    required this.actionType,
    required this.rewardCoins,
    required this.multiplier,
    required this.minedAt,
    this.actionRef,
  });

  final int blockHeight;
  final String blockHash;
  final String actionType;
  final String? actionRef;
  final int rewardCoins;
  final double multiplier;
  final DateTime minedAt;

  /// First 8 chars of the hash — the "block id" badge in the ledger UI.
  String get shortHash =>
      blockHash.length >= 8 ? blockHash.substring(0, 8) : blockHash;

  /// Display-friendly label for the action. Maps the wire action_type to
  /// a human bucket the user understands; raw codes stay in actionType.
  String get actionLabel => switch (actionType) {
        'power_claim' => 'POWER',
        'wheel_spin' || 'wheel_spin_paid' => 'WHEEL',
        'scratch_reveal' => 'SCRATCH',
        'shootout_goal' => 'SHOOTOUT',
        'pick_win' => 'PICK',
        'quiz_completed' => 'QUIZ',
        'daily_login' => 'DAILY',
        'welcome_bonus' => 'WELCOME',
        'first_win_bonus' => 'FIRST WIN',
        'referral_referrer' || 'referral_referred' => 'REFERRAL',
        'ad_watched' => 'AD BOOST',
        'bp_tier_claim' => 'BATTLE PASS',
        _ => 'BLOCK',
      };
}

/// Streams the aggregate mining stats for the signed-in user via
/// `v_user_mining_stats`. Fail-soft: returns empty stats on RLS / network
/// blips so the dashboard always renders.
final myMiningStatsProvider =
    FutureProvider.autoDispose<MiningStats>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) return MiningStats.empty;

  try {
    final row = await supabase
        .from('v_user_mining_stats')
        .select(
          'total_blocks_mined, total_coins_mined, last_mined_at, '
          'blocks_last_24h, blocks_last_7d',
        )
        .eq('user_id', userId)
        .maybeSingle();

    if (row == null) return MiningStats.empty;

    return MiningStats(
      totalBlocksMined: (row['total_blocks_mined'] as num?)?.toInt() ?? 0,
      totalCoinsMined: (row['total_coins_mined'] as num?)?.toInt() ?? 0,
      blocksLast24h: (row['blocks_last_24h'] as num?)?.toInt() ?? 0,
      blocksLast7d: (row['blocks_last_7d'] as num?)?.toInt() ?? 0,
      lastMinedAt: row['last_mined_at'] is String
          ? DateTime.tryParse(row['last_mined_at'] as String)?.toLocal()
          : null,
    );
  } on PostgrestException {
    return MiningStats.empty;
  }
});

/// Streams the most recent N blocks for the signed-in user. Default 30
/// = roughly a day of mining for an active user. The ledger view widget
/// uses this to render the cascading list.
final myMiningBlocksProvider =
    FutureProvider.autoDispose.family<List<MiningBlock>, int>(
        (ref, limit) async {
  final supabase = ref.watch(supabaseClientProvider);
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) return const <MiningBlock>[];

  try {
    final rows = await supabase
        .from('mining_blocks')
        .select(
          'block_height, block_hash, action_type, action_ref, '
          'reward_coins, multiplier, mined_at',
        )
        .eq('user_id', userId)
        .order('mined_at', ascending: false)
        .limit(limit);

    final list = (rows as List<dynamic>).cast<Map<String, dynamic>>();
    return list
        .map(
          (r) => MiningBlock(
            blockHeight: (r['block_height'] as num?)?.toInt() ?? 0,
            blockHash: (r['block_hash'] as String?) ?? '',
            actionType: (r['action_type'] as String?) ?? 'unknown',
            actionRef: r['action_ref'] as String?,
            rewardCoins: (r['reward_coins'] as num?)?.toInt() ?? 0,
            multiplier: (r['multiplier'] as num?)?.toDouble() ?? 1.0,
            minedAt: DateTime.tryParse(r['mined_at'] as String? ?? '')
                    ?.toLocal() ??
                DateTime.now(),
          ),
        )
        .toList(growable: false);
  } on PostgrestException {
    return const <MiningBlock>[];
  }
});
