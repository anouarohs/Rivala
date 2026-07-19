import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/profile_provider.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/rivala_progress_ring.dart';

class ArenaStreakBanner extends ConsumerWidget {
  const ArenaStreakBanner({
    super.key,
    this.onTap,
  });

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider).valueOrNull;
    final streak = _resolveStreak(profile);
    final isActive = streak > 0;

    // v18.3.33 TOKENOMICS_V1 §3 — daily-mint escalator (0138): progress ring
    // toward the next tier (days 1/3/7/14/30 → rising daily mint).
    final escalatorRaw =
        ref.watch(featureFlagProvider('daily_login_escalator')).valueOrNull;
    final escalator = _parseEscalator(escalatorRaw);
    final (tierProgress, nextTierDay, nextTierAmount) =
        _escalatorState(streak, escalator);
    // S114 (D8) — the banner used to advertise `streak_daily_bonus` (50), a
    // flag NO server function reads: day 1 really pays 10 (×5 over-promise),
    // day 30 pays 200. The truth is the escalator tier for the CURRENT
    // streak, mirroring the server's CASE exactly (0152:135-141).
    final bonus = _currentTierAmount(streak, escalator);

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
              // Escalator ring around the flame: fills toward the next
              // daily-mint tier (the flame keeps its own pulse).
              RivalaProgressRing(
                progress: tierProgress,
                size: 48,
                color: AppColors.warning,
                breathe: false,
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.warning,
                  size: 22,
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
                      !isActive
                          ? 'streak.bonus_today'.tr(
                              namedArgs: {'amount': bonus.toString()},
                            )
                          : nextTierDay == null
                              ? 'streak.tier_max'.tr(
                                  namedArgs: {
                                    'amount': nextTierAmount.toString(),
                                  },
                                )
                              : 'streak.next_tier'.tr(
                                  namedArgs: {
                                    'next': nextTierDay.toString(),
                                    'amount': nextTierAmount.toString(),
                                  },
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

  /// S114 (D8) — what today's login mints at this streak, mirroring the
  /// server's tier selection (0152:135-141): highest breakpoint ≤ streak,
  /// else the day-1 amount.
  static int _currentTierAmount(int streak, Map<int, int> escalator) {
    if (escalator.isEmpty) return 10;
    final days = escalator.keys.toList()..sort();
    var amount = escalator[days.first]!;
    for (final d in days) {
      if (streak >= d) amount = escalator[d]!;
    }
    return amount;
  }

  /// Parses the daily_login_escalator flag ({day_1:10, day_3:30, …}) into
  /// day→amount. The fallback mirrors the SEEDED values (0073:8) — the old
  /// one invented 25/60/100 where the server pays 30/80/150 (D15).
  static Map<int, int> _parseEscalator(String? raw) {
    const fallback = {1: 10, 3: 30, 7: 80, 14: 150, 30: 200};
    if (raw == null || raw.isEmpty) return fallback;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final out = <int, int>{};
      for (final e in decoded.entries) {
        final day = int.tryParse(e.key.replaceFirst('day_', ''));
        final amount = (e.value is num)
            ? (e.value as num).toInt()
            : int.tryParse('${e.value}');
        if (day != null && amount != null) out[day] = amount;
      }
      return out.isEmpty ? fallback : out;
    } on Object {
      return fallback;
    }
  }

  /// (progress vers le prochain palier, jour du prochain palier | null si
  /// max, montant du prochain palier — ou du palier max atteint).
  static (double, int?, int) _escalatorState(
    int streak,
    Map<int, int> escalator,
  ) {
    final days = escalator.keys.toList()..sort();
    if (days.isEmpty) return (0, null, 0);

    int prevDay = 0;
    for (final d in days) {
      if (streak >= d) {
        prevDay = d;
      } else {
        final span = (d - prevDay).clamp(1, 1 << 30);
        final progress = ((streak - prevDay) / span).clamp(0.0, 1.0);
        return (progress, d, escalator[d]!);
      }
    }
    // Maxed: full ring, no next tier, show the max daily mint.
    return (1.0, null, escalator[days.last]!);
  }
}
