import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

class IAAnalystCard extends StatelessWidget {
  const IAAnalystCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ArenaCard(
      padding: const EdgeInsets.all(20),
      borderColor: AppColors.primary.withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology_outlined, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              const Text(
                'IA ANALYST — INSIGHT TACTIQUE',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'JetBrainsMono',
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              _ScanningIndicator(),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'L\'Arène détecte un bloc bas compact chez l\'équipe visiteuse. Les transitions rapides et les centres depuis les ailes seront cruciaux lors des 15 prochaines minutes.',
            style: TextStyle(
              color: AppColors.foreground,
              fontSize: 13,
              height: 1.5,
              fontWeight: FontWeight.w500,
              fontFamily: 'Inter',
            ),
          ).animate().fadeIn(duration: 800.ms, curve: Curves.easeIn),
          const SizedBox(height: 16),
          _InsightMetric(label: 'INTENSITÉ DÉTECTÉE', value: 'ÉLEVÉE'),
        ],
      ),
    );
  }
}

class _ScanningIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 2,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(1),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            child: Container(
              width: 10,
              height: 2,
              color: AppColors.primary,
            ).animate(onPlay: (c) => c.repeat()).moveX(begin: 0, end: 30, duration: 1.5.seconds, curve: Curves.easeInOut),
          ),
        ],
      ),
    );
  }
}

class _InsightMetric extends StatelessWidget {
  const _InsightMetric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.mutedForeground, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1),
        ),
      ],
    );
  }
}
