import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

/// A specialized card for displaying achievement badges with FUT-style prestige.
class ArenaBadgeCard extends StatelessWidget {
  const ArenaBadgeCard({
    required this.name,
    required this.icon,
    required this.rarity,
    super.key,
    this.isEarned = true,
    this.onTap,
  });

  final String name;
  final Widget icon;
  final String rarity;
  final bool isEarned;
  final VoidCallback? onTap;

  Color _getRarityColor() {
    switch (rarity.toLowerCase()) {
      case 'common':
        return Colors.blueGrey.shade400;
      case 'rare':
        return AppColors.primary;
      case 'epic':
        // S112 — doctrine: no purple outside Ultra/wheel. Epic = cyan.
        return AppColors.accent;
      case 'legendary':
        return Colors.amber;
      case 'seasonal':
        return Colors.cyanAccent;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getRarityColor();
    final opacity = isEarned ? 1.0 : 0.3;

    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: opacity,
        child: ArenaCard(
          padding: const EdgeInsets.all(8),
          borderColor: color.withValues(alpha: 0.5),
          glowColor:
              isEarned ? color.withValues(alpha: 0.1) : Colors.transparent,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Badge Icon with specific background for rarity
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        color.withValues(alpha: 0.15),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Center(
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: icon,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: BrandTypography.display(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: isEarned
                      ? AppColors.foreground
                      : AppColors.mutedForeground,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              // Rarity Tag
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  rarity.toUpperCase(),
                  style: BrandTypography.mono(
                    fontSize: 7,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
