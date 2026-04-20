import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'dart:ui';

import 'package:confetti/confetti.dart';
import 'package:flutter/services.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/auth/data/auth_repository.dart';
import 'package:rivala/features/profile/presentation/widgets/referral_card.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/features/profile/presentation/widgets/elite_member_card.dart';
import 'package:rivala/features/profile/data/avatar_repository.dart';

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
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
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
        body: Center(child: Text('profile.not_connected'.tr(), style: const TextStyle(color: AppColors.mutedForeground))),
      );
    }

    final asyncProfile = ref.watch(profileProvider(effectiveUserId));
    final currentUserId = ref.watch(currentUserProvider)?.id;
    final isOwnProfile = effectiveUserId == currentUserId;

    return ArenaScaffold(
      body: Stack(
        children: [
          asyncProfile.when(
            data: (profile) {
              return CustomScrollView(
                slivers: [
                  _UHDHeader(profile: profile, isOwnProfile: isOwnProfile),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _UHDStatsGrid(profile: profile),
                        const SizedBox(height: 20),
                        ReferralCard(
                          referralCode: profile?.referralCode as String?,
                          isOwnProfile: isOwnProfile,
                        ),
                        const SizedBox(height: 30),
                        if (isOwnProfile) _ActionListUHD(),
                        const SizedBox(height: 150),
                      ]),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
            error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: AppColors.foreground))),
          ),

          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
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
      expandedHeight: 320,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          alignment: Alignment.center,
          children: [
            // Ambient Glow Layer
            Positioned(
              top: -50,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [AppColors.primary.withOpacity(0.05), Colors.transparent],
                  ),
                ),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                   EliteMemberCardWidget(profile: profile),
                   const SizedBox(height: 16),
                   _DivisionBadgeUHD(division: profile?.division as String?),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (isOwnProfile)
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppColors.foreground),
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
        color: AppColors.surface3.withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.surfaceHover.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.workspace_premium, color: AppColors.primary, size: 14),
          const SizedBox(width: 8),
          Text(
            (division ?? 'rookie').toUpperCase(),
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              fontFamily: 'JetBrainsMono',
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
    final balance = balanceAsync.valueOrNull ?? profile?.coins ?? 0;

    return Row(
      children: [
        Expanded(
          child: _StatBox(
            label: 'COINS',
            value: '$balance',
            icon: Icons.bolt_rounded,
            color: AppColors.warning,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            label: 'XP',
            value: '${profile?.xp ?? 0}',
            icon: Icons.star_rounded,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            label: 'RANK',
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
            color: AppColors.surface2.withOpacity(0.72),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.25)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.07), Colors.transparent],
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(height: 7),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'JetBrainsMono',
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

class _ActionListUHD extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _ActionTileUHD(icon: Icons.emoji_events, label: 'GLOBAL LEADERBOARD', onTap: () => context.push('/leaderboard'), isPremium: true),
        _ActionTileUHD(icon: Icons.track_changes, label: 'MISSIONS & OBJECTIVES', onTap: () => context.push('/missions')),
        _ActionTileUHD(icon: Icons.history, label: 'PREDICTION HISTORY', onTap: () {}),
        _ActionTileUHD(icon: Icons.face_outlined, label: 'AVATAR SHOP', onTap: () => context.push('/store'), isPremium: true),
        _ActionTileUHD(icon: Icons.inventory_2_outlined, label: 'MY INVENTORY', onTap: () => context.push('/store')),
        _ActionTileUHD(icon: Icons.share, label: 'REFER & EARN', onTap: () {}),
        const SizedBox(height: 20),
        _ActionTileUHD(icon: Icons.logout, label: 'SIGN OUT', color: AppColors.loss, onTap: () async => await ref.read(authRepositoryProvider).signOut()),
      ],
    );
  }
}

class _ActionTileUHD extends StatelessWidget {
  const _ActionTileUHD({required this.icon, required this.label, required this.onTap, this.color, this.isPremium = false});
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
          leading: Icon(icon, color: isPremium ? AppColors.primary : c.withOpacity(0.6), size: 20),
          title: Text(
            label,
            style: TextStyle(color: c.withOpacity(0.9), fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 0.5, fontFamily: 'SpaceGrotesk'),
          ),
          trailing: const Icon(Icons.chevron_right, color: AppColors.surfaceHover, size: 18),
        ),
      ),
    );
  }
}
