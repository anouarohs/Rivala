import 'package:flutter/foundation.dart';

/// Lifecycle status of a TOTW week. Mirrors the `status` CHECK in
/// migration 0064. The Flutter UI only ever reacts to two of them
/// (`voting`, `announced`) — the cron-side states (`nominating`,
/// `archived`) are not surfaced to end users, but we model them so a
/// future admin dashboard can render them without a follow-up enum.
enum TotwWeekStatus {
  nominating,
  voting,
  announced,
  archived;

  static TotwWeekStatus fromString(String? value) {
    switch (value) {
      case 'nominating':
        return TotwWeekStatus.nominating;
      case 'voting':
        return TotwWeekStatus.voting;
      case 'announced':
        return TotwWeekStatus.announced;
      case 'archived':
        return TotwWeekStatus.archived;
      default:
        // Unknown status → treat as archived so we never accidentally
        // unlock the voting UI on a stale read.
        return TotwWeekStatus.archived;
    }
  }

  String get wire => name;

  bool get isVoting => this == TotwWeekStatus.voting;
  bool get isAnnounced => this == TotwWeekStatus.announced;
}

/// One TOTW week row, projected from `get_current_totw_week_v1`.
@immutable
class TotwWeek {
  const TotwWeek({
    required this.weekId,
    required this.yearIso,
    required this.weekIso,
    required this.status,
    required this.votingOpenAt,
    required this.votingCloseAt,
    this.winnerAnnouncedAt,
    this.winnerUserId,
  });

  factory TotwWeek.fromJson(Map<String, dynamic> json) {
    return TotwWeek(
      weekId: json['week_id'] as String? ?? '',
      yearIso: (json['year_iso'] as num?)?.toInt() ?? 0,
      weekIso: (json['week_iso'] as num?)?.toInt() ?? 0,
      status: TotwWeekStatus.fromString(json['status'] as String?),
      votingOpenAt: _tryDate(json['voting_open_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      votingCloseAt: _tryDate(json['voting_close_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      winnerAnnouncedAt: _tryDate(json['winner_announced_at']),
      winnerUserId: json['winner_user_id'] as String?,
    );
  }

  final String weekId;
  final int yearIso;
  final int weekIso;
  final TotwWeekStatus status;
  final DateTime votingOpenAt;
  final DateTime votingCloseAt;
  final DateTime? winnerAnnouncedAt;
  final String? winnerUserId;

  bool get isVotingOpen {
    if (!status.isVoting) return false;
    final now = DateTime.now().toUtc();
    return now.isAfter(votingOpenAt) && now.isBefore(votingCloseAt);
  }

  /// Time left in the voting window, clamped to non-negative.
  /// LAW-31 friendly: callers that animate a countdown should compute
  /// this once per second on a Ticker, not on every build.
  Duration get timeLeftToVote {
    final now = DateTime.now().toUtc();
    final diff = votingCloseAt.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  static DateTime? _tryDate(Object? raw) {
    if (raw is String) return DateTime.tryParse(raw);
    if (raw is DateTime) return raw.toUtc();
    return null;
  }
}

/// One nominee row, projected from `get_totw_nominees_v1`.
@immutable
class TotwNominee {
  const TotwNominee({
    required this.position,
    required this.tipsterId,
    required this.username,
    required this.displayName,
    required this.totalWeight,
    required this.votesCount,
    this.avatarUrl,
    this.countryCode,
    this.tipsterXp = 0,
    this.tipsterLevel = 1,
    this.trustScore,
    this.picksCountWeek = 0,
    this.winRateWeek,
  });

  factory TotwNominee.fromJson(Map<String, dynamic> json) {
    return TotwNominee(
      position: (json['position'] as num?)?.toInt() ?? 0,
      tipsterId: json['tipster_id'] as String? ?? '',
      username: json['tipster_username'] as String? ?? '',
      displayName: (json['tipster_display_name'] as String?) ??
          (json['tipster_username'] as String?) ??
          '',
      avatarUrl: json['tipster_avatar_url'] as String?,
      countryCode: json['tipster_country_code'] as String?,
      tipsterXp: (json['tipster_xp'] as num?)?.toInt() ?? 0,
      tipsterLevel: (json['tipster_level'] as num?)?.toInt() ?? 1,
      trustScore: (json['trust_score'] as num?)?.toDouble(),
      picksCountWeek: (json['picks_count_week'] as num?)?.toInt() ?? 0,
      winRateWeek: (json['win_rate_week'] as num?)?.toDouble(),
      totalWeight: (json['total_weight'] as num?)?.toInt() ?? 0,
      votesCount: (json['votes_count'] as num?)?.toInt() ?? 0,
    );
  }

  final int position;
  final String tipsterId;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String? countryCode;
  final int tipsterXp;
  final int tipsterLevel;
  final double? trustScore;
  final int picksCountWeek;
  final double? winRateWeek;
  final int totalWeight;
  final int votesCount;

  /// Display name with `@` fallback when display_name is empty.
  String get visibleName => displayName.isNotEmpty ? displayName : '@$username';
}

/// Result of `vote_totw_v1`. Carries every documented error code from
/// the SECURITY DEFINER RPC so the caller can switch on a typed value
/// instead of raw `Map<String, dynamic>` keys.
///
/// Documented error codes (kept locked-step with migration 0064):
///   * NOT_AUTHENTICATED   — caller has no JWT
///   * CANNOT_VOTE_SELF    — voter == nominee
///   * NO_ACTIVE_VOTE      — no week currently in 'voting' status
///   * NOT_A_NOMINEE       — the tipster is not in this week's top 5
///   * DIVISION_TOO_LOW    — voter is below Captain (anti-spam gate)
@immutable
class TotwVoteResult {
  const TotwVoteResult({
    required this.success,
    this.weekId,
    this.tipsterId,
    this.weight,
    this.votingCloseAt,
    this.errorCode,
    this.minDivision,
  });

  factory TotwVoteResult.fromJson(Map<String, dynamic> json) {
    return TotwVoteResult(
      success: json['success'] == true,
      weekId: json['week_id'] as String?,
      tipsterId: json['tipster_id'] as String?,
      weight: (json['weight'] as num?)?.toInt(),
      votingCloseAt: _tryDate(json['voting_close_at']),
      errorCode: json['code'] as String?,
      minDivision: json['min_division'] as String?,
    );
  }

  final bool success;
  final String? weekId;
  final String? tipsterId;
  final int? weight;
  final DateTime? votingCloseAt;
  final String? errorCode;
  final String? minDivision;

  static DateTime? _tryDate(Object? raw) {
    if (raw is String) return DateTime.tryParse(raw);
    if (raw is DateTime) return raw.toUtc();
    return null;
  }
}

/// One vote the viewer has cast this week (from `get_my_totw_vote_v1`).
@immutable
class TotwMyVote {
  const TotwMyVote({
    required this.tipsterId,
    required this.weight,
    required this.votedAt,
  });

  factory TotwMyVote.fromJson(Map<String, dynamic> json) {
    return TotwMyVote(
      tipsterId: json['tipster_id'] as String? ?? '',
      weight: (json['weight'] as num?)?.toInt() ?? 0,
      votedAt: DateTime.tryParse(json['voted_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  final String tipsterId;
  final int weight;
  final DateTime votedAt;
}
