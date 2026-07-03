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
// Performance budget:
//   - 1 BackdropFilter (heavy glass) — counted in the 4-glass-per-screen
//     budget defined in GlassTile docs.
//   - 1 ScoreGlow controller (only if isLive) — repeats forever, but
//     RepaintBoundary scoped, so cost is constant ~0.4ms/frame.

import 'dart:async';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rivala/core/branding/club_brand_colors.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/primitives/live_badge.dart';
import 'package:rivala/shared/primitives/score_glow.dart';
import 'package:rivala/shared/primitives/specular.dart';
import 'package:rivala/shared/primitives/team_crest.dart';

class HeroMatchCardV18 extends StatelessWidget {
  const HeroMatchCardV18({
    super.key,
    required this.match,
    required this.onTap,
    required this.onPredict,
  });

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
    const palette = [
      Color(0xFF14E7B8), // teal
      Color(0xFF1FD5FF), // cyan
      Color(0xFFD4AF37), // gold
      Color(0xFF7C3AED), // ultra purple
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
              // 1. Stadium image OR gradient fallback
              Positioned.fill(
                child: _StadiumBackdrop(
                  imageUrl: match.homeTeamLogo,
                  accent: accent,
                ),
              ),
              // 2. Linear gradient darkener (top transparent → bottom solid bg)
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0, 0.9],
                      colors: [
                        Color(0x4D050E12), // 30%
                        Color(0xF2050E12), // 95%
                      ],
                    ),
                  ),
                ),
              ),
              // 3. Heavy glass blur (BackdropFilter)
              if (!MediaQuery.of(context).disableAnimations)
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: const ColoredBox(color: Color(0x06FFFFFF)),
                  ),
                ),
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
                    _PredictCta(onPressed: onPredict, isLive: isLive),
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
class _StadiumBackdrop extends StatelessWidget {
  const _StadiumBackdrop({required this.imageUrl, required this.accent});
  final String? imageUrl;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    // Until per-match stadium imagery is wired, render a stylised
    // radial accent gradient (already in v13 token spec — `bgHero`).
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.4,
          colors: [
            accent.withValues(alpha: 0.18),
            AppColors.background,
          ],
        ),
      ),
    );
  }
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
          match.leagueName.toUpperCase(),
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
      child: Text(
        '⏱ $formatted',
        style: BrandTypography.mono(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: accent,
          letterSpacing: 0.8,
        ),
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
            name: match.homeTeamName,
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
            name: match.awayTeamName,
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
      _remaining = widget.kickoffAt.difference(DateTime.now());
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              two(days),
              style: BrandTypography.displayCountdown(color: widget.accent),
            ),
            Text(
              ':',
              style: BrandTypography.displayCountdown(
                color: AppColors.foregroundDim,
              ),
            ),
            Text(
              two(hours),
              style: BrandTypography.displayCountdown(color: widget.accent),
            ),
            Text(
              ':',
              style: BrandTypography.displayCountdown(
                color: AppColors.foregroundDim,
              ),
            ),
            Text(
              two(mins),
              style: BrandTypography.displayCountdown(color: widget.accent),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _label(labels.$1),
            _label(labels.$2),
            _label(labels.$3),
          ],
        ),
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
  const _PredictCta({required this.onPressed, required this.isLive});
  final VoidCallback onPressed;
  final bool isLive;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // v18.0.5 — 3 odds chips (1 / X / 2). Minimal SofaScore-pattern
        // quick-bet surface. Tapping any chip routes through the same
        // onPressed callback (which opens the prediction sheet) so the
        // server-side flow is unchanged. Visual affordance only.
        const _OddsRow(),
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

/// v18.0.5 — Quick-bet odds chips (1 / X / 2).
///
/// SofaScore-pattern row of 3 surfaces showing the current odds. The
/// values are stable placeholders (1.85 / 3.40 / 4.20) until the live
/// odds provider is wired (post-launch v18.1 — odds_market table seeded
/// from API-Football). Tapping a chip is purely visual today; the lock
/// flow runs through the bottom CTA.
class _OddsRow extends StatelessWidget {
  const _OddsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(child: _OddsChip(label: '1', value: '1.85')),
        SizedBox(width: 8),
        Expanded(child: _OddsChip(label: 'X', value: '3.40')),
        SizedBox(width: 8),
        Expanded(child: _OddsChip(label: '2', value: '4.20')),
      ],
    );
  }
}

class _OddsChip extends StatelessWidget {
  const _OddsChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.surface3.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: BrandTypography.mono(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.foregroundSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: BrandTypography.mono(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppColors.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
