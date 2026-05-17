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

class _SharedTradeCard extends StatelessWidget {
  const _SharedTradeCard({required this.metadata});
  final Map<String, dynamic> metadata;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ArenaCard(
        padding: const EdgeInsets.all(16),
        borderColor: AppColors.primary.withValues(alpha: 0.4),
        onTap: () {
          final matchId = metadata['match_id'];
          if (matchId != null) context.push('/marketplace/match/$matchId');
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.show_chart,
                    color: AppColors.primary, size: 14),
                const SizedBox(width: 8),
                Text(
                  'ACTIVE TRADE'.toUpperCase(),
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              (metadata['match_title'] as String?) ?? 'MATCH TRADING',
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
                    label: 'POSITION',
                    value:
                        metadata['outcome']?.toString().toUpperCase() ?? '???'),
                _MiniStat(
                    label: 'SHARES',
                    value: metadata['shares']?.toString() ?? '0'),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('VIEW MARKET',
                  style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w900)),
            ),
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
        borderColor: Colors.blue.withValues(alpha: 0.4),
        onTap: () {
          final matchId = metadata['match_id'];
          if (matchId != null) context.push('/match/$matchId');
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: Colors.blue, size: 14),
                const SizedBox(width: 8),
                Text(
                  'ARENA PREDICTION'.toUpperCase(),
                  style: const TextStyle(
                      color: Colors.blue,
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
