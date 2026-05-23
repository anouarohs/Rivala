import 'dart:ui';

import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/constants/app_constants.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/auth/data/auth_repository.dart';
import 'package:rivala/features/profile/data/avatar_repository.dart';
import 'package:rivala/features/profile/presentation/widgets/elite_member_card.dart';
import 'package:rivala/features/profile/presentation/widgets/referral_card.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/streak_multiplier_badge.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/empty_state_premium.dart';
import 'package:rivala/shared/widgets/badge_rail.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.userId});
  final String? userId;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final viewedUserId = widget.userId ?? ref.read(currentUserProvider)?.id;
      ref.read(analyticsServiceProvider).track(
        AnalyticsEvents.profileViewed,
        props: {
          'viewed_user_id': viewedUserId,
          'is_own': widget.userId == null,
        },
      );
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveUserId = widget.userId ?? ref.watch(currentUserProvider)?.id;

    if (effectiveUserId == null) {
      return ArenaScaffold(
        showFieldPattern: false,
        body: Center(
          child: Text(
            'profile.not_connected'.tr(),
            style: const TextStyle(color: AppColors.mutedForeground),
          ),
        ),
      );
    }

    final asyncProfile = ref.watch(profileProvider(effectiveUserId));
    final currentUserId = ref.watch(currentUserProvider)?.id;
    final isOwnProfile = effectiveUserId == currentUserId;

    return ArenaScaffold(
      showFieldPattern: false,
      body: Stack(
        children: [
          asyncProfile.when(
            data: (profile) {
              return CustomScrollView(
                slivers: [
                  _UHDHeader(profile: profile, isOwnProfile: isOwnProfile),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // v18.0.5 — _UHDStatsGrid removed: stats live in the
                        // EliteMemberCardWidget header now (coins / xp / rank
                        // tiles inside the hero card). Avoids the previous
                        // "duplicate stats" pattern that made the screen feel
                        // empty + repetitive.
                        if (isOwnProfile) ...[
                          const Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: StreakMultiplierBadge(),
                          ),
                          const SizedBox(height: 16),
                        ],
                        _DivisionProgressPanel(profile: profile),
                        const SizedBox(height: 16),
                        _RecentFormPanel(profile: profile),
                        const SizedBox(height: 20),
                        ReferralCard(
                          referralCode: profile?.referralCode as String?,
                          isOwnProfile: isOwnProfile,
                        ),
                        const SizedBox(height: 30),
                        if (isOwnProfile) const _ActionListUHD(),
                        const SizedBox(height: 150),
                      ]),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
            error: (err, _) => Center(
              child: Text(
                'profile.error_loading'.tr(),
                style: const TextStyle(color: AppColors.foreground),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              colors: const [AppColors.primary, Colors.blue, Colors.amber],
            ),
          ),
        ],
      ),
    );
  }
}

class _UHDHeader extends StatelessWidget {
  const _UHDHeader({required this.profile, required this.isOwnProfile});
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

class _DivisionBadgeUHD extends StatelessWidget {
  const _DivisionBadgeUHD({this.division});
  final String? division;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface3.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
        border:
            Border.all(color: AppColors.surfaceHover.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.workspace_premium,
            color: AppColors.divisionColor(division),
            size: 14,
          ),
          const SizedBox(width: 8),
          Text(
            'profile.division_names.${division ?? 'rookie'}'.tr(),
            style: BrandTypography.mono(
              color: AppColors.foreground,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _UHDStatsGrid extends ConsumerWidget {
  const _UHDStatsGrid({required this.profile});
  final dynamic profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(watchCoinBalanceProvider);
    final balance = balanceAsync.valueOrNull ?? 0;

    return Row(
      children: [
        Expanded(
          child: _StatBox(
            label: 'profile.stats.coins'.tr(),
            value: '$balance',
            icon: Icons.bolt_rounded,
            color: AppColors.warning,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            label: 'profile.stats.xp'.tr(),
            value: '${profile?.xp ?? 0}',
            icon: Icons.star_rounded,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            label: 'profile.stats.rank'.tr(),
            value: '#${profile?.globalRank ?? '—'}',
            icon: Icons.emoji_events_rounded,
            color: AppColors.divElite,
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.surface2.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.25)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withValues(alpha: 0.07), Colors.transparent],
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(height: 7),
              Text(
                value,
                style: BrandTypography.mono(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: BrandTypography.mono(
                  color: AppColors.mutedForeground,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DivisionProgressPanel extends StatelessWidget {
  const _DivisionProgressPanel({required this.profile});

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

class _RecentFormPanel extends StatelessWidget {
  const _RecentFormPanel({required this.profile});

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

class _ActionListUHD extends ConsumerWidget {
  const _ActionListUHD();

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
          icon: Icons.inventory_2_outlined,
          label: 'profile.tiles.inventory'.tr(),
          onTap: () => context.push('/profile/inventory'),
        ),
        _ActionTileUHD(
          icon: Icons.share,
          label: 'profile.tiles.refer'.tr(),
          onTap: () {},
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
