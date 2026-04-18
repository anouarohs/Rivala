import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/features/profile/data/badges_repository.dart';

class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(currentUserProvider)?.id;
    if (userId == null) return const Scaffold();

    final asyncBadges = ref.watch(userBadgesProvider(userId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.foreground, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'badges.title'.tr(),
          style: TextStyle(
            color: AppColors.foreground,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
      ),
      body: asyncBadges.when(
        data: (badges) {
          final earned = badges.where((b) => b.isEarned).toList();
          final locked = badges.where((b) => !b.isEarned).toList();

          return CustomScrollView(
            slivers: [
              if (earned.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _SectionHeader(title: 'badges.section_earned'.tr()),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.8,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _BadgeItem(badge: earned[index]),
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
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.8,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _BadgeItem(badge: locked[index]),
                      childCount: locked.length,
                    ),
                  ),
                ),
              ],
              const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, _) => Center(child: Text('Erreur: $err', style: const TextStyle(color: Colors.white))),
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
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.mutedForeground,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _BadgeItem extends StatelessWidget {
  const _BadgeItem({required this.badge});
  final RivalaBadge badge;

  @override
  Widget build(BuildContext context) {
    final opacity = badge.isEarned ? 1.0 : 0.3;
    
    return GestureDetector(
      onTap: () => _showRivalaBadgeDetail(context),
      child: Column(
        children: [
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface2,
                  border: Border.all(
                    color: _rarityColor(badge.rarity).withOpacity(opacity),
                    width: 2,
                  ),
                  boxShadow: badge.isEarned ? [
                    BoxShadow(
                      color: _rarityColor(badge.rarity).withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 2,
                    )
                  ] : null,
                ),
                padding: const EdgeInsets.all(12),
                child: Opacity(
                  opacity: opacity,
                  child: _buildIcon(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            badge.name,
            style: TextStyle(
              color: badge.isEarned ? AppColors.foreground : AppColors.mutedForeground,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildIcon() {
    // Placeholder logic for icons
    IconData icon = Icons.emoji_events_outlined;
    if (badge.code.contains('streak')) icon = Icons.local_fire_department;
    if (badge.code.contains('prediction')) icon = Icons.analytics_outlined;
    if (badge.code.contains('quiz')) icon = Icons.quiz_outlined;
    if (badge.code.contains('div')) icon = Icons.workspace_premium;
    
    return Icon(icon, color: _rarityColor(badge.rarity), size: 32);
  }

  Color _rarityColor(String rarity) {
    switch (rarity) {
      case 'common': return Colors.grey;
      case 'rare': return AppColors.primary;
      case 'epic': return Colors.purpleAccent;
      case 'legendary': return Colors.amber;
      case 'seasonal': return Colors.cyanAccent;
      default: return Colors.grey;
    }
  }

  void _showRivalaBadgeDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _RivalaBadgeDetailSheet(badge: badge),
    );
  }
}

class _RivalaBadgeDetailSheet extends StatelessWidget {
  const _RivalaBadgeDetailSheet({required this.badge});
  final RivalaBadge badge;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface3,
                border: Border.all(
                  color: _rarityColor(badge.rarity).withOpacity(badge.isEarned ? 1 : 0.2),
                  width: 3,
                ),
              ),
              child: Icon(Icons.emoji_events, color: _rarityColor(badge.rarity), size: 40),
            ),
            const SizedBox(height: 16),
            Text(
              badge.name,
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _rarityColor(badge.rarity).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badge.rarity.toUpperCase(),
                style: TextStyle(color: _rarityColor(badge.rarity), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              badge.description ?? 'Aucune description disponible.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.mutedForeground, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 32),
            if (badge.isEarned)
              Text(
                'Obtenu le ${badge.earnedAt?.day}/${badge.earnedAt?.month}/${badge.earnedAt?.year}',
                style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold),
              )
            else
              const Text(
                'CONTINUEZ À JOUER POUR DÉBLOQUER',
                style: const TextStyle(color: AppColors.mutedForeground, fontSize: 11, fontWeight: FontWeight.w900),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Color _rarityColor(String rarity) {
    switch (rarity) {
      case 'common': return Colors.grey;
      case 'rare': return AppColors.primary;
      case 'epic': return Colors.purpleAccent;
      case 'legendary': return Colors.amber;
      case 'seasonal': return Colors.cyanAccent;
      default: return Colors.grey;
    }
  }
}
