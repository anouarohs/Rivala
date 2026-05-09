import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/match_lineup.dart';

void main() {
  group('LineupPosition', () {
    test('fromString tolerates unknown / null', () {
      expect(LineupPosition.fromString('G'), LineupPosition.goalkeeper);
      expect(LineupPosition.fromString('D'), LineupPosition.defender);
      expect(LineupPosition.fromString('M'), LineupPosition.midfielder);
      expect(LineupPosition.fromString('F'), LineupPosition.forward);
      expect(LineupPosition.fromString(null), LineupPosition.midfielder);
      expect(LineupPosition.fromString('X'), LineupPosition.midfielder);
    });

    test('wire matches the SQL CHECK list (migration 0066)', () {
      expect(LineupPosition.goalkeeper.wire, 'G');
      expect(LineupPosition.defender.wire, 'D');
      expect(LineupPosition.midfielder.wire, 'M');
      expect(LineupPosition.forward.wire, 'F');
    });
  });

  group('MatchLineupPlayer parsing', () {
    test('full payload roundtrips', () {
      final p = MatchLineupPlayer.fromJson(const {
        'player_id': 42,
        'player_number': 9,
        'player_name': 'Hakim Ziyech',
        'position': 'F',
        'grid_x': 50,
        'grid_y': 70,
        'is_starter': true,
      });
      expect(p.playerNumber, 9);
      expect(p.playerName, 'Hakim Ziyech');
      expect(p.position, LineupPosition.forward);
      expect(p.gridX, 50);
      expect(p.gridY, 70);
      expect(p.isStarter, isTrue);
      expect(p.jerseyLabel, '#9');
    });

    test('missing fields default safely', () {
      final p = MatchLineupPlayer.fromJson(const {
        'player_name': 'Sub Player',
        'position': 'M',
      });
      expect(p.playerNumber, isNull);
      expect(p.gridX, isNull);
      expect(p.gridY, isNull);
      expect(p.isStarter, isTrue); // Default
      expect(p.jerseyLabel, '');
    });
  });

  group('MatchLineup.listFromRows', () {
    test('groups two teams from a flat row stream', () {
      final rows = <Map<String, dynamic>>[
        {
          'lineup_id': 'L-home',
          'team_id': 1,
          'is_home': true,
          'formation': '4-3-3',
          'coach_name': 'Walid Regragui',
          'player_id': 1,
          'player_number': 1,
          'player_name': 'Bono',
          'position': 'G',
          'grid_x': 50,
          'grid_y': 5,
          'is_starter': true,
        },
        {
          'lineup_id': 'L-home',
          'team_id': 1,
          'is_home': true,
          'formation': '4-3-3',
          'coach_name': 'Walid Regragui',
          'player_id': 9,
          'player_number': 9,
          'player_name': 'En-Nesyri',
          'position': 'F',
          'grid_x': 50,
          'grid_y': 70,
          'is_starter': true,
        },
        {
          'lineup_id': 'L-home',
          'team_id': 1,
          'is_home': true,
          'formation': '4-3-3',
          'coach_name': 'Walid Regragui',
          'player_id': 13,
          'player_number': 13,
          'player_name': 'Bench Player',
          'position': 'M',
          'is_starter': false,
        },
        {
          'lineup_id': 'L-away',
          'team_id': 2,
          'is_home': false,
          'formation': '4-4-2',
          'coach_name': 'Coach 2',
          'player_id': 22,
          'player_number': 22,
          'player_name': 'Striker 2',
          'position': 'F',
          'grid_x': 50,
          'grid_y': 70,
          'is_starter': true,
        },
      ];

      final lineups = MatchLineup.listFromRows(rows);
      expect(lineups.length, 2);

      final home = lineups.firstWhere((l) => l.isHome);
      expect(home.formation, '4-3-3');
      expect(home.coachName, 'Walid Regragui');
      expect(home.starters.length, 2);
      expect(home.bench.length, 1);
      expect(home.bench.first.playerName, 'Bench Player');

      final away = lineups.firstWhere((l) => !l.isHome);
      expect(away.formation, '4-4-2');
      expect(away.starters.length, 1);
      expect(away.bench, isEmpty);
    });

    test('lineup row with no player attached is preserved', () {
      // get_match_lineups_v1 LEFT JOINs players, so a freshly-inserted
      // lineup with no players yet returns a single row with null
      // player columns. The model must still emit the lineup so the
      // header shows the formation.
      final rows = <Map<String, dynamic>>[
        {
          'lineup_id': 'L-empty',
          'team_id': 99,
          'is_home': true,
          'formation': '3-5-2',
          'coach_name': 'Empty Coach',
          // No player columns.
        },
      ];

      final lineups = MatchLineup.listFromRows(rows);
      expect(lineups.length, 1);
      expect(lineups.first.starters, isEmpty);
      expect(lineups.first.formation, '3-5-2');
    });
  });

  group('FormationCoordinates', () {
    test('every supported formation returns 11 tuples', () {
      for (final formation in const [
        '4-3-3',
        '4-4-2',
        '4-2-3-1',
        '3-5-2',
        '5-3-2',
        '3-4-3',
        '4-1-4-1',
      ]) {
        final coords =
            FormationCoordinates.resolve(formation: formation, isHome: true);
        expect(coords.length, 11, reason: '$formation should have 11 slots');
      }
    });

    test('away formation is mirrored across the halfway line', () {
      final home =
          FormationCoordinates.resolve(formation: '4-3-3', isHome: true);
      final away =
          FormationCoordinates.resolve(formation: '4-3-3', isHome: false);

      // GK at home y=8, away mirrors to y=92.
      expect(home.first.$2, 8);
      expect(away.first.$2, 100 - 8);
    });

    test('unknown formation falls back to 4-3-3', () {
      final fallback =
          FormationCoordinates.resolve(formation: 'WAT-2-1', isHome: true);
      final fourThreeThree =
          FormationCoordinates.resolve(formation: '4-3-3', isHome: true);
      expect(fallback, fourThreeThree);
    });
  });
}
