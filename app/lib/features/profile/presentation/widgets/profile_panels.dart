import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/constants/app_constants.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/features/auth/data/auth_repository.dart';
import 'package:rivala/features/profile/presentation/widgets/elite_member_card.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/badge_rail.dart';
import 'package:rivala/shared/widgets/empty_state_premium.dart';
import 'package:rivala/shared/widgets/rivala_share_action.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

/// Profile sliver panels module — extracted from profile_screen.dart in
/// v18.0.22 (pure cut, no behavioural change).
///
/// Public surface (consumed by ProfileScreen's body):
///   - [ProfileUHDHeader]            elite card hero + divider
///   - [ProfileDivisionProgressPanel] tier ladder + progress
///   - [ProfileRecentFormPanel]      last 10 picks W/L/D dots
///   - [ProfileActionList]           settings + sign-out + delete account list
///
/// _DivisionMilestone data class + _ActionTileUHD stay file-private.

class ProfileUHDHeader extends StatelessWidget {
  const ProfileUHDHeader({super.key, required this.profile, required this.isOwnProfile});
  final dynamic profile;
  final bool isOwnProfile;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      // v18.0.5 — collapsed from 320 to 240. The previous header had a
      // 3D-tilt holographic card that wanted breathing room; the new
      // minimalist EliteMemberCardWidget is denser so the dead space
      // wasn't earning its scroll cost.
      expandedHeight: 240,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EliteMemberCardWidget(profile: profile),
              const SizedBox(height: 12),
              if (profile?.id != null)
                BadgeRail(
                  userId: profile.id as String,
                  size: 22,
                  alignment: MainAxisAlignment.center,
                ),
            ],
          ),
        ),
      ),
      actions: [
        if (isOwnProfile)
          IconButton(
            icon: const Icon(
              Icons.settings_outlined,
              color: AppColors.foreground,
            ),
            onPressed: () => context.push('/profile/settings'),
          ),
      ],
    );
  }
}

// _DivisionBadgeUHD / _UHDStatsGrid / _StatBox removed in v18.0.12 — dead
// code since v18.0.5 (commit 9f55950) when the elite_card UI was
// simplified and the stats grid moved INTO the EliteMemberCard. The three
// classes lingered as unused declarations triggering analyzer warnings.

class ProfileDivisionProgressPanel extends StatelessWidget {
  const ProfileDivisionProgressPanel({super.key, required this.profile});

  final dynamic profile;

  static const List<_DivisionMilestone> _milestones = [
    _DivisionMilestone(id: 'rookie', label: 'STARTER', winsRequired: 5),
    _DivisionMilestone(id: 'starter', label: 'CAPTAIN', winsRequired: 15),
    _DivisionMilestone(id: 'captain', label: 'ULTRA', winsRequired: 35),
    _DivisionMilestone(id: 'ultra', label: 'ELITE', winsRequired: 75),
    _DivisionMilestone(id: 'elite', label: 'LEGEND', winsRequired: 150),
    _DivisionMilestone(id: 'legend', label: 'ICON', winsRequired: 500),
  ];

  @override
  Widget build(BuildContext context) {
    final division = (profile?.division as String? ?? 'rookie').toLowerCase();
    final wins = profile?.picksWon as int? ?? 0;
    final milestoneIndex =
        _milestones.indexWhere((entry) => entry.id == division);

    if (division == 'icon' || milestoneIndex == -1) {
      return ArenaCard(
        level: ArenaCardLevel.subtle,
        padding: const EdgeInsets.all(18),
        borderColor: AppColors.divElite.withValues(alpha: 0.18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'profile.division_panel.status'.tr(),
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                fontFamily: 'Inter',
                letterSpacing: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'profile.division_panel.icon_reached'.tr(),
              style: BrandTypography.display(
                color: AppColors.foreground,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'profile.division_panel.wins_prestige'
                  .tr(namedArgs: {'count': '$wins'}),
              style: BrandTypography.mono(
                color: AppColors.divElite,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      );
    }

    final previousThreshold =
        milestoneIndex == 0 ? 0 : _milestones[milestoneIndex - 1].winsRequired;
    final nextMilestone = _milestones[milestoneIndex];
    final winsToNext = (nextMilestone.winsRequired - wins).clamp(0, 9999);
    final currentXp = (profile?.xp as num? ?? 0).toInt();
    final nextDivisionKey = nextMilestone.label.toLowerCase();
    final nextDivisionXp =
        AppConstants.divisionThresholds[nextDivisionKey] ?? currentXp;
    final xpToNext = (nextDivisionXp - currentXp).clamp(0, 999999);
    final progress = ((wins - previousThreshold) /
            (nextMilestone.winsRequired - previousThreshold))
        .clamp(0.0, 1.0);

    return ArenaCard(
      level: ArenaCardLevel.subtle,
      padding: const EdgeInsets.all(18),
      borderColor: AppColors.primary.withValues(alpha: 0.18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'profile.division_panel.progress'.tr(),
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              fontFamily: 'Inter',
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'profile.division_panel.wins_to'.tr(
              namedArgs: {
                'count': '$winsToNext',
                'label': 'profile.division_names.$nextDivisionKey'.tr(),
              },
            ),
            style: BrandTypography.mono(
              color: AppColors.foreground,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'profile.division_panel.wins_count'.tr(
              namedArgs: {
                'current': '$wins',
                'target': '${nextMilestone.winsRequired}',
              },
            ),
            style: BrandTypography.mono(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: AppColors.border,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'profile.division_panel.xp_to'.tr(
              namedArgs: {
                'count': '$xpToNext',
                'label': 'profile.division_names.$nextDivisionKey'.tr(),
              },
            ),
            style: BrandTypography.mono(
              color: AppColors.mutedForeground,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileRecentFormPanel extends StatelessWidget {
  const ProfileRecentFormPanel({super.key, required this.profile});

  final dynamic profile;

  @override
  Widget build(BuildContext context) {
    final rawForm = (profile?.recentForm as String?)?.trim() ?? '';

    // If no form data, show premium empty state instead of 10 dashes
    if (rawForm.isEmpty || rawForm == '----------') {
      return EmptyStatePremium(
        svgAsset: 'assets/badges/glyphs/target.svg',
        headline: 'profile.recent_form.empty_headline'.tr(),
        subline: 'profile.recent_form.empty_subline'.tr(),
        primaryCta: 'profile.recent_form.empty_cta'.tr(),
        onPrimary: () => context.go('/'),
      );
    }

    final visibleForm = rawForm;

    return ArenaCard(
      level: ArenaCardLevel.subtle,
      padding: const EdgeInsets.all(18),
      borderColor: AppColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'profile.recent_form.label'.tr(),
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              fontFamily: 'Inter',
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'profile.recent_form.subtitle'.tr(),
            style: BrandTypography.display(
              color: AppColors.foreground,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: visibleForm.split('').take(10).map((result) {
              final color = switch (result) {
                'W' => AppColors.profit,
                'L' => AppColors.loss,
                'D' => AppColors.warning,
                _ => AppColors.mutedForeground,
              };

              return Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withValues(alpha: 0.24)),
                ),
                child: Text(
                  result,
                  style: BrandTypography.mono(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _DivisionMilestone {
  const _DivisionMilestone({
    required this.id,
    required this.label,
    required this.winsRequired,
  });

  final String id;
  final String label;
  final int winsRequired;
}

class ProfileActionList extends ConsumerWidget {
  const ProfileActionList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _ActionTileUHD(
          icon: Icons.emoji_events,
          label: 'profile.tiles.leaderboard'.tr(),
          onTap: () => context.push('/leaderboard'),
          isPremium: true,
        ),
        _ActionTileUHD(
          icon: Icons.track_changes,
          label: 'profile.tiles.missions'.tr(),
          onTap: () => context.push('/missions'),
        ),
        _ActionTileUHD(
          icon: Icons.history,
          label: 'profile.tiles.history'.tr(),
          onTap: () => context.push('/profile/picks'),
        ),
        // v18.2.0 — Match Log entry (foot-themed mining ledger).
        _ActionTileUHD(
          icon: Icons.stadium_outlined,
          label: 'profile.tiles.match_log'.tr(),
          onTap: () => context.push('/profile/match-log'),
          isPremium: true,
        ),
        // v18.2.7 — Trophy Cabinet (14 hero badges grid).
        _ActionTileUHD(
          icon: Icons.emoji_events_outlined,
          label: 'profile.tiles.trophies'.tr(),
          onTap: () => context.push('/profile/trophies'),
          isPremium: true,
        ),
        _ActionTileUHD(
          icon: Icons.account_balance_wallet_outlined,
          label: 'profile.tiles.wallet'.tr(),
          onTap: () => context.push('/profile/wallet'),
        ),
        _ActionTileUHD(
          icon: Icons.face_outlined,
          label: 'profile.tiles.avatar_shop'.tr(),
          onTap: () => context.push('/profile/avatar-shop'),
          isPremium: true,
        ),
        _ActionTileUHD(
          icon: Icons.auto_awesome_outlined,
          label: 'cosmetics.title'.tr(),
          onTap: () => context.push('/profile/cosmetics'),
          isPremium: true,
        ),
        _ActionTileUHD(
          icon: Icons.inventory_2_outlined,
          label: 'profile.tiles.inventory'.tr(),
          onTap: () => context.push('/profile/inventory'),
        ),
        // v18.2.11 INC#1 fix — tile était no-op (S88 UX matrix §8). Tap
        // déclenche maintenant la même share action que la ReferralCard
        // au-dessus, pour les users qui scrollent direct vers la liste
        // d'actions sans voir la card.
        _ActionTileUHD(
          icon: Icons.share,
          label: 'profile.tiles.refer'.tr(),
          onTap: () => _shareReferral(context, ref),
        ),
        const SizedBox(height: 20),
        _ActionTileUHD(
          icon: Icons.logout,
          label: 'profile.tiles.sign_out'.tr(),
          color: AppColors.loss,
          onTap: () => ref.read(authRepositoryProvider).signOut(),
        ),
      ],
    );
  }

  /// v18.2.11 INC#1 — Share referral code via OS share sheet. Reads the
  /// current user's referral_code from the profile stream. Shows a warning
  /// snackbar if the code is unavailable (e.g. profile mid-fetch). Reuses
  /// the same RivalaShareAction surface as the ReferralCard above for
  /// behavioural consistency.
  Future<void> _shareReferral(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(currentProfileStreamProvider).valueOrNull;
    final code = profile?['referral_code'] as String?;
    if (code == null || code.isEmpty) {
      RivalaSnackbar.warning(context, 'Code de parrainage indisponible');
      return;
    }
    await RivalaShareAction.share(
      context,
      ref,
      subject: 'Rejoins-moi sur Rivala',
      text: 'Rejoins-moi sur Rivala — pronos foot live, R-Coins gratuits. '
          'Utilise mon code $code et on gagne tous les deux : '
          'https://rivala.app/r/$code',
      errorFallback: 'Partage impossible',
    );
  }
}

class _ActionTileUHD extends StatelessWidget {
  const _ActionTileUHD({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.isPremium = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.foreground;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ArenaCard(
        padding: EdgeInsets.zero,
        borderColor: isPremium ? AppColors.primary : AppColors.surfaceHover,
        child: ListTile(
          onTap: onTap,
          leading: Icon(
            icon,
            color: isPremium ? AppColors.primary : c.withValues(alpha: 0.6),
            size: 20,
          ),
          title: Text(
            label,
            style: BrandTypography.display(
              color: c.withValues(alpha: 0.9),
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right,
            color: AppColors.surfaceHover,
            size: 18,
          ),
        ),
      ),
    );
  }
}
