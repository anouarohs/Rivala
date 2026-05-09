import 'package:flutter/foundation.dart';

/// Three durations a tipster can buy when amplifying a public pending pick.
/// LAW-26: costs are server-authoritative (`amplify_pick_v1` migration
/// 0062). The Dart map mirrors them for UX previews; the actual debit is
/// the value returned by the RPC payload.
enum AmplifyDuration {
  oneHour(1, 200),
  sixHours(6, 800),
  twentyFourHours(24, 2500);

  const AmplifyDuration(this.hours, this.costCoins);

  final int hours;
  final int costCoins;

  /// `tipsters.amplify.tier_<suffix>.{title,description}` resolves through
  /// this suffix.
  String get i18nSuffix {
    switch (this) {
      case AmplifyDuration.oneHour:
        return '1h';
      case AmplifyDuration.sixHours:
        return '6h';
      case AmplifyDuration.twentyFourHours:
        return '24h';
    }
  }

  /// Push notification eligibility: 6h+ tiers send a single batched push
  /// to the tipster's followers.
  bool get pushEligible => hours >= 6;

  static AmplifyDuration? fromHours(int? hours) {
    switch (hours) {
      case 1:
        return AmplifyDuration.oneHour;
      case 6:
        return AmplifyDuration.sixHours;
      case 24:
        return AmplifyDuration.twentyFourHours;
      default:
        return null;
    }
  }
}

/// Active amplification row as returned by `get_active_amplified_picks_v1`
/// or read from `v_active_amplified_picks`. Used by the Home Featured
/// rail to render compact cards (avatar + level + match + countdown).
@immutable
class AmplifiedPick {
  const AmplifiedPick({
    required this.amplificationId,
    required this.predictionId,
    required this.tipsterId,
    required this.matchId,
    required this.matchKickoffAt,
    required this.expiresAt,
    required this.durationHours,
    required this.tipsterUsername,
    required this.tipsterDisplayName,
    required this.tipsterCountryCode,
    required this.matchHomeTeamName,
    required this.matchAwayTeamName,
    required this.pickType,
    required this.stakeCoins,
    required this.potentialReturn,
    required this.tipsterXp,
    required this.tipsterLevel,
    required this.pushEligible,
    this.tipsterAvatarUrl,
    this.pickValue,
  });

  factory AmplifiedPick.fromRpc(Map<String, dynamic> row) {
    return AmplifiedPick(
      amplificationId: row['amplification_id'] as String? ?? '',
      predictionId: row['prediction_id'] as String? ?? '',
      tipsterId: row['tipster_id'] as String? ?? '',
      tipsterUsername: row['tipster_username'] as String? ?? '',
      tipsterDisplayName:
          (row['tipster_display_name'] as String?) ??
          (row['tipster_username'] as String?) ??
          '',
      tipsterAvatarUrl: row['tipster_avatar_url'] as String?,
      tipsterCountryCode: row['tipster_country_code'] as String? ?? '',
      tipsterXp: (row['tipster_xp'] as num?)?.toInt() ?? 0,
      tipsterLevel: (row['tipster_level'] as num?)?.toInt() ?? 1,
      matchId: row['match_id'] as String? ?? '',
      matchKickoffAt: DateTime.tryParse(row['match_kickoff_at'] as String? ?? '')
          ?.toUtc() ??
          DateTime.now().toUtc(),
      matchHomeTeamName: row['match_home_team_name'] as String? ?? '',
      matchAwayTeamName: row['match_away_team_name'] as String? ?? '',
      pickType: row['pick_type'] as String? ?? '',
      pickValue: row['pick_value'] is Map<String, dynamic>
          ? row['pick_value'] as Map<String, dynamic>
          : (row['pick_value'] is Map
              ? (row['pick_value'] as Map).cast<String, dynamic>()
              : null),
      stakeCoins: (row['stake_coins'] as num?)?.toInt() ?? 0,
      potentialReturn: (row['potential_return'] as num?)?.toInt() ?? 0,
      durationHours: (row['duration_hours'] as num?)?.toInt() ?? 1,
      expiresAt: DateTime.tryParse(row['expires_at'] as String? ?? '')
          ?.toUtc() ??
          DateTime.now().toUtc(),
      pushEligible: row['push_eligible'] == true,
    );
  }

  final String amplificationId;
  final String predictionId;
  final String tipsterId;
  final String tipsterUsername;
  final String tipsterDisplayName;
  final String? tipsterAvatarUrl;
  final String tipsterCountryCode;
  final int tipsterXp;
  final int tipsterLevel;
  final String matchId;
  final DateTime matchKickoffAt;
  final String matchHomeTeamName;
  final String matchAwayTeamName;
  final String pickType;
  final Map<String, dynamic>? pickValue;
  final int stakeCoins;
  final int potentialReturn;
  final int durationHours;
  final DateTime expiresAt;
  final bool pushEligible;

  /// Hot pick visual sticker only on the longest tier (24h).
  bool get isHotTier => durationHours >= 24;

  /// Minutes left in the active window. Clamped to `[0, 24*60]`.
  int get minutesRemaining {
    final delta = expiresAt.difference(DateTime.now().toUtc());
    if (delta.isNegative) return 0;
    final minutes = delta.inMinutes;
    return minutes > 24 * 60 ? 24 * 60 : minutes;
  }

  /// True when the amplification window dies in the next 5 minutes — the
  /// rail card uses this to render an urgent "expires soon" pulse.
  bool get isExpiringSoon => minutesRemaining > 0 && minutesRemaining <= 5;
}

/// Structured response of `amplify_pick_v1`. Maps every error code the RPC
/// can return to a typed value the bottom sheet can branch on without
/// indexing into a `Map<String, dynamic>` at the callsite.
@immutable
class AmplifyPickResult {
  const AmplifyPickResult({
    required this.success,
    required this.cost,
    this.amplificationId,
    this.durationHours,
    this.startedAt,
    this.expiresAt,
    this.balanceAfter,
    this.extends_,
    this.pushEligible = false,
    this.errorCode,
    this.missingCoins,
    this.kickoffAt,
  });

  factory AmplifyPickResult.fromJson(Map<String, dynamic> json) {
    final success = json['success'] == true;
    return AmplifyPickResult(
      success: success,
      amplificationId: json['amplification_id'] as String?,
      durationHours: (json['duration_hours'] as num?)?.toInt(),
      cost: (json['cost'] as num?)?.toInt() ?? 0,
      startedAt: _tryDate(json['started_at']),
      expiresAt: _tryDate(json['expires_at']),
      balanceAfter: (json['balance_after'] as num?)?.toInt(),
      extends_: json['extends'] == true,
      pushEligible: json['push_eligible'] == true,
      errorCode: json['code'] as String?,
      missingCoins: (json['missing'] as num?)?.toInt(),
      kickoffAt: _tryDate(json['kickoff_at']),
    );
  }

  final bool success;
  final String? amplificationId;
  final int? durationHours;
  final int cost;
  final DateTime? startedAt;
  final DateTime? expiresAt;
  final int? balanceAfter;

  /// True when the call extended an existing active window rather than
  /// creating a fresh row. Drives the `success_toast_extend` copy.
  // Trailing underscore avoids Dart's reserved `extends` keyword.
  final bool? extends_;
  final bool pushEligible;
  final String? errorCode;
  final int? missingCoins;
  final DateTime? kickoffAt;

  static DateTime? _tryDate(Object? raw) {
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }
}
