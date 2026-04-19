import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/goal_post_icon.dart';

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/goal_post_icon.dart';
import 'package:rivala/shared/widgets/pulse_ripple.dart';
import 'package:rivala/features/home/data/matches_repository.dart';

/// The custom UHD bottom navigation bar for Rivala.
/// Features 4 standard tabs and a central 'Goal Post' button.
class ArenaBottomNav extends ConsumerWidget {
  const ArenaBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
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
                color: AppColors.background.withOpacity(0.7),
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withOpacity(0.05),
                    width: 0.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                   _buildTab(context, 0, Icons.grid_view_outlined, 'Home'),
                   _buildTab(context, 1, Icons.search_outlined, 'Explore'),
                   const Spacer(flex: 2), // Space for center button
                   _buildTab(context, 3, Icons.chat_bubble_outline, 'Chat'),
                   _buildTab(context, 4, Icons.person_outline, 'Profile'),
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
              onTap(2);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PulseRipple(
                  isActive: hasLiveMatches,
                  color: Colors.redAccent,
                  pulseCount: 2,
                  child: Container(
                    width: centerButtonSize,
                    height: centerButtonSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.background,
                      border: Border.all(
                        color: hasLiveMatches ? Colors.redAccent.withOpacity(0.5) : AppColors.primary.withOpacity(0.3),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (hasLiveMatches ? Colors.redAccent : AppColors.primary).withOpacity(0.2),
                          blurRadius: 20,
                          spreadRadius: -2,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(14),
                    child: GoalPostIcon(isLive: hasLiveMatches),
                  ),
                ),
                const SizedBox(height: 6),
                Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Text(
                      'ARENA',
                      style: TextStyle(
                        color: hasLiveMatches ? Colors.redAccent : AppColors.primary.withOpacity(0.9),
                        fontFamily: 'SpaceGrotesk',
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.0,
                      ),
                    ),
                    if (hasLiveMatches)
                      Positioned(
                        top: -12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'LIVE',
                            style: TextStyle(color: Colors.white, fontSize: 6, fontWeight: FontWeight.w900),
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

  Widget _buildTab(BuildContext context, int index, IconData icon, String label) {
    final isSelected = currentIndex == index;
    final color = isSelected ? AppColors.primary : AppColors.mutedForeground.withOpacity(0.6);

    return Expanded(
      flex: 2,
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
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
    );
  }
}

  Widget _buildTab(BuildContext context, int index, IconData icon, String label) {
    final isSelected = currentIndex == index;
    final color = isSelected ? AppColors.primary : AppColors.mutedForeground.withOpacity(0.6);

    return Expanded(
      flex: 2,
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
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
    );
  }
}
