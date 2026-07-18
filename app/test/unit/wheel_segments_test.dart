import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/features/missions/presentation/widgets/wheel_segments.dart';

/// S114 — guards the wheel face against drifting from the server payouts.
///
/// The bug this replaces: the painter hard-coded 8 segments while
/// `wheel_probability_table` (0112:16-25) declares 9, and four labels promised
/// more than the server paid (`+50` for a 25-coin segment). The 9th segment
/// then made `segmentIndex * 45°` compute a full 360°, parking the pointer on
/// segment 0 — so 2 % of spins displayed the wrong prize.
void main() {
  group('parseWheelSegments', () {
    test('parses the real 0112 table, all nine segments, in index order', () {
      const raw = '''
{"seg_0":{"pct":42,"type":"coins","value":25},
 "seg_1":{"pct":22,"type":"coins","value":50},
 "seg_2":{"pct":15,"type":"xp_boost","value":1},
 "seg_3":{"pct":10,"type":"energy","value":1},
 "seg_4":{"pct":5,"type":"coins","value":100},
 "seg_5":{"pct":2,"type":"coins","value":250},
 "seg_6":{"pct":1.5,"type":"coins","value":500},
 "seg_7":{"pct":0.5,"type":"jackpot","value":1000},
 "seg_8":{"pct":2,"type":"coins","value":10}}''';

      final segments = parseWheelSegments(raw);

      expect(segments.length, 9, reason: 'the 9th segment must not vanish');
      expect([for (final s in segments) s.index], [0, 1, 2, 3, 4, 5, 6, 7, 8]);
      // The four values the old hard-coded face lied about.
      expect(segments[0].value, 25);
      expect(segments[1].value, 50);
      expect(segments[4].value, 100);
      expect(segments[5].value, 250);
      expect(segments[7].type, 'jackpot');
      expect(segments[8].value, 10);
    });

    test('coin segments label themselves with the amount actually paid', () {
      final segments = parseWheelSegments(
        '{"seg_0":{"type":"coins","value":25}}',
      );
      expect(segments.single.label, '+25');
    });

    test('unordered keys still come back index-ordered', () {
      final segments = parseWheelSegments(
        '{"seg_2":{"type":"coins","value":3},'
        '"seg_0":{"type":"coins","value":1},'
        '"seg_1":{"type":"coins","value":2}}',
      );
      expect([for (final s in segments) s.value], [1, 2, 3]);
    });

    test('a server table with MORE segments is honoured, not truncated', () {
      final raw = StringBuffer('{');
      for (var i = 0; i < 12; i++) {
        raw.write('${i > 0 ? ',' : ''}"seg_$i":{"type":"coins","value":$i}');
      }
      raw.write('}');
      expect(parseWheelSegments(raw.toString()).length, 12);
    });

    test('falls back to the 0112 table on null, empty, or malformed input', () {
      for (final bad in <String?>[null, '', 'not json', '[]', '{}']) {
        expect(
          parseWheelSegments(bad),
          kWheelFallbackSegments,
          reason: 'input $bad must not produce an empty or invented wheel',
        );
      }
    });

    test('the fallback tells the truth about the server payouts', () {
      // An offline wheel must never promise more than the ledger credits.
      expect(kWheelFallbackSegments.length, 9);
      expect(kWheelFallbackSegments[0].value, 25);
      expect(kWheelFallbackSegments[8].value, 10);
    });

    test('non-seg_ keys are ignored', () {
      final segments = parseWheelSegments(
        '{"seg_0":{"type":"coins","value":25},"note":"tuning 2026"}',
      );
      expect(segments.length, 1);
    });
  });
}
