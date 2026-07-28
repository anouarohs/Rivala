
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/identity/rivala_icons.dart';
import 'package:rivala/shared/primitives/coin_odometer.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

class CoinBalanceChip extends ConsumerWidget {
  const CoinBalanceChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // D5.023: resolvedCoinBalanceProvider is already a derived Provider<int>
    // — no .select needed, it's already minimal (single int value).
    final balance = ref.watch(resolvedCoinBalanceProvider);

    return GestureDetector(
      onTap: () => context.push('/profile/store'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: V4Glass.content,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface2.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                RivalaIcons.coin(size: 16),
                const SizedBox(width: 5),
                // S102 — odometer: rolls prev→new + glow bloom on gain
                // (was a 0→balance count-up on every rebuild).
                CoinOdometer(
                  value: balance,
                  fontSize: 13,
                  color: AppColors.warning,
                  compact: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
