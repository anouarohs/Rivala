import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// Global Arena HUD — shows real live picks count from DB.
/// NEVER hardcoded. If DB is empty → shows 0.
class GlobalArenaHud extends ConsumerWidget {
  const GlobalArenaHud({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countAsync = ref.watch(livePicksCountProvider);
    final count = countAsync.valueOrNull ?? 0;

    final label = count == 0
        ? 'GLOBAL ARENA'
        : count >= 1000
            ? '${(count / 1000).toStringAsFixed(1)}K LIVE PICKS'
            : '$count LIVE PICKS';

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.surface2.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pulsing live dot
              if (count > 0)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.6),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                )
                    .animate(onPlay: (c) => c.repeat())
                    .fade(
                      begin: 0.4,
                      end: 1.0,
                      duration: 900.ms,
                      curve: Curves.easeInOut,
                    )
              else
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.mutedForeground.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                ),
              const SizedBox(width: 7),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'JetBrainsMono',
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

