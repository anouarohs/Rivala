import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/data/badges_repository.dart';
import 'package:rivala/shared/widgets/arena_badge_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';

class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(currentUserProvider)?.id;
    if (userId == null) return const Scaffold();

    final asyncBadges = ref.watch(userBadgesProvider(userId));

    return ArenaScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child:
                Container(color: AppColors.background.withValues(alpha: 0.5)),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: AppColors.foreground, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'badges.title'.tr().toUpperCase(),
          style: const TextStyle(
            color: AppColors.foreground,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            fontFamily: 'SpaceGrotesk',
            letterSpacing: 2,
          ),
        ),
      ),
      body: asyncBadges.when(
        data: (badges) {
          final earned = badges.where((b) => b.isEarned).toList();
          final locked = badges.where((b) => !b.isEarned).toList();

          return CustomScrollView(
            slivers: [
              const SliverPadding(padding: EdgeInsets.only(top: 80)),
              if (earned.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _SectionHeader(title: 'badges.section_earned'.tr()),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _BadgeItem(badge: earned[index], index: index),
                      childCount: earned.length,
                    ),
                  ),
                ),
              ],
              if (locked.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _SectionHeader(title: 'badges.section_locked'.tr()),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _BadgeItem(badge: locked[index], index: index + 10),
                      childCount: locked.length,
                    ),
                  ),
                ),
              ],
              const SliverPadding(padding: EdgeInsets.only(bottom: 60)),
            ],
          );
        },
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, _) => const EmptyStateWidget(
            icon: Icons.error_outline,
            title: 'Oops!',
            subtitle: 'Unable to load badges. Pull to retry.'),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          Container(width: 2, height: 12, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              fontFamily: 'JetBrainsMono',
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeItem extends StatelessWidget {
  const _BadgeItem({required this.badge, required this.index});
  final RivalaBadge badge;
  final int index;

  @override
  Widget build(BuildContext context) {
    return ArenaBadgeCard(
      name: badge.name,
      rarity: badge.rarity,
      isEarned: badge.isEarned,
      onTap: () => _showRivalaBadgeDetail(context),
      icon: _buildIcon(badge),
    )
        .animate()
        .fadeIn(delay: (50 * index).ms)
        .scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack);
  }

  Widget _buildIcon(RivalaBadge badge) {
    var iconData = Icons.emoji_events_outlined;
    if (badge.code.contains('streak')) iconData = Icons.local_fire_department;
    if (badge.code.contains('prediction')) iconData = Icons.analytics_outlined;
    if (badge.code.contains('quiz')) iconData = Icons.quiz_outlined;
    if (badge.code.contains('div')) iconData = Icons.workspace_premium;

    final color = _rarityColor(badge.rarity);

    return Icon(iconData, color: color, size: 28);
  }

  Color _rarityColor(String rarity) {
    switch (rarity.toLowerCase()) {
      case 'common':
        return Colors.blueGrey.shade400;
      case 'rare':
        return AppColors.primary;
      case 'epic':
        return Colors.purpleAccent;
      case 'legendary':
        return Colors.amber;
      case 'seasonal':
        return Colors.cyanAccent;
      default:
        return Colors.grey;
    }
  }

  void _showRivalaBadgeDetail(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _RivalaBadgeDetailSheet(badge: badge),
    );
  }
}

class _RivalaBadgeDetailSheet extends StatelessWidget {
  const _RivalaBadgeDetailSheet({required this.badge});
  final RivalaBadge badge;

  @override
  Widget build(BuildContext context) {
    final color = _BadgeItem(badge: badge, index: 0)._rarityColor(badge.rarity);

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.8),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 32),
            // Ultra-Premium Badge Focus
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.1),
                boxShadow: [
                  BoxShadow(
                      color: color.withValues(alpha: 0.2),
                      blurRadius: 40,
                      spreadRadius: 10),
                ],
              ),
              child: Center(
                child: _BadgeItem(badge: badge, index: 0)
                    ._buildIcon(badge)
                    .animate(onPlay: (c) => c.repeat())
                    .shimmer(duration: 2.seconds, color: Colors.white),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              badge.name.toUpperCase(),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'SpaceGrotesk',
                  letterSpacing: 1),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withValues(alpha: 0.5)),
              ),
              child: Text(
                badge.rarity.toUpperCase(),
                style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'JetBrainsMono',
                    letterSpacing: 2),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              badge.description ??
                  'Un trophée de mérite pour un citoyen de l' 'Arène.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 15,
                  height: 1.6,
                  fontFamily: 'Inter'),
            ),
            const SizedBox(height: 40),
            if (badge.isEarned) ...[
              const Icon(Icons.check_circle,
                  color: AppColors.primary, size: 32),
              const SizedBox(height: 8),
              Text(
                'Obtenu le ${badge.earnedAt?.day}/${badge.earnedAt?.month}/${badge.earnedAt?.year}'
                    .toUpperCase(),
                style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'JetBrainsMono'),
              ),
            ] else
              Text(
                'CONTINUEZ À JOUER POUR DÉBLOQUER'.toUpperCase(),
                style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'JetBrainsMono',
                    letterSpacing: 1),
              ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}
