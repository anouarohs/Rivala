import 'package:flutter/material.dart';

/// Rivala Design System Colors
/// Source: shared/tokens.json
class AppColors {
  AppColors._();

  // Backgrounds
  static const Color background = Color(0xFF050E12);
  static const Color surface1 = Color(0xFF050E12);
  static const Color surface2 = Color(0xFF071018);
  static const Color surface3 = Color(0xFF0D1924);
  static const Color surface = surface2;
  static const Color surfaceHover = Color(0xFF15242F);
  static const Color border = Color(0xFF1A2A37);
  static const Color borderVariant = Color(0xFF243A4B);

  // Foregrounds
  static const Color foreground = Color(0xFFE6EAEE);
  static const Color mutedForeground = Color(0xFF8B95A1);
  static const Color secondaryForeground = Color(0xFFD4DAE1);

  // Brand
  static const Color primary = Color(0xFF14E7B8); // Teal neon
  static const Color secondary = Color(0xFF1FD5FF); // Cyan
  static const Color accent = Color(0xFF1FD5FF); // Cyan
  static const Color neonPurple = Color(0xFFA46EF0);

  // Semantic
  static const Color profit = Color(0xFF18C866);
  static const Color loss = Color(0xFFD93636);
  static const Color warning = Color(0xFFF5A524);
  static const Color destructive = Color(0xFFD93636);

  // Divisions
  static const Color divRookie = Color(0xFF78848F);
  static const Color divStarter = Color(0xFF3B82F6);
  static const Color divCaptain = Color(0xFF10B981);
  static const Color divUltra = Color(0xFF7C3AED);
  static const Color divElite = Color(0xFFD4AF37);
  static const Color divLegend = Color(0xFFBE123C);
  static const Color divIcon = Color(0xFF1F1F1F);

  // Roles
  static const Color rolePremium = Color(0xFF10B981);
  static const Color roleTipster = Color(0xFFD4AF37);
  static const Color roleVerified = Color(0xFF4A90E2);
  static const Color roleSponsor = Color(0xFFF59E0B);
  static const Color roleFounder = Color(0xFFE5E4E2);

  static Color divisionColor(String? division) {
    return switch ((division ?? 'rookie').toLowerCase()) {
      'starter' => divStarter,
      'captain' => divCaptain,
      'ultra' => divUltra,
      'elite' => divElite,
      'legend' => divLegend,
      'icon' => divElite,
      _ => divRookie,
    };
  }
}

