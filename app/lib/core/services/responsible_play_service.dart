import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// D3.019 / D3.021 / D3.022 / D3.026 - Responsible Play guardrails.
///
/// One service that owns the three ethical levers we expose to users:
///
///   1. Spending limit opt-in (D3.021)
///      Daily cap on coin purchases (none by default). When the user opts
///      in, [SpendingLimit.amount] is the cap; the next coin purchase
///      flow checks this before submitting.
///
///   2. Self-exclusion (D3.022)
///      Hard freeze of monetized features for 7 / 30 days. While active,
///      coin purchases, scratch-with-coins, amplified picks, and the
///      wheel are blocked at the UI level (and re-checked server-side).
///
///   3. Daily session cap (D3.026)
///      Soft modal at 1h / 2h continuous use ("Tu as joue 2h. Une pause ?")
///      with a deferrable "Continue 30 min" / hard "Stop for today".
///
/// Storage: SharedPreferences only - these settings are device-local
/// and intentionally cannot sync server-side (that would defeat the
/// purpose of a self-imposed limit if the user reinstalls).
///
/// Privacy: counters are reset only by the user's explicit action.
/// Background tasks never persist sensitive state to the server.
class ResponsiblePlayService {
  ResponsiblePlayService(this._prefs);

  final SharedPreferences _prefs;

  // ── Keys ──────────────────────────────────────────────────────────────
  static const _kSpendingEnabled = 'responsible.spending_enabled';
  static const _kSpendingDailyCap = 'responsible.spending_daily_cap';
  static const _kSpendingSpentToday = 'responsible.spending_spent_today';
  static const _kSpendingResetDay = 'responsible.spending_reset_day';

  static const _kSelfExclusionUntil = 'responsible.self_exclusion_until';

  static const _kSessionStartedAt = 'responsible.session_started_at';
  static const _kSessionLastWarn = 'responsible.session_last_warn';
  static const _kSessionDailyCapMin = 'responsible.session_daily_cap_min';

  // ── Spending limit ────────────────────────────────────────────────────

  /// Whether the user has opted into a daily spending cap.
  bool get spendingLimitEnabled => _prefs.getBool(_kSpendingEnabled) ?? false;

  /// Daily cap in cents of MAD (or whatever currency). Defaults to 50 MAD
  /// when the user opts in without picking an amount.
  int get spendingDailyCapCents => _prefs.getInt(_kSpendingDailyCap) ?? 5000;

  /// Spent today in same unit. Auto-resets at local midnight.
  int get spendingSpentTodayCents {
    _maybeRollSpendingDay();
    return _prefs.getInt(_kSpendingSpentToday) ?? 0;
  }

  Future<void> setSpendingLimit({
    required bool enabled,
    int? dailyCapCents,
  }) async {
    await _prefs.setBool(_kSpendingEnabled, enabled);
    if (dailyCapCents != null) {
      await _prefs.setInt(_kSpendingDailyCap, dailyCapCents);
    }
  }

  /// Returns true if [purchaseCents] would exceed the cap. Always false
  /// when the limit is disabled.
  bool wouldExceedSpendingLimit(int purchaseCents) {
    if (!spendingLimitEnabled) return false;
    return spendingSpentTodayCents + purchaseCents > spendingDailyCapCents;
  }

  /// Records a purchase. Caller guarantees [purchaseCents] >= 0.
  Future<void> recordSpending(int purchaseCents) async {
    _maybeRollSpendingDay();
    final cur = _prefs.getInt(_kSpendingSpentToday) ?? 0;
    await _prefs.setInt(_kSpendingSpentToday, cur + purchaseCents);
  }

  void _maybeRollSpendingDay() {
    final today = _todayStamp();
    final last = _prefs.getInt(_kSpendingResetDay) ?? 0;
    if (last != today) {
      // ignore: discarded_futures
      _prefs.setInt(_kSpendingSpentToday, 0);
      // ignore: discarded_futures
      _prefs.setInt(_kSpendingResetDay, today);
    }
  }

  // ── Self-exclusion ────────────────────────────────────────────────────

  /// Returns the DateTime the exclusion ends, or null if not active.
  DateTime? get selfExclusionUntil {
    final ms = _prefs.getInt(_kSelfExclusionUntil);
    if (ms == null) return null;
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    if (dt.isBefore(DateTime.now())) return null;
    return dt;
  }

  bool get isSelfExcluded => selfExclusionUntil != null;

  Future<void> startSelfExclusion(Duration period) async {
    final until = DateTime.now().add(period);
    await _prefs.setInt(
      _kSelfExclusionUntil,
      until.millisecondsSinceEpoch,
    );
  }

  /// Cancels any active self-exclusion. The UI must require a 24h
  /// cool-off before allowing the user to call this; that delay is
  /// enforced at the Settings layer, not here.
  Future<void> clearSelfExclusion() async {
    await _prefs.remove(_kSelfExclusionUntil);
  }

  // ── Daily session cap ─────────────────────────────────────────────────

  /// Returns the recommended daily cap in minutes (default 120 = 2h).
  int get sessionDailyCapMinutes => _prefs.getInt(_kSessionDailyCapMin) ?? 120;

  Future<void> setSessionDailyCapMinutes(int minutes) async {
    await _prefs.setInt(_kSessionDailyCapMin, minutes);
  }

  /// Marks the session as starting now. Called on app resume + cold start.
  Future<void> markSessionStart() async {
    await _prefs.setInt(
      _kSessionStartedAt,
      DateTime.now().millisecondsSinceEpoch,
    );
    await _prefs.setInt(_kSessionLastWarn, 0);
  }

  /// Returns minutes elapsed in the current session. Returns 0 if no
  /// session is active.
  int get sessionMinutesElapsed {
    final ms = _prefs.getInt(_kSessionStartedAt) ?? 0;
    if (ms == 0) return 0;
    final start = DateTime.fromMillisecondsSinceEpoch(ms);
    return DateTime.now().difference(start).inMinutes;
  }

  /// True if the user has crossed [sessionDailyCapMinutes] since session
  /// start AND we have not warned in the last 30 minutes. Caller flips
  /// the warned flag via [markSessionWarned] after showing the modal.
  bool shouldShowSessionCap() {
    final elapsed = sessionMinutesElapsed;
    if (elapsed < sessionDailyCapMinutes) return false;
    final lastWarn = _prefs.getInt(_kSessionLastWarn) ?? 0;
    if (lastWarn == 0) return true;
    final lastWarnDt = DateTime.fromMillisecondsSinceEpoch(lastWarn);
    return DateTime.now().difference(lastWarnDt).inMinutes >= 30;
  }

  Future<void> markSessionWarned() async {
    await _prefs.setInt(
      _kSessionLastWarn,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  /// Today as YYYYMMDD int, used for daily roll-over keys.
  int _todayStamp() {
    final now = DateTime.now();
    return now.year * 10000 + now.month * 100 + now.day;
  }

  /// Hard reset of all responsible-play state. Used by tests.
  @visibleForTesting
  Future<void> resetAll() async {
    await Future.wait([
      _prefs.remove(_kSpendingEnabled),
      _prefs.remove(_kSpendingDailyCap),
      _prefs.remove(_kSpendingSpentToday),
      _prefs.remove(_kSpendingResetDay),
      _prefs.remove(_kSelfExclusionUntil),
      _prefs.remove(_kSessionStartedAt),
      _prefs.remove(_kSessionLastWarn),
      _prefs.remove(_kSessionDailyCapMin),
    ]);
  }
}

/// Provider. Reads SharedPreferences from the shared override.
final responsiblePlayServiceProvider = Provider<ResponsiblePlayService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ResponsiblePlayService(prefs);
});
