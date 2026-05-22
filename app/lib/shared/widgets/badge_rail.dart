import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/data/badges_repository.dart';

/// v17.BADGE-RAIL — X/Twitter-style stackable badge rail.
///
/// Shows up to 6 badges next to a user's name (avatar / profile / chat).
/// Renders emoji-only fallback (solo-founder mode — no SVG/Rive needed v1).
/// Stacked horizontally with subtle rarity glow.
class BadgeRail extends ConsumerWidget {
  const BadgeRail({
    required this.userId,
    super.key,
    this.size = 14,
    this.maxVisible = 6,
    this.spacing = 2,
    this.alignment = MainAxisAlignment.start,
  });

  final String userId;
  final double size;
  final int maxVisible;
  final double spacing;
  final MainAxisAlignment alignment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncRail = ref.watch(userBadgeRailProvider(userId));
    return asyncRail.when(
      data: (badges) {
        if (badges.isEmpty) return const SizedBox.shrink();
        final visible = badges.take(maxVisible).toList();
        return Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: alignment,
          children: [
            for (var i = 0; i < visible.length; i++) ...[
              if (i > 0) SizedBox(width: spacing),
              _BadgePill(badge: visible[i], size: size),
            ],
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({required this.badge, required this.size});
  final RivalaBadge badge;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = _rarityColor(badge.rarity);
    final emoji = badge.iconEmoji ?? '🏅';
    return Tooltip(
      message: badge.name,
      child: Container(
        width: size + 6,
        height: size + 6,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: 0.5), width: 0.8),
        ),
        child: Text(
          emoji,
          style: TextStyle(fontSize: size * 0.85, height: 1),
        ),
      ),
    );
  }

  Color _rarityColor(String rarity) {
    switch (rarity.toLowerCase()) {
      case 'legendary':
        return AppColors.goldIconic;
      case 'epic':
        return AppColors.primary;
      case 'rare':
        return AppColors.accent;
      case 'seasonal':
        return AppColors.foilCyan;
      case 'common':
      default:
        return AppColors.mutedForeground;
    }
  }
}
