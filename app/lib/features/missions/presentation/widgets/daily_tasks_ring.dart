import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/missions/data/missions_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// v17 DE-016 — Daily 5-task progress ring.
///
/// Reads the same `missionsWithProgressProvider` the missions list uses and
/// counts how many of the 5 v17 daily missions have been completed today.
/// Surfaces a compact ring at the top of the missions screen so users see
/// the all-5 combo bonus is within reach (50 R-Coin payoff).
class DailyTasksRing extends ConsumerWidget {
  const DailyTasksRing({super.key});

  // Codes seeded by migration 0100. v17_daily_all5 is the bonus and not
  // counted in the denominator (it's the reward, not a task).
  static const Set<String> _dailyV17Codes = <String>{
    'v17_daily_pick',
    'v17_daily_follow',
    'v17_daily_chat',
    'v17_daily_watch_ad',
    'v17_daily_share',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMissions = ref.watch(missionsWithProgressProvider);
    return asyncMissions.when(
      data: (missions) {
        final daily = missions
            .where((m) => _dailyV17Codes.contains(m['code'] as String?))
            .toList();
        if (daily.isEmpty) return const SizedBox.shrink();

        final completed = daily
            .where(
              (m) => (m['is_completed'] as bool?) ?? false,
            )
            .length;
        final total = daily.length;
        final progress = total == 0 ? 0.0 : completed / total;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 56,
                      height: 56,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 4,
                        backgroundColor:
                            AppColors.surface3.withValues(alpha: 0.4),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          progress >= 1
                              ? AppColors.goldIconic
                              : AppColors.primary,
                        ),
                      ),
                    ),
                    Text(
                      '$completed/$total',
                      // S100 Scoreboard Numerals — daily tasks counter.
                      style: BrandTypography.speed(
                        color: AppColors.foreground,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'missions.daily_ring_title'.tr(),
                      style: BrandTypography.display(
                        color: AppColors.foreground,
                        fontSize: 14,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      progress >= 1
                          ? 'missions.daily_ring_complete'.tr()
                          : 'missions.daily_ring_subtitle'.tr(
                              namedArgs: {'remaining': '${total - completed}'},
                            ),
                      style: BrandTypography.mono(
                        color: progress >= 1
                            ? AppColors.goldIconic
                            : AppColors.mutedForeground,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
