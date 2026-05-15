import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/stands/data/stand_repository.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

/// S80.1 — Stand Visibility Display.
///
/// Shows estimated impressions, clicks, and CTR for a stand slot
/// based on 30-day rolling historical data. Displayed on the stand
/// booking flow so tipsters can make informed purchasing decisions.
///
/// Hidden when data is unavailable (LAW-28).
class StandVisibilityCard extends ConsumerWidget {
  const StandVisibilityCard({required this.slotId, super.key});

  final String slotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(standVisibilityMetricsProvider(slotId));

    return metricsAsync.when(
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ArenaCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'stand_visibility.loading'.tr(),
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (metrics) {
        if (metrics == null) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ArenaCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: AppColors.mutedForeground, size: 16),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'stand_visibility.unavailable'.tr(),
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final numFmt = intl.NumberFormat.compact();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ArenaCard(
            padding: const EdgeInsets.all(16),
            borderColor: AppColors.primary.withValues(alpha: 0.25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Icon(Icons.visibility_rounded,
                        color: AppColors.primary, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'stand_visibility.title'.tr(),
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'SpaceGrotesk',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'stand_visibility.subtitle'.tr(),
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 14),
                // Metrics row
                Row(
                  children: [
                    _MetricTile(
                      label: 'stand_visibility.impressions_label'.tr(),
                      value: numFmt.format(metrics.impressions30d),
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    _MetricTile(
                      label: 'stand_visibility.clicks_label'.tr(),
                      value: numFmt.format(metrics.clicks30d),
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 12),
                    _MetricTile(
                      label: 'stand_visibility.ctr_label'.tr(),
                      value: '${metrics.ctrPercent.toStringAsFixed(1)}%',
                      color: AppColors.profit,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                fontFamily: 'JetBrainsMono',
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
