import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/features/live/data/match_stats_repository.dart';

void main() {
  group('MatchStats parsing', () {
    test('full payload roundtrips with xG', () {
      final s = MatchStats.fromJson(const {
        'home_possession': 58,
        'away_possession': 42,
        'home_shots': 14,
        'away_shots': 9,
        'home_shots_on_target': 6,
        'away_shots_on_target': 3,
        'home_attacks': 92,
        'away_attacks': 78,
        'home_dangerous_attacks': 41,
        'away_dangerous_attacks': 25,
        'home_xg': 1.84,
        'away_xg': 0.62,
        'has_data': true,
        'updated_at': '2026-05-09T20:30:00Z',
      });
      expect(s.homePossession, 58);
      expect(s.awayPossession, 42);
      expect(s.homeShots, 14);
      expect(s.homeXg, 1.84);
      expect(s.awayXg, 0.62);
      expect(s.hasData, isTrue);
      expect(s.hasXgData, isTrue);
      expect(s.updatedAt!.year, 2026);
    });

    test('hasXgData is false when both xG are zero', () {
      final s = MatchStats.fromJson(const {
        'home_possession': 50,
        'away_possession': 50,
        'home_shots': 0,
        'away_shots': 0,
        'home_shots_on_target': 0,
        'away_shots_on_target': 0,
        'home_attacks': 0,
        'away_attacks': 0,
        'home_dangerous_attacks': 0,
        'away_dangerous_attacks': 0,
        'home_xg': 0,
        'away_xg': 0,
        'has_data': true,
      });
      expect(s.hasXgData, isFalse);
    });

    test('missing fields default safely', () {
      final s = MatchStats.fromJson(const <String, dynamic>{});
      expect(s.homePossession, 50);
      expect(s.awayPossession, 50);
      expect(s.homeShots, 0);
      expect(s.homeXg, 0);
      expect(s.hasData, isTrue);
    });

    test('mock returns hasData=false (drives the empty hint)', () {
      final s = MatchStats.mock('match-uuid');
      expect(s.hasData, isFalse);
      expect(s.hasXgData, isFalse);
      // Possessions sum to 100 by construction.
      expect(s.homePossession + s.awayPossession, 100);
    });

    test('mock is deterministic on the same matchId', () {
      final a = MatchStats.mock('m-1');
      final b = MatchStats.mock('m-1');
      expect(a.homePossession, b.homePossession);
      expect(a.homeShots, b.homeShots);
    });
  });
}
