import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';

import 'package:confetti/confetti.dart';
import 'package:flutter/services.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/tipsters/presentation/widgets/follow_button.dart';
import 'package:rivala/features/auth/data/auth_repository.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/features/profile/presentation/widgets/referral_card.dart';
import 'package:rivala/features/profile/data/profile_local_repository.dart';
import 'package:rivala/features/predict/data/prediction_repository.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';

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

  void _checkPromotion(dynamic profile) {
    if (profile == null || widget.userId != null) return; // Only for own profile

    final currentDivision = profile.division as String? ?? 'rookie';
    if (_lastDivision != null && _lastDivision != currentDivision) {
      // Check if it's a "level up" (simple check for now, ranking list would be better)
      _confettiController.play();
      HapticFeedback.heavyImpact();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showPromotionModal(currentDivision);
      });
    }
    _lastDivision = currentDivision;
  }

  void _showPromotionModal(String division) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🏆', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              'PROMOTION !',
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: 2),
            ),
            const SizedBox(height: 8),
            Text(
              'Tu es maintenant dans la division',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.foreground, fontSize: 16),
            ),
            const SizedBox(height: 12),
            _DivisionChip(division: division),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('CONTINUER →', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveUserId = widget.userId ?? ref.watch(currentUserProvider)?.id;

    if (effectiveUserId == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: Text('profile.not_connected'.tr(), style: const TextStyle(color: AppColors.foreground))),
      );
    }

    final asyncProfile = ref.watch(futureProviderForUserId(effectiveUserId));
    final currentUserId = ref.watch(currentUserProvider)?.id;
    final isOwnProfile = effectiveUserId == currentUserId;

    // Listen for changes to trigger promotion
    if (isOwnProfile) {
      asyncProfile.whenData(_checkPromotion);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          asyncProfile.when(
            data: (profile) {
              return CustomScrollView(
                slivers: [
                  _SliverAppBar(profile: profile, isOwnProfile: isOwnProfile),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          ReferralCard(
                            referralCode: profile?.referralCode as String?,
                            isOwnProfile: isOwnProfile,
                          ),
                          const SizedBox(height: 16),
                          _StatsGrid(profile: profile),
                          const SizedBox(height: 24),
                          if (isOwnProfile) _ActionList(),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
            error: (err, _) => Center(child: Text('common.error'.tr(namedArgs: {'error': err.toString()}), style: const TextStyle(color: AppColors.foreground))),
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

// Simple family provider to fetch tipster profile
final futureProviderForUserId = FutureProvider.family<dynamic, String>((ref, userId) {
  return ref.watch(tipsterRepositoryProvider).getTipsterProfile(userId);
});

class _SliverAppBar extends StatelessWidget {
  const _SliverAppBar({required this.profile, required this.isOwnProfile});
  final dynamic profile;
  final bool isOwnProfile;

  @override
  Widget build(BuildContext context) {
    final displayName = (profile?.displayName as String?) ?? 'Utilisateur';

    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: AppColors.surface,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                _Avatar(profile: profile),
                const SizedBox(height: 12),
                Text(
                  displayName,
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                Text(
                  (profile?.roleLabel as String?) ?? 'profile.member'.tr(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    context.push('/profile/divisions', extra: (profile?.division ?? 'rookie') as String);
                  },
                  child: _DivisionChip(division: profile?.division as String?),
                ),
                if (profile is TipsterProfile && !isOwnProfile)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: FollowButton(tipster: profile as TipsterProfile),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        if (isOwnProfile)
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppColors.foreground),
            onPressed: () {
              context.push('/profile/settings');
            },
          ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.profile});
  final dynamic profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 2),
        image: profile?.avatarUrl != null
            ? DecorationImage(
                image: NetworkImage(profile!.avatarUrl as String),
                fit: BoxFit.cover,
              )
            : null,
        color: AppColors.surface3,
      ),
      alignment: Alignment.center,
      child: profile?.avatarUrl == null
          ? Text(
              ((profile?.displayName as String?) ?? '?')[0].toUpperCase(),
              style: const TextStyle(color: AppColors.foreground, fontSize: 32, fontWeight: FontWeight.bold),
            )
          : null,
    );
  }

  Color _divisionColor(String? division) {
    switch (division) {
      case 'rookie': return AppColors.divRookie;
      case 'starter': return AppColors.divStarter;
      case 'captain': return AppColors.divCaptain;
      case 'ultra': return AppColors.divUltra;
      case 'elite': return AppColors.divElite;
      case 'legend': return AppColors.divLegend;
      case 'icon': return AppColors.primary;
      default: return AppColors.divRookie;
    }
  }
}

class _DivisionChip extends StatelessWidget {
  const _DivisionChip({this.division});
  final String? division;

  @override
  Widget build(BuildContext context) {
    final color = _color();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.workspace_premium, color: color, size: 14),
          const SizedBox(width: 4),
          Text(
            (division ?? 'rookie').toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Color _color() {
    switch (division) {
      case 'rookie': return AppColors.divRookie;
      case 'starter': return AppColors.divStarter;
      case 'captain': return AppColors.divCaptain;
      case 'ultra': return AppColors.divUltra;
      case 'elite': return AppColors.divElite;
      case 'legend': return AppColors.divLegend;
      case 'icon': return AppColors.primary;
      default: return AppColors.divRookie;
    }
  }
}

class _StatsGrid extends ConsumerWidget {
  const _StatsGrid({required this.profile});
  final dynamic profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(watchCoinBalanceProvider);
    final balance = balanceAsync.valueOrNull ?? profile?.coins ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatCard(
            label: 'profile.stat_coins'.tr(),
            value: balance.toString(),
            icon: Icons.monetization_on_outlined,
            color: Colors.amber,
          ),
          _StatCard(
            label: 'profile.stat_xp'.tr(),
            value: (profile?.xp ?? 0).toString(),
            icon: Icons.bolt,
            color: Colors.blue,
          ),
          _StatCard(
            label: 'profile.stat_win_rate'.tr(),
            value: profile is TipsterProfile ? (profile as TipsterProfile).winRateDisplay : '—',
            icon: Icons.trending_up,
            color: AppColors.profit,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(color: AppColors.foreground, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        Text(
          label,
          style: const TextStyle(color: AppColors.mutedForeground, fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _ActionList extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _ActionTile(
          icon: Icons.track_changes,
          label: 'profile.action_missions'.tr(),
          onTap: () {
            context.push('/profile/missions');
          },
        ),
        _ActionTile(
          icon: Icons.history, 
          label: 'profile.action_history'.tr(), 
          onTap: () {
            // context.push('/profile/history');
          }
        ),
        _ActionTile(
          icon: Icons.emoji_events_outlined,
          label: 'profile.action_badges'.tr(),
          onTap: () {
            context.push('/profile/badges');
          },
        ),
        _ActionTile(
          icon: Icons.people_outline, 
          label: 'profile.action_follows'.tr(), 
          onTap: () {}
        ),
        _ActionTile(
          icon: Icons.storefront,
          label: 'profile.action_store'.tr(),
          onTap: () {
            context.push('/profile/store');
          },
        ),
        _ActionTile(
          icon: Icons.inventory_2_outlined,
          label: 'profile.action_inventory'.tr(),
          onTap: () {
            context.push('/profile/inventory');
          },
        ),
        _ActionTile(
          icon: Icons.help_outline, 
          label: 'profile.action_help'.tr(), 
          onTap: () {}
        ),
        const SizedBox(height: 16),
        _ActionTile(
          icon: Icons.logout,
          label: 'profile.action_logout'.tr(),
          color: AppColors.loss,
          onTap: () async {
            await ref.read(authRepositoryProvider).signOut();
          },
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.label, required this.onTap, this.color});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.foreground;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: c.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: c, size: 20),
      ),
      title: Text(
        label,
        style: TextStyle(color: c, fontSize: 15, fontWeight: FontWeight.w500),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppColors.surface3),
      onTap: onTap,
    );
  }
}
