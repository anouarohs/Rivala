import 'dart:math' as math;

import 'package:flutter/material.dart';

/// D1.005 — WCAG AA Contrast verification helpers.
///
/// Computes the WCAG 2.1 contrast ratio between two colors. Used to:
///
///   1. Document the brand palette compliance (see audit doc).
///   2. Optionally guard runtime contrast in debug mode when devs add
///      new color combinations (assert at top of widget build()).
///
/// Targets:
///   - Normal text   (< 18pt or < 14pt bold) -> 4.5:1 AA / 7:1 AAA
///   - Large text    (>= 18pt or >= 14pt bold) -> 3:1   AA / 4.5:1 AAA
///   - UI components (icons, borders)        -> 3:1   AA non-text
///
/// Reference: https://www.w3.org/TR/WCAG21/#contrast-minimum
class WcagContrast {
  WcagContrast._();

  /// Relative luminance per WCAG 2.1 sRGB formula.
  static double luminance(Color c) {
    double channel(double s) {
      return s <= 0.03928
          ? s / 12.92
          : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
    }

    final r = channel(c.r);
    final g = channel(c.g);
    final b = channel(c.b);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  /// Contrast ratio between [a] and [b] in the range [1, 21].
  static double ratio(Color a, Color b) {
    final la = luminance(a);
    final lb = luminance(b);
    final lighter = la > lb ? la : lb;
    final darker = la > lb ? lb : la;
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// True if [fg] on [bg] passes WCAG AA for normal-sized body text.
  static bool passesAaNormalText(Color fg, Color bg) => ratio(fg, bg) >= 4.5;

  /// True if [fg] on [bg] passes WCAG AA for large text or non-text UI.
  static bool passesAaLargeOrUi(Color fg, Color bg) => ratio(fg, bg) >= 3.0;

  /// True if [fg] on [bg] passes WCAG AAA for normal-sized body text.
  static bool passesAaaNormalText(Color fg, Color bg) => ratio(fg, bg) >= 7.0;

  /// Returns a textual report - used in dev-only auditing.
  static String auditPair(String label, Color fg, Color bg) {
    final r = ratio(fg, bg);
    final aa = r >= 4.5 ? 'AA' : (r >= 3.0 ? 'AA-large' : 'FAIL');
    final aaa = r >= 7.0 ? ' AAA' : '';
    return '$label : ${r.toStringAsFixed(2)}:1 [$aa$aaa]';
  }
}
