import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/features/home/data/derby_repository.dart';

void main() {
  group('DerbyCombo.fromJson', () {
    test('no derby today → DerbyCombo.none equivalent', () {
      final c = DerbyCombo.fromJson({'has_derby': false});
      expect(c.hasDerby, isFalse);
      expect(c.matchId, isNull);
      expect(c.entered, isFalse);
    });

    test('derby present, not entered → window-open picker state', () {
      final c = DerbyCombo.fromJson({
        'has_derby': true,
        'match_id': 'm-1',
        'kickoff_at': '2026-06-13T18:00:00Z',
        'score': 87.5,
        'is_derby': true,
        'is_marquee': true,
        'window_open': true,
        'entered': false,
        'is_settled': false,
      });
      expect(c.hasDerby, isTrue);
      expect(c.matchId, 'm-1');
      expect(c.score, 87.5);
      expect(c.isDerby, isTrue);
      expect(c.isMarquee, isTrue);
      expect(c.windowOpen, isTrue);
      expect(c.entered, isFalse);
      expect(c.myPick, isNull);
      expect(c.kickoffAt, isNotNull);
    });

    test('entered, window open → carries the pick', () {
      final c = DerbyCombo.fromJson({
        'has_derby': true,
        'match_id': 'm-2',
        'window_open': true,
        'entered': true,
        'my_pick': 'home',
        'is_settled': false,
      });
      expect(c.entered, isTrue);
      expect(c.myPick, 'home');
      expect(c.isSettled, isFalse);
    });

    test('settled correct → carries bonus + isCorrect true', () {
      final c = DerbyCombo.fromJson({
        'has_derby': true,
        'match_id': 'm-3',
        'window_open': false,
        'entered': true,
        'my_pick': 'away',
        'is_settled': true,
        'is_correct': true,
        'bonus_coins': 500,
      });
      expect(c.isSettled, isTrue);
      expect(c.isCorrect, isTrue);
      expect(c.bonusCoins, 500);
      expect(c.windowOpen, isFalse);
    });

    test('settled wrong → isCorrect false, zero bonus', () {
      final c = DerbyCombo.fromJson({
        'has_derby': true,
        'match_id': 'm-4',
        'window_open': false,
        'entered': true,
        'my_pick': 'draw',
        'is_settled': true,
        'is_correct': false,
        'bonus_coins': 0,
      });
      expect(c.isSettled, isTrue);
      expect(c.isCorrect, isFalse);
      expect(c.bonusCoins, 0);
    });

    test('malformed kickoff_at → null, does not throw', () {
      final c = DerbyCombo.fromJson({
        'has_derby': true,
        'match_id': 'm-5',
        'kickoff_at': 'not-a-date',
        'window_open': true,
      });
      expect(c.kickoffAt, isNull);
      expect(c.hasDerby, isTrue);
    });

    test('DerbyCombo.none is a stable empty state', () {
      expect(DerbyCombo.none.hasDerby, isFalse);
      expect(DerbyCombo.none.entered, isFalse);
      expect(DerbyCombo.none.bonusCoins, 0);
    });
  });

  group('DerbyCombo double-down (v18.3.8)', () {
    test('entered + window open + not doubled → canDoubleDown true', () {
      final c = DerbyCombo.fromJson({
        'has_derby': true,
        'match_id': 'm-6',
        'window_open': true,
        'entered': true,
        'my_pick': 'home',
        'is_settled': false,
        'doubled_down': false,
        'double_down_cost': 500,
      });
      expect(c.doubledDown, isFalse);
      expect(c.doubleDownCost, 500);
      expect(c.canDoubleDown, isTrue);
    });

    test('already doubled → doubledDown true, canDoubleDown false', () {
      final c = DerbyCombo.fromJson({
        'has_derby': true,
        'match_id': 'm-7',
        'window_open': true,
        'entered': true,
        'my_pick': 'away',
        'is_settled': false,
        'doubled_down': true,
      });
      expect(c.doubledDown, isTrue);
      expect(c.canDoubleDown, isFalse);
    });

    test('double_down_cost defaults to 500 when absent', () {
      final c = DerbyCombo.fromJson({
        'has_derby': true,
        'match_id': 'm-8',
        'window_open': true,
        'entered': true,
      });
      expect(c.doubleDownCost, 500);
      expect(c.doubledDown, isFalse);
    });

    test('not entered → canDoubleDown false', () {
      final c = DerbyCombo.fromJson({
        'has_derby': true,
        'match_id': 'm-9',
        'window_open': true,
        'entered': false,
      });
      expect(c.canDoubleDown, isFalse);
    });

    test('settled → canDoubleDown false (window closed)', () {
      final c = DerbyCombo.fromJson({
        'has_derby': true,
        'match_id': 'm-10',
        'window_open': false,
        'entered': true,
        'is_settled': true,
        'doubled_down': false,
      });
      expect(c.canDoubleDown, isFalse);
    });
  });
}
