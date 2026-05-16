import 'package:intl/intl.dart';

/// D1.031 - Compact and currency number formatting.
///
/// Two flavours:
///
///   * [compactCoins] - "1.2K", "850K", "1.4M" using locale-aware compact
///                      grammar. Replaces the half-dozen inline
///                      `(value / 1000).toStringAsFixed(1)` patterns.
///   * [currency]     - "12,99 MAD" / "$12.99" / "12,99 ?" via locale +
///                      currency code arguments. MENA codes (MAD, DZD,
///                      EGP, TND) are handled like any standard ISO 4217.
class NumberFormatRivala {
  NumberFormatRivala._();

  /// Compact coin balance: "999" -> "999", "1234" -> "1.2K", "850000"
  /// -> "850K", "1500000" -> "1.5M". Locale-aware (Arabic uses Eastern
  /// Arabic numerals when Intl.getCurrentLocale() == 'ar').
  static String compactCoins(num value, {String? locale}) {
    final lc = locale ?? Intl.getCurrentLocale();
    final fmt = NumberFormat.compact(locale: lc);
    return fmt.format(value);
  }

  /// Plain integer with thousands separator: "1234" -> "1,234" (en) or
  /// "1 234" (fr) or "??????" digits (ar).
  static String thousands(num value, {String? locale}) {
    final lc = locale ?? Intl.getCurrentLocale();
    return NumberFormat.decimalPattern(lc).format(value);
  }

  /// Currency formatting: ([12.99], 'MAD', 'fr') -> "12,99 MAD".
  /// Use [currencyCode] in ISO 4217 form (MAD, DZD, EGP, TND, EUR, USD).
  /// When [currencyCode] is null, defaults to MAD (primary launch market).
  static String currency(
    num value, {
    String? currencyCode,
    String? locale,
    int decimals = 2,
  }) {
    final lc = locale ?? Intl.getCurrentLocale();
    final code = currencyCode ?? 'MAD';
    final fmt = NumberFormat.currency(
      locale: lc,
      name: code,
      decimalDigits: decimals,
    );
    return fmt.format(value);
  }
}
