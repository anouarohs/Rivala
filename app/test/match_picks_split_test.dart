import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/match_picks_split.dart';

void main() {
  group('PickSide', () {
    test('fromString tolerates unknown / null', () {
      expect(PickSide.fromString('home'), PickSide.home);
      expect(PickSide.fromString('draw'), PickSide.draw);
      expect(PickSide.fromString('away'), PickSide.away);
      expect(PickSide.fromString(null), isNull);
      expect(PickSide.fromString('something'), isNull);
    });

    test('wire matches the JSON path used in submit-prediction', () {
      expect(PickSide.home.wire, 'home');
      expect(PickSide.draw.wire, 'draw');
      expect(PickSide.away.wire, 'away');
    });
  });

  group('MatchPicksSplit parsing', () {
    test('full payload roundtrips', () {
      final s = MatchPicksSplit.fromJson(const {
        'match_id': 'm-1',
        'pick_type': '1x2',
        'home_pct': 52.4,
        'draw_pct': 23.1,
        'away_pct': 24.5,
        'total_picks': 247,
        'viewer_side': 'away',
        'viewer_stake_coins': 100,
        'updated_at': '2026-05-09T12:34:56Z',
      });
      expect(s.matchId, 'm-1');
      expect(s.homePct, 52.4);
      expect(s.totalPicks, 247);
      expect(s.viewerSide, PickSide.away);
      expect(s.viewerStakeCoins, 100);
      expect(s.updatedAt!.year, 2026);
      expect(s.hasCommunityData, isTrue);
    });

    test('empty aggregate exposes the empty flag', () {
      final s = MatchPicksSplit.fromJson(const {
        'match_id': 'm-2',
        'home_pct': 0,
        'draw_pct': 0,
        'away_pct': 0,
        'total_picks': 0,
      });
      expect(s.hasCommunityData, isFalse);
      expect(s.viewerSide, isNull);
      expect(s.majoritySide, isNull);
      expect(s.viewerIsContrarian, isFalse);
    });

    test('majoritySide picks the largest bucket', () {
      final s = MatchPicksSplit.fromJson(const {
        'match_id': 'm-3',
        'home_pct': 60,
        'draw_pct': 25,
        'away_pct': 15,
        'total_picks': 100,
      });
      expect(s.majoritySide, PickSide.home);
    });

    test('majoritySide returns null on a strict tie', () {
      final s = MatchPicksSplit.fromJson(const {
        'match_id': 'm-4',
        'home_pct': 33,
        'draw_pct': 33,
        'away_pct': 34,
        'total_picks': 100,
      });
      // away wins on numeric, this case is NOT a tie.
      expect(s.majoritySide, PickSide.away);

      final tied = MatchPicksSplit.fromJson(const {
        'match_id': 'm-4b',
        'home_pct': 40,
        'draw_pct': 40,
        'away_pct': 20,
        'total_picks': 100,
      });
      expect(tied.majoritySide, isNull);
    });

    test('viewerIsContrarian flips when viewer is on the minority', () {
      final majority = MatchPicksSplit.fromJson(const {
        'match_id': 'm-5',
        'home_pct': 60,
        'draw_pct': 20,
        'away_pct': 20,
        'total_picks': 100,
        'viewer_side': 'home',
      });
      expect(majority.viewerIsContrarian, isFalse);

      final contrarian = MatchPicksSplit.fromJson(const {
        'match_id': 'm-6',
        'home_pct': 60,
        'draw_pct': 20,
        'away_pct': 20,
        'total_picks': 100,
        'viewer_side': 'away',
      });
      expect(contrarian.viewerIsContrarian, isTrue);
    });

    test('pctFor returns the right bucket for each side', () {
      final s = MatchPicksSplit.fromJson(const {
        'match_id': 'm-7',
        'home_pct': 50,
        'draw_pct': 30,
        'away_pct': 20,
        'total_picks': 1,
      });
      expect(s.pctFor(PickSide.home), 50);
      expect(s.pctFor(PickSide.draw), 30);
      expect(s.pctFor(PickSide.away), 20);
    });
  });
}
