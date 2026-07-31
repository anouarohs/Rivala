// v18 D3.001 — Hero match card.
//
// The signature visual block on Home: image-stadium background blurred
// behind a heavy glass overlay, with a 3-column layout (home crest →
// score / countdown → away crest), a CTA pill, and the LiveBadge or
// kickoff countdown chip. Replaces the flat ArenaCard fallback.
//
// Visual references:
//   - rivala_v13_extracted/v13-home.jsx :: HeroMatchV13
//   - rivala_v13_extracted/v11-tokens.jsx :: T.display1, T.monoXl
//
// S119 — the hero now carries the v4 pick row (1 / X / 2 + coin gain) on
// V4Glass.pickIdle / pickSelected, and the club wash no longer mixes the two
// club hues (that mix is what turned Raja × Wydad into mud).
//
// Performance budget:
//   - 3 small BackdropFilter (blur 10, no saturate) — the three pick
//     buttons. They take the heavy-glass slot freed in S109 (see note 3
//     below); each is ~44×100 px, so the cost stays well under the single
//     full-card blur it replaces.
//   - 1 ScoreGlow controller (only if isLive) — repeats forever, but
//     RepaintBoundary scoped, so cost is constant ~0.4ms/frame.

import 'dart:async';
// Préfixé : `easy_localization` ré-exporte `intl`, dont la classe
// `TextDirection` (LTR/RTL) entre en collision avec l'énumération de
// `dart:ui` (ltr/rtl) utilisée par `Directionality`.
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/services.dart';
import 'package:rivala/core/branding/club_brand_colors.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/primitives/live_badge.dart';
import 'package:rivala/shared/primitives/rivala_coin_icon.dart';
import 'package:rivala/shared/primitives/score_glow.dart';
import 'package:rivala/shared/primitives/specular.dart';
import 'package:rivala/shared/primitives/team_crest.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

class HeroMatchCardV18 extends StatelessWidget {
  const HeroMatchCardV18({
    super.key,
    required this.match,
    required this.onTap,
    required this.onPredict,
  });

  /// Injectable clock for the countdown — golden tests pin it so the
  /// remaining-time digits are deterministic (S109).
  @visibleForTesting
  static DateTime Function() clockNow = DateTime.now;

  final RivalaMatch match;
  final VoidCallback onTap;
  final VoidCallback onPredict;

  Color _accentColor() {
    if (match.isLive) return AppColors.live;
    if (match.isDerby) return AppColors.goldBrand;
    return AppColors.primary;
  }

  /// Real club brand color via const map (top 30 European clubs + 32 WC2026
  /// NTs). Falls back to a stable hash-derived palette when the club isn't
  /// in the registry — so unknown lower-tier clubs still get a consistent
  /// colour, but Real Madrid is white/gold instead of teal.
  Color _teamColor(String name) {
    final brand = clubBrandFor(name);
    if (brand != null) return brand.primary;
    if (name.isEmpty) return AppColors.primary;
    final hash = name.codeUnits.fold<int>(0, (s, c) => s + c);
    // S109 — ultra purple removed from the fallback palette (S92: no
    // purple outside Ultra division + wheel; a violet crest is a tell).
    const palette = [
      Color(0xFF14E7B8), // teal
      Color(0xFF1FD5FF), // cyan
      Color(0xFFD4AF37), // gold
      Color(0xFFE0455B), // loss rose
      Color(0xFF18C866), // profit green
    ];
    return palette[hash % palette.length];
  }

  /// Secondary brand color when known — used as the second crest gradient
  /// stop. Falls back to a darkened primary (the legacy single-color crest)
  /// when the club is not in the registry.
  Color _teamSecondary(String name) {
    final brand = clubBrandFor(name);
    return brand?.secondary ?? _teamColor(name);
  }

  String _crestCode(String teamName) {
    final words = teamName.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      return words.first
          .substring(0, words.first.length.clamp(0, 3))
          .toUpperCase();
    }
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor();
    final isLive = match.isLive;
    final homeColor = _teamColor(match.homeTeamName);
    final awayColor = _teamColor(match.awayTeamName);
    final homeSecondary = _teamSecondary(match.homeTeamName);
    final awaySecondary = _teamSecondary(match.awayTeamName);

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 8),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // 1. Stadium ambiance (Claude Design V4) + club wash (S102)
              Positioned.fill(
                child: _StadiumBackdrop(
                  accent: accent,
                  homeColor: homeColor,
                  awayColor: awayColor,
                  isDerby: match.isDerby,
                ),
              ),
              // 2. Linear gradient darkener (top transparent → bottom solid bg)
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      // S118 — the top of the veil was 30 % opaque, which
                      // flattened the stadium ambiance into a plain dark
                      // gradient (the same trap that killed the painted bowl
                      // in S109). Opened to 10 % so the sky and floodlight
                      // bloom read; the bottom stays heavy for text contrast.
                      //
                      // S119 — a 30 % "sky cap" is back on the FIRST 16 % only
                      // (not the first 55 %): on a wide card the cover-crop
                      // used to land the floodlight masts of the SVG
                      // (`M60 118 L92 168`, stroke #5A6B78 w5) right at the
                      // top edge — the "white diagonal streaks". The cap
                      // drowns whatever the bottom alignment doesn't crop,
                      // and by 16 % height we are back to S118's open 12 %.
                      // 25 % is also what the handoff asks for: MAPPING.md
                      // line 14, "cover + voile #050E12 .25→.9".
                      stops: [0, 0.16, 0.55, 0.9],
                      colors: [
                        Color(0x40050E12), // 25%
                        Color(0x1F050E12), // 12%
                        Color(0x99050E12), // 60%
                        Color(0xF2050E12), // 95%
                      ],
                    ),
                  ),
                ),
              ),
              // 3. (S109) The heavy BackdropFilter glass was REMOVED: a
              // sigma-14 backdrop blur kills every painted feature (a 5px
              // floodlight dot loses ~99% intensity — proven by three
              // golden passes). Softness is baked into the bowl painter
              // itself (maskFilter blurs), matching the v13 spec's
              // blur(2px) stadium image. Also frees the heavy-glass
              // budget slot on Home.
              // 4. Specular top-left highlight
              Specular(
                borderRadius: BorderRadius.circular(20),
                opacity: 0.55,
              ),
              // 5. Inner glow stroke
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.34),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.12),
                          blurRadius: 24,
                          spreadRadius: -4,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // 6. Content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _TopRow(match: match, accent: accent),
                    const SizedBox(height: 20),
                    _TeamsRow(
                      match: match,
                      homeColor: homeColor,
                      awayColor: awayColor,
                      homeSecondary: homeSecondary,
                      awaySecondary: awaySecondary,
                      homeCode: _crestCode(match.homeTeamName),
                      awayCode: _crestCode(match.awayTeamName),
                      accent: accent,
                    ),
                    // v18.3.38 #15 — live momentum bar (Captain bonus).
                    // Honest heuristic from score+minute; live only, never
                    // faked on scheduled matches.
                    if (isLive) ...[
                      const SizedBox(height: 14),
                      _MomentumBar(
                        match: match,
                        homeColor: homeColor,
                        awayColor: awayColor,
                      ),
                      const SizedBox(height: 14),
                    ] else
                      const SizedBox(height: 20),
                    _PredictCta(
                      match: match,
                      onPressed: onPredict,
                      isLive: isLive,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Momentum bar (v18.3.38 #15) ──────────────────────────────────────
/// "Who's on top" visual for LIVE matches: the score lead weighted by how
/// deep into the match we are (a late lead is more decisive). This is an
/// honest heuristic from public score+minute data — NOT odds and NOT a
/// probability claim (LAW-13). Clamped so neither side ever hits 0.
class _MomentumBar extends StatelessWidget {
  const _MomentumBar({
    required this.match,
    required this.homeColor,
    required this.awayColor,
  });

  final RivalaMatch match;
  final Color homeColor;
  final Color awayColor;

  double get _homeShare {
    final diff = (match.homeScore ?? 0) - (match.awayScore ?? 0);
    final t = ((match.minute ?? 0) / 90).clamp(0.0, 1.0);
    final share = 0.5 + diff * 0.15 * (0.5 + 0.5 * t);
    return share.clamp(0.08, 0.92);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'home.momentum'.tr(),
              style: BrandTypography.mono(
                fontSize: 8,
                fontWeight: FontWeight.w900,
                color: AppColors.mutedForeground.withValues(alpha: 0.8),
                letterSpacing: 1.6,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.5, end: _homeShare),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, share, _) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: SizedBox(
                height: 5,
                child: Row(
                  children: [
                    Expanded(
                      flex: (share * 1000).round(),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              homeColor,
                              homeColor.withValues(alpha: 0.55),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      flex: ((1 - share) * 1000).round(),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              awayColor.withValues(alpha: 0.55),
                              awayColor,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

// ─── Stadium backdrop ─────────────────────────────────────────────────
/// S118 — the Claude Design V4 stadium ambiance, washed with the two club
/// colours. Supersedes the S109 hand-painted bowl (deleted): the asset
/// ships a real sky gradient, floodlight bloom and stand texture that a
/// painter can't match cheaply. The Arena Wash survives as an overlay, so
/// every match still reads uniquely.
class _StadiumBackdrop extends StatelessWidget {
  const _StadiumBackdrop({
    required this.accent,
    required this.homeColor,
    required this.awayColor,
    required this.isDerby,
  });
  final Color accent;
  final Color homeColor;
  final Color awayColor;
  final bool isDerby;

  @override
  Widget build(BuildContext context) {
    // S118 — the Claude Design V4 stadium ambiance replaces the hand-painted
    // bowl as the BASE layer: it carries a real sky gradient, floodlight
    // bloom and stand texture that a painter can't match cheaply.
    // MAPPING.md: "hero match (night ; derby si tag)".
    //
    // The S102 Arena Wash is NOT dropped — the ambiance is a fixed-colour
    // asset, so the two club colours are re-applied over it as a soft wash.
    // That keeps each match reading uniquely, which was the whole point of
    // the wash, while gaining the asset's depth.
    // S119 — LA source du « bordeaux/marron » n'était pas le lavis club :
    // c'était la variante `stadium_derby.svg`, prise dès qu'un match est
    // taggé derby (Raja × Wydad l'est). Son ciel est #140A10→#1A0C14 (un
    // noir grenat, pas l'ancre #050E12) et son halo est #FF3358 à .20 : le
    // cœur du halo composite à **#481422**, du bordeaux pur, pile derrière
    // les crests. Le lavis rouge du Wydad l'emmenait ensuite à #531622.
    //
    // Les trois autres variantes livrées ne sauvent pas la mise :
    // `stadium_gold` a un ciel #120E06→#1A1408 et un cœur à #46370B (essayé,
    // rendu, marron), `stadium_cyan` et `stadium_night` sont les seules
    // posées sur l'ancre (#06121C / #08131C). On garde donc UNE ambiance,
    // `stadium_night` (ciel #08131C→#0A1824, halo teal .20, cœur #0C4142) :
    // aucune chance de virer au brun, et c'est la couleur de la marque.
    //
    // Le derby ne perd pas sa signature pour autant — il la porte déjà en
    // OR, ce qui est la doctrine (COLORS.md : or = ce qui a de la valeur ;
    // rouge = le live et la perte, pas une affiche) : accent doré
    // (`_accentColor`, l.54) sur la bordure, le halo, le compte à rebours et
    // le nom de ligue. Le rouge reste au LIVE (LiveBadge + ScoreGlow).
    const ambiance = 'assets/stadiums/stadium_night.svg';

    return Stack(
      fit: StackFit.expand,
      children: [
        SvgPicture.asset(
          ambiance,
          fit: BoxFit.cover,
          // S119 — bottom-aligned crop. The artwork is 780×440 (aspect 1.77);
          // as soon as the card is WIDER than that (tablet / web viewport)
          // `cover` crops vertically, and a centred crop lands the two
          // floodlight masts — `M60 118 L92 168` / `M720 118 L688 168`,
          // stroke #5A6B78 width 5 — plus their #EAF4F8 lamp dots on the top
          // edge of the card. That is the parasitic white diagonal the
          // founder saw. Anchoring the crop to the bottom keeps the pitch and
          // the stand curve and throws the mast band away.
          alignment: Alignment.bottomCenter,
          // Decorative: the match identity is carried by the crests and text.
          excludeFromSemantics: true,
          placeholderBuilder: (_) => const ColoredBox(color: AppColors.background),
        ),
        // ── Club wash, S119 rewrite ────────────────────────────────────
        // Was two radials (α .14) centred at ±0.85 with radius 1.1: they
        // overlapped across the whole middle of the card and ADDED up.
        // Raja green + Wydad red = the bordeaux mud. Two fixes, both
        // structural rather than cosmetic:
        //   1. `_washSafe` clamps each club hue into a chroma band, so a dark
        //      garnet or a muddy olive can never be laid down as-is;
        //   2. one horizontal SPLIT gradient replaces the two radials — each
        //      hue dies out before the centre (transparent from 38 % to
        //      62 %), so there is no longer a single pixel where the two
        //      colours mix. Mud is impossible by construction, not by luck.
        // Directional (start/end) so the wash follows the crests in RTL.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart.resolve(
                Directionality.of(context),
              ),
              end: AlignmentDirectional.centerEnd.resolve(
                Directionality.of(context),
              ),
              stops: const [0, 0.38, 0.62, 1],
              colors: [
                _washSafe(homeColor).withValues(alpha: 0.20),
                Colors.transparent,
                Colors.transparent,
                _washSafe(awayColor).withValues(alpha: 0.20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Ramène une couleur de club dans une bande de chroma « lavis ».
///
/// Un club sombre (grenat du Wydad) ou terne posé en lavis sur l'ancre
/// #050E12 ne tinte pas : il salit. On garde la TEINTE — c'est elle qui
/// identifie le club — et on impose la saturation et la luminance.
///
/// Cas particulier des maillots blancs / argent (saturation quasi nulle,
/// Real Madrid) : forcer la saturation les ferait virer au rouge, puisque
/// leur teinte HSL est arbitraire. On les rend en argent froid.
Color _washSafe(Color source) {
  final hsl = HSLColor.fromColor(source);
  if (hsl.saturation < 0.18) {
    return hsl.withSaturation(0.06).withLightness(0.66).toColor();
  }
  return hsl
      .withSaturation(hsl.saturation.clamp(0.55, 1))
      .withLightness(hsl.lightness.clamp(0.46, 0.62))
      .toColor();
}


// ─── Top row : tag + league ───────────────────────────────────────────
class _TopRow extends StatelessWidget {
  const _TopRow({required this.match, required this.accent});
  final RivalaMatch match;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (match.isLive)
          LiveBadge(minute: match.minute, size: LiveBadgeSize.medium)
        else
          _KickoffChip(match: match, accent: accent),
        const Spacer(),
        Text(
          context.getLocalizedLeagueName(match).toUpperCase(),
          style: BrandTypography.mono(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color:
                match.isDerby ? AppColors.goldBrand : AppColors.mutedForeground,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}

class _KickoffChip extends StatelessWidget {
  const _KickoffChip({required this.match, required this.accent});
  final RivalaMatch match;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final ko = match.kickoffAt.toLocal();
    final formatted = '${ko.hour.toString().padLeft(2, '0')}:'
        '${ko.minute.toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withValues(alpha: 0.34)),
      ),
      // S109 — glyph icon, not an OS emoji (cheap-o-mètre #8).
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule_rounded, size: 12, color: accent),
          const SizedBox(width: 5),
          Text(
            formatted,
            style: BrandTypography.mono(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: accent,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Teams row: crest | score / countdown | crest ─────────────────────
class _TeamsRow extends StatelessWidget {
  const _TeamsRow({
    required this.match,
    required this.homeColor,
    required this.awayColor,
    required this.homeSecondary,
    required this.awaySecondary,
    required this.homeCode,
    required this.awayCode,
    required this.accent,
  });

  final RivalaMatch match;
  final Color homeColor;
  final Color awayColor;
  final Color homeSecondary;
  final Color awaySecondary;
  final String homeCode;
  final String awayCode;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: _TeamColumn(
            code: homeCode,
            color: homeColor,
            secondaryColor: homeSecondary,
            logoUrl: match.homeTeamLogo,
            name: context.getLocalizedHomeTeamName(match),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: match.isLive
              ? _LiveScore(match: match, accent: accent)
              : _Countdown(kickoffAt: match.kickoffAt, accent: accent),
        ),
        Expanded(
          child: _TeamColumn(
            code: awayCode,
            color: awayColor,
            secondaryColor: awaySecondary,
            logoUrl: match.awayTeamLogo,
            name: context.getLocalizedAwayTeamName(match),
          ),
        ),
      ],
    );
  }
}

class _TeamColumn extends StatelessWidget {
  const _TeamColumn({
    required this.code,
    required this.color,
    required this.name,
    this.logoUrl,
    this.secondaryColor,
  });
  final String code;
  final Color color;
  final Color? secondaryColor;
  final String? logoUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TeamCrest(
          code: code,
          teamName: name,
          logoUrl: logoUrl,
          primaryColor: color,
          secondaryColor: secondaryColor,
          size: 60,
        ),
        const SizedBox(height: 8),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: BrandTypography.display(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.foreground,
          ),
        ),
      ],
    );
  }
}

class _LiveScore extends StatelessWidget {
  const _LiveScore({required this.match, required this.accent});
  final RivalaMatch match;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final h = match.homeScore ?? 0;
    final a = match.awayScore ?? 0;
    return ScoreGlow(
      color: accent,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text('$h', style: BrandTypography.display1(fontSize: 80)),
          const SizedBox(width: 12),
          Text(
            '·',
            style: BrandTypography.display1(
              fontSize: 60,
              color: AppColors.foregroundDim,
            ),
          ),
          const SizedBox(width: 12),
          Text('$a', style: BrandTypography.display1(fontSize: 80)),
        ],
      ),
    );
  }
}

class _Countdown extends StatefulWidget {
  const _Countdown({required this.kickoffAt, required this.accent});
  final DateTime kickoffAt;
  final Color accent;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    setState(() {
      _remaining =
          widget.kickoffAt.difference(HeroMatchCardV18.clockNow());
      if (_remaining.isNegative) _remaining = Duration.zero;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = _remaining;
    final days = d.inDays;
    final hours = d.inHours.remainder(24);
    final mins = d.inMinutes.remainder(60);
    String two(int v) => v.toString().padLeft(2, '0');
    final lang = Localizations.localeOf(context).languageCode;
    final labels = switch (lang) {
      'fr' => ('JOURS', 'HEURES', 'MINUTES'),
      'ar' => ('أيام', 'ساعات', 'دقائق'),
      _ => ('DAYS', 'HOURS', 'MINS'),
    };
    // S120 — les libellés ne tombaient pas sous leurs chiffres.
    //
    // La rangée de mots était séparée de celle des nombres et distribuée en
    // `spaceAround` : les deux rangées n'ayant ni la même largeur ni les
    // mêmes découpes, « DAYS HOURS MINS » dérivait et se collait —
    // « DAYSHOURSMINS » à l'écran. En arabe et en français, où les mots sont
    // plus longs (JOURS / HEURES / MINUTES), c'était pire.
    //
    // Chaque unité devient une colonne « nombre + mot ». Le mot est ancré à
    // SON nombre par construction : aucune longueur de traduction ne peut
    // plus les désaccorder. Les deux-points restent des colonnes à part,
    // alignées sur la ligne de base des chiffres et sans libellé.
    Widget unit(int value, String label) => Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              two(value),
              style: BrandTypography.displayCountdown(color: widget.accent),
            ),
            const SizedBox(height: 6),
            _label(label),
          ],
        );

    Widget colon() => Padding(
          // Le deux-points s'aligne sur les chiffres, pas sur la colonne
          // entière : sans ce décalage il flotterait à mi-hauteur entre le
          // nombre et le mot.
          padding: const EdgeInsets.only(bottom: 21),
          child: Text(
            ':',
            style: BrandTypography.displayCountdown(
              color: AppColors.foregroundDim,
            ),
          ),
        );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        unit(days, labels.$1),
        colon(),
        unit(hours, labels.$2),
        colon(),
        unit(mins, labels.$3),
      ],
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: BrandTypography.mono(
        fontSize: 9,
        fontWeight: FontWeight.w700,
        color: AppColors.mutedForeground,
        letterSpacing: 1.4,
      ),
    );
  }
}

// ─── CTA pill (teal gradient w/ glow) ─────────────────────────────────
class _PredictCta extends StatelessWidget {
  const _PredictCta({
    required this.match,
    required this.onPressed,
    required this.isLive,
  });
  final RivalaMatch match;
  final VoidCallback onPressed;
  final bool isLive;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // v18.0.5 — 3 pick chips (1 / X / 2). Minimal SofaScore-pattern
        // quick-bet surface. Tapping any chip routes through the same
        // onPressed callback (which opens the prediction sheet) so the
        // server-side flow is unchanged.
        _PickRow(match: match, onPredict: onPressed),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primaryHi, AppColors.accent],
              ),
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.32),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () {
                  HapticFeedback.mediumImpact();
                  onPressed();
                },
                child: Center(
                  child: Text(
                    'home.hero_lock_cta'.tr(),
                    style: BrandTypography.display(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.background,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Pick row : 1 / X / 2 + coin gain (v4) ────────────────────────────
//
// S109 — the row used to be "quick-bet odds chips" with FABRICATED odds
// (1.85 / 3.40 / 4.20) shown as if real: a LAW-13 "faux compteurs"
// violation, so the numbers were stripped and the chips went mute.
//
// S119 — the numbers come back, but as a COIN GAIN, which is what the v4
// prototype shows on its hero (`Rivala App V3.dc.html:134-143`: pick glyph
// + coin + `+{gain}` in JetBrains Mono #F5C518). Never a decimal odd.

/// Mise de référence du hero, en coins. Le prototype affiche le gain pour
/// une mise de 100 ; l'app pré-remplit la feuille de prono plus bas — on
/// annonce donc la mise à l'utilisateur au lieu de la laisser deviner.
const int _kHeroStake = 50;

/// Multiplicateur 1X2 de base de l'économie réelle
/// (`prediction_sheet.dart:110` — `'1x2': 2.0`).
const double _kBase1x2Multiplier = 2.0;

class _PickRow extends StatefulWidget {
  const _PickRow({required this.match, required this.onPredict});

  final RivalaMatch match;
  final VoidCallback onPredict;

  @override
  State<_PickRow> createState() => _PickRowState();
}

class _PickRowState extends State<_PickRow> {
  /// Issue sous le doigt. C'est un état d'INTERACTION, pas un pronostic
  /// enregistré : le verre `pickSelected` ne doit jamais laisser croire
  /// qu'un pari est verrouillé alors que la feuille n'est pas validée.
  String? _pressed;

  /// Gain en coins pour une issue.
  ///
  /// Source de vérité = le serveur : `match.metadata` peut porter
  /// `payout_home` / `payout_draw` / `payout_away` (déjà en coins). Dès que
  /// le provider les remplit, les trois montants se différencient seuls,
  /// comme dans le prototype.
  ///
  /// Sans donnée serveur, on applique la règle d'économie réelle de l'app —
  /// mise × multiplicateur 1X2 de base — et les trois montants sont donc
  /// identiques. C'est volontaire : inventer trois montants différents
  /// reviendrait à publier une cote déguisée (LAW-13).
  int? _serverGain(String key) {
    final raw = widget.match.metadata?[key];
    if (raw is num && raw > 0) return raw.round();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final home = _serverGain('payout_home');
    final draw = _serverGain('payout_draw');
    final away = _serverGain('payout_away');
    final fallback = (_kHeroStake * _kBase1x2Multiplier).round();
    final fromServer = home != null || draw != null || away != null;

    // La légende porte la mise UNIQUEMENT quand le gain est calculé depuis
    // elle. Un payout serveur peut reposer sur une autre base : annoncer
    // « mise 50 » dans ce cas serait faux.
    final caption = fromServer
        ? 'home.hero_gain_caption'.tr()
        : 'home.hero_gain_caption_stake'
            .tr(namedArgs: {'stake': '$_kHeroStake'});

    Widget button(String label, String outcome, int? gain) {
      return Expanded(
        child: _PickButton(
          label: label,
          outcomeLabel: outcome,
          gain: gain ?? fallback,
          pressed: _pressed == label,
          onPressedChange: (down) =>
              setState(() => _pressed = down ? label : null),
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onPredict();
          },
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          caption,
          textAlign: TextAlign.center,
          style: BrandTypography.mono(
            fontSize: 8,
            fontWeight: FontWeight.w900,
            color: AppColors.mutedForeground.withValues(alpha: 0.8),
            letterSpacing: 1.6,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            button('1', context.getLocalizedHomeTeamName(widget.match), home),
            const SizedBox(width: 8),
            button('X', 'predict.labels.draw'.tr(), draw),
            const SizedBox(width: 8),
            button('2', context.getLocalizedAwayTeamName(widget.match), away),
          ],
        ),
      ],
    );
  }
}

/// Bouton de prono du hero : verre v4 (`pickIdle` / `pickSelected`), glyphe
/// d'issue en Anton, gain en coins en OR mono (COLORS.md : l'or = la valeur).
class _PickButton extends StatelessWidget {
  const _PickButton({
    required this.label,
    required this.outcomeLabel,
    required this.gain,
    required this.pressed,
    required this.onPressedChange,
    required this.onTap,
  });

  final String label;

  /// Libellé humain de l'issue, pour le lecteur d'écran (« 1 » ne dit rien).
  final String outcomeLabel;
  final int gain;
  final bool pressed;
  final ValueChanged<bool> onPressedChange;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final recipe = pressed ? V4Glass.pickSelected : V4Glass.pickIdle;
    return Semantics(
      button: true,
      label: 'home.hero_pick_a11y'.tr(
        namedArgs: {'pick': outcomeLabel, 'gain': '$gain'},
      ),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => onPressedChange(true),
        onTapUp: (_) => onPressedChange(false),
        onTapCancel: () => onPressedChange(false),
        onTap: onTap,
        // SPECS.md §2 « PRESSION » : scale .97 · 120ms.
        child: AnimatedScale(
          scale: pressed ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          child: V4GlassSurface(
            recipe: recipe,
            height: 50,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: BrandTypography.displayCountdown(
                      fontSize: 16,
                      color: pressed ? AppColors.primary : AppColors.foreground,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ExcludeSemantics(child: RivalaCoinIcon(size: 11)),
                      const SizedBox(width: 3),
                      // SPECS.md §8 : les nombres restent LTR en arabe.
                      Directionality(
                        textDirection: ui.TextDirection.ltr,
                        child: Text(
                          '+$gain',
                          style: BrandTypography.mono(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.goldBrand,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
