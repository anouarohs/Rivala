import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/tipster_xp_level.dart';

/// Pinning the level math so a server formula tweak in migration 0059
/// surfaces as a noisy test failure rather than as silent UI drift.
void main() {
  group('TipsterXpLevel.fromXp — formula must match migration 0059', () {
    final fixtures = <int, int>{
      // xp -> expected level (clamped 1..20)
      0: 1,
      99: 1,
      100: 2,
      399: 2,
      400: 3,
      1599: 4,
      1600: 5,
      8099: 9,
      8100: 10,
      19600: 15,
      36100: 20,
      999999: 20, // capped
    };

    fixtures.forEach((xp, level) {
      test('xp=$xp -> level=$level', () {
        expect(TipsterXpLevel.fromXp(xp).level, level);
      });
    });

    test('negative xp clamps to level 1, xp=0', () {
      final lvl = TipsterXpLevel.fromXp(-50);
      expect(lvl.level, 1);
      expect(lvl.xp, 0);
    });
  });

  group('thresholds', () {
    test('level 1 starts at xp=0, reaches level 2 at xp=100', () {
      final lvl = TipsterXpLevel.fromXp(0);
      expect(lvl.xpForCurrentLevel, 0);
      expect(lvl.xpForNextLevel, 100);
      expect(lvl.xpToNextLevel, 100);
    });

    test('level 5 thresholds', () {
      final lvl = TipsterXpLevel.fromXp(2000);
      expect(lvl.level, 5);
      expect(lvl.xpForCurrentLevel, 1600);
      expect(lvl.xpForNextLevel, 2500);
      expect(lvl.xpToNextLevel, 500);
    });

    test('level 20 progress is 1.0 and xpToNextLevel is 0', () {
      final lvl = TipsterXpLevel.fromXp(50000);
      expect(lvl.level, 20);
      expect(lvl.isMaxLevel, isTrue);
      expect(lvl.progress, 1);
      expect(lvl.xpToNextLevel, 0);
    });

    test('progress halfway between levels approximates 0.5', () {
      // xp=1100 sits between level 4 (900) and level 5 (1600); halfway = 1250
      final lvl = TipsterXpLevel.fromXp(1250);
      expect(lvl.level, 4);
      expect(lvl.xpForCurrentLevel, 900);
      expect(lvl.xpForNextLevel, 1600);
      expect(lvl.progress, closeTo(0.5, 0.001));
    });
  });

  group('fromRow trusts the server-generated level', () {
    test('row carrying tipster_level wins over xp-derived level', () {
      // Construct a (deliberately inconsistent) row where the server level
      // disagrees with what we'd compute. We trust the server.
      final lvl = TipsterXpLevel.fromRow({
        'tipster_xp': 100, // would compute level 2
        'tipster_level': 7, // server says 7 (e.g. legacy row)
      });
      expect(lvl.level, 7);
      // thresholds still computed from the server-given level
      expect(lvl.xpForCurrentLevel, 3600);
    });

    test('row missing tipster_level falls back to xp-derived level', () {
      final lvl = TipsterXpLevel.fromRow({'tipster_xp': 1700});
      expect(lvl.level, 5);
    });

    test('null xp clamps to 0/level 1', () {
      final lvl = TipsterXpLevel.fromRow({});
      expect(lvl.xp, 0);
      expect(lvl.level, 1);
    });

    test('server level out of range gets clamped', () {
      final lvl = TipsterXpLevel.fromRow({
        'tipster_xp': 100,
        'tipster_level': 99,
      });
      expect(lvl.level, 20);
    });
  });

  group('titleSuffix maps to the 5 i18n buckets', () {
    test('level 1-4 -> l1', () {
      expect(TipsterXpLevel.fromXp(0).titleSuffix, 'l1');
      expect(TipsterXpLevel.fromXp(900).titleSuffix, 'l1');
    });
    test('level 5-9 -> l5', () {
      expect(TipsterXpLevel.fromXp(1600).titleSuffix, 'l5');
      expect(TipsterXpLevel.fromXp(7800).titleSuffix, 'l5');
    });
    test('level 10-14 -> l10', () {
      expect(TipsterXpLevel.fromXp(8100).titleSuffix, 'l10');
      expect(TipsterXpLevel.fromXp(19000).titleSuffix, 'l10');
    });
    test('level 15-19 -> l15', () {
      expect(TipsterXpLevel.fromXp(19600).titleSuffix, 'l15');
      expect(TipsterXpLevel.fromXp(35000).titleSuffix, 'l15');
    });
    test('level 20 -> l20', () {
      expect(TipsterXpLevel.fromXp(36100).titleSuffix, 'l20');
      expect(TipsterXpLevel.fromXp(99999999).titleSuffix, 'l20');
    });
  });
}
