import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';

class AppTheme {
  AppTheme._();

  // v18.3.10 — Arabic typography fallback. Bundled IBM Plex Sans Arabic
  // (see pubspec.yaml flutter: fonts:) is listed FIRST so AR glyphs render
  // identically on every device instead of a broken/Tofu system font; the
  // platform Arabic fonts follow as a safety net. Flutter silently ignores
  // any unknown family in this list, so it is safe even before the .ttf is
  // bundled — it will NOT break the build. Mirrors
  // BrandTypography._arabicFallback for call-sites that bypass the theme.
  static const List<String> _arabicFallback = <String>[
    'IBMPlexSansArabic', // bundled (assets/fonts/), preferred for AR
    '.SF Arabic', // iOS system Arabic
    'Geeza Pro', // older iOS fallback
    'Noto Naskh Arabic', // Android system Arabic
  ];

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      // S120 — la police PAR DÉFAUT du thème manquait.
      //
      // Le `textTheme` ci-dessous déclare des tailles, des graisses et un
      // `fontFamilyFallback` arabe, mais jamais de `fontFamily`. Tout texte
      // qui ne passe pas par `BrandTypography` retombait donc sur la police
      // système : Roboto sur Android, SF Pro sur iOS, Arial sur web. Trois
      // rendus différents pour la même app, et aucun n'est la marque.
      //
      // C'est le premier golden plein cadre qui l'a montré : dans un test,
      // « police système » veut dire Ahem, qui dessine chaque glyphe en
      // rectangle plein — l'écran Divisions était pavé de blocs blancs là
      // où il y a du texte. Le test ne mentait pas, il révélait.
      //
      // Inter est déjà la police de corps de la marque et est empaquetée.
      // Le repli arabe reste explicite : IBM Plex Sans Arabic n'a pas de
      // glyphes latins, il ne peut donc pas servir de police primaire.
      fontFamily: 'Inter',
      fontFamilyFallback: _arabicFallback,
      // S102 #17 — design tokens (motion Kowalski + radii) via extension:
      // widgets read RivalaTokens.of(context), tests inject variants.
      extensions: const [RivalaTokens.standard],
      // v15 PP-024 — iOS-style bounce on all platforms for premium feel.
      // Overrides Android's default clamping scroll physics globally.
      scrollbarTheme: const ScrollbarThemeData(
        thumbVisibility: WidgetStatePropertyAll(false),
      ),
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface2,
        error: AppColors.destructive,
        onSurface: AppColors.foreground,
        onError: Colors.white,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 48,
          fontWeight: FontWeight.w700,
          color: AppColors.foreground,
          height: 1,
          fontFamilyFallback: _arabicFallback,
        ),
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: AppColors.foreground,
          height: 1.1,
          fontFamilyFallback: _arabicFallback,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.foreground,
          height: 1.2,
          fontFamilyFallback: _arabicFallback,
        ),
        headlineSmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: AppColors.foreground,
          height: 1.3,
          fontFamilyFallback: _arabicFallback,
        ),
        bodyLarge: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w400,
          color: AppColors.foreground,
          height: 1.5,
          fontFamilyFallback: _arabicFallback,
        ),
        bodyMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: AppColors.foreground,
          height: 1.5,
          fontFamilyFallback: _arabicFallback,
        ),
        bodySmall: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.mutedForeground,
          height: 1.4,
          fontFamilyFallback: _arabicFallback,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.mutedForeground,
          height: 1.3,
          fontFamilyFallback: _arabicFallback,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface2,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: Colors.white.withValues(alpha: 0.05),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.black,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.foreground,
          side: BorderSide(
            color: Colors.white.withValues(alpha: 0.1),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface3,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: 0.05),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: 0.05),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.destructive,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }
}
