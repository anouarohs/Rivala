import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/models/chat_message.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

class SharedContentBubble extends StatelessWidget {
  const SharedContentBubble({required this.message, super.key});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.isSharedTrade) {
      return _SharedTradeCard(metadata: message.metadata ?? {});
    }
    if (message.isSharedPrediction) {
      return _SharedPredictionCard(metadata: message.metadata ?? {});
    }
    return const SizedBox.shrink();
  }
}

/// S120 P0-3 — la bulle « trade » dégradée en simple renvoi au match.
///
/// AVANT : une carte « ACTIVE TRADE » avec icône de courbe, POSITION,
/// SHARES et un CTA « VIEW MARKET » qui poussait vers
/// `/marketplace/match/:id`. Tout le vocabulaire d'un carnet d'ordres, dans
/// un salon de chat, à un tap.
///
/// La surface de trading est gelée (migration 0164), donc plus aucun message
/// `shared_trade` ne peut être créé. Mais ceux DÉJÀ EN BASE continueraient de
/// s'afficher : on ne peut pas simplement supprimer le rendu sans laisser des
/// trous dans des conversations existantes. La bulle devient donc un renvoi
/// neutre vers la fiche du match — même information utile (de quel match on
/// parle), zéro lexique de pari (LAW-13).
class _SharedTradeCard extends StatelessWidget {
  const _SharedTradeCard({required this.metadata});
  final Map<String, dynamic> metadata;

  @override
  Widget build(BuildContext context) {
    final matchId = metadata['match_id'];
    final title = (metadata['match_title'] as String?) ?? '';

    return Container(
      width: 240,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ArenaCard(
        padding: const EdgeInsets.all(14),
        borderColor: AppColors.primary.withValues(alpha: 0.3),
        onTap: matchId == null ? null : () => context.push('/match/$matchId'),
        child: Row(
          children: [
            const Icon(Icons.sports_soccer_rounded,
                color: AppColors.primary, size: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title.isEmpty ? 'chat.shared_match'.tr() : title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: BrandTypography.display(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const Icon(Icons.chevron_right,
                color: AppColors.mutedForeground, size: 16),
          ],
        ),
      ),
    );
  }
}

class _SharedPredictionCard extends StatelessWidget {
  const _SharedPredictionCard({required this.metadata});
  final Map<String, dynamic> metadata;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ArenaCard(
        padding: const EdgeInsets.all(16),
        borderColor: AppColors.roleVerified.withValues(alpha: 0.4),
        onTap: () {
          final matchId = metadata['match_id'];
          if (matchId != null) context.push('/match/$matchId');
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppColors.roleVerified, size: 14),
                const SizedBox(width: 8),
                Text(
                  'ARENA PREDICTION'.toUpperCase(),
                  style: const TextStyle(
                      color: AppColors.roleVerified,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              (metadata['match_title'] as String?) ?? 'PREDICTION',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _MiniStat(
                    label: 'PICK',
                    value: metadata['selection']?.toString().toUpperCase() ??
                        '???'),
                _MiniStat(label: 'STAKE', value: '${metadata['stake']} RC'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(color: AppColors.mutedForeground, fontSize: 8)),
        Text(value,
            style: BrandTypography.mono(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            )),
      ],
    );
  }
}
