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
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/primitives/badge_frame.dart';

class _BadgeSpec {
  const _BadgeSpec({
    required this.glyph,
    required this.rarity,
    required this.category,
    this.hero,
  });

  final String glyph;
  final BadgeRarity rarity;
  final BadgeCategory category;

  /// S112 — premium rendered badge (assets/badges/badge_<code>_hero.png)
  /// used at detail/celebration sizes instead of the vector glyph. The
  /// founder shipped 14 of these; the vector [BadgeFrame] stays the
  /// fallback + the small-size representation.
  final String? hero;
}

const String _glyphRoot = 'assets/badges/glyphs';
const String _heroRoot = 'assets/badges';
const String _v2Root = 'assets/badges/v2';

const Map<String, _BadgeSpec> _registry = {
  // ── RANK (6 + icon_reached) ─────────────────────────────────────────
  // S118 — `div_rookie` was MISSING while its two SVGs and its registry.json
  // entry both shipped: `RivalaBadge.fromCode('div_rookie')` fell through to
  // the unknown-code path, so the entry division — the one EVERY new player
  // holds — rendered as a generic frame instead of its badge.
  'div_rookie': _BadgeSpec(
      glyph: '$_glyphRoot/target.svg',
      rarity: BadgeRarity.common,
      category: BadgeCategory.rank),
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
      category: BadgeCategory.streak,
      hero: '$_heroRoot/badge_streak_365_hero.png'),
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
      category: BadgeCategory.performance,
      hero: '$_heroRoot/badge_exact_score_master_hero.png'),
  'derby_night': _BadgeSpec(
      glyph: '$_glyphRoot/swords.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.performance,
      hero: '$_heroRoot/badge_derby_night_hero.png'),
  'hot_streak_5': _BadgeSpec(
      glyph: '$_glyphRoot/bolt.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.performance),
  'hot_streak_10': _BadgeSpec(
      glyph: '$_glyphRoot/bolt.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.performance,
      hero: '$_heroRoot/badge_hot_streak_10_hero.png'),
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
      category: BadgeCategory.event,
      hero: '$_heroRoot/badge_signup_og_hero.png'),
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
      category: BadgeCategory.event,
      hero: '$_heroRoot/badge_wc2026_pioneer_hero.png'),
  'wc2026_participant': _BadgeSpec(
      glyph: '$_glyphRoot/globe.svg',
      rarity: BadgeRarity.seasonal,
      category: BadgeCategory.event,
      hero: '$_heroRoot/badge_wc2026_participant_hero.png'),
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
      category: BadgeCategory.monetary,
      hero: '$_heroRoot/badge_premium_holder_hero.png'),
  'adfree_holder': _BadgeSpec(
      glyph: '$_glyphRoot/shield.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.monetary),
  'battle_pass_holder': _BadgeSpec(
      glyph: '$_glyphRoot/trophy.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.monetary,
      hero: '$_heroRoot/badge_battle_pass_holder_hero.png'),
  'founding_supporter': _BadgeSpec(
      glyph: '$_glyphRoot/diamond.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.monetary,
      hero: '$_heroRoot/badge_founding_supporter_hero.png'),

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
      category: BadgeCategory.tipsterStand,
      hero: '$_heroRoot/badge_tipster_verified_hero.png'),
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
      category: BadgeCategory.social,
      hero: '$_heroRoot/badge_recruiter_5_hero.png'),
  'recruiter_25': _BadgeSpec(
      glyph: '$_glyphRoot/users.svg',
      rarity: BadgeRarity.epic,
      category: BadgeCategory.social,
      hero: '$_heroRoot/badge_recruiter_25_hero.png'),
  'viral_share_10': _BadgeSpec(
      glyph: '$_glyphRoot/share.svg',
      rarity: BadgeRarity.rare,
      category: BadgeCategory.social,
      hero: '$_heroRoot/badge_viral_share_10_hero.png'),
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
    this.heroAsset,
    this.vectorAsset,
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
      heroAsset: spec.hero,
      // S114 — Claude Design V2 vector badge (earned + locked variants).
      vectorAsset: '$_v2Root/badge_$code${locked ? '_locked' : ''}.svg',
    );
  }

  final String glyphAsset;
  final BadgeRarity rarity;
  final BadgeCategory category;
  final double size;
  final bool locked;
  final String? semanticsLabel;

  /// Premium rendered badge PNG (when the code has one). Rendered at
  /// detail/celebration sizes; the vector [BadgeFrame] stays the fallback.
  final String? heroAsset;

  /// S114 — Claude Design V2 vector badge (assets/badges/v2). Crisp at
  /// every size and ~4.5 KB, so it serves the grid; the 3D [heroAsset]
  /// takes over at detail size.
  final String? vectorAsset;

  /// Returns true if [code] is registered.
  static bool knows(String code) => _registry.containsKey(code);

  /// All registered codes (for tests + storybook).
  static Iterable<String> get allCodes => _registry.keys;

  @override
  Widget build(BuildContext context) {
    final frame = BadgeFrame(
      glyphAsset: glyphAsset,
      rarity: rarity,
      category: category,
      size: size,
      locked: locked,
      semanticsLabel: semanticsLabel,
    );

    // S114 — 3-tier ladder:
    //   detail (>=96) + unlocked + 3D render  → the spectacular raster
    //   everything else                       → the V2 vector badge (crisp
    //                                            at any size, ~4.5 KB, has
    //                                            a real locked variant)
    //   asset missing                          → the legacy BadgeFrame
    // S112 — unlocked + a rendered hero + a display size → show the real
    // premium 3D badge render. Small chips / locked states keep the vector
    // frame (the detailed render is illegible tiny + shouldn't spoil locks).
    if (heroAsset != null && !locked && size >= 96) {
      final radius = size * 0.16;
      // Premium halo — gold for the top tiers, teal otherwise (no purple).
      final glow = switch (rarity) {
        BadgeRarity.legendary || BadgeRarity.epic => AppColors.goldBrand,
        BadgeRarity.seasonal => AppColors.accent,
        _ => AppColors.primary,
      };
      return Semantics(
        label: semanticsLabel,
        image: true,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(
                color: glow.withValues(alpha: 0.28),
                blurRadius: size * 0.22,
                spreadRadius: -size * 0.04,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Image.asset(
              heroAsset!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, __, ___) => frame,
            ),
          ),
        ),
      );
    }

    // Tier 2 — the V2 vector badge (grid + locked states + small chips).
    if (vectorAsset != null) {
      return Semantics(
        label: semanticsLabel,
        image: true,
        child: SvgPicture.asset(
          vectorAsset!,
          width: size,
          height: size,
          placeholderBuilder: (_) => frame,
        ),
      );
    }
    return frame;
  }
}
