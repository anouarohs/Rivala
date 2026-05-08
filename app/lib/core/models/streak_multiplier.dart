class StreakMultiplierModifier {
  const StreakMultiplierModifier({
    required this.code,
    required this.multiplier,
  });

  final String code;
  final double multiplier;
}

class StreakMultiplierSnapshot {
  const StreakMultiplierSnapshot({
    required this.multiplier,
    required this.modifiers,
  });

  factory StreakMultiplierSnapshot.fromProfile(
    Map<String, dynamic>? profile, {
    bool wc2026Mode = false,
    bool matchHasMorocco = false,
  }) {
    final loginStreak =
        _readInt(profile?['streak_days'] ?? profile?['current_streak']);
    final quizStreak = _readInt(profile?['streak_quiz_days']);
    final modifiers = <StreakMultiplierModifier>[];

    if (loginStreak >= 100) {
      modifiers.add(
        const StreakMultiplierModifier(code: 'login_100', multiplier: 1.5),
      );
    } else if (loginStreak >= 30) {
      modifiers.add(
        const StreakMultiplierModifier(code: 'login_30', multiplier: 1.2),
      );
    } else if (loginStreak >= 7) {
      modifiers.add(
        const StreakMultiplierModifier(code: 'login_7', multiplier: 1.1),
      );
    }

    if (quizStreak >= 7) {
      modifiers.add(
        const StreakMultiplierModifier(code: 'quiz_7', multiplier: 1.05),
      );
    }

    if (wc2026Mode && matchHasMorocco) {
      modifiers.add(
        const StreakMultiplierModifier(code: 'wc_morocco', multiplier: 2),
      );
    }

    final combined = modifiers.fold<double>(
      1,
      (value, modifier) => value + (modifier.multiplier - 1),
    );

    return StreakMultiplierSnapshot(
      multiplier: combined.clamp(1, 2.5),
      modifiers: List.unmodifiable(modifiers),
    );
  }

  final double multiplier;
  final List<StreakMultiplierModifier> modifiers;

  bool get isActive => multiplier > 1 && modifiers.isNotEmpty;

  String get displayMultiplier {
    final fixed = multiplier.toStringAsFixed(2);
    return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static int _readInt(Object? rawValue) {
    if (rawValue is num) return rawValue.toInt();
    if (rawValue is String) return int.tryParse(rawValue) ?? 0;
    return 0;
  }
}
