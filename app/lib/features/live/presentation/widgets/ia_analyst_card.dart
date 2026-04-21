import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/core/services/ia_service.dart';
import 'package:rivala/features/live/data/ia_analyst_repository.dart';

class IAAnalystCard extends ConsumerWidget {
  const IAAnalystCard({super.key, required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Prepare params for the unified provider
    final params = {
      'matchId': match.id,
      'homeTeam': match.homeTeamName,
      'awayTeam': match.awayTeamName,
      'currentScore': '${match.homeScore ?? 0}-${match.awayScore ?? 0}',
      'minute': match.minute ?? 0,
    };

    final analysisAsync = ref.watch(iaAnalysisProvider(match.id));

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface2.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1.0),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.05), blurRadius: 20)],
      ),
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
              _GeneratingBadge(isGenerating: analysisAsync.isLoading),
            ],
          ),
          const SizedBox(height: 24),
          _InsightSection(
            label: 'ia_analyst.tactical_view'.tr(),
            value: analysisAsync.when(
              data: (data) => data['insight'] as String? ?? '...',
              loading: () => 'Generating tactical intelligence...',
              error: (err, _) => 'AI Analyst temporarily unavailable.',
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _MetricItem(
                  label: 'ia_analyst.win_prob'.tr(),
                  value: analysisAsync.when(
                    data: (data) => '${(((data['win_probability_home'] as num? ?? 0.5) * 100).toStringAsFixed(0))}%',
                    loading: () => '--%',
                    error: (_, __) => 'N/A',
                  ),
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _MetricItem(
                  label: 'MOMENTUM',
                  value: analysisAsync.when(
                    data: (data) => (data['momentum'] as String? ?? 'BALANCED').toUpperCase(),
                    loading: () => '...',
                    error: (_, __) => '...',
                  ),
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack);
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
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.primary.withValues(alpha: isGenerating ? 0.6 : 0.2)),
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
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: color.withValues(alpha: 0.7),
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

