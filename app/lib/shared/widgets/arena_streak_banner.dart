import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/profile_provider.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

class ArenaStreakBanner extends ConsumerWidget {
  const ArenaStreakBanner({
    super.key,
    this.onTap,
  });

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider).valueOrNull;
    final bonusRaw =
        ref.watch(featureFlagProvider('streak_daily_bonus')).valueOrNull;
    final streak = _resolveStreak(profile);
    final bonus = int.tryParse(bonusRaw ?? '') ?? 50;
    final isActive = streak > 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: ArenaCard(
          borderColor: AppColors.warning,
          glowColor: AppColors.warning.withValues(alpha: 0.1),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.warning,
                  size: 24,
                )
                    .animate(
                      onPlay: (controller) => controller.repeat(reverse: true),
                    )
                    .scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.08, 1.08),
                      duration: 750.ms,
                    )
                    .then()
                    .scale(
                      end: const Offset(1, 1),
                      duration: 750.ms,
                    ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isActive
                          ? 'missions.streak.active'.tr(
                              namedArgs: {
                                'n': streak.toString(),
                                'bonus': bonus.toString(),
                              },
                            )
                          : 'missions.streak.start'.tr(),
                      style: BrandTypography.display(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppColors.foreground,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isActive
                          ? 'streak.progress'.tr(
                              namedArgs: {
                                'current': streak.toString(),
                                'target': '7',
                              },
                            )
                          : 'streak.bonus_today'.tr(
                              namedArgs: {'amount': bonus.toString()},
                            ),
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 12),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.mutedForeground,
                  size: 16,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  int _resolveStreak(Map<String, dynamic>? profile) {
    final rawValue = profile?['streak_days'] ?? profile?['current_streak'];
    if (rawValue is num) return rawValue.toInt();
    return 0;
  }
}
