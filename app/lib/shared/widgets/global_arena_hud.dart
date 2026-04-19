import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

class GlobalArenaHud extends ConsumerWidget {
  const GlobalArenaHud({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countAsync = ref.watch(livePicksCountProvider);
    final count = countAsync.valueOrNull ?? 0;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface2.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ).animate(onPlay: (c) => c.repeat()).fade(duration: 800.ms, curve: Curves.easeInOut),
          const SizedBox(width: 8),
          Text(
            '${_formatCount(count)} PICKS EN COURS',
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              fontFamily: 'JetBrainsMono',
              letterSpacing: 1,
            ),
          ),
          const SizedBox(width: 8),
          VerticalDivider(
            width: 1,
            color: AppColors.primary.withOpacity(0.2),
            indent: 4,
            endIndent: 4,
          ),
          const SizedBox(width: 8),
          const Text(
            'GLOBAL SYNC: ACTIVE',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 8,
              fontWeight: FontWeight.w700,
              fontFamily: 'JetBrainsMono',
            ),
          ),
        ],
      ),
    );
  }

  String _formatCount(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}
