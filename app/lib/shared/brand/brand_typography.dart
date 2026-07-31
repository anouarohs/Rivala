import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// Rivala type scale.
///
/// The runtime bundle ships three families:
///   * SpaceGrotesk (500, 700) — display / hero / tile labels
///   * Inter        (400, 500, 600) — body, UI, descriptions
///   * JetBrainsMono (500, 600, 700) — KPIs, scores, timestamps
///
/// The constants below are the seven scales we use across the app. Add
/// here BEFORE inlining a new `TextStyle(fontFamily: ..., fontSize: ...)`
/// at a callsite. Drift across screens is what kills brand consistency.
///
/// Source-of-truth doc: `shared/brand/README.md` (typography table).
class BrandTypography {
  BrandTypography._();

  // ── Display (SpaceGrotesk Bold) ───────────────────────────────────────

  /// Hero title, splash wordmark. 32sp.
  static const TextStyle displayLarge = TextStyle(
    fontFamily: 'SpaceGrotesk',
    fontFamilyFallback: _arabicFallback,
    fontWeight: FontWeight.w700,
    fontSize: 32,
    height: 1.1,
    letterSpacing: -0.5,
    color: AppColors.foreground,
  );

  /// Section header, panel title. 22sp.
  static const TextStyle displayMedium = TextStyle(
    fontFamily: 'SpaceGrotesk',
    fontFamilyFallback: _arabicFallback,
    fontWeight: FontWeight.w700,
    fontSize: 22,
    height: 1.2,
    color: AppColors.foreground,
  );

  /// Card title. 16sp.
  static const TextStyle displaySmall = TextStyle(
    fontFamily: 'SpaceGrotesk',
    fontFamilyFallback: _arabicFallback,
    fontWeight: FontWeight.w700,
    fontSize: 16,
    height: 1.3,
    color: AppColors.foreground,
  );

  // ── Body (Inter) ──────────────────────────────────────────────────────

  /// Default body copy. 14sp.
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: _arabicFallback,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    height: 1.4,
    color: AppColors.foreground,
  );

  /// Caption, footnote, secondary metadata. 12sp.
  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: _arabicFallback,
    fontWeight: FontWeight.w500,
    fontSize: 12,
    height: 1.35,
    color: AppColors.mutedForeground,
  );

  // ── Numeric / mono (JetBrainsMono) ────────────────────────────────────

  /// Hero numeric — coin balance, division progress, big KPI. 24sp.
  static const TextStyle monoLarge = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontFamilyFallback: _arabicFallback,
    fontWeight: FontWeight.w700,
    fontSize: 24,
    letterSpacing: 0.5,
    color: AppColors.foreground,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Stat box value, leaderboard rank. 14sp.
  static const TextStyle monoMedium = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontFamilyFallback: _arabicFallback,
    fontWeight: FontWeight.w600,
    fontSize: 14,
    letterSpacing: 0.5,
    color: AppColors.foreground,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Tag, badge label, timestamp. 10sp.
  static const TextStyle monoSmall = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontFamilyFallback: _arabicFallback,
    fontWeight: FontWeight.w600,
    fontSize: 10,
    letterSpacing: 1,
    color: AppColors.mutedForeground,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // ── v15 D1.003 — Arabic-aware helper ──────────────────────────────────
  //
  // For Arabic text, we use platform fontFamilyFallback chain so the OS
  // picks the best Arabic font available (San Francisco Arabic on iOS,
  // Noto Naskh / system Arabic on Android). This keeps APK size small
  // and gives native-feel readability in MENA. If we ever bundle
  // IBMPlexSansArabic .ttf locally (see pubspec.yaml comment), the
  // fallback chain still works as a safety net.
  // S120 — `Inter` OUVRE désormais la chaîne, avant l'arabe.
  //
  // Le nom `_arabicFallback` disait la seule chose qu'il faisait, et c'était
  // le trou : les polices d'affichage de la marque ne couvrent pas tous les
  // signes qu'on met dans les traductions. Lu directement dans les `cmap` :
  //
  //   Archivo, SpaceGrotesk  →  ni ▶  ni ✓  ni ✗
  //   Anton                  →  ni ✓  ni ✗
  //   IBM Plex Sans Arabic   →  ni ▶  ni ✗
  //   Inter, JetBrains Mono  →  tout
  //
  // Sans repli latin, un glyphe absent tombait directement sur l'arabe (qui
  // ne l'a pas non plus) puis sur le tofu — le carré vide. Vu à l'écran sur
  // le hub Jeux : le bouton « ▶ ×2 (AD) » affichait un carré. Et ça touchait
  // les trois langues, pas seulement l'arabe.
  //
  // Inter est déjà empaquetée et couvre tout ce qu'on utilise : la mettre en
  // tête coûte zéro octet et ferme la classe entière. L'arabe reste juste
  // derrière — Inter n'a pas de glyphes arabes, elle ne peut donc pas
  // « voler » un caractère arabe à IBM Plex.
  static const List<String> _arabicFallback = <String>[
    'Inter', // couvre les signes que les polices d'affichage n'ont pas
    'IBMPlexSansArabic', // bundled if added later
    '.SF Arabic', // iOS system Arabic
    'Geeza Pro', // older iOS fallback
    'Noto Naskh Arabic', // Android system Arabic
  ];

  /// Apply Arabic-aware fontFamilyFallback to any base TextStyle.
  ///
  /// Usage: `BrandTypography.arabic(BrandTypography.bodyMedium)`
  /// Or wire automatically in `BrandTypography.body(locale)` based on
  /// `Localizations.localeOf(context).languageCode == 'ar'`.
  static TextStyle arabic(TextStyle base) {
    return base.copyWith(fontFamilyFallback: _arabicFallback);
  }

  /// Locale-aware variant of [bodyMedium].
  static TextStyle bodyMediumFor(Locale locale) {
    return locale.languageCode == 'ar' ? arabic(bodyMedium) : bodyMedium;
  }

  // ── S100 — Archivo variable: sports-editorial display roles ───────────
  //
  // 2026 sports type grammar (see docs/RIVALA_S100_SIGNATURE_KIT.md):
  // condensed = intensity, extended = swagger, italic = motion. Archivo's
  // wght×wdth axes + italics do all three from one bundled file. These
  // roles COMPLEMENT Anton (hero scores) — they do not replace it.

  /// Speed headline — condensed bold ITALIC. For anything live/hot/
  /// streaking: live banners, momentum labels, hot-streak headlines.
  /// Pairs with the -8° Speed Slant on containers.
  static TextStyle speed({
    double fontSize = 14,
    Color? color,
    double letterSpacing = 0.4,
  }) {
    return TextStyle(
      fontFamily: 'Archivo',
      fontStyle: FontStyle.italic,
      fontWeight: FontWeight.w800,
      fontVariations: const [
        FontVariation('wght', 800),
        FontVariation('wdth', 75),
      ],
      fontFeatures: const [FontFeature.tabularFigures()],
      fontSize: fontSize,
      height: 1.05,
      letterSpacing: letterSpacing,
      color: color ?? AppColors.foreground,
      fontFamilyFallback: _arabicFallback,
    );
  }

  /// Swagger caps — EXPANDED black. For section/brand moments only
  /// (division names, tournament titles, promotion screens). Use
  /// sparingly: extended caps lose their power when everywhere.
  static TextStyle swagger({
    double fontSize = 18,
    Color? color,
    double letterSpacing = 1.2,
  }) {
    return TextStyle(
      fontFamily: 'Archivo',
      fontWeight: FontWeight.w900,
      fontVariations: const [
        FontVariation('wght', 880),
        FontVariation('wdth', 118),
      ],
      // Tabular so a swagger label carrying a number (division tier,
      // tournament count) never jitters — S105 premium craft §9.
      fontFeatures: const [FontFeature.tabularFigures()],
      fontSize: fontSize,
      height: 1.05,
      letterSpacing: letterSpacing,
      color: color ?? AppColors.foreground,
      fontFamilyFallback: _arabicFallback,
    );
  }

  // ── v15 D1.002 — Semantic text style factories ────────────────────────
  //
  // Use these instead of inlining `fontFamily: 'SpaceGrotesk'` at call
  // sites. They compose with copyWith so you can override size/weight
  // without losing the family assignment.

  /// Display family (SpaceGrotesk). Use for titles, hero text, CTAs.
  static TextStyle display({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double? height,
    double? letterSpacing,
  }) =>
      TextStyle(
        fontFamily: 'SpaceGrotesk',
        fontFamilyFallback: _arabicFallback,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color ?? AppColors.foreground,
        height: height,
        letterSpacing: letterSpacing,
      );

  /// Body family (Inter). Use for descriptions, subtitles, form labels.
  static TextStyle body({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? height,
  }) =>
      TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: _arabicFallback,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color ?? AppColors.foreground,
        height: height,
      );

  /// Mono family (JetBrainsMono). Use for KPIs, scores, timestamps, badges.
  /// Includes tabular figures for aligned numeric columns.
  static TextStyle mono({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
    double? letterSpacing,
  }) =>
      TextStyle(
        fontFamily: 'JetBrainsMono',
        fontFamilyFallback: _arabicFallback,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color ?? AppColors.foreground,
        letterSpacing: letterSpacing,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  // ── v18 D1.003 — Anton (signature display) ────────────────────────────
  //
  // Anton is the v13 signature display font for hero scores, countdown
  // numbers, the RIVALA wordmark, and any "wow" numeric. It's a tall
  // narrow display sans serif with high impact density. We bundle it
  // local (170KB OFL).
  //
  // Default lineHeight is 0.9 (matches v13 spec). Letter spacing is
  // negative for big sizes to tighten the visual block.

  /// Anton family (signature display). Use ONLY for hero scores,
  /// countdown numbers, hero CTAs, the wordmark, and division
  /// elevation moments. Do not use for body copy.
  static TextStyle display1({
    double fontSize = 80,
    Color? color,
    double height = 0.9,
    double letterSpacing = -1.6,
  }) =>
      TextStyle(
        fontFamily: 'Anton',
        fontFamilyFallback: _arabicFallback,
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.foreground,
        height: height,
        letterSpacing: letterSpacing,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Anton, smaller scale for VS / countdown. 50sp default.
  static TextStyle displayCountdown({
    double fontSize = 50,
    Color? color,
    double letterSpacing = -1.0,
  }) =>
      TextStyle(
        fontFamily: 'Anton',
        fontFamilyFallback: _arabicFallback,
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.foreground,
        height: 0.9,
        letterSpacing: letterSpacing,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  // ── v18 D1.006 — Display1 desktop variant + label-caps ────────────────
  //
  // From RIVALA_Final_Design_v18/v18/tokens.jsx typography spec:
  //   - display-hero (desktop)  120px / 0.95 lh / -0.04em
  //   - display-hero-mobile      64px / 0.95 lh / -0.02em (we keep our 80px)
  //   - label-caps               10px / SpaceGrotesk 700 / 0.2em letter
  //
  // The desktop variant is for tablet/web hero panels. Mobile keeps the
  // 80px display1() above. labelCaps replaces the inline 11px caption
  // pattern across the v18 chips/tags.

  /// Anton, desktop hero variant 120px. Use for tablet/web hero panels
  /// (LayoutBuilder > 600px width).
  static TextStyle display1Desktop({
    double fontSize = 120,
    Color? color,
  }) =>
      TextStyle(
        fontFamily: 'Anton',
        fontFamilyFallback: _arabicFallback,
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.foreground,
        height: 0.95,
        letterSpacing: -fontSize * 0.04,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Space Grotesk caps at 10px with wide tracking, for chips/tags/labels.
  /// v18 spec calls this `label-caps` and uses it on every micro-label.
  static TextStyle labelCaps({Color? color}) => TextStyle(
        fontFamily: 'SpaceGrotesk',
        fontFamilyFallback: _arabicFallback,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 2,
        color: color ?? AppColors.mutedForeground,
      );
}
