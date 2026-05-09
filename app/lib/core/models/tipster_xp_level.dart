import 'dart:math';

/// Tipster prestige level derived from cumulative XP. Server-authoritative
/// (the column `tipster_profiles.tipster_level` is GENERATED in
/// `supabase/migrations/0059_tipster_xp_track.sql`); the Dart code mirrors
/// the math so the UI can render level previews without an extra round-trip.
///
/// Formula (must stay in sync with migration 0059):
///   level = clamp(1, 20, floor(sqrt(xp / 100)) + 1)
///
/// Sample thresholds:
///   level  1 ≥       0 xp
///   level  2 ≥     100 xp
///   level  5 ≥   1 600 xp
///   level 10 ≥   8 100 xp
///   level 15 ≥  19 600 xp
///   level 20 ≥  36 100 xp
class TipsterXpLevel {
  const TipsterXpLevel({
    required this.xp,
    required this.level,
    required this.xpForCurrentLevel,
    required this.xpForNextLevel,
  });

  /// Build from a raw XP value, computing all derived fields.
  factory TipsterXpLevel.fromXp(int xp) {
    final safeXp = xp < 0 ? 0 : xp;
    final level = _levelFromXp(safeXp);
    return TipsterXpLevel(
      xp: safeXp,
      level: level,
      xpForCurrentLevel: _xpForLevel(level),
      xpForNextLevel: _xpForLevel(level + 1),
    );
  }

  /// Build from a Supabase row that already carries the GENERATED level
  /// (e.g. `select tipster_xp, tipster_level from tipster_profiles`). When
  /// the server level is present we trust it; we still compute the
  /// thresholds locally for the progress bar.
  factory TipsterXpLevel.fromRow(Map<String, dynamic> row) {
    final xp = (row['tipster_xp'] as num?)?.toInt() ?? 0;
    final serverLevel = (row['tipster_level'] as num?)?.toInt();
    final level = serverLevel ?? _levelFromXp(xp);
    final clamped = level.clamp(1, 20);
    return TipsterXpLevel(
      xp: xp < 0 ? 0 : xp,
      level: clamped,
      xpForCurrentLevel: _xpForLevel(clamped),
      xpForNextLevel: _xpForLevel(clamped + 1),
    );
  }

  /// Cumulative XP earned by the tipster.
  final int xp;

  /// Current level, clamped to 1-20.
  final int level;

  /// XP threshold at which the current level was reached.
  final int xpForCurrentLevel;

  /// XP threshold at which the next level will be reached.
  /// Equal to `xpForCurrentLevel` when `level == 20`.
  final int xpForNextLevel;

  /// Progress toward the next level in `[0.0, 1.0]`.
  /// Always `1.0` at the cap (level 20).
  double get progress {
    if (level >= 20) return 1;
    final span = xpForNextLevel - xpForCurrentLevel;
    if (span <= 0) return 1;
    final delta = (xp - xpForCurrentLevel).clamp(0, span);
    return delta / span;
  }

  /// XP remaining to reach the next level. Always `0` at level 20.
  int get xpToNextLevel {
    if (level >= 20) return 0;
    return (xpForNextLevel - xp).clamp(0, 1 << 30);
  }

  /// True at the cap.
  bool get isMaxLevel => level >= 20;

  static int _levelFromXp(int xp) {
    if (xp <= 0) return 1;
    final raw = sqrt(xp / 100.0).floor() + 1;
    if (raw < 1) return 1;
    if (raw > 20) return 20;
    return raw;
  }

  /// Inverse of `_levelFromXp`: minimum xp to reach a given level.
  /// Level 1 starts at 0; level N starts at (N-1)^2 * 100.
  static int _xpForLevel(int level) {
    if (level <= 1) return 0;
    if (level > 20) return _xpForLevel(20);
    final n = level - 1;
    return n * n * 100;
  }

  /// i18n key suffix for the localized title at this level. The actual
  /// localized strings live under `tipster.xp.level_titles.<suffix>` so
  /// every callsite resolves through `tr()` and stays RTL-safe.
  String get titleSuffix {
    if (level >= 20) return 'l20';
    if (level >= 15) return 'l15';
    if (level >= 10) return 'l10';
    if (level >= 5) return 'l5';
    return 'l1';
  }
}
