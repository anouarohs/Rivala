import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// Spacing scale — multiples of 4. Use these constants instead of raw numbers.
///
/// Source of truth for all paddings, gaps, insets across the app. Extending
/// is allowed, but do not introduce intermediate values (e.g. 14, 18).
///
/// Reference:
///   - Apple HIG (8pt grid)
///   - Material 3 (4dp grid)
///   - Linear / Robinhood / Coinbase (4-8 grid)
class AppSpacing {
  AppSpacing._();

  static const double x0 = 0;
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20;
  static const double x6 = 24;
  static const double x7 = 28;
  static const double x8 = 32;
  static const double x10 = 40;
  static const double x12 = 48;
  static const double x14 = 56;
  static const double x16 = 64;
  static const double x20 = 80;
  static const double x24 = 96;
}

/// Border radius tokens — only these values are allowed.
///
/// Reference:
///   - 8  : chips, badges
///   - 12 : inputs, small buttons
///   - 16 : cards, primary buttons
///   - 20 : large buttons, segments
///   - 24 : modals (top), sheets
///   - 32 : full sheets, pills
class AppRadius {
  AppRadius._();

  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double full = 999;

  static BorderRadius get rxs => BorderRadius.circular(xs);
  static BorderRadius get rsm => BorderRadius.circular(sm);
  static BorderRadius get rmd => BorderRadius.circular(md);
  static BorderRadius get rlg => BorderRadius.circular(lg);
  static BorderRadius get rxl => BorderRadius.circular(xl);
  static BorderRadius get rxxl => BorderRadius.circular(xxl);
  static BorderRadius get rfull => BorderRadius.circular(full);
}

/// Elevation tokens — semantic shadow + border combinations.
///
/// Material elevation does not work cleanly in dark mode glass UIs, so each
/// level is expressed as a pre-baked BoxShadow list against `AppColors`.
///
///   - flat     : flat surfaces (cards inline in feed)
///   - raised   : cards lifted from background (1dp)
///   - lifted   : modals, bottom sheets (4dp)
///   - floating : FABs, toasts, dialogs (8dp)
class AppElevation {
  AppElevation._();

  static const List<BoxShadow> flat = <BoxShadow>[];

  static List<BoxShadow> get raised => <BoxShadow>[
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get lifted => <BoxShadow>[
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.20),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> get floating => <BoxShadow>[
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.32),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.06),
          blurRadius: 32,
          offset: const Offset(0, 0),
        ),
      ];
}
