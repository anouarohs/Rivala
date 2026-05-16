/// D3.010 - Push timing rules.
///
/// Helpers to gate when a push (or any visible interruption) is
/// permitted in the user's local time. Used by:
///
///   - Server-side scheduling (mirror these rules in Edge Functions
///     match-start-broadcast / coin-drop-broadcast - see steering doc
///     `docs/PUSH_TIMING.md` once that EF is touched).
///   - Client-side local notifications (foreground InAppBanner).
///
/// Rules (single-source-of-truth for v15):
///   - Quiet hours : 23:00 - 07:00 local time, no push at all.
///   - Match start : OK 15 min before kickoff.
///   - Tipster picks : OK only when user follows the tipster.
///   - Derby reminders : max 1 / day, OK 1h before kickoff.
///
/// All checks are pure functions on a [DateTime] so they can be
/// invoked from tests deterministically.
class PushTiming {
  PushTiming._();

  /// Quiet hours start (inclusive) - 23:00.
  static const int quietStartHour = 23;

  /// Quiet hours end (exclusive) - 07:00.
  static const int quietEndHour = 7;

  /// True if [when] (typically `DateTime.now()`) is inside the quiet
  /// window. Treats quietStart..24:00 + 00:00..quietEnd as quiet.
  static bool isInQuietHours(DateTime when) {
    final h = when.hour;
    return h >= quietStartHour || h < quietEndHour;
  }

  /// Returns the next time outside quiet hours. Used by Edge Functions
  /// to defer scheduled pushes until 07:00 local.
  static DateTime nextNonQuietTime(DateTime from) {
    if (!isInQuietHours(from)) return from;
    // If we are after quietStartHour, jump to next day's quietEndHour.
    final next = from.hour >= quietStartHour
        ? DateTime(from.year, from.month, from.day + 1, quietEndHour)
        : DateTime(from.year, from.month, from.day, quietEndHour);
    return next;
  }

  /// True if a match-start push for [kickoffAt] should fire now.
  /// Window: 15 minutes before kickoff, but never inside quiet hours.
  static bool shouldFireMatchStart(DateTime kickoffAt, {DateTime? now}) {
    final at = now ?? DateTime.now();
    if (isInQuietHours(at)) return false;
    final diff = kickoffAt.difference(at).inMinutes;
    return diff <= 15 && diff >= -1; // 15min before to 1min after
  }

  /// True if a derby reminder push for [kickoffAt] should fire now.
  /// Window: 1h before kickoff, never inside quiet hours.
  static bool shouldFireDerbyReminder(DateTime kickoffAt, {DateTime? now}) {
    final at = now ?? DateTime.now();
    if (isInQuietHours(at)) return false;
    final diff = kickoffAt.difference(at).inMinutes;
    return diff <= 60 && diff > 15;
  }
}
