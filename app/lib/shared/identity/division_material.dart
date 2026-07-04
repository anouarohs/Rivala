import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// S102 P2 — Evolving Division Materials.
///
/// The FUT lesson (docs/RIVALA_S100_SIGNATURE_KIT.md §B4): the material
/// communicates the rank, not just the color. G+D's "exclusivity through
/// restraint" — lower tiers are dark and matte; only the top tiers earn
/// metallic sheen, a shimmer sweep and a glow. One parametric renderer,
/// seven materials, applied consistently everywhere a division shows.
///
/// Purple is reserved for Ultra (brand doctrine) — it appears here only
/// on that tier.
@immutable
class DivisionMaterial {
  const DivisionMaterial({
    required this.face,
    required this.rim,
    required this.glyph,
    this.metallic = false,
    this.shimmer = false,
    this.glow = 0,
  });

  /// Top→bottom gradient of the shield face.
  final List<Color> face;

  /// Border/rim color.
  final Color rim;

  /// Shield glyph tint.
  final Color glyph;

  /// Adds a specular top-left sheen (brushed-metal read).
  final bool metallic;

  /// Slow ambient foil sweep — reserved for the earned tiers (elite+).
  final bool shimmer;

  /// Outer glow alpha (0 = matte, no bloom).
  final double glow;

  static DivisionMaterial of(String? division) {
    switch ((division ?? 'rookie').toLowerCase()) {
      case 'starter':
        return const DivisionMaterial(
          face: [Color(0xFF213448), Color(0xFF151E29)],
          rim: Color(0xFF3B82F6),
          glyph: Color(0xFF6FA8FF),
          glow: 0.12,
        );
      case 'captain':
        return const DivisionMaterial(
          face: [Color(0xFF12362A), Color(0xFF0C2018)],
          rim: Color(0xFF10B981),
          glyph: Color(0xFF3FE0A8),
          metallic: true,
          glow: 0.15,
        );
      case 'ultra':
        return const DivisionMaterial(
          face: [Color(0xFF2E1A55), Color(0xFF190E33)],
          rim: Color(0xFF7C3AED),
          glyph: Color(0xFFB18CFF),
          metallic: true,
          glow: 0.22,
        );
      case 'elite':
        return const DivisionMaterial(
          face: [Color(0xFF4A3A12), Color(0xFF261C08)],
          rim: AppColors.goldBrand,
          glyph: AppColors.goldHi,
          metallic: true,
          shimmer: true,
          glow: 0.24,
        );
      case 'legend':
        return const DivisionMaterial(
          face: [Color(0xFF4E121F), Color(0xFF2A0A11)],
          rim: Color(0xFFBE123C),
          glyph: Color(0xFFFF5C79),
          metallic: true,
          shimmer: true,
          glow: 0.26,
        );
      case 'icon':
        // Stark platinum + gold (FUT Icon codes): near-white foil.
        return const DivisionMaterial(
          face: [Color(0xFF3A3A3E), Color(0xFF1A1A1D)],
          rim: AppColors.silverIcon,
          glyph: AppColors.goldIconic,
          metallic: true,
          shimmer: true,
          glow: 0.22,
        );
      default: // rookie — matte graphite, no light earned yet.
        return const DivisionMaterial(
          face: [Color(0xFF2A333C), Color(0xFF171E25)],
          rim: Color(0xFF4A5866),
          glyph: Color(0xFF8B95A1),
        );
    }
  }
}
