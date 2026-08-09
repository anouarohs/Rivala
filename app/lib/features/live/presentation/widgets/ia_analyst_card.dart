import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/live/data/ia_analyst_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class IAAnalystCard extends ConsumerWidget {
  const IAAnalystCard({required this.match, super.key});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysisAsync = ref.watch(iaAnalysisProvider(match.id));

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface2.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.05), blurRadius: 20)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology_outlined,
                  color: AppColors.primary, size: 22),
              const SizedBox(width: 12),
              Text(
                'ia_analyst.title'.tr(),
                style: BrandTypography.display(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AppColors.foreground,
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
              loading: () => 'ia_analyst.generating'.tr(),
              error: (err, _) => 'ia_analyst.unavailable'.tr(),
            ),
          ),
          const SizedBox(height: 24),
          // v18.3.69 — la métrique « probabilité de victoire » a été RETIRÉE.
          //
          // Elle affichait `win_probability_home`, un nombre produit par un
          // modèle 8B (`llama-3.1-8b-instant`) à qui le prompt ne donnait QUE
          // les noms d'équipes, le score et la minute : aucune forme, aucun
          // xG, aucun Elo. À `temperature: 0.7`, deux appels sur le même match
          // rendaient deux probabilités différentes — et l'écran les
          // présentait en pourcentage net, à zéro décimale, ce qui leur
          // donnait l'apparence d'une mesure.
          //
          // C'était la seule chose du dépôt qui mentait à l'utilisateur, et
          // LAW-28 l'interdit. Même geste qu'en S114 sur les faux 500 coins :
          // le mensonge disparaît, la carte reste.
          //
          // Ce que la littérature dit du remplacement (Soccer Prediction
          // Challenge 2023, 300 000+ matchs) : les bookmakers font RPS 0,2063,
          // le meilleur modèle du concours 0,2085, et le deep learning
          // n'apporte que ~0,001 de mieux qu'un gradient boosting sur
          // pi-ratings. Un vrai chiffre se calcule donc en code déterministe
          // (Elo/pi-ratings + Dixon-Coles sur xG), le LLM ne fait que le
          // verbaliser. C'est un lot à part entière, pas une retouche.
          _MetricItem(
            label: 'ia_analyst.momentum'.tr(),
            value: analysisAsync.when(
              data: (data) =>
                  (data['momentum'] as String? ?? 'BALANCED').toUpperCase(),
              loading: () => '...',
              error: (_, __) => '...',
            ),
            color: AppColors.accent,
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
        border: Border.all(
            color:
                AppColors.primary.withValues(alpha: isGenerating ? 0.6 : 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isGenerating)
            const SizedBox(
              width: 8,
              height: 8,
              child: CircularProgressIndicator(
                  strokeWidth: 1.5, color: AppColors.primary),
            )
          else
            const Icon(Icons.check_circle, color: AppColors.primary, size: 10),
          const SizedBox(width: 10),
          Text(
            (isGenerating ? 'ia_analyst.generating'.tr() : 'SMART SCAN')
                .toUpperCase(),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 8,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    )
        .animate(onPlay: (c) => isGenerating ? c.repeat() : null)
        .shimmer(duration: 2.seconds);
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
          style: BrandTypography.mono(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: AppColors.mutedForeground,
            letterSpacing: 2,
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
  const _MetricItem(
      {required this.label, required this.value, required this.color});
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
            style: BrandTypography.mono(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
