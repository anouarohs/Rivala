import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

class TournamentBanner extends StatelessWidget {
  const TournamentBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/tournament-hub'),
      child: ArenaCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        borderColor: AppColors.primary.withOpacity(0.5),
        glowColor: AppColors.primary.withOpacity(0.1),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -20,
              child: const Icon(
                Icons.emoji_events,
                size: 100,
                color: Color(0x0D00F2FF), // AppColors.primary.withOpacity(0.05) fallback
              ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 3.seconds),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    ).animate(onPlay: (c) => c.repeat()).fade(duration: 1.seconds, curve: Curves.easeInOut),
                    const SizedBox(width: 8),
                    Text(
                      'WEEKLY ARENA CUP — LIVE'.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'JetBrainsMono',
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'DOMINEZ L\'ARÈNE',
                  style: TextStyle(
                    color: AppColors.foreground,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'SpaceGrotesk',
                    letterSpacing: 1,
                  ),
                ),
                const Text(
                  'Le Top 10 recevra des Badges Légendaires uniques.',
                  style: TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 20),
                const Row(
                  children: [
                    _TimerSegment(value: '02', label: 'JOURS'),
                    _TimerSeparator(),
                    _TimerSegment(value: '14', label: 'HRS'),
                    _TimerSeparator(),
                    _TimerSegment(value: '45', label: 'MIN'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerSegment extends StatelessWidget {
  const _TimerSegment({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            fontFamily: 'JetBrainsMono',
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 8,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _TimerSeparator extends StatelessWidget {
  const _TimerSeparator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        ':',
        style: TextStyle(
          color: AppColors.mutedForeground,
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
