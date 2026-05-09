import 'package:flutter/foundation.dart';

/// Side a viewer picked on a 1x2 market. Wire matches the
/// `pick_value->>'side'` JSON path used in `submit-prediction`.
enum PickSide {
  home('home'),
  draw('draw'),
  away('away');

  const PickSide(this.wire);
  final String wire;

  static PickSide? fromString(String? value) {
    switch (value) {
      case 'home':
        return PickSide.home;
      case 'draw':
        return PickSide.draw;
      case 'away':
        return PickSide.away;
      default:
        return null;
    }
  }
}

/// One row from `get_match_picks_split_v1`. Carries the community
/// split (home/draw/away percentages summing to ≤ 100) AND the
/// viewer's own pick side (when present) so the rail can overlay
/// "MY PICK" without a second round trip.
@immutable
class MatchPicksSplit {
  const MatchPicksSplit({
    required this.matchId,
    required this.homePct,
    required this.drawPct,
    required this.awayPct,
    required this.totalPicks,
    this.pickType = '1x2',
    this.viewerSide,
    this.viewerStakeCoins,
    this.updatedAt,
  });

  factory MatchPicksSplit.fromJson(Map<String, dynamic> json) {
    return MatchPicksSplit(
      matchId: json['match_id'] as String? ?? '',
      pickType: json['pick_type'] as String? ?? '1x2',
      homePct: ((json['home_pct'] as num?) ?? 0).toDouble(),
      drawPct: ((json['draw_pct'] as num?) ?? 0).toDouble(),
      awayPct: ((json['away_pct'] as num?) ?? 0).toDouble(),
      totalPicks: (json['total_picks'] as num?)?.toInt() ?? 0,
      viewerSide: PickSide.fromString(json['viewer_side'] as String?),
      viewerStakeCoins: (json['viewer_stake_coins'] as num?)?.toInt(),
      updatedAt: _tryDate(json['updated_at']),
    );
  }

  final String matchId;
  final String pickType;
  final double homePct;
  final double drawPct;
  final double awayPct;
  final int totalPicks;
  final PickSide? viewerSide;
  final int? viewerStakeCoins;
  final DateTime? updatedAt;

  /// True when the aggregate has at least one community pick.
  bool get hasCommunityData => totalPicks > 0;

  /// Percentage for a given side. Used by the renderer to size bars.
  double pctFor(PickSide side) {
    switch (side) {
      case PickSide.home:
        return homePct;
      case PickSide.draw:
        return drawPct;
      case PickSide.away:
        return awayPct;
    }
  }

  /// Returns the side with the highest percentage, or null on a tie /
  /// empty aggregate.
  PickSide? get majoritySide {
    if (!hasCommunityData) return null;
    final pairs = [
      (PickSide.home, homePct),
      (PickSide.draw, drawPct),
      (PickSide.away, awayPct),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    if (pairs[0].$2 == pairs[1].$2) return null; // exact tie
    return pairs[0].$1;
  }

  /// True when the viewer is on the contrarian side (i.e. NOT the
  /// majority). Drives the "you picked the underdog" copy on the rail.
  bool get viewerIsContrarian {
    if (viewerSide == null || !hasCommunityData) return false;
    final majority = majoritySide;
    if (majority == null) return false;
    return viewerSide != majority;
  }

  static DateTime? _tryDate(Object? raw) {
    if (raw is String) return DateTime.tryParse(raw);
    if (raw is DateTime) return raw.toUtc();
    return null;
  }
}
