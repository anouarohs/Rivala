import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/streak_multiplier.dart';

void main() {
  test('uses the highest login streak tier only', () {
    final snapshot = StreakMultiplierSnapshot.fromProfile({
      'streak_days': 35,
      'streak_quiz_days': 0,
    });

    expect(snapshot.displayMultiplier, '1.2');
    expect(snapshot.modifiers.map((m) => m.code), ['login_30']);
  });

  test('combines quiz and WC modifiers additively up to the cap', () {
    final snapshot = StreakMultiplierSnapshot.fromProfile(
      {
        'streak_days': 100,
        'streak_quiz_days': 7,
      },
      wc2026Mode: true,
      matchHasMorocco: true,
    );

    expect(snapshot.displayMultiplier, '2.5');
    expect(
      snapshot.modifiers.map((m) => m.code),
      ['login_100', 'quiz_7', 'wc_morocco'],
    );
  });

  test('is inactive below thresholds', () {
    final snapshot = StreakMultiplierSnapshot.fromProfile({
      'streak_days': 6,
      'streak_quiz_days': 3,
    });

    expect(snapshot.isActive, isFalse);
    expect(snapshot.displayMultiplier, '1');
  });
}
