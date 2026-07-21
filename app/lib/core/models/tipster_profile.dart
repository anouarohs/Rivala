import 'package:flutter/foundation.dart';

// ─── TipsterProfile model ────────────────────────────────────────────────────

@immutable
class TipsterProfile {
  const TipsterProfile({
    required this.userId,
    required this.username,
    required this.displayName,
    required this.isVerified,
    required this.totalPicks,
    required this.picksWon,
    required this.picksLost,
    required this.picksVoid,
    required this.currentStreak,
    required this.bestStreak,
    required this.followersCount, // Computed at query time
    required this.isFollowedByMe,
    this.avatarUrl,
    this.avatarId,
    this.countryCode,
    this.pitch,
    this.telegramUrl,
    this.whatsappUrl,
    this.snapHandle,
    this.websiteUrl,
    this.verifiedAt,
    this.winRate7d,
    this.winRate30d,
    this.winRateLifetime,
    this.roi7d,
    this.roi30d,
    this.roiLifetime,
    this.avgPickLeadTimeMinutes,
    this.trustScoreSnapshot,
    this.activatedAt,
    this.lastRecomputeAt,
    this.tipsterXp,
    this.tipsterLevel,
    // Joined from profiles
    this.role,
    this.division,
    this.xp,
    this.premiumUntil,
    this.recentForm,
  });
  // ── Factory ───────────────────────────────────────────────────────────────

  factory TipsterProfile.fromJson(
    Map<String, dynamic> json, {
    bool isFollowedByMe = false,
  }) {
    final profile = json['profiles'] as Map<String, dynamic>? ?? {};
    return TipsterProfile(
      userId: json['user_id'] as String,
      username: profile['username'] as String? ?? '',
      displayName: profile['display_name'] as String? ??
          profile['username'] as String? ??
          '',
      avatarUrl: profile['avatar_url'] as String?,
      avatarId: profile['avatar_id'] as String?,
      countryCode: profile['country_code'] as String?,
      pitch: json['pitch'] as String?,
      telegramUrl: json['telegram_url'] as String?,
      whatsappUrl: json['whatsapp_url'] as String?,
      snapHandle: json['snap_handle'] as String?,
      websiteUrl: json['website_url'] as String?,
      isVerified: json['is_verified'] as bool? ?? false,
      verifiedAt: json['verified_at'] != null
          ? DateTime.parse(json['verified_at'] as String)
          : null,
      winRate7d: (json['win_rate_7d'] as num?)?.toDouble(),
      winRate30d: (json['win_rate_30d'] as num?)?.toDouble(),
      winRateLifetime: (json['win_rate_lifetime'] as num?)?.toDouble(),
      roi7d: (json['roi_7d'] as num?)?.toDouble(),
      roi30d: (json['roi_30d'] as num?)?.toDouble(),
      roiLifetime: (json['roi_lifetime'] as num?)?.toDouble(),
      avgPickLeadTimeMinutes: json['avg_pick_lead_time_minutes'] as int?,
      totalPicks: json['total_picks'] as int? ?? 0,
      picksWon: json['picks_won'] as int? ?? 0,
      picksLost: json['picks_lost'] as int? ?? 0,
      picksVoid: json['picks_void'] as int? ?? 0,
      currentStreak: json['current_streak'] as int? ?? 0,
      bestStreak: json['best_streak'] as int? ?? 0,
      followersCount: json['followers_count'] as int? ?? 0,
      trustScoreSnapshot: (json['trust_score_snapshot'] as num?)?.toDouble(),
      activatedAt: json['activated_at'] != null
          ? DateTime.parse(json['activated_at'] as String)
          : null,
      lastRecomputeAt: json['last_recompute_at'] != null
          ? DateTime.parse(json['last_recompute_at'] as String)
          : null,
      tipsterXp: (json['tipster_xp'] as num?)?.toInt(),
      tipsterLevel: (json['tipster_level'] as num?)?.toInt(),
      role: profile['role'] as String?,
      division: profile['division'] as String?,
      xp: profile['xp'] as int?,
      premiumUntil: profile['premium_until'] != null
          ? DateTime.tryParse(profile['premium_until'] as String)
          : null,
      isFollowedByMe: isFollowedByMe,
      recentForm: json['recent_form'] as String?,
    );
  }

  final String userId;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String? avatarId;
  final String? countryCode;

  /// v18.3.17 B10 — active-premium timestamp from `profiles.premium_until`.
  final DateTime? premiumUntil;

  /// True when this tipster has active Rivala Premium. Premium is a
  /// subscription (`premium_until > now()`), NOT a role — B10 fix (the old
  /// `role == 'premium'` was dead code: no role value is 'premium').
  bool get isPremium => premiumUntil?.isAfter(DateTime.now()) ?? false;

  // Tipster-specific
  final String? pitch;
  final String? telegramUrl;
  final String? whatsappUrl;
  final String? snapHandle;
  final String? websiteUrl;
  final bool isVerified;
  final DateTime? verifiedAt;

  // Stats
  final double? winRate7d;
  final double? winRate30d;
  final double? winRateLifetime;
  final double? roi7d;
  final double? roi30d;
  final double? roiLifetime;
  final int? avgPickLeadTimeMinutes;
  final int totalPicks;
  final int picksWon;
  final int picksLost;
  final int picksVoid;
  final int currentStreak;
  final int bestStreak;
  final int followersCount;
  final double? trustScoreSnapshot;
  final DateTime? activatedAt;
  final DateTime? lastRecomputeAt;

  // Tipster prestige (S73.1). Server is authoritative; tipsterLevel is
  // GENERATED in `tipster_profiles` (migration 0059).
  final int? tipsterXp;
  final int? tipsterLevel;

  // From profiles join
  final String? role;
  final String? division;
  final int? xp;

  // Not in DB, computed at query time
  final bool isFollowedByMe;

  // Recent form string e.g. "WWLWWWDWWL" — derived from picks history
  final String? recentForm;

  // ── Computed ──────────────────────────────────────────────────────────────

  String get flag {
    if (countryCode == null || countryCode!.isEmpty) return '';
    return countryCode!.toUpperCase().replaceAllMapped(
          RegExp('[A-Z]'),
          (m) => String.fromCharCode(m.group(0)!.codeUnitAt(0) + 127397),
        );
  }

  String get divisionLabel {
    switch (division) {
      case 'rookie':
        return 'Rookie';
      case 'starter':
        return 'Starter';
      case 'captain':
        return 'Captain';
      case 'ultra':
        return 'Ultra';
      case 'elite':
        return 'Elite';
      case 'legend':
        return 'Legend';
      case 'icon':
        return 'Icon';
      default:
        return '';
    }
  }

  String get roleLabel {
    switch (role) {
      case 'verified_tipster':
        return 'Verified Tipster';
      case 'tipster':
        return 'Tipster';
      case 'founder':
        return 'Founder';
      case 'sponsor':
        return 'Sponsor';
      case 'premium':
        return 'Premium';
      default:
        return '';
    }
  }

  bool get isVerifiedTipster => role == 'verified_tipster';

  String get winRateDisplay {
    final wr = winRateLifetime;
    if (wr == null) return '—';
    return '${wr.toStringAsFixed(0)}%';
  }

  String get roiDisplay {
    final r = roiLifetime;
    if (r == null) return '—';
    final sign = r >= 0 ? '+' : '';
    return '$sign${r.toStringAsFixed(1)}%';
  }

  String get picksDisplay => totalPicks > 0 ? '$totalPicks picks' : '—';

  TipsterProfile copyWith({
    bool? isFollowedByMe,
    int? followersCount,
    String? avatarId,
    String? recentForm,
  }) {
    return TipsterProfile(
      userId: userId,
      username: username,
      displayName: displayName,
      avatarUrl: avatarUrl,
      avatarId: avatarId ?? this.avatarId,
      countryCode: countryCode,
      pitch: pitch,
      telegramUrl: telegramUrl,
      whatsappUrl: whatsappUrl,
      snapHandle: snapHandle,
      websiteUrl: websiteUrl,
      isVerified: isVerified,
      verifiedAt: verifiedAt,
      winRate7d: winRate7d,
      winRate30d: winRate30d,
      winRateLifetime: winRateLifetime,
      roi7d: roi7d,
      roi30d: roi30d,
      roiLifetime: roiLifetime,
      avgPickLeadTimeMinutes: avgPickLeadTimeMinutes,
      totalPicks: totalPicks,
      picksWon: picksWon,
      picksLost: picksLost,
      picksVoid: picksVoid,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      followersCount: followersCount ?? this.followersCount,
      trustScoreSnapshot: trustScoreSnapshot,
      activatedAt: activatedAt,
      lastRecomputeAt: lastRecomputeAt,
      tipsterXp: tipsterXp,
      tipsterLevel: tipsterLevel,
      role: role,
      division: division,
      xp: xp,
      isFollowedByMe: isFollowedByMe ?? this.isFollowedByMe,
      recentForm: recentForm ?? this.recentForm,
    );
  }
}

// ─── LeaderboardEntry model ───────────────────────────────────────────────────

@immutable
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.userId,
    required this.username,
    required this.displayName,
    required this.points,
    required this.winRate,
    required this.picksCount,
    this.avatarUrl,
    this.avatarId,
    this.countryCode,
    this.division,
    this.role,
    this.premiumUntil,
    this.badgeKey,
    this.period,
  });
  factory LeaderboardEntry.fromJson(Map<String, dynamic> json, int rank) {
    return LeaderboardEntry(
      rank: rank,
      userId: json['user_id'] as String,
      username: json['username'] as String? ?? '',
      displayName:
          json['display_name'] as String? ?? json['username'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      avatarId: json['avatar_id'] as String?,
      countryCode: json['country_code'] as String?,
      division: json['division'] as String?,
      role: json['role'] as String?,
      premiumUntil: json['premium_until'] != null
          ? DateTime.tryParse(json['premium_until'] as String)
          : null,
      points: (json['points'] as num?)?.toDouble() ?? 0.0,
      // S116 — read `win_rate` / `picks_count`: those are the real columns of
      // `leaderboard_snapshots` (0011:12-13) and exactly what the SELECT asks
      // for (tipster_repository.dart:108-109). This factory used to read
      // `win_rate_lifetime` / `total_picks` — keys absent from the response —
      // so EVERY leaderboard row showed 0 % and 0 picks in production.
      // The `_lifetime`/`total_` names are kept as a fallback because the
      // tipster-profile payload does use them.
      winRate: (json['win_rate'] as num?)?.toDouble() ??
          (json['win_rate_lifetime'] as num?)?.toDouble() ??
          0.0,
      picksCount:
          json['picks_count'] as int? ?? json['total_picks'] as int? ?? 0,
      badgeKey: json['badge_key'] as String?,
      period: json['period'] as String?,
    );
  }

  final int rank;
  final String userId;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String? avatarId;
  final String? countryCode;
  final String? division;
  final String? role;
  final DateTime? premiumUntil;
  final double points;
  final double winRate;
  final int picksCount;
  final String? badgeKey;
  final String? period; // 'weekly' | 'monthly' | 'season'

  /// v18.3.37 — identity truths for [IdentityRow]. Verified comes from the
  /// role flipped by the 0142 promotion engine; premium = premium_until
  /// (the B10 lesson: NEVER role=='premium').
  bool get isVerified => role == 'verified_tipster';
  bool get isPremium => premiumUntil?.isAfter(DateTime.now()) ?? false;

  // S102 GAP-7 — dead emoji-flag + rankMedal getters purged (zero usages;
  // flags render via CountryFlag SVG, ranks via IdentityRow/PremiumChip).
}
