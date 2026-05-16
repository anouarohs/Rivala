import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/models/match_lineup.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/live/data/match_lineups_repository.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

/// LineupsCard — pitch SVG-style renderer with 11 home + 11 away
/// player tokens positioned per formation. The pitch is a
/// CustomPainter (markings: outline, halfway line, center circle,
/// penalty boxes) and players are stacked Align'd circles with a
/// jersey number + last name truncated to 14 chars.
///
/// Three states:
///   1. Loading  → ShimmerCard
///   2. Empty    → EmptyStateWidget ("Lineups drop ~30 min before kickoff")
///   3. Loaded   → header (formation + coach × 2) + pitch + bench list
///
/// LAW-31: animations are non-blocking (entry fadeIn 320ms, players
/// fade in with 30ms stagger). LAW-33: emits `match.lineup_viewed`
/// once per mount when the loaded state appears.
/// iOS+Android: pure Material primitives, no SVG asset, no Cupertino.
class LineupsCard extends ConsumerStatefulWidget {
  const LineupsCard({required this.match, super.key});

  final RivalaMatch match;

  @override
  ConsumerState<LineupsCard> createState() => _LineupsCardState();
}

class _LineupsCardState extends ConsumerState<LineupsCard> {
  bool _viewedTracked = false;

  @override
  Widget build(BuildContext context) {
    final lineupsAsync = ref.watch(matchLineupsProvider(widget.match.id));

    return lineupsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ShimmerCard(
          height: 320,
          borderRadius: 22,
          margin: EdgeInsets.zero,
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (lineups) {
        if (lineups.isEmpty) {
          // Pre-30-min state — show a one-line empty hint, not a hero
          // illustration (we don't want to dominate the scroll with
          // empty content on a match that's still 4 hours away).
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ArenaCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              level: ArenaCardLevel.subtle,
              child: Row(
                children: [
                  const Icon(
                    Icons.sports_soccer_outlined,
                    color: AppColors.mutedForeground,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'match.lineup.empty_subtitle'.tr(),
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontFamily: 'JetBrainsMono',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (!_viewedTracked) {
          _viewedTracked = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            ref.read(analyticsServiceProvider).track(
              AnalyticsEvents.matchLineupViewed,
              props: {
                'match_id': widget.match.id,
                'home_formation': lineups
                    .firstWhere(
                      (l) => l.isHome,
                      orElse: () => lineups.first,
                    )
                    .formation,
                'away_formation': lineups
                    .firstWhere(
                      (l) => !l.isHome,
                      orElse: () => lineups.last,
                    )
                    .formation,
              },
            );
          });
        }

        final home = lineups.firstWhere(
          (l) => l.isHome,
          orElse: () => lineups.first,
        );
        final away = lineups.firstWhere(
          (l) => !l.isHome,
          orElse: () => lineups.last,
        );

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ArenaCard(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
            borderRadius: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(
                  match: widget.match,
                  home: home,
                  away: away,
                ),
                const SizedBox(height: 16),
                AspectRatio(
                  aspectRatio: 0.65, // pitch is taller than wide
                  child: _Pitch(
                    home: home,
                    away: away,
                  ),
                ),
                if (home.bench.isNotEmpty || away.bench.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _BenchRow(home: home, away: away),
                ],
              ],
            ),
          ),
        ).animate().fadeIn(duration: 320.ms);
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.match,
    required this.home,
    required this.away,
  });

  final RivalaMatch match;
  final MatchLineup home;
  final MatchLineup away;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TeamHeader(
            teamName: context.getLocalizedHomeTeamName(match),
            formation: home.formation,
            coach: home.coachName,
            alignEnd: false,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surface3,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            'match.lineup.title'.tr().toUpperCase(),
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontFamily: 'JetBrainsMono',
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _TeamHeader(
            teamName: context.getLocalizedAwayTeamName(match),
            formation: away.formation,
            coach: away.coachName,
            alignEnd: true,
          ),
        ),
      ],
    );
  }
}

class _TeamHeader extends StatelessWidget {
  const _TeamHeader({
    required this.teamName,
    required this.formation,
    required this.coach,
    required this.alignEnd,
  });

  final String teamName;
  final String? formation;
  final String? coach;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final align = alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final textAlign = alignEnd ? TextAlign.end : TextAlign.start;

    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          teamName.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: const TextStyle(
            color: AppColors.foreground,
            fontFamily: 'SpaceGrotesk',
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 3),
        if (formation != null && formation!.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              formation!,
              style: const TextStyle(
                color: AppColors.primary,
                fontFamily: 'JetBrainsMono',
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
            ),
          ),
        if (coach != null && coach!.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            coach!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: textAlign,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontFamily: 'SpaceGrotesk',
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

class _Pitch extends StatelessWidget {
  const _Pitch({required this.home, required this.away});

  final MatchLineup home;
  final MatchLineup away;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: CustomPaint(
        painter: _PitchPainter(),
        child: Stack(
          children: [
            ..._tokensFor(home, isHome: true),
            ..._tokensFor(away, isHome: false),
          ],
        ),
      ),
    );
  }

  List<Widget> _tokensFor(MatchLineup lineup, {required bool isHome}) {
    if (!lineup.hasStarters) return const <Widget>[];

    // Use server-supplied (gridX, gridY) when present, otherwise fall
    // back to the canonical formation coordinates.
    final fallback = FormationCoordinates.resolve(
      formation: lineup.formation,
      isHome: isHome,
    );

    final tokens = <Widget>[];
    for (var i = 0; i < lineup.starters.length && i < 11; i++) {
      final p = lineup.starters[i];
      final x = (p.gridX ?? fallback[i].$1) / 100.0;
      final y = (p.gridY ?? fallback[i].$2) / 100.0;

      tokens.add(
        Align(
          alignment: FractionalOffset(x, y),
          child: _PlayerToken(player: p, isHome: isHome, index: i),
        ),
      );
    }
    return tokens;
  }
}

class _PlayerToken extends StatelessWidget {
  const _PlayerToken({
    required this.player,
    required this.isHome,
    required this.index,
  });

  final MatchLineupPlayer player;
  final bool isHome;
  final int index;

  @override
  Widget build(BuildContext context) {
    final color = isHome ? AppColors.primary : AppColors.warning;
    final lastName = _lastName(player.playerName);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.42),
                blurRadius: 8,
                spreadRadius: -1,
              ),
            ],
          ),
          child: Text(
            player.playerNumber == null ? '?' : '${player.playerNumber}',
            style: const TextStyle(
              color: Colors.black,
              fontFamily: 'JetBrainsMono',
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            lastName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'SpaceGrotesk',
              fontSize: 8,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ).animate(delay: (30 * index).ms).fadeIn(duration: 240.ms).scale(
          begin: const Offset(0.6, 0.6),
          end: const Offset(1, 1),
          duration: 240.ms,
          curve: Curves.easeOutBack,
        );
  }

  String _lastName(String full) {
    final trimmed = full.trim();
    if (trimmed.isEmpty) return '—';
    // Take the last whitespace-separated token, capped at 14 chars.
    final parts = trimmed.split(RegExp(r'\s+'));
    final last = parts.last;
    if (last.length <= 14) return last;
    return '${last.substring(0, 13)}…';
  }
}

class _PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Pitch background — radial gradient hint, then halfway line +
    // center circle + penalty boxes.
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.pitchDarkGreen,
          AppColors.pitchDeepGreen,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      bgPaint,
    );

    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    // Outer rectangle.
    canvas.drawRect(
      Rect.fromLTWH(8, 8, size.width - 16, size.height - 16),
      linePaint,
    );

    // Halfway line + center circle.
    canvas.drawLine(
      Offset(8, size.height / 2),
      Offset(size.width - 8, size.height / 2),
      linePaint,
    );
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.13,
      linePaint,
    );

    // Penalty boxes — top + bottom.
    final boxWidth = size.width * 0.55;
    final boxHeight = size.height * 0.16;
    final boxLeft = (size.width - boxWidth) / 2;

    canvas.drawRect(
      Rect.fromLTWH(boxLeft, 8, boxWidth, boxHeight),
      linePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        boxLeft,
        size.height - 8 - boxHeight,
        boxWidth,
        boxHeight,
      ),
      linePaint,
    );

    // 6-yard boxes — top + bottom.
    final smallBoxWidth = size.width * 0.32;
    final smallBoxHeight = size.height * 0.06;
    final smallBoxLeft = (size.width - smallBoxWidth) / 2;

    canvas.drawRect(
      Rect.fromLTWH(smallBoxLeft, 8, smallBoxWidth, smallBoxHeight),
      linePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        smallBoxLeft,
        size.height - 8 - smallBoxHeight,
        smallBoxWidth,
        smallBoxHeight,
      ),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(_PitchPainter oldDelegate) => false;
}

class _BenchRow extends StatelessWidget {
  const _BenchRow({required this.home, required this.away});

  final MatchLineup home;
  final MatchLineup away;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'match.lineup.bench'.tr().toUpperCase(),
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontFamily: 'JetBrainsMono',
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _BenchSide(players: home.bench, isHome: true)),
            const SizedBox(width: 12),
            Expanded(child: _BenchSide(players: away.bench, isHome: false)),
          ],
        ),
      ],
    );
  }
}

class _BenchSide extends StatelessWidget {
  const _BenchSide({required this.players, required this.isHome});

  final List<MatchLineupPlayer> players;
  final bool isHome;

  @override
  Widget build(BuildContext context) {
    if (players.isEmpty) {
      return Text(
        '—',
        style:
            TextStyle(color: AppColors.mutedForeground.withValues(alpha: 0.6)),
      );
    }
    final color = isHome ? AppColors.primary : AppColors.warning;
    return Column(
      crossAxisAlignment:
          isHome ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: players.take(7).map((p) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isHome) ...[
                Flexible(
                  child: Text(
                    p.playerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                p.jerseyLabel,
                style: TextStyle(
                  color: color,
                  fontFamily: 'JetBrainsMono',
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (isHome) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    p.playerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }
}
