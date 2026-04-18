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

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.userId});
  final String? userId;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late ConfettiController _confettiController;
  String? _lastDivision;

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
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: Text('profile.not_connected'.tr(), style: const TextStyle(color: Colors.white60))),
      );
    }

    final asyncProfile = ref.watch(futureProviderForUserId(effectiveUserId));
    final currentUserId = ref.watch(currentUserProvider)?.id;
    final isOwnProfile = effectiveUserId == currentUserId;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Glow
          Positioned(
            top: -100,
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: 400,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [AppColors.primary.withOpacity(0.15), Colors.transparent],
                  radius: 1.0,
                ),
              ),
            ),
          ),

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
                        const SizedBox(height: 100),
                      ]),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
            error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.white))),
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
      expandedHeight: 300,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          alignment: Alignment.center,
          children: [
            // Perspective Tilt Effect
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateX(-0.1),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 60),
                  GestureDetector(
                    onTap: () => context.push('/profile/avatar-shop'),
                    child: RivalaAvatar(
                      size: 100,
                      avatarId: profile?.avatarId as String?,
                      division: (profile?.division as String?) ?? 'rookie',
                    ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 26,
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
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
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
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.workspace_premium, color: AppColors.primary, size: 14),
          const SizedBox(width: 8),
          Text(
            (division ?? 'rookie').toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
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
    final balance = balanceAsync.valueOrNull ?? profile?.coins ?? 0;

    return Row(
      children: [
        Expanded(child: _StatBox(label: 'COINS', value: '$balance', icon: Icons.toll)),
        const SizedBox(width: 12),
        Expanded(child: _StatBox(label: 'XP', value: '${profile?.xp ?? 0}', icon: Icons.bolt)),
        const SizedBox(width: 12),
        Expanded(child: _StatBox(label: 'RANK', value: '#${profile?.globalRank ?? '—'}', icon: Icons.emoji_events)),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primary, size: 18),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18, fontFamily: 'JetBrainsMono'),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(color: Colors.white38, fontSize: 9, fontWeight: FontWeight.black, letterSpacing: 1),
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
        _ActionTileUHD(icon: Icons.track_changes, label: 'MISSIONS & OBJECTIVES', onTap: () => context.push('/profile/missions')),
        _ActionTileUHD(icon: Icons.history, label: 'PREDICTION HISTORY', onTap: () {}),
        _ActionTileUHD(icon: Icons.face_outlined, label: 'AVATAR SHOP', onTap: () => context.push('/profile/avatar-shop'), isPremium: true),
        _ActionTileUHD(icon: Icons.inventory_2_outlined, label: 'MY INVENTORY', onTap: () => context.push('/profile/inventory')),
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
    final c = color ?? Colors.white;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: isPremium ? AppColors.primary : c.withOpacity(0.6), size: 20),
        title: Text(
          label,
          style: TextStyle(color: c.withOpacity(0.9), fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.white10, size: 18),
      ),
    );
  }
}
