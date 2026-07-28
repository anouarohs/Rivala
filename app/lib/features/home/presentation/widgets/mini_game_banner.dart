import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

/// Three-tile banner on the Home tab linking to the mini-games:
/// shootout, wheel, scratch. Each tile is a [MiniGameTile] with a
/// distinct accent color (teal / neon-purple / warning-yellow).
///
/// Extracted from home_screen.dart in v18.0.10 (pure cut, no behavioural
/// change). Companion: [MiniGameTile].
class MiniGameBanner extends StatelessWidget {
  const MiniGameBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: MiniGameTile(
              icon: Icons.sports_soccer_rounded,
              title: 'missions.shootout_title'.tr(),
              subtitle: 'missions.shootout_subtitle'.tr(),
              color: AppColors.primary,
              onTap: () => context.push('/missions/shootout'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: MiniGameTile(
              icon: Icons.rotate_right_rounded,
              title: 'wheel.title'.tr(),
              subtitle: 'missions.wheel_subtitle'.tr(),
              color: AppColors.neonPurple,
              onTap: () => context.push('/missions/wheel'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: MiniGameTile(
              icon: Icons.style_rounded,
              title: 'SCRATCH',
              subtitle: 'Gratte & gagne',
              color: AppColors.warning,
              onTap: () => context.push('/missions/scratch'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Glass tile for a single mini-game entry. Icon chip + title + subtitle
/// on a blurred translucent surface, tinted by [color]. Used by
/// [MiniGameBanner] but also reusable from any future surface that wants
/// to surface a mini-game shortcut.
class MiniGameTile extends StatelessWidget {
  const MiniGameTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: V4Glass.content,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface2.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withValues(alpha: 0.25)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: 0.08),
                  Colors.transparent,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: BrandTypography.display(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.foreground,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
