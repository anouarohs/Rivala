class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Rivala';
  static const String appVersion = '1.0.0-beta.2'; // sync with pubspec.yaml
  static const String appTaglineFr = 'Le foot, en live, entre rivaux.';
  static const String appTaglineAr = 'الكرة. لايف. بين المنافسين.';
  static const String appTaglineEn = 'Football. Live. Between rivals.';

  // API Endpoints (will be loaded from env)
  static const String supabaseUrlKey = 'SUPABASE_URL';
  static const String supabaseAnonKeyKey = 'SUPABASE_ANON_KEY';
  static const String apiFootballKeyKey = 'API_FOOTBALL_KEY';

  // S115 — the dead coin constants are GONE, not commented out.
  // `signupBonusCoins = 500` had zero readers but contradicted the founder
  // decision that killed the signup bonus (S114 D2, migration 0156): a
  // booby trap waiting for the next person to "wire it up". Economy values
  // live in `feature_flags`, never in client constants.

  // ⚠️ D13-adjacent — these XP thresholds feed profile_panels.dart:154 for
  // the division-progress display, but the SERVER promotes on WINS +
  // WIN-RATE (0032:203-218), not XP. The display is directionally wrong;
  // fixing it means showing wins + win-rate progress (Lot 6 / D13).
  /// ⚠ CETTE TABLE NE DÉTERMINE PAS LA DIVISION.
  ///
  /// L'autorité est `recompute_division()` (migration
  /// `0032_critical_fixes.sql:204-218`), qui promeut sur **victoires + taux
  /// de réussite** et n'a jamais regardé l'XP. Le panneau de progression du
  /// profil lisait cette table et affichait « 0 XP jusqu'à ULTRA » sous
  /// « 9 victoires jusqu'à ULTRA » : deux critères contradictoires pour une
  /// seule promotion, dont un que le serveur ignore (retiré en S120).
  ///
  /// Elle reste ici parce que l'XP est une vraie monnaie de progression
  /// (niveau, cosmétiques), mais NE PAS la rebrancher sur les divisions.
  static const Map<String, int> divisionThresholds = {
    'rookie': 0,
    'starter': 1000,
    'captain': 3000,
    'ultra': 7000,
    'elite': 15000,
    'legend': 30000,
    'icon': 60000,
  };

  // Limits
  static const int maxBioLength = 160;
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 20;
  static const int maxChatMessageLength = 500;

  // Timing
  static const Duration predictionLockBeforeKickoff =
      Duration(minutes: 5); // lock picks 5min before kickoff
  static const Duration liveScoreRefreshInterval = Duration(seconds: 30);
  static const Duration chatMessageDebounce = Duration(milliseconds: 300);

  /// D3.027 - Win celebration cap. Per ethical-design audit, no win
  /// confetti / fanfare should run longer than 2 seconds. Beyond this
  /// the user can't dismiss it ergonomically and the celebration shifts
  /// from "moment of joy" to "interruption".
  ///
  /// Used by: confetti controllers, overlay show timers, sound cue
  /// trim. Pair with a tap-to-dismiss when possible.
  static const Duration winCelebrationCap = Duration(seconds: 2);

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Cache
  static const Duration profileCacheDuration = Duration(minutes: 5);
  static const Duration matchCacheDuration = Duration(minutes: 1);
  static const Duration leaderboardCacheDuration = Duration(minutes: 10);
}
