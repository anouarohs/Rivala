import 'package:easy_localization/easy_localization.dart';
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
  String get actionLabel {
    // v18.3.44 — routes through the EXISTING localized keys
    // profile.match_log.actions.* (fr/en/ar) instead of a hardcoded EN
    // map that bypassed i18n (caught by the hardened copy_audit).
    final key = switch (actionType) {
      'wheel_spin' || 'wheel_spin_paid' => 'wheel_spin',
      'referral_referrer' || 'referral_referred' => 'referral',
      'power_claim' ||
      'scratch_reveal' ||
      'shootout_goal' ||
      'pick_win' ||
      'quiz_completed' ||
      'daily_login' ||
      'welcome_bonus' ||
      'first_win_bonus' ||
      'ad_watched' ||
      'network_boost' ||
      'bp_tier_claim' =>
        actionType,
      _ => 'unknown',
    };
    return 'profile.match_log.actions.$key'.tr();
  }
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

/// v18.2.10 P0.3 — Halving + Network Boost dashboard snapshot.
///
/// Read once per home refresh from `get_mining_dashboard(p_user_id)` RPC
/// (migration 0124). One round-trip returns:
///   • Current halving epoch + total blocks mined globally
///   • Blocks remaining until next halving (drives the progress bar)
///   • Current vs next genesis reward (drives the "rate now / after halving"
///     copy)
///   • User's `mining_network_boost` (1.0..1.5) from confirmed referrals
///   • Confirmed referrals count (display only — already exposed via stats
///     elsewhere, dup'd here to avoid an extra fetch)
class MiningDashboard {
  const MiningDashboard({
    required this.networkBoost,
    required this.confirmedReferrals,
    required this.currentEpoch,
    required this.blocksToNextHalving,
    required this.halvingPeriod,
    required this.currentGenesisReward,
    required this.nextGenesisReward,
    required this.totalBlocksMined,
  });

  /// 1.000 (no boost) .. 1.500 (max +50%). Recomputed nightly by
  /// `cron_refresh_mining_boost()`.
  final double networkBoost;

  /// Number of confirmed referrals (completed_at IS NOT NULL).
  final int confirmedReferrals;

  /// Current halving epoch (0 = pre-halving genesis era).
  final int currentEpoch;

  /// How many blocks left in the current epoch.
  final int blocksToNextHalving;

  /// Total blocks per epoch (from feature_flag
  /// `mining_halving_period_blocks`, default 1 000 000).
  final int halvingPeriod;

  /// Current per-block genesis reward = floor(50 / 2^epoch), min 1.
  final int currentGenesisReward;

  /// Next per-block reward AFTER the upcoming halving.
  final int nextGenesisReward;

  /// Total blocks mined globally (the chain head). Drives social-proof
  /// "you're part of the bigger chain" feel.
  final int totalBlocksMined;

  /// Progress (0..1) toward the next halving.
  double get halvingProgress {
    if (halvingPeriod <= 0) return 0;
    final completed = halvingPeriod - blocksToNextHalving;
    return (completed / halvingPeriod).clamp(0.0, 1.0);
  }

  /// True when the user's referrals add a measurable boost.
  bool get hasNetworkBoost => networkBoost > 1.000;

  /// "+N%" — int percentage for compact display.
  int get boostPercent => ((networkBoost - 1.0) * 100).round();

  static const empty = MiningDashboard(
    networkBoost: 1,
    confirmedReferrals: 0,
    currentEpoch: 0,
    blocksToNextHalving: 1000000,
    halvingPeriod: 1000000,
    currentGenesisReward: 50,
    nextGenesisReward: 25,
    totalBlocksMined: 0,
  );
}

/// Streams the dashboard snapshot via `get_mining_dashboard` RPC.
/// One round-trip = network boost + epoch + halving progress + rate.
/// Fail-soft: empty dashboard on RLS / network / RPC-missing blips.
final miningDashboardProvider =
    FutureProvider.autoDispose<MiningDashboard>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) return MiningDashboard.empty;

  try {
    final raw = await supabase.rpc<dynamic>(
      'get_mining_dashboard',
      params: {'p_user_id': userId},
    );
    if (raw is! Map) return MiningDashboard.empty;
    final j = Map<String, dynamic>.from(raw);

    return MiningDashboard(
      networkBoost: (j['network_boost'] as num?)?.toDouble() ?? 1.0,
      confirmedReferrals: (j['confirmed_referrals'] as num?)?.toInt() ?? 0,
      currentEpoch: (j['current_epoch'] as num?)?.toInt() ?? 0,
      blocksToNextHalving:
          (j['blocks_to_next_halving'] as num?)?.toInt() ?? 1000000,
      halvingPeriod: (j['halving_period'] as num?)?.toInt() ?? 1000000,
      currentGenesisReward:
          (j['current_genesis_reward'] as num?)?.toInt() ?? 50,
      nextGenesisReward: (j['next_genesis_reward'] as num?)?.toInt() ?? 25,
      totalBlocksMined: (j['total_blocks_mined'] as num?)?.toInt() ?? 0,
    );
  } on PostgrestException {
    return MiningDashboard.empty;
  } on Object {
    // RPC not yet deployed in some environments — defensive.
    return MiningDashboard.empty;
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
