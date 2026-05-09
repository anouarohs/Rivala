import 'package:flutter/foundation.dart';

/// The three follow tiers offered to a user on a tipster profile.
///
/// LAW-26: the costs / durations are mirrored from the server-side
/// constants inside `upgrade_follow_tier_v1` (migration 0060). The
/// server is the truth: if the server returns a different cost the UI
/// re-reads it from the response payload before debiting the
/// optimistic balance counter.
enum FollowTier {
  free,
  notify,
  priority;

  static FollowTier fromString(String? value) {
    switch (value) {
      case 'priority':
        return FollowTier.priority;
      case 'notify':
        return FollowTier.notify;
      default:
        return FollowTier.free;
    }
  }

  /// Server wire value. Must match the CHECK list in migration 0060.
  String get wire => name;

  /// Mirror of the server cost (coins / 30-day window).
  int get costCoins {
    switch (this) {
      case FollowTier.free:
        return 0;
      case FollowTier.notify:
        return 100;
      case FollowTier.priority:
        return 300;
    }
  }

  /// Days a paid window lasts. Currently uniform; here as a constant so
  /// future per-tier overrides land in one place.
  int get durationDays => this == FollowTier.free ? 0 : 30;

  /// Strict ordering used for "is X higher than Y" comparisons.
  int get rank {
    switch (this) {
      case FollowTier.free:
        return 0;
      case FollowTier.notify:
        return 1;
      case FollowTier.priority:
        return 2;
    }
  }

  /// `tipsters.follow.<tier>.title` etc. resolve via this suffix.
  String get i18nSuffix => name;
}

/// Snapshot of the signed-in viewer's follow relationship to a tipster.
@immutable
class FollowState {
  const FollowState({
    required this.tier,
    required this.isFollowed,
    this.activeUntil,
    this.totalCoinsPaidLifetime = 0,
  });

  factory FollowState.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const FollowState(tier: FollowTier.free, isFollowed: false);
    }
    final tierStr = json['tier'] as String?;
    final until = json['tier_active_until'];
    return FollowState(
      tier: FollowTier.fromString(tierStr),
      isFollowed: true,
      activeUntil: until is String ? DateTime.tryParse(until) : null,
      totalCoinsPaidLifetime:
          (json['total_coins_paid_lifetime'] as num?)?.toInt() ?? 0,
    );
  }

  /// Anonymous "no follow row" baseline.
  factory FollowState.unfollowed() =>
      const FollowState(tier: FollowTier.free, isFollowed: false);

  final FollowTier tier;
  final bool isFollowed;
  final DateTime? activeUntil;
  final int totalCoinsPaidLifetime;

  bool get isPaidActive {
    if (tier == FollowTier.free) return false;
    final until = activeUntil;
    return until != null && until.isAfter(DateTime.now());
  }

  /// Days remaining on the active paid window. `0` when no paid tier
  /// is active.
  int get daysRemaining {
    final until = activeUntil;
    if (until == null) return 0;
    final delta = until.difference(DateTime.now());
    if (delta.isNegative) return 0;
    return delta.inDays;
  }

  /// `true` when an upgrade to `target` would extend an existing paid
  /// window of the same tier (renewal) rather than open a fresh one.
  bool isRenewalOf(FollowTier target) =>
      tier == target && isPaidActive;
}

/// Structured result of `upgrade_follow_tier_v1`. Maps the JSON returned
/// by the RPC into a typed object so callers don't index into a
/// Map<String, dynamic> at every callsite.
@immutable
class FollowUpgradeResult {
  const FollowUpgradeResult({
    required this.success,
    required this.tier,
    required this.cost,
    this.balanceAfter,
    this.activeUntil,
    this.previousTier,
    this.kickbackAmount,
    this.isRenewal = false,
    this.errorCode,
    this.missingCoins,
  });

  factory FollowUpgradeResult.fromJson(Map<String, dynamic> json) {
    final success = json['success'] == true;
    final tierStr = json['tier'] as String?;
    final activeUntilStr = json['tier_active_until'];
    return FollowUpgradeResult(
      success: success,
      tier: FollowTier.fromString(tierStr),
      cost: (json['cost'] as num?)?.toInt() ?? 0,
      balanceAfter: (json['balance_after'] as num?)?.toInt(),
      activeUntil: activeUntilStr is String
          ? DateTime.tryParse(activeUntilStr)
          : null,
      previousTier: json['previous_tier'] is String
          ? FollowTier.fromString(json['previous_tier'] as String)
          : null,
      kickbackAmount: (json['kickback_amount'] as num?)?.toInt(),
      isRenewal: json['is_renewal'] == true,
      errorCode: json['code'] as String?,
      missingCoins: (json['missing'] as num?)?.toInt(),
    );
  }

  final bool success;
  final FollowTier tier;
  final int cost;
  final int? balanceAfter;
  final DateTime? activeUntil;
  final FollowTier? previousTier;
  final int? kickbackAmount;
  final bool isRenewal;
  final String? errorCode;
  final int? missingCoins;
}
