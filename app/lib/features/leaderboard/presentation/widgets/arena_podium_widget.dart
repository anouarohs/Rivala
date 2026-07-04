import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';

class ArenaPodiumWidget extends StatelessWidget {
  const ArenaPodiumWidget({required this.entries, super.key});
  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();

    final first = entries[0];
    final second = entries.length > 1 ? entries[1] : null;
    final third = entries.length > 2 ? entries[2] : null;

    return RepaintBoundary(
      child: Container(
        height: 300,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Rank 2 (Left)
            if (second != null)
              Expanded(
                child: _PodiumPedestal(
                  entry: second,
                  rank: 2,
                  height: 120,
                  color: AppColors.podiumSilver,
                ),
              ),

            // Rank 1 (Center)
            Expanded(
              child: _PodiumPedestal(
                entry: first,
                rank: 1,
                height: 160,
                color: AppColors.primary, // Gold
                isCenter: true,
              ),
            ),

            // Rank 3 (Right)
            if (third != null)
              Expanded(
                child: _PodiumPedestal(
                  entry: third,
                  rank: 3,
                  height: 100,
                  color: AppColors.podiumBronze,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PodiumPedestal extends StatelessWidget {
  const _PodiumPedestal({
    required this.entry,
    required this.rank,
    required this.height,
    required this.color,
    this.isCenter = false,
  });

  final LeaderboardEntry entry;
  final int rank;
  final double height;
  final Color color;
  final bool isCenter;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // 1. Avatar & Hero Glow
        Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (isCenter)
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [color.withValues(alpha: 0.2), Colors.transparent],
                  ),
                ),
              ).animate(onPlay: (c) => c.repeat()).scale(
                  duration: 2.seconds,
                  begin: const Offset(0.8, 0.8),
                  curve: Curves.easeInOut),
            RivalaAvatar(
              size: isCenter ? 80 : 60,
              avatarId: entry.avatarId,
              seed: entry.username,
              division: entry.division ?? 'rookie',
            ),
            Positioned(
              bottom: -4,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: color.withValues(alpha: 0.5), blurRadius: 10)
                  ],
                ),
                child: Text(
                  '#$rank',
                  // S100 Scoreboard Numerals — podium rank.
                  style: BrandTypography.speed(
                    color: Colors.black,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // 2. Pedestal Class
        Container(
          width: double.infinity,
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.4),
                color.withValues(alpha: 0.05),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                entry.displayName.toUpperCase(),
                style: BrandTypography.display(
                  color: Colors.white,
                  fontSize: isCenter ? 12 : 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '${entry.points.toStringAsFixed(0)} PTS',
                // S100 Scoreboard Numerals — podium points.
                style: BrandTypography.speed(
                  color: color,
                  fontSize: isCenter ? 10 : 8,
                ),
              ),
            ],
          ),
        ).animate().slideY(
            begin: 1, end: 0, duration: 800.ms, curve: Curves.easeOutCubic),
      ],
    );
  }
}
