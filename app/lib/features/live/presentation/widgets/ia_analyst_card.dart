import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/features/live/data/ia_analyst_repository.dart';

class IAAnalystCard extends ConsumerWidget {
  const IAAnalystCard({super.key, required this.matchId});
  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightAsync = ref.watch(insightStreamProvider(matchId));
    final winProbAsync = ref.watch(winProbabilityProvider(matchId));

    return ArenaCard(
      padding: const EdgeInsets.all(24),
      borderColor: AppColors.primary.withOpacity(0.3),
      glowColor: AppColors.primary.withOpacity(0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology_outlined, color: AppColors.primary, size: 22),
              const SizedBox(width: 12),
              Text(
                'ia_analyst.title'.tr(),
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  fontFamily: 'SpaceGrotesk',
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              _GeneratingBadge(isGenerating: insightAsync.isLoading),
            ],
          ),
          const SizedBox(height: 24),
          _InsightSection(
            label: 'ia_analyst.tactical_view'.tr(),
            value: insightAsync.when(
              data: (text) => text,
              loading: () => '...',
              error: (err, _) => 'Erreur technique de l\'Arène.',
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _MetricItem(
                  label: 'ia_analyst.win_prob'.tr(),
                  value: winProbAsync.when(
                    data: (v) => '${(v * 100).toStringAsFixed(0)}%',
                    loading: () => '--%',
                    error: (_, __) => 'N/A',
                  ),
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _MetricItem(
                  label: 'ia_analyst.key_stat'.tr(),
                  value: '${(matchId.hashCode % 10 / 2).toStringAsFixed(1)} xG',
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic);
  }
}

class _GeneratingBadge extends StatelessWidget {
  const _GeneratingBadge({required this.isGenerating});
  final bool isGenerating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.primary.withOpacity(isGenerating ? 0.6 : 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isGenerating)
            const SizedBox(
              width: 8,
              height: 8,
              child: CircularProgressIndicator(strokeWidth: 1.5, color: AppColors.primary),
            )
          else
            const Icon(Icons.check_circle, color: AppColors.primary, size: 10),
          const SizedBox(width: 10),
          Text(
            (isGenerating ? 'ia_analyst.generating'.tr() : 'SMART SCAN').toUpperCase(),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 8,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    ).animate(onPlay: (c) => isGenerating ? c.repeat() : null).shimmer(duration: 2.seconds);
  }
}

class _InsightSection extends StatelessWidget {
  const _InsightSection({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            fontFamily: 'JetBrainsMono',
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 60, // Fixed height to prevent layout jumps during streaming
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 14,
              height: 1.6,
              fontWeight: FontWeight.w500,
              fontFamily: 'Inter',
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricItem extends StatelessWidget {
  const _MetricItem({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: color.withOpacity(0.7),
              fontSize: 8,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              fontFamily: 'JetBrainsMono',
            ),
          ),
        ],
      ),
    );
  }
}
