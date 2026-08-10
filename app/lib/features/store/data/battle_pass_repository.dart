import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

/// v17 P1-4 — WC2026 Battle Pass repository.
///
/// Wraps the 0106 schema:
///   - battle_passes  (1 active row at a time during WC2026 window)
///   - battle_pass_tiers (60 ordered tiers per pass)
///   - user_battle_pass (per-user XP / claim state)
///
/// Auth + premium status is the single source of truth on the server. The
/// client mirror returned here is read-only for display; mutations go
/// through the [claimTier] / [unlockPremium] RPC paths which are
/// SECURITY DEFINER on the DB.
class BattlePassRepository {
  BattlePassRepository(this._ref);
  final Ref _ref;

  /// Loads the currently active pass. Returns null when no pass is in
  /// its [starts_at, ends_at] window (e.g. pre-WC2026 launch).
  ///
  /// v18.3.72 — ce docstring décrivait déjà ce comportement, mais la requête
  /// ne filtrait QUE `is_active`. Le pass WC2026, terminé le 19 juillet et
  /// resté actif en base, restait donc affiché en boutique. Le filtre de
  /// fenêtre est maintenant écrit, comme annoncé.
  ///
  /// Ce filtre est un filtre d'AFFICHAGE, pas une garantie : l'horloge vient
  /// du téléphone. La règle qui compte vit côté serveur — `0177` a mis la
  /// même borne dans `unlock_battle_pass_premium`, en miroir de
  /// `claim_battle_pass_tier` qui l'avait déjà. Une règle d'économie vérifiée
  /// par le client n'est pas une règle.
  Future<BattlePass?> loadActivePass() async {
    final client = _ref.read(supabaseClientProvider);
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final row = await client
        .from('battle_passes')
        .select('id, code, name_fr, name_en, name_ar, description_fr, '
            'starts_at, ends_at, total_tiers, iap_sku, iap_price_usd')
        .eq('is_active', true)
        .lte('starts_at', nowIso)
        .gte('ends_at', nowIso)
        .order('starts_at', ascending: false)
        .limit(1)
        .maybeSingle();
    if (row == null) return null;
    return BattlePass.fromJson(row);
  }

  /// Loads all 60 tier definitions for a pass. Sorted by tier_number.
  Future<List<BattlePassTier>> loadTiers(String passId) async {
    final client = _ref.read(supabaseClientProvider);
    final rows = await client
        .from('battle_pass_tiers')
        .select('id, pass_id, tier_number, xp_required, free_reward, '
            'premium_reward')
        .eq('pass_id', passId)
        .order('tier_number', ascending: true);
    return (rows as List)
        .map((r) => BattlePassTier.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  /// Loads the current user's progress on the active pass.
  /// Returns null if the user hasn't accumulated XP yet.
  Future<UserBattlePass?> loadUserProgress(String passId) async {
    final client = _ref.read(supabaseClientProvider);
    final userId = client.auth.currentUser?.id;
    if (userId == null) return null;

    final row = await client
        .from('user_battle_pass')
        .select('id, user_id, pass_id, current_xp, current_tier, '
            'is_premium, premium_purchased_at, free_claimed_tiers, '
            'premium_claimed_tiers')
        .eq('user_id', userId)
        .eq('pass_id', passId)
        .maybeSingle();
    if (row == null) return null;
    return UserBattlePass.fromJson(row);
  }

  /// Claims a tier on either the free or premium track.
  /// Throws [BattlePassException] for predictable error states.
  Future<BattlePassClaim> claimTier({
    required int tier,
    required String track,
  }) async {
    final client = _ref.read(supabaseClientProvider);
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw const BattlePassException('not_authenticated');
    try {
      final response = await client.rpc<dynamic>(
        'claim_battle_pass_tier',
        params: {'p_user_id': userId, 'p_tier': tier, 'p_track': track},
      );
      if (response is Map) {
        final reward = response['reward'] as Map<String, dynamic>?;
        final coins = (response['coins_credited'] as num?)?.toInt() ?? 0;
        return BattlePassClaim(
          tier: tier,
          track: track,
          reward: reward,
          coinsCredited: coins,
        );
      }
      throw const BattlePassException('unexpected_response');
    } on Object catch (e) {
      final msg = e.toString();
      if (msg.contains('TIER_NOT_REACHED')) {
        throw const BattlePassException('tier_not_reached');
      }
      if (msg.contains('PREMIUM_LOCKED')) {
        throw const BattlePassException('premium_locked');
      }
      if (msg.contains('ALREADY_CLAIMED')) {
        throw const BattlePassException('already_claimed');
      }
      if (msg.contains('NO_ACTIVE_PASS')) {
        throw const BattlePassException('no_active_pass');
      }
      rethrow;
    }
  }
}

/// Pass catalog row.
class BattlePass {
  const BattlePass({
    required this.id,
    required this.code,
    required this.nameFr,
    required this.nameEn,
    required this.totalTiers,
    required this.startsAt,
    required this.endsAt,
    this.nameAr,
    this.descriptionFr,
    this.iapSku,
    this.iapPriceUsd,
  });

  factory BattlePass.fromJson(Map<String, dynamic> json) => BattlePass(
        id: json['id'] as String,
        code: json['code'] as String,
        nameFr: json['name_fr'] as String,
        nameEn: json['name_en'] as String,
        nameAr: json['name_ar'] as String?,
        descriptionFr: json['description_fr'] as String?,
        startsAt: DateTime.parse(json['starts_at'] as String),
        endsAt: DateTime.parse(json['ends_at'] as String),
        totalTiers: (json['total_tiers'] as num).toInt(),
        iapSku: json['iap_sku'] as String?,
        iapPriceUsd: (json['iap_price_usd'] as num?)?.toDouble(),
      );

  final String id;
  final String code;
  final String nameFr;
  final String nameEn;
  final String? nameAr;
  final String? descriptionFr;
  final DateTime startsAt;
  final DateTime endsAt;
  final int totalTiers;
  final String? iapSku;
  final double? iapPriceUsd;

  Duration get remaining {
    final now = DateTime.now();
    if (endsAt.isBefore(now)) return Duration.zero;
    return endsAt.difference(now);
  }
}

/// One tier of a battle pass — defines free + premium reward shape.
class BattlePassTier {
  const BattlePassTier({
    required this.id,
    required this.passId,
    required this.tierNumber,
    required this.xpRequired,
    this.freeReward,
    this.premiumReward,
  });

  factory BattlePassTier.fromJson(Map<String, dynamic> json) => BattlePassTier(
        id: json['id'] as String,
        passId: json['pass_id'] as String,
        tierNumber: (json['tier_number'] as num).toInt(),
        xpRequired: (json['xp_required'] as num).toInt(),
        freeReward: json['free_reward'] as Map<String, dynamic>?,
        premiumReward: json['premium_reward'] as Map<String, dynamic>?,
      );

  final String id;
  final String passId;
  final int tierNumber;
  final int xpRequired;
  final Map<String, dynamic>? freeReward;
  final Map<String, dynamic>? premiumReward;

  bool get isMilestone => tierNumber % 10 == 0 || tierNumber == 60;
  bool get isLegendary => tierNumber == 60;
  bool get hasPremiumCosmetic =>
      premiumReward != null &&
      (premiumReward!['cosmetic_pack'] != null ||
          premiumReward!['badge_code'] != null);
}

/// User's progress + claim state.
class UserBattlePass {
  const UserBattlePass({
    required this.id,
    required this.userId,
    required this.passId,
    required this.currentXp,
    required this.currentTier,
    required this.isPremium,
    required this.freeClaimedTiers,
    required this.premiumClaimedTiers,
    this.premiumPurchasedAt,
  });

  factory UserBattlePass.fromJson(Map<String, dynamic> json) => UserBattlePass(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        passId: json['pass_id'] as String,
        currentXp: (json['current_xp'] as num).toInt(),
        currentTier: (json['current_tier'] as num).toInt(),
        isPremium: json['is_premium'] as bool? ?? false,
        premiumPurchasedAt: _parseTs(json['premium_purchased_at']),
        freeClaimedTiers:
            ((json['free_claimed_tiers'] as List?) ?? const <dynamic>[])
                .map((e) => (e as num).toInt())
                .toList(),
        premiumClaimedTiers:
            ((json['premium_claimed_tiers'] as List?) ?? const <dynamic>[])
                .map((e) => (e as num).toInt())
                .toList(),
      );

  final String id;
  final String userId;
  final String passId;
  final int currentXp;
  final int currentTier;
  final bool isPremium;
  final DateTime? premiumPurchasedAt;
  final List<int> freeClaimedTiers;
  final List<int> premiumClaimedTiers;

  bool isFreeClaimed(int tier) => freeClaimedTiers.contains(tier);
  bool isPremiumClaimed(int tier) => premiumClaimedTiers.contains(tier);

  static DateTime? _parseTs(Object? raw) {
    if (raw is String) return DateTime.tryParse(raw)?.toLocal();
    return null;
  }
}

class BattlePassClaim {
  const BattlePassClaim({
    required this.tier,
    required this.track,
    required this.reward,
    required this.coinsCredited,
  });
  final int tier;
  final String track;
  final Map<String, dynamic>? reward;
  final int coinsCredited;
}

class BattlePassException implements Exception {
  const BattlePassException(this.code);
  final String code;
  @override
  String toString() => 'BattlePassException($code)';
}

final battlePassRepositoryProvider = Provider<BattlePassRepository>((ref) {
  return BattlePassRepository(ref);
});

/// Loads the active pass + user progress + tiers as a single AsyncValue.
final activeBattlePassProvider =
    FutureProvider.autoDispose<BattlePassBundle?>((ref) async {
  final repo = ref.read(battlePassRepositoryProvider);
  final pass = await repo.loadActivePass();
  if (pass == null) return null;
  final tiers = await repo.loadTiers(pass.id);
  final progress = await repo.loadUserProgress(pass.id);
  return BattlePassBundle(pass: pass, tiers: tiers, progress: progress);
});

/// Bundle returned by the active provider.
class BattlePassBundle {
  const BattlePassBundle({
    required this.pass,
    required this.tiers,
    this.progress,
  });
  final BattlePass pass;
  final List<BattlePassTier> tiers;
  final UserBattlePass? progress;

  /// Convenience: tier the user is currently sitting at (0 if no progress).
  int get currentTier => progress?.currentTier ?? 0;

  /// XP toward next tier (0 if at max).
  double progressToNextTier() {
    final cur = currentTier;
    if (cur >= pass.totalTiers) return 1;
    if (cur == 0) {
      final t1 = tiers.isNotEmpty ? tiers.first.xpRequired : 1;
      return ((progress?.currentXp ?? 0) / t1).clamp(0.0, 1.0);
    }
    final curTier =
        tiers.firstWhere((t) => t.tierNumber == cur, orElse: () => tiers.first);
    final nextTier =
        tiers.firstWhere((t) => t.tierNumber == cur + 1, orElse: () => curTier);
    final span = nextTier.xpRequired - curTier.xpRequired;
    if (span <= 0) return 1;
    final delta = (progress?.currentXp ?? 0) - curTier.xpRequired;
    return (delta / span).clamp(0.0, 1.0);
  }
}
