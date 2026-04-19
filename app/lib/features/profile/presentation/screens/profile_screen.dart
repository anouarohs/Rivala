import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'dart:ui';
import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/services.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/presentation/widgets/follow_button.dart';
import 'package:rivala/features/auth/data/auth_repository.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/features/profile/presentation/widgets/referral_card.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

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

    final asyncProfile = ref.watch(futureProviderForUserId(effectiveUserId));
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

final futureProviderForUserId = FutureProvider.family<dynamic, String>((ref, userId) {
  return ref.watch(tipsterRepositoryProvider).getTipsterProfile(userId);
});

class _UHDHeader extends StatelessWidget {
  const _UHDHeader({required this.profile, required this.isOwnProfile});
  final dynamic profile;
  final bool isOwnProfile;

  @override
  Widget build(BuildContext context) {
    final displayName = (profile?.displayName as String?) ?? 'RIVAL';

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
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [AppColors.primary.withOpacity(0.1), Colors.transparent],
                  ),
                ),
              ),
            ),
            
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 60),
                GestureDetector(
                  onTap: () => context.push('/store'), // Redirect to store for avatars
                  child: RivalaAvatar(
                    size: 110,
                    avatarId: profile?.avatarId as String?,
                    division: (profile?.division as String?) ?? 'rookie',
                  ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
                ),
                const SizedBox(height: 16),
                Text(
                  displayName.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontWeight: FontWeight.w900,
                    fontSize: 28,
                    fontFamily: 'SpaceGrotesk',
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ((profile?.roleLabel as String?) ?? 'profile.member'.tr()).toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    fontFamily: 'JetBrainsMono',
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 16),
                _DivisionBadgeUHD(division: profile?.division as String?),
              ],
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
        Expanded(child: _StatBox(label: 'COINS', value: '$balance', icon: Icons.toll, color: Colors.amber)),
        const SizedBox(width: 12),
        Expanded(child: _StatBox(label: 'XP', value: '${profile?.xp ?? 0}', icon: Icons.bolt, color: Colors.blue)),
        const SizedBox(width: 12),
        Expanded(child: _StatBox(label: 'RANK', value: '#${profile?.globalRank ?? '—'}', icon: Icons.emoji_events, color: AppColors.primary)),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value, required this.icon, required this.color});
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ArenaCard(
      padding: const EdgeInsets.all(16),
      borderColor: color,
      glowColor: color.withOpacity(0.05),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(color: AppColors.foreground, fontWeight: FontWeight.w900, fontSize: 18, fontFamily: 'JetBrainsMono'),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: AppColors.mutedForeground, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1, fontFamily: 'JetBrainsMono'),
          ),
        ],
      ),
    );
  }
}

class _ActionListUHD extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _ActionTileUHD(icon: Icons.emoji_events, label: 'CLASSEMENT MONDIAL', onTap: () => context.push('/leaderboard'), isPremium: true),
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
