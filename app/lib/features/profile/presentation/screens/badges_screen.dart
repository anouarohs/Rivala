import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/config/local_view.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/profile/data/badges_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/primitives/rivala_badge.dart' as primitives;
import 'package:rivala/shared/widgets/arena_badge_card.dart';
import 'package:rivala/shared/widgets/rivala_share_action.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // S112 — LOCAL_VIEW: no session → demo user id so the screen still
    // renders (the provider falls back to the demo catalog).
    final userId =
        ref.watch(currentUserProvider)?.id ?? (kLocalView ? 'demo' : null);
    if (userId == null) return const Scaffold();

    final asyncBadges = ref.watch(userBadgesProvider(userId));

    return ArenaScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: V4Glass.chrome,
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
          style: BrandTypography.display(
            color: AppColors.foreground,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
      ),
      body: asyncBadges.when(
        data: (badges) {
          final earned = badges.where((b) => b.isEarned).toList();
          // v18.3.39 S97 — hide LOCKED wc2026_* badges pre-launch (the WC hook
          // is dead evergreen). Earned ones remain as historical collectibles;
          // we just don't taunt users with a locked World-Cup goal that has no
          // active window.
          final locked = badges
              .where((b) => !b.isEarned && !b.code.startsWith('wc2026'))
              .toList();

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
      padding: const EdgeInsetsDirectional.fromSTEB(16, 24, 16, 12),
      child: Row(
        children: [
          Container(width: 2, height: 12, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: BrandTypography.mono(
              color: AppColors.mutedForeground,
              fontSize: 10,
              fontWeight: FontWeight.w900,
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
    final localizedName = badge.nameFor(context.languageCode);
    return ArenaBadgeCard(
      name: localizedName,
      rarity: badge.rarity,
      isEarned: badge.isEarned,
      onTap: () => _showRivalaBadgeDetail(context),
      icon: _buildIcon(badge, localizedName),
    )
        .animate()
        .fadeIn(delay: (50 * index).ms)
        .scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack);
  }

  Widget _buildIcon(RivalaBadge badge, [String? localizedName]) {
    // v18.0.6 — Use the v18 primitive BadgeFrame when the code is in the
    // registry, falling back to a Material icon for legacy/unknown codes.
    // This wires the 38 atomic SVG-glyph + rarity-halo badges into the
    // /profile/badges grid so the user actually sees the v18 art.
    if (primitives.RivalaBadge.knows(badge.code)) {
      return primitives.RivalaBadge.fromCode(
        badge.code,
        size: 64,
        locked: !badge.isEarned,
        // Optional param: caller usually resolves once via nameFor(languageCode)
        // and forwards; if omitted (detail sheet reuses _buildIcon in isolation),
        // fall back on the badge code — never leak the FR-first getter.
        semanticsLabel: localizedName ?? badge.code,
      );
    }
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

  void _showRivalaBadgeDetail(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _RivalaBadgeDetailSheet(badge: badge),
    );
  }
}

class _RivalaBadgeDetailSheet extends ConsumerWidget {
  const _RivalaBadgeDetailSheet({required this.badge});
  final RivalaBadge badge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _BadgeItem(badge: badge, index: 0)._rarityColor(badge.rarity);
    final localizedName = badge.nameFor(context.languageCode);
    final localizedDesc = badge.descriptionFor(context.languageCode);

    return BackdropFilter(
      filter: V4Glass.content,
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
              localizedName.toUpperCase(),
              style: BrandTypography.display(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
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
                style: BrandTypography.mono(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              // S118 — was FR-first (`badge.description ?? hardcoded FR`).
              // Now respects the active locale; the fallback keeps the same
              // French copy for backward compat but flagged as a follow-up:
              // the string itself should move to profile.badges.default_desc
              // in the i18n bundle (LAW-27).
              localizedDesc ?? 'profile.badges_screen.default_desc'.tr(),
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
                style: BrandTypography.mono(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 20),
              // v17 GV-017 / DE-028 — Share badge unlock for viral loop.
              SizedBox(
                width: 180,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: () => _shareBadge(context, ref),
                  icon: const Icon(Icons.ios_share_rounded, size: 18),
                  label: Text('nav.share'.tr().toUpperCase()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: color,
                    side: BorderSide(color: color.withValues(alpha: 0.5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: BrandTypography.display(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ] else
              Text(
                'profile.badges_screen.keep_playing'.tr().toUpperCase(),
                style: BrandTypography.mono(
                  color: AppColors.mutedForeground,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  /// v17 GV-017 / DE-028 — Share badge unlock with deeplink.
  Future<void> _shareBadge(BuildContext context, WidgetRef ref) async {
    // S118 avait localisé le NOM du badge mais laissé la phrase autour en
    // français. Un partage est la seule copie de l'app qui sort de l'app :
    // elle atterrit chez des gens qui ne l'ont pas installée. La livrer en
    // français à un anglophone, c'est rater exactement l'acquisition qu'elle
    // vise. S120 — la phrase entière suit maintenant la locale active.
    final localizedName = badge.nameFor(context.languageCode);
    await RivalaShareAction.share(
      context,
      ref,
      subject: 'profile.badges_screen.share_subject'.tr(),
      text: 'profile.badges_screen.share_text'
          .tr(args: <String>[localizedName]),
    );
  }
}
