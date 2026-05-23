import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/data/badges_repository.dart';
import 'package:rivala/shared/primitives/badge_frame.dart';
import 'package:rivala/shared/primitives/rivala_badge.dart' as primitives;

/// v18.BADGE-RAIL — X/Twitter-style stackable badge rail.
///
/// Renders the user's top showcased badges using the v18 atomic
/// BadgeFrame (hex frame + rarity halo + tinted glyph). Falls back to
/// the legacy emoji pill for badge codes the registry does not know
/// about, so seeding a brand new badge in DB before adding it to the
/// registry never breaks the rail at runtime.
class BadgeRail extends ConsumerWidget {
  const BadgeRail({
    required this.userId,
    super.key,
    this.size = 22,
    this.maxVisible = 6,
    this.spacing = 4,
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
    // Prefer the v18 atomic BadgeFrame when the badge code is in the
    // registry. The frame ships glyph + rarity tinting + halo + specular
    // overlay — premium look across iOS / Android / Web.
    if (primitives.RivalaBadge.knows(badge.code)) {
      return primitives.RivalaBadge.fromCode(
        badge.code,
        size: size,
        semanticsLabel: badge.name,
      );
    }
    // Fallback: emoji pill (legacy path). Only hit when the registry
    // hasn't been updated for a new DB badge yet — never blocking.
    return _LegacyEmojiPill(badge: badge, size: size);
  }
}

class _LegacyEmojiPill extends StatelessWidget {
  const _LegacyEmojiPill({required this.badge, required this.size});
  final RivalaBadge badge;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = _rarityColor(badge.rarity);
    final emoji = badge.iconEmoji ?? '🏅';
    return Tooltip(
      message: badge.name,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: 0.5), width: 0.8),
        ),
        child: Text(
          emoji,
          style: TextStyle(fontSize: size * 0.6, height: 1),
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

/// Public surface so feature modules can pre-flight a badge code before
/// rendering an unlock celebration overlay.
bool badgeCodeKnown(String code) => primitives.RivalaBadge.knows(code);
