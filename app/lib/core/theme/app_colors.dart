import 'package:flutter/material.dart';

/// Rivala Design System Colors
/// Source: shared/tokens.json
class AppColors {
  AppColors._();

  // Backgrounds — S118: aligned on the Claude Design V4 spec (COLORS.md).
  //
  // The old ladder was flat where it mattered most: `surface1` was the SAME
  // hex as `background`, so a card sitting on the page did not lift off it
  // AT ALL, and the two upper steps were darker than the design. Depth on a
  // near-black UI comes almost entirely from this ladder — that flattening
  // is a concrete cause of the "cheap" read the founder kept reporting.
  //
  // The V4 steps are ~+3 % luminance apart, which is the smallest gap that
  // still separates two panels without looking like grey boxes.
  static const Color background = Color(0xFF050E12);
  static const Color surface1 = Color(0xFF0A141D);
  static const Color surface2 = Color(0xFF0C1620);
  static const Color surface3 = Color(0xFF12242B);
  static const Color surface = surface2;
  static const Color surfaceHover =
      Color(0xFF131F2C); // v18 D1.001 — match v13 exact
  // v18 D1.001 — borders are translucent white in v13. Translucent
  // borders compose correctly with BackdropFilter and gradient hero
  // backgrounds where the opaque slate would create a visible seam.
  static Color get borderTranslucent => Colors.white.withValues(alpha: 0.08);
  static Color get borderTranslucentHi => Colors.white.withValues(alpha: 0.14);
  // Legacy opaque borders kept for non-glass surfaces.
  static const Color border = Color(0xFF1A2A37);
  static const Color borderVariant = Color(0xFF243A4B);

  // Foregrounds
  static const Color foreground = Color(0xFFE6EAEE);
  static const Color foregroundSecondary =
      Color(0xFFB8C2CC); // v18 D1.001 — v13 fg2
  static const Color mutedForeground = Color(0xFF8B95A1);
  static const Color foregroundDim =
      Color(0xFF5A6470); // v18 D1.001 — v13 fgDim
  static const Color secondaryForeground = Color(0xFFD4DAE1);

  // Brand
  static const Color primary = Color(0xFF14E7B8); // Teal neon
  static const Color primaryHi =
      Color(0xFF22F5C7); // v18 D1.001 — hover/glow stop
  static const Color secondary = Color(0xFF1FD5FF); // Cyan
  static const Color accent = Color(0xFF1FD5FF); // Cyan
  static const Color accentHi = Color(0xFF5BE0FF); // v18 D1.001
  static const Color neonPurple = Color(0xFFA46EF0);

  // Semantic
  static const Color profit = Color(0xFF18C866);
  static const Color loss = Color(0xFFE0455B); // v18 D1.001 — v13 spec rose-red
  static const Color live = Color(0xFFFF4757); // v18 D1.001 — distinct LIVE red
  static const Color warning = Color(0xFFF5A524);
  static const Color amber = Color(0xFFD7972F); // v18 D1.001 — sponsored tone
  static const Color destructive = loss;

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
      'icon' => divIcon,
      _ => divRookie,
    };
  }

  // ─── v15 D1.001 — Brand gold scale (R-Coin gradient + premium badges) ───
  static const Color goldHi =
      Color(0xFFFFE269); // bright gold (jersey, crown gradient top)
  static const Color goldMid =
      Color(0xFFFFE36A); // light gold (coin face highlight)
  static const Color goldLo =
      Color(0xFF9E7A11); // deep gold (crown gradient bottom)
  static const Color goldDeep = Color(0xFF8E6713); // coin rim deep gold
  static const Color goldShadow = Color(0xFF5C3F0A); // R-Coin debossed letter
  static const Color goldBrand = Color(0xFFF5C518); // primary brand gold
  static const Color goldElite =
      Color(0xFFD4AF37); // elite division gold (alias divElite)
  static const Color goldIconic = Color(0xFFFFD700); // iconic rarity gold

  // ─── v15 D1.001 — Rarity colors (avatars + store packs) ─────────────
  static const Color rarityCommon = Color(0xFF9D9D9D);
  static const Color rarityRare = Color(0xFF0070DD); // blue
  static const Color rarityEpic = Color(0xFF8B5CF6); // purple
  static const Color rarityEpicAlt = Color(0xFFA335EE); // store epic
  static const Color rarityMythicPink = Color(0xFFFF3CAC); // mythic pink-purple
  static const Color rarityMythicGold =
      Color(0xFFFF6B9D); // mythic pink gradient

  // ─── v15 D1.001 — Silver / steel (icon division light variant) ──────
  static const Color silverIcon = Color(0xFFE5E4E2); // icon division on dark bg

  // ─── v15 D1.001 — Holographic scratch foil colors ───────────────────
  static const Color foilTeal = Color(0xFF14E7B8); // = primary
  static const Color foilViolet = Color(0xFFA46EF0); // = neonPurple
  static const Color foilCyan = Color(0xFF1FD5FF); // = accent

  // ─── v15 D1.001 — Stadium & banner backgrounds ──────────────────────
  static const Color stadiumNavy = Color(0xFF0A1F2C);
  static const Color stadiumGreen = Color(0xFF0E3A20);
  static const Color stadiumDark = Color(0xFF0A2410);
  static const Color matchEventBg = Color(0xFF1A0A0A); // dark red banner bg
  static const Color splashRadial = Color(0xFF071A22);

  // ─── v15 D1.001 — Social platform brand colors (verified palette) ───
  static const Color socialTelegram = Color(0xFF24A1DE);
  static const Color socialWhatsapp = Color(0xFF25D366);
  static const Color socialSnap = Color(0xFFFFFC00);

  // ─── v15 D1.001 — Pure black for jersey / coin embossed text ────────
  static const Color jetBlack = Color(0xFF0A0A0A);

  // ─── v15 D1.001 — Podium colors (leaderboard ranks) ─────────────────
  static const Color podiumSilver = Color(0xFFC0C0C0);
  static const Color podiumBronze = Color(0xFFCD7F32);

  // ─── v15 D1.001 — Leaderboard radial bg ─────────────────────────────
  static const Color leaderboardRadialOuter = Color(0xFF03101C);
  static const Color leaderboardRadialInner = Color(0xFF010810);

  // ─── v15 D1.001 — Mission banners (red + blue + purple gradients) ───
  static const Color missionRedDark = Color(0xFF800000);
  static const Color missionRedLight = Color(0xFFB00000);
  static const Color missionBlueDeep = Color(0xFF0D47A1);
  static const Color missionIndigoDark = Color(0xFF1A237E);
  static const Color missionPurpleDeep = Color(0xFF311B92);

  // ─── v15 D1.001 — Pitch grass + lineups card ────────────────────────
  static const Color pitchGrass = Color(0xFF0E5530);
  static const Color pitchDarkGreen = Color(0xFF0F2A1F);
  static const Color pitchDeepGreen = Color(0xFF051710);

  // ─── v15 D1.001 — Keeper SVG palette (jersey teal scale + skin) ─────
  static const Color jerseyTealHi = Color(0xFF22F5C7);
  static const Color jerseyTealMid = Color(0xFF14E7B8); // alias primary
  static const Color jerseyTealLo = Color(0xFF0FAE8A);
  static const Color skinTone = Color(0xFFE8B894);
  static const Color hairBlack = Color(0xFF1A1A1A);

  // ─── v15 D1.001 — Bronze trophy color (for trophy() helper) ─────────
  static const Color bronzeTrophy = Color(0xFFE8A872);

  // ─── v18 D1.005 — Extended tokens from RIVALA_Final_Design_v18 ──────
  // Source: RIVALA_Final_Design_v18/v18/tokens.jsx :: C18 + GRAD18.
  // These extend (not replace) the v13 base palette and bring the v18
  // glass system + halo helpers needed by the new GlassTile / hero
  // primitives. See docs/RIVALA_v18_QA_MASSIVE.md §3.1 for rationale.

  /// Teal border at 34% (default accent border on glass cards).
  static Color get borderTeal => primary.withValues(alpha: 0.34);

  /// Teal border at 60% (hover/focused state on accent glass).
  static Color get borderTealHi => primary.withValues(alpha: 0.60);

  /// Gold border at 34% (premium / TOTW / Elite glass).
  static Color get borderGold => goldBrand.withValues(alpha: 0.34);

  /// Live red border at 50% (live match cards, Dynamic Island live).
  static Color get borderLive => live.withValues(alpha: 0.50);

  /// Surface2 alpha 0.78 — subtle glass base.
  static Color get surface2A => surface2.withValues(alpha: 0.78);

  /// Surface2 alpha 0.62 — tile glass base.
  static Color get surface2B => surface2.withValues(alpha: 0.62);

  /// Surface2 alpha 0.48 — heavy glass base.
  static Color get surface2C => surface2.withValues(alpha: 0.48);

  /// Teal halo at 22% (CTAs glow, FAB ripple).
  static Color get haloTeal => primary.withValues(alpha: 0.22);

  /// Gold halo at 20% (gold glass glow).
  static Color get haloGold => goldBrand.withValues(alpha: 0.20);

  /// Live red halo at 26% (live match cards glow).
  static Color get haloRed => live.withValues(alpha: 0.26);

  /// Ultra purple halo at 22% (Ultra division glow).
  static Color get haloPurple => divUltra.withValues(alpha: 0.22);

  /// Primary teal low (#0FAE8A) — gradient stop for premium keepers.
  static const Color primaryLo = Color(0xFF0FAE8A);

  /// Derby crimson (#E63946) — high-tension accent for rivalries,
  /// derby badges, Maroc-Brésil hype banner. Distinct from `live`
  /// (LIVE indicator) and `loss` (pick lost).
  static const Color derbyCrimson = Color(0xFFE63946);

  /// S120 — la couleur d'une rareté, à un seul endroit.
  ///
  /// Deux écrans portaient la MÊME table en dur (`badges_screen` et
  /// `arena_badge_card`, switch identique, `Colors.blueGrey.shade400` /
  /// `Colors.amber` / `Colors.cyanAccent`), pendant que la boutique et le
  /// shop d'avatars lisaient les `rarity*` ci-dessus. Un badge légendaire
  /// n'avait donc pas la même couleur selon l'écran où on le regardait —
  /// exactement le genre d'incohérence qui fait qu'une app « fait cheap »
  /// sans qu'on sache dire pourquoi.
  ///
  /// Épique reste CYAN et non violet : le violet est réservé à la division
  /// Ultra et à la roue (doctrine de marque).
  static Color forRarity(String? rarity) {
    return switch ((rarity ?? '').toLowerCase()) {
      'rare' => primary,
      'epic' => accent,
      'legendary' => goldBrand,
      'seasonal' => accentHi,
      'mythic' => rarityMythicPink,
      'common' => rarityCommon,
      _ => mutedForeground,
    };
  }
}
