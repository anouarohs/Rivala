import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';

/// S76.2 — Tutorial pick screen.
///
/// Shown optionally after welcome overlay. Presents the first available
/// match and guides the user to make their first prediction with a
/// pulsing CTA. Skippable via "Later" button.
class TutorialPickScreen extends ConsumerWidget {
  const TutorialPickScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchesAsync = ref.watch(upcomingMatchesProvider);
    final liveAsync = ref.watch(liveMatchesProvider);

    // Pick the best match to show (live first, then upcoming featured)
    final heroMatch = liveAsync.valueOrNull?.firstOrNull ??
        matchesAsync.valueOrNull?.firstOrNull;

    return ArenaScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // Tutorial header
              Text(
                'onboarding.tutorial_title'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'SpaceGrotesk',
                ),
              ).animate().fadeIn().slideY(begin: 0.2),

              const SizedBox(height: 12),

              Text(
                'onboarding.tutorial_subtitle'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 14,
                  height: 1.5,
                ),
              ).animate().fadeIn(delay: 200.ms),

              const SizedBox(height: 40),

              // Mock match card
              if (heroMatch != null)
                ArenaCard(
                  padding: const EdgeInsets.all(20),
                  borderRadius: 20,
                  borderColor: AppColors.primary.withValues(alpha: 0.2),
                  child: Column(
                    children: [
                      // League
                      Text(
                        heroMatch.leagueName.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'JetBrainsMono',
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Teams
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              heroMatch.homeTeamName,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.foreground,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'SpaceGrotesk',
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'VS',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'JetBrainsMono',
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              heroMatch.awayTeamName,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.foreground,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'SpaceGrotesk',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Pulsing CTA
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            unawaited(HapticFeedback.mediumImpact());
                            context.go('/match/${heroMatch.id}');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.background,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'onboarding.tutorial_cta'.tr(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                            begin: const Offset(1, 1),
                            end: const Offset(1.03, 1.03),
                            duration: 1500.ms,
                          ),
                    ],
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.15)
              else
                // Loading state
                const CircularProgressIndicator(color: AppColors.primary),

              const Spacer(flex: 3),

              // Skip button
              TextButton(
                onPressed: () => context.go('/'),
                child: Text(
                  'onboarding.tutorial_skip'.tr(),
                  style: TextStyle(
                    color: AppColors.mutedForeground.withValues(alpha: 0.7),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ).animate().fadeIn(delay: 1.seconds),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
