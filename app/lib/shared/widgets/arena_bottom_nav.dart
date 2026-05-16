import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:rivala/core/services/audio_haptic_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/shared/identity/rivala_icons.dart';
import 'package:rivala/shared/widgets/pulse_ripple.dart';

/// The custom UHD bottom navigation bar for Rivala.
/// Features 4 standard tabs and a central 'Goal Post' button.
class ArenaBottomNav extends ConsumerWidget {
  const ArenaBottomNav({
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const double barHeight = 70;
    const double centerButtonSize = 65;

    final liveMatchesAsync = ref.watch(watchLiveMatchesProvider);
    final hasLiveMatches = liveMatchesAsync.valueOrNull?.isNotEmpty ?? false;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        // 1. Heavy Glassmorphic Bar Background (UHD Refined)
        ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: Container(
              height: barHeight + MediaQuery.of(context).padding.bottom,
              decoration: BoxDecoration(
                color: AppColors.background.withValues(alpha: 0.7),
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withValues(alpha: 0.05),
                    width: 0.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  _buildTab(context, 0, Icons.home_rounded, 'Home'),
                  _buildTab(context, 1, Icons.emoji_events_rounded, 'Explore'),
                  const Spacer(flex: 2), // Space for center button
                  _buildTab(context, 3, Icons.chat_bubble_rounded, 'Chat'),
                  _buildTab(
                      context, 4, Icons.account_circle_rounded, 'Profile'),
                ],
              ),
            ),
          ),
        ),

        // 2. Central 'Luxury Arena' Button with Pulse
        Positioned(
          bottom: MediaQuery.of(context).padding.bottom + 12,
          child: GestureDetector(
            onTap: () {
              ref.read(audioHapticServiceProvider).uiTap();
              onTap(2);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PulseRipple(
                  isActive: hasLiveMatches,
                  color: Colors.redAccent,
                  child: RepaintBoundary(
                    child: Container(
                      width: centerButtonSize,
                      height: centerButtonSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.background,
                        border: Border.all(
                          color: hasLiveMatches
                              ? Colors.redAccent.withValues(alpha: 0.5)
                              : AppColors.goldBrand.withValues(alpha: 0.4),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (hasLiveMatches
                                    ? Colors.redAccent
                                    : AppColors.goldBrand)
                                .withValues(alpha: 0.25),
                            blurRadius: 20,
                            spreadRadius: -2,
                          ),
                          const BoxShadow(
                            color: Color(0x40000000),
                            blurRadius: 12,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(8),
                      child: RepaintBoundary(child: RivalaIcons.coin(size: 38)),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Text(
                      'arena.nav_label'.tr(),
                      style: TextStyle(
                        color: hasLiveMatches
                            ? Colors.redAccent
                            : AppColors.primary.withValues(alpha: 0.9),
                        fontFamily: 'SpaceGrotesk',
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    if (hasLiveMatches)
                      Positioned(
                        top: -12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'LIVE',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 6,
                                fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTab(
      BuildContext context, int index, IconData icon, String label) {
    final isSelected = currentIndex == index;
    final color = isSelected
        ? AppColors.primary
        : AppColors.mutedForeground.withValues(alpha: 0.6);

    return Expanded(
      flex: 2,
      child: Consumer(
        builder: (context, ref, _) => GestureDetector(
          onTap: () {
            // D1.027: tab haptic on switch (no sound, only on actual change)
            if (!isSelected) {
              ref.read(audioHapticServiceProvider).uiTap();
            }
            onTap(index);
          },
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              // Active indicator line
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isSelected ? 16 : 0,
                height: 2,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  color: color,
                  fontFamily: 'SpaceGrotesk',
                  fontSize: 8,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
