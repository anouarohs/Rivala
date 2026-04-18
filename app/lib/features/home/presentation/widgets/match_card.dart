import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'dart:ui';
import 'package:flutter_animate/flutter_animate.dart';

/// Main match card used in home feed and live tab (UHD Edition).
class MatchCard extends StatelessWidget {
  const MatchCard({
    super.key,
    required this.match,
    this.onTap,
    this.showLeague = true,
  });

  final RivalaMatch match;
  final VoidCallback? onTap;
  final bool showLeague;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(
              decoration: BoxDecoration(
                color: match.isLive 
                    ? AppColors.surface.withOpacity(0.8) 
                    : AppColors.surface.withOpacity(0.6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: match.isLive 
                      ? AppColors.primary.withOpacity(0.3) 
                      : Colors.white.withOpacity(0.05),
                  width: 1.5,
                ),
                boxShadow: match.isLive ? [
                  BoxShadow(color: AppColors.primary.withOpacity(0.1), blurRadius: 15, spreadRadius: 2)
                ] : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showLeague) ...[
                    if (context.getLocalizedLeagueName(match).isNotEmpty)
                      _LeagueHeader(
                        name: context.getLocalizedLeagueName(match),
                        isLive: match.isLive,
                        isDerby: match.isDerby,
                      ),
                  ],
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Row(
                      children: [
                        // Home team
                        Expanded(
                          child: _TeamSide(
                            name: context.getLocalizedHomeTeamName(match),
                            logo: match.homeTeamLogo,
                            align: CrossAxisAlignment.start,
                          ),
                        ),
                        
                        // Score Center
                        _ScoreCenterUHD(match: match),

                        // Away team
                        Expanded(
                          child: _TeamSide(
                            name: context.getLocalizedAwayTeamName(match),
                            logo: match.awayTeamLogo,
                            align: CrossAxisAlignment.end,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.05),
    );
  }
}

class _LeagueHeader extends StatelessWidget {
  const _LeagueHeader({required this.name, required this.isLive, required this.isDerby});
  final String name;
  final bool isLive;
  final bool isDerby;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isLive ? AppColors.primary.withOpacity(0.1) : Colors.white.withOpacity(0.02),
        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05))),
      ),
      child: Row(
        children: [
          if (isLive) ...[
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: AppColors.loss, shape: BoxShape.circle),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(duration: 1.seconds),
            const SizedBox(width: 8),
          ],
          Text(
            name.toUpperCase(),
            style: TextStyle(
              color: isLive ? AppColors.primary : Colors.white24,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              fontFamily: 'SpaceGrotesk',
            ),
          ),
          if (isDerby) ...[
            const Spacer(),
            const Text('🔥 DERBY', style: TextStyle(color: AppColors.warning, fontSize: 9, fontWeight: FontWeight.black, letterSpacing: 1)),
          ],
        ],
      ),
    );
  }
}

class _TeamSide extends StatelessWidget {
  const _TeamSide({required this.name, required this.align, this.logo});
  final String name;
  final String? logo;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.black26,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white10),
          ),
          child: ClipOval(
            child: logo != null ? Image.network(logo!, fit: BoxFit.contain) : const Icon(Icons.sports_soccer, color: Colors.white24),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            fontFamily: 'SpaceGrotesk',
          ),
          textAlign: align == CrossAxisAlignment.start ? TextAlign.left : TextAlign.right,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _ScoreCenterUHD extends StatelessWidget {
  const _ScoreCenterUHD({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    final showScore = match.isLive || match.isFinished;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                showScore ? '${match.homeScore ?? 0}' : '-',
                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, fontFamily: 'JetBrainsMono'),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(':', style: TextStyle(color: Colors.white24, fontSize: 24, fontWeight: FontWeight.bold)),
              ),
              Text(
                showScore ? '${match.awayScore ?? 0}' : '-',
                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, fontFamily: 'JetBrainsMono'),
              ),
            ],
          ),
          if (match.isLive) 
            Text('${match.minute}\'', style: const TextStyle(color: AppColors.loss, fontWeight: FontWeight.w900, fontSize: 13, fontFamily: 'JetBrainsMono')),
          if (!match.isLive && !match.isFinished)
            Text(DateFormat('HH:mm').format(match.kickoffAt.toLocal()), style: const TextStyle(color: Colors.white38, fontWeight: FontWeight.bold, fontSize: 11)),
          if (match.isFinished)
            const Text('FINISHED', style: TextStyle(color: Colors.white24, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1)),
        ],
      ),
    );
  }
}
