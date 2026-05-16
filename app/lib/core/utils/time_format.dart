import 'package:easy_localization/easy_localization.dart';
import 'package:intl/intl.dart';

/// D1.032 - Time formatting helpers.
///
/// Two outputs that map to the brand surfaces:
///
///   * [timeAgo]   - relative (e.g. "2 min", "1 h", "hier") for activity
///                   feed, chat messages, recent picks.
///   * [matchTime] - absolute (e.g. "20:30", "ven 16 mai 20:30") for
///                   matches, kickoffs, scheduled events.
///
/// Locale-aware: pulls strings from translations when available,
/// otherwise falls back to French short forms (most defensive default
/// for the MENA + EU market).
class TimeFormat {
  TimeFormat._();

  /// Returns a short relative string ("just now", "2 min", "3 h", "hier").
  /// Uses the current EasyLocalization locale via [locale] arg or context.
  static String timeAgo(DateTime when, {String? locale}) {
    final lc = locale ?? Intl.getCurrentLocale();
    final now = DateTime.now();
    final delta = now.difference(when);

    if (delta.inSeconds < 30) return _t(lc, 'now');
    if (delta.inMinutes < 1) return _t(lc, 'sec', delta.inSeconds);
    if (delta.inMinutes < 60) return _t(lc, 'min', delta.inMinutes);
    if (delta.inHours < 24) return _t(lc, 'hour', delta.inHours);
    if (delta.inDays == 1) return _t(lc, 'yesterday');
    if (delta.inDays < 7) return _t(lc, 'day', delta.inDays);
    if (delta.inDays < 30) return _t(lc, 'week', (delta.inDays / 7).floor());

    // Older than 30 days - show absolute date.
    final fmt = DateFormat.MMMd(lc);
    return fmt.format(when);
  }

  /// Match kickoff time. Two flavours:
  /// - Same day: "20:30"
  /// - Different day: "ven 16 mai 20:30"
  static String matchTime(DateTime when, {String? locale}) {
    final lc = locale ?? Intl.getCurrentLocale();
    final now = DateTime.now();
    final sameDay =
        now.year == when.year && now.month == when.month && now.day == when.day;
    if (sameDay) {
      return DateFormat.Hm(lc).format(when);
    }
    return DateFormat('EEE d MMM HH:mm', lc).format(when);
  }

  static String _t(String lc, String token, [int? n]) {
    final dict = _strings[lc] ?? _strings['fr']!;
    final tpl = dict[token] ?? token;
    return n == null ? tpl : tpl.replaceAll('{n}', '$n');
  }

  // Inline mini-dictionary  not worth a JSON round-trip for 8 strings.
  static const Map<String, Map<String, String>> _strings = {
    'fr': {
      'now': "a l'instant",
      'sec': '{n} s',
      'min': '{n} min',
      'hour': '{n} h',
      'yesterday': 'hier',
      'day': 'il y a {n} j',
      'week': 'il y a {n} sem',
    },
    'en': {
      'now': 'just now',
      'sec': '{n}s',
      'min': '{n}m',
      'hour': '{n}h',
      'yesterday': 'yesterday',
      'day': '{n}d ago',
      'week': '{n}w ago',
    },
    'ar': {
      'now': 'الآن',
      'sec': 'منذ {n} ث',
      'min': 'منذ {n} د',
      'hour': 'منذ {n} س',
      'yesterday': 'أمس',
      'day': 'منذ {n} ي',
      'week': 'منذ {n} أسبوع',
    },
  };
}

extension TimeAgoExt on DateTime {
  /// Convenience: `myDate.timeAgo()` returns the localized timeago string.
  String timeAgo({String? locale}) => TimeFormat.timeAgo(this, locale: locale);
}
