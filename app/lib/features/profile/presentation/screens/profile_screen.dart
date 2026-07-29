
import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/config/local_view.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/data/avatar_repository.dart';
import 'package:rivala/features/profile/presentation/widgets/profile_panels.dart';
import 'package:rivala/features/profile/presentation/widgets/referral_card.dart';
import 'package:rivala/shared/dopamine/streak_multiplier_badge.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';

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
    // S116 — same escape hatch as badges_screen: in LOCAL_VIEW there is no
    // session, and this guard used to short-circuit BEFORE the provider ran,
    // so the whole Profile tab rendered "not connected" and no amount of
    // demo data downstream could ever show. A synthetic id lets the provider
    // run and serve its demo payload.
    final effectiveUserId = widget.userId ??
        ref.watch(currentUserProvider)?.id ??
        (kLocalView ? 'demo' : null);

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
                  ProfileUHDHeader(profile: profile, isOwnProfile: isOwnProfile),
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
                        ProfileDivisionProgressPanel(profile: profile),
                        const SizedBox(height: 16),
                        ProfileRecentFormPanel(profile: profile),
                        const SizedBox(height: 20),
                        // S120 — BUG DE PRODUCTION.
                        //
                        // Cette ligne lisait `profile?.referralCode`, or
                        // `profile` est un `TipsterProfile` et cette classe
                        // n'a pas ce getter : le code de parrainage vit sur
                        // la ligne `profiles` (migration 0086), pas sur le
                        // profil de tipster. `profileProvider` étant typé
                        // `dynamic`, le compilateur ne voyait rien —
                        // l'erreur ne sortait qu'à l'exécution, en
                        // NoSuchMethodError, et l'onglet Profil entier
                        // basculait en ErrorWidget.
                        //
                        // Sournois : ça n'atteignait QUE les utilisateurs
                        // ayant une ligne `tipster_profiles`. Pour tous les
                        // autres `profile` vaut null, `?.` court-circuite,
                        // et rien ne casse. Donc invisible en test manuel
                        // sur un compte neuf, systématique pour un tipster.
                        //
                        // `profile_panels.dart:421` lisait déjà la bonne
                        // source ; c'est elle qu'on prend.
                        ReferralCard(
                          referralCode: ref
                              .watch(currentProfileStreamProvider)
                              .valueOrNull?['referral_code'] as String?,
                          isOwnProfile: isOwnProfile,
                        ),
                        const SizedBox(height: 30),
                        if (isOwnProfile) const ProfileActionList(),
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
              colors: const [AppColors.primary, AppColors.roleVerified, AppColors.goldBrand],
            ),
          ),
        ],
      ),
    );
  }
}


// ─── Profile panels ─────────────────────────────────────────────────────

// 6 widgets (_UHDHeader, _DivisionProgressPanel, _RecentFormPanel,
// _DivisionMilestone helper, _ActionListUHD, _ActionTileUHD) previously
// inlined here extracted to
// features/profile/presentation/widgets/profile_panels.dart in v18.0.22.
// Public classes now: ProfileUHDHeader, ProfileDivisionProgressPanel,
// ProfileRecentFormPanel, ProfileActionList.
