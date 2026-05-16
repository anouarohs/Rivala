import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/wcag_contrast.dart';

/// D1.005 - WCAG AA contrast audit for the canonical brand pairs.
///
/// Locks in the contrast budget at CI time. Adding a new color pair to
/// the UI without verifying it fails this test if you call WcagContrast
/// from a widget. The pairs below are the high-impact text surfaces
/// users see on every screen.
void main() {
  group('WCAG AA - body text on backgrounds', () {
    test('foreground on background', () {
      final r = WcagContrast.ratio(AppColors.foreground, AppColors.background);
      // Body text must be >= 4.5:1.
      expect(r, greaterThanOrEqualTo(4.5),
          reason: 'AppColors.foreground on background = $r:1, AA needs 4.5');
    });

    test('foreground on surface2', () {
      final r = WcagContrast.ratio(AppColors.foreground, AppColors.surface2);
      expect(r, greaterThanOrEqualTo(4.5));
    });

    test('foreground on surface3', () {
      final r = WcagContrast.ratio(AppColors.foreground, AppColors.surface3);
      expect(r, greaterThanOrEqualTo(4.5));
    });

    test('mutedForeground on background passes large-text AA', () {
      final r = WcagContrast.ratio(
        AppColors.mutedForeground,
        AppColors.background,
      );
      // mutedForeground is reserved for large/secondary text - 3:1 minimum.
      expect(r, greaterThanOrEqualTo(3.0),
          reason: 'mutedForeground on background = $r:1, AA-large needs 3.0');
    });
  });

  group('WCAG AA - brand accents on backgrounds', () {
    test('primary teal on background passes large-text AA', () {
      final r = WcagContrast.ratio(AppColors.primary, AppColors.background);
      // Primary teal is used for icons / large CTAs - 3:1 minimum.
      expect(r, greaterThanOrEqualTo(3.0));
    });

    test('warning gold on background passes large-text AA', () {
      final r = WcagContrast.ratio(AppColors.warning, AppColors.background);
      expect(r, greaterThanOrEqualTo(3.0));
    });

    test('destructive red on background passes large-text AA', () {
      final r = WcagContrast.ratio(
        AppColors.destructive,
        AppColors.background,
      );
      expect(r, greaterThanOrEqualTo(3.0));
    });

    test('profit green on background passes large-text AA', () {
      final r = WcagContrast.ratio(AppColors.profit, AppColors.background);
      expect(r, greaterThanOrEqualTo(3.0));
    });
  });

  group('WCAG AA - black-on-gold (R-Coin / premium chips)', () {
    test('jetBlack on goldBrand passes normal-text AA', () {
      final r = WcagContrast.ratio(AppColors.jetBlack, AppColors.goldBrand);
      // Used inside the R-Coin glyph + premium tier chips.
      expect(r, greaterThanOrEqualTo(4.5));
    });
  });
}
