// v18 D2.008 — RivalaBadge: high-level wrapper that maps a DB badge
// code to its visual representation (glyph + rarity + category) via
// a static registry.
//
// Usage:
//   RivalaBadge.fromCode('streak_365', size: 64)
//
// The registry covers all 38 badges seeded in DB (see
// supabase/migrations/0015_seed_badges.sql + 0110_badges_v17_expansion.sql).
// Adding a new badge requires:
//   1. Add row to one of the migrations
//   2. Append entry to `_registry` map below
//   3. (Optional) Add a new glyph SVG under assets/badges/glyphs/
//
// Glyph reuse is intentional: a single SVG (e.g. flame.svg) services
// streak_7/30/100/365 with rarity tiering doing the visual lift.

import 'package:flutter/material.dart';
import 'package:rivala/shared/primitives/badge_frame.dart';

class _BadgeSpec {
  const _BadgeSpec({
    required this.glyph,
    required this.rarity,
    required this.category,
  });

  final String glyph;
  final BadgeRarity rarity;
  final BadgeCategory category;
}

const String _glyphRoot = 'assets/badges/glyphs';

const Map<String, _BadgeSpec> _registry = {
  // ── RANK (5 + icon_reached) ─────────────────────────────────────────
  'div_starter': _BadgeSpec(
      glyph: '$_glyphRoot/bolt.svg',
      rarity: BadgeRarity.common,
      category: BadgeCategory.rank),
  'div_captain': _BadgeSpec(
      glyph: '$_glyphRoot/shield.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.rank),
  'div_ultra': _BadgeSpec(
      glyph: '$_glyphRoot/rocket.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.rank),
  'div_elite': _BadgeSpec(
      glyph: '$_glyphRoot/crown.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.rank),
  'div_legend': _BadgeSpec(
      glyph: '$_glyphRoot/trophy.svg',
      rarity: BadgeRarity.legendary,
      category: BadgeCategory.rank),
  'icon_reached': _BadgeSpec(
      glyph: '$_glyphRoot/diamond.svg',
      rarity: BadgeRarity.legendary,
      category: BadgeCategory.rank),

  // ── STREAK (4) — same glyph, escalating rarity ──────────────────────
  'streak_7': _BadgeSpec(
      glyph: '$_glyphRoot/flame.svg',
      rarity: BadgeRarity.common,
      category: BadgeCategory.streak),
  'streak_30': _BadgeSpec(
      glyph: '$_glyphRoot/flame.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.streak),
  'streak_100': _BadgeSpec(
      glyph: '$_glyphRoot/flame.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.streak),
  'streak_365': _BadgeSpec(
      glyph: '$_glyphRoot/flame.svg',
      rarity: BadgeRarity.legendary,
      category: BadgeCategory.streak),
  // v18.0.6 — POWER mining triple-cycle badge
  'power_triple': _BadgeSpec(
      glyph: '$_glyphRoot/bolt.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.streak),

  // ── PERFORMANCE (15) ────────────────────────────────────────────────
  'first_prediction': _BadgeSpec(
      glyph: '$_glyphRoot/target.svg',
      rarity: BadgeRarity.common,
      category: BadgeCategory.performance),
  'first_win': _BadgeSpec(
      glyph: '$_glyphRoot/check.svg',
      rarity: BadgeRarity.common,
      category: BadgeCategory.performance),
  'first_quiz': _BadgeSpec(
      glyph: '$_glyphRoot/brain.svg',
      rarity: BadgeRarity.common,
      category: BadgeCategory.performance),
  'exact_score_master': _BadgeSpec(
      glyph: '$_glyphRoot/target.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.performance),
  'derby_night': _BadgeSpec(
      glyph: '$_glyphRoot/swords.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.performance),
  'hot_streak_5': _BadgeSpec(
      glyph: '$_glyphRoot/bolt.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.performance),
  'hot_streak_10': _BadgeSpec(
      glyph: '$_glyphRoot/bolt.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.performance),
  'quiz_brain': _BadgeSpec(
      glyph: '$_glyphRoot/brain.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.performance),
  'quiz_regular': _BadgeSpec(
      glyph: '$_glyphRoot/calendar-check.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.performance),
  'top_country_week': _BadgeSpec(
      glyph: '$_glyphRoot/medal.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.performance),
  'top_league_week': _BadgeSpec(
      glyph: '$_glyphRoot/medal.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.performance),
  'top_country_month': _BadgeSpec(
      glyph: '$_glyphRoot/crown.svg',
      rarity: BadgeRarity.legendary,
      category: BadgeCategory.performance),
  'top_country_season': _BadgeSpec(
      glyph: '$_glyphRoot/crown.svg',
      rarity: BadgeRarity.legendary,
      category: BadgeCategory.performance),
  'roi_75': _BadgeSpec(
      glyph: '$_glyphRoot/trending-up.svg',
      rarity: BadgeRarity.legendary,
      category: BadgeCategory.performance),
  'marquee_winner': _BadgeSpec(
      glyph: '$_glyphRoot/sparkle.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.performance),

  // ── EVENT (8) ───────────────────────────────────────────────────────
  'signup_og': _BadgeSpec(
      glyph: '$_glyphRoot/sparkle.svg',
      rarity: BadgeRarity.common,
      category: BadgeCategory.event),
  'founder': _BadgeSpec(
      glyph: '$_glyphRoot/crown.svg',
      rarity: BadgeRarity.common,
      category: BadgeCategory.event),
  'founder_plus': _BadgeSpec(
      glyph: '$_glyphRoot/crown.svg',
      rarity: BadgeRarity.legendary,
      category: BadgeCategory.event),
  'season_zero': _BadgeSpec(
      glyph: '$_glyphRoot/sparkle.svg',
      rarity: BadgeRarity.common,
      category: BadgeCategory.event),
  'wc2026_pioneer': _BadgeSpec(
      glyph: '$_glyphRoot/globe.svg',
      rarity: BadgeRarity.common,
      category: BadgeCategory.event),
  'wc2026_participant': _BadgeSpec(
      glyph: '$_glyphRoot/globe.svg',
      rarity: BadgeRarity.seasonal,
      category: BadgeCategory.event),
  'wc2026_morocco_win': _BadgeSpec(
      glyph: '$_glyphRoot/flag.svg',
      rarity: BadgeRarity.seasonal,
      category: BadgeCategory.event),
  'wc2026_finalist': _BadgeSpec(
      glyph: '$_glyphRoot/trophy.svg',
      rarity: BadgeRarity.seasonal,
      category: BadgeCategory.event),

  // ── MONETARY (4) ────────────────────────────────────────────────────
  'premium_holder': _BadgeSpec(
      glyph: '$_glyphRoot/sparkle.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.monetary),
  'adfree_holder': _BadgeSpec(
      glyph: '$_glyphRoot/shield.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.monetary),
  'battle_pass_holder': _BadgeSpec(
      glyph: '$_glyphRoot/trophy.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.monetary),
  'founding_supporter': _BadgeSpec(
      glyph: '$_glyphRoot/diamond.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.monetary),

  // ── NATION_CLUB (4) — flag glyph, common rarity ─────────────────────
  'nation_morocco': _BadgeSpec(
      glyph: '$_glyphRoot/flag.svg',
      rarity: BadgeRarity.common,
      category: BadgeCategory.nationClub),
  'nation_algeria': _BadgeSpec(
      glyph: '$_glyphRoot/flag.svg',
      rarity: BadgeRarity.common,
      category: BadgeCategory.nationClub),
  'nation_tunisia': _BadgeSpec(
      glyph: '$_glyphRoot/flag.svg',
      rarity: BadgeRarity.common,
      category: BadgeCategory.nationClub),
  'nation_france': _BadgeSpec(
      glyph: '$_glyphRoot/flag.svg',
      rarity: BadgeRarity.common,
      category: BadgeCategory.nationClub),

  // ── TIPSTER_STAND (4) ───────────────────────────────────────────────
  'tipster_verified': _BadgeSpec(
      glyph: '$_glyphRoot/check.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.tipsterStand),
  'stand_owner': _BadgeSpec(
      glyph: '$_glyphRoot/store.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.tipsterStand),
  'stand_legend': _BadgeSpec(
      glyph: '$_glyphRoot/store.svg',
      rarity: BadgeRarity.legendary,
      category: BadgeCategory.tipsterStand),
  'partner_badge': _BadgeSpec(
      glyph: '$_glyphRoot/handshake.svg',
      rarity: BadgeRarity.legendary,
      category: BadgeCategory.tipsterStand),

  // ── SOCIAL (4) ──────────────────────────────────────────────────────
  'recruiter_5': _BadgeSpec(
      glyph: '$_glyphRoot/users.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.social),
  'recruiter_25': _BadgeSpec(
      glyph: '$_glyphRoot/users.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.social),
  'viral_share_10': _BadgeSpec(
      glyph: '$_glyphRoot/share.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.social),
  'referrer_century': _BadgeSpec(
      glyph: '$_glyphRoot/link.svg',
      rarity: BadgeRarity.legendary,
      category: BadgeCategory.social),
};

class RivalaBadge extends StatelessWidget {
  const RivalaBadge({
    super.key,
    required this.glyphAsset,
    required this.rarity,
    required this.category,
    this.size = 64,
    this.locked = false,
    this.semanticsLabel,
  });

  factory RivalaBadge.fromCode(
    String code, {
    Key? key,
    double size = 64,
    bool locked = false,
    String? semanticsLabel,
  }) {
    final spec = _registry[code];
    if (spec == null) {
      // Fallback: unknown code → render a locked common rank shield.
      return RivalaBadge(
        key: key,
        glyphAsset: '$_glyphRoot/shield.svg',
        rarity: BadgeRarity.common,
        category: BadgeCategory.event,
        size: size,
        locked: true,
        semanticsLabel: semanticsLabel ?? code,
      );
    }
    return RivalaBadge(
      key: key,
      glyphAsset: spec.glyph,
      rarity: spec.rarity,
      category: spec.category,
      size: size,
      locked: locked,
      semanticsLabel: semanticsLabel ?? code,
    );
  }

  final String glyphAsset;
  final BadgeRarity rarity;
  final BadgeCategory category;
  final double size;
  final bool locked;
  final String? semanticsLabel;

  /// Returns true if [code] is registered.
  static bool knows(String code) => _registry.containsKey(code);

  /// All registered codes (for tests + storybook).
  static Iterable<String> get allCodes => _registry.keys;

  @override
  Widget build(BuildContext context) {
    return BadgeFrame(
      glyphAsset: glyphAsset,
      rarity: rarity,
      category: category,
      size: size,
      locked: locked,
      semanticsLabel: semanticsLabel,
    );
  }
}
