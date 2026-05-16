import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/utils/push_timing.dart';

void main() {
  group('PushTiming.isInQuietHours (D3.010)', () {
    test('22:30 is allowed', () {
      expect(
        PushTiming.isInQuietHours(DateTime(2026, 6, 1, 22, 30)),
        isFalse,
      );
    });

    test('23:00 is quiet', () {
      expect(
        PushTiming.isInQuietHours(DateTime(2026, 6, 1, 23, 0)),
        isTrue,
      );
    });

    test('02:30 is quiet', () {
      expect(
        PushTiming.isInQuietHours(DateTime(2026, 6, 1, 2, 30)),
        isTrue,
      );
    });

    test('07:00 is allowed', () {
      expect(
        PushTiming.isInQuietHours(DateTime(2026, 6, 1, 7, 0)),
        isFalse,
      );
    });
  });

  group('PushTiming.nextNonQuietTime', () {
    test('returns same when already outside quiet', () {
      final now = DateTime(2026, 6, 1, 14, 30);
      expect(PushTiming.nextNonQuietTime(now), now);
    });

    test('jumps to 07:00 next day from 23:30', () {
      final now = DateTime(2026, 6, 1, 23, 30);
      final next = PushTiming.nextNonQuietTime(now);
      expect(next.day, 2);
      expect(next.hour, 7);
    });

    test('jumps to 07:00 same day from 03:00', () {
      final now = DateTime(2026, 6, 1, 3, 0);
      final next = PushTiming.nextNonQuietTime(now);
      expect(next.day, 1);
      expect(next.hour, 7);
    });
  });

  group('PushTiming.shouldFireMatchStart', () {
    test('10 min before kickoff fires', () {
      final kickoff = DateTime(2026, 6, 1, 20, 30);
      final now = DateTime(2026, 6, 1, 20, 20);
      expect(PushTiming.shouldFireMatchStart(kickoff, now: now), isTrue);
    });

    test('30 min before kickoff does not fire', () {
      final kickoff = DateTime(2026, 6, 1, 20, 30);
      final now = DateTime(2026, 6, 1, 20, 0);
      expect(PushTiming.shouldFireMatchStart(kickoff, now: now), isFalse);
    });

    test('inside quiet hours does not fire', () {
      final kickoff = DateTime(2026, 6, 1, 23, 30);
      final now = DateTime(2026, 6, 1, 23, 25);
      expect(PushTiming.shouldFireMatchStart(kickoff, now: now), isFalse);
    });
  });

  group('PushTiming.shouldFireDerbyReminder', () {
    test('45 min before kickoff fires', () {
      final kickoff = DateTime(2026, 6, 1, 20, 30);
      final now = DateTime(2026, 6, 1, 19, 45);
      expect(PushTiming.shouldFireDerbyReminder(kickoff, now: now), isTrue);
    });

    test('10 min before kickoff does not fire (match-start window owns it)',
        () {
      final kickoff = DateTime(2026, 6, 1, 20, 30);
      final now = DateTime(2026, 6, 1, 20, 20);
      expect(PushTiming.shouldFireDerbyReminder(kickoff, now: now), isFalse);
    });
  });
}
