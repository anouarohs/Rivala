import 'package:flutter/foundation.dart';

/// Position bucket as stored on the wire. Mirrors the SQL CHECK in
/// migration 0066 (`G | D | M | F`). Wire is intentionally English so
/// the i18n layer translates display strings without affecting
/// equality on the server.
enum LineupPosition {
  goalkeeper('G'),
  defender('D'),
  midfielder('M'),
  forward('F');

  const LineupPosition(this.wire);
  final String wire;

  static LineupPosition fromString(String? value) {
    switch (value) {
      case 'G':
        return LineupPosition.goalkeeper;
      case 'D':
        return LineupPosition.defender;
      case 'M':
        return LineupPosition.midfielder;
      case 'F':
        return LineupPosition.forward;
      default:
        // Unknown → midfielder is the safest filler (most common bucket).
        return LineupPosition.midfielder;
    }
  }

  /// `match.lineup.position.<suffix>` resolves through this.
  String get i18nSuffix {
    switch (this) {
      case LineupPosition.goalkeeper:
        return 'goalkeeper';
      case LineupPosition.defender:
        return 'defender';
      case LineupPosition.midfielder:
        return 'midfielder';
      case LineupPosition.forward:
        return 'forward';
    }
  }
}

/// One player slot on a lineup. (gridX, gridY) is normalized 0..100;
/// the Flutter pitch renderer divides by 100 to get a `FractionalOffset`
/// for the pitch overlay. (50, 5) is the keeper, (50, 95) is on the
/// opposing goal line.
@immutable
class MatchLineupPlayer {
  const MatchLineupPlayer({
    required this.playerName,
    required this.position,
    required this.isStarter,
    this.playerId,
    this.playerNumber,
    this.gridX,
    this.gridY,
  });

  factory MatchLineupPlayer.fromJson(Map<String, dynamic> json) {
    return MatchLineupPlayer(
      playerId: (json['player_id'] as num?)?.toInt(),
      playerNumber: (json['player_number'] as num?)?.toInt(),
      playerName: json['player_name'] as String? ?? '—',
      position: LineupPosition.fromString(json['position'] as String?),
      gridX: (json['grid_x'] as num?)?.toInt(),
      gridY: (json['grid_y'] as num?)?.toInt(),
      isStarter: json['is_starter'] != false,
    );
  }

  final int? playerId;
  final int? playerNumber;
  final String playerName;
  final LineupPosition position;
  final int? gridX;
  final int? gridY;
  final bool isStarter;

  /// Display-friendly jersey number (`#9`, `#11`, or empty if missing).
  String get jerseyLabel =>
      playerNumber == null ? '' : '#$playerNumber';
}

/// One team's lineup for a match. The 11 starters live in `starters`,
/// the bench (if surfaced by API-Football) lives in `bench`.
@immutable
class MatchLineup {
  const MatchLineup({
    required this.lineupId,
    required this.teamId,
    required this.isHome,
    required this.starters,
    required this.bench,
    this.formation,
    this.coachName,
  });

  /// Builds a `MatchLineup` from the flat rows returned by
  /// `get_match_lineups_v1`. Each row has both lineup + player
  /// columns; we group by `lineup_id` and split starters vs bench.
  static List<MatchLineup> listFromRows(List<Map<String, dynamic>> rows) {
    final byLineup = <String, _LineupBuilder>{};
    for (final row in rows) {
      final lineupId = row['lineup_id'] as String?;
      if (lineupId == null) continue;
      final builder = byLineup.putIfAbsent(
        lineupId,
        () => _LineupBuilder(
          lineupId: lineupId,
          teamId: (row['team_id'] as num?)?.toInt() ?? 0,
          isHome: row['is_home'] == true,
          formation: row['formation'] as String?,
          coachName: row['coach_name'] as String?,
        ),
      );
      // A lineup row with no player attached lands here as a single
      // row with null player_name. Skip those.
      final name = row['player_name'] as String?;
      if (name == null || name.isEmpty) continue;
      final player = MatchLineupPlayer.fromJson(row);
      if (player.isStarter) {
        builder.starters.add(player);
      } else {
        builder.bench.add(player);
      }
    }
    return byLineup.values.map((b) => b.build()).toList(growable: false);
  }

  final String lineupId;
  final int teamId;
  final bool isHome;
  final String? formation;
  final String? coachName;
  final List<MatchLineupPlayer> starters;
  final List<MatchLineupPlayer> bench;

  bool get hasStarters => starters.isNotEmpty;
  bool get hasFormation => formation != null && formation!.isNotEmpty;
}

class _LineupBuilder {
  _LineupBuilder({
    required this.lineupId,
    required this.teamId,
    required this.isHome,
    this.formation,
    this.coachName,
  });

  final String lineupId;
  final int teamId;
  final bool isHome;
  final String? formation;
  final String? coachName;
  final List<MatchLineupPlayer> starters = <MatchLineupPlayer>[];
  final List<MatchLineupPlayer> bench = <MatchLineupPlayer>[];

  MatchLineup build() {
    return MatchLineup(
      lineupId: lineupId,
      teamId: teamId,
      isHome: isHome,
      formation: formation,
      coachName: coachName,
      starters: List.unmodifiable(starters),
      bench: List.unmodifiable(bench),
    );
  }
}

/// Helper that derives client-side default `(gridX, gridY)` for the
/// 11 starters when the wire payload is missing them. Keeps the
/// renderer functional even on a partial sync where API-Football
/// returned the formation string but not the grid coordinates.
///
/// Coordinates are emitted in the SAME 0..100 system used on the wire.
/// `isHome=true` puts the keeper at gridY=5; `isHome=false` rotates
/// to gridY=95 so the same widget can stack the two teams on a
/// single pitch.
class FormationCoordinates {
  FormationCoordinates._();

  /// Returns 11 (gridX, gridY) tuples for the given formation, in the
  /// reading order GK → defenders → midfielders → forwards.
  ///
  /// Supports the common formations: 4-3-3, 4-4-2, 4-2-3-1, 3-5-2,
  /// 5-3-2, 3-4-3, 4-1-4-1. Falls back to 4-3-3 on unknown strings.
  static List<(int x, int y)> resolve({
    required String? formation,
    required bool isHome,
  }) {
    final spec = _byKey[formation] ?? _byKey['4-3-3']!;

    // The spec is authored from the home perspective (keeper at
    // gridY=5). Rotate for away by mapping y → 100 - y.
    return spec
        .map((p) => (p.$1, isHome ? p.$2 : 100 - p.$2))
        .toList(growable: false);
  }

  // Each entry has 11 tuples: 1 GK + (defenders + midfielders + forwards).
  // The y coordinate is the row, x the column. Authored at home perspective.
  static final Map<String, List<(int, int)>> _byKey = {
    '4-3-3': [
      (50, 8),                                                       // GK
      (15, 22), (38, 22), (62, 22), (85, 22),                        // 4 D
      (28, 42), (50, 42), (72, 42),                                  // 3 M
      (22, 60), (50, 62), (78, 60),                                  // 3 F
    ],
    '4-4-2': [
      (50, 8),
      (15, 22), (38, 22), (62, 22), (85, 22),
      (15, 42), (38, 42), (62, 42), (85, 42),
      (38, 62), (62, 62),
    ],
    '4-2-3-1': [
      (50, 8),
      (15, 22), (38, 22), (62, 22), (85, 22),
      (35, 38), (65, 38),
      (22, 54), (50, 54), (78, 54),
      (50, 68),
    ],
    '3-5-2': [
      (50, 8),
      (28, 22), (50, 22), (72, 22),
      (10, 42), (32, 42), (50, 42), (68, 42), (90, 42),
      (38, 62), (62, 62),
    ],
    '5-3-2': [
      (50, 8),
      (10, 22), (30, 22), (50, 22), (70, 22), (90, 22),
      (28, 42), (50, 42), (72, 42),
      (38, 62), (62, 62),
    ],
    '3-4-3': [
      (50, 8),
      (28, 22), (50, 22), (72, 22),
      (15, 42), (38, 42), (62, 42), (85, 42),
      (22, 62), (50, 62), (78, 62),
    ],
    '4-1-4-1': [
      (50, 8),
      (15, 22), (38, 22), (62, 22), (85, 22),
      (50, 36),
      (15, 50), (38, 50), (62, 50), (85, 50),
      (50, 64),
    ],
  };
}
