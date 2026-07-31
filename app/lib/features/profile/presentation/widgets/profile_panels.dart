import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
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
import 'package:rivala/core/models/tipster_profile.dart';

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
  final TipsterProfile? profile;
  final bool isOwnProfile;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      // v18.0.5 — collapsed from 320 to 240. The previous header had a
      // 3D-tilt holographic card that wanted breathing room; the new
      // minimalist EliteMemberCardWidget is denser so the dead space
      // wasn't earning its scroll cost.
      // S120 — 240 → 288. La bannière de stade fait 170 px ; avec la carte
      // d'identité collée à 12 px du haut, il n'en restait que 12 de visibles
      // et le stade ne se lisait pas. Le proto laisse 56 px de tribune avant
      // l'avatar. On descend la carte à 44 et on paie la hauteur — sinon
      // autant ne pas poser la bannière.
      expandedHeight: 288,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: <Widget>[
            // LA BANNIÈRE DE STADE — relevée sur le prototype.
            //
            // S120 — le profil du proto ouvre sur `stadium_cyan.svg`, 170 px
            // de haut, `object-fit:cover`, opacité .5, puis un voile
            // `linear-gradient(180deg, rgba(5,14,18,.15), #050E12 92%)`.
            // C'est ce qui donne à cet écran son air de tribune. Le nôtre
            // ouvrait sur du vide : l'identité du joueur flottait sur le
            // fond général, sans lieu.
            //
            // Les quatre ambiances étaient déjà dans `assets/stadiums/` et
            // servaient l'accueil — celle-ci n'avait simplement jamais été
            // posée ici.
            //
            // `bottomCenter` et non le centre : leçon S119 payée sur la
            // carte hero. L'artwork fait 780×440 ; dans une boîte plus large
            // que 1.77 le recadrage vertical amène les deux mâts de
            // projecteurs (`M60 118 L92 168`, trait #5A6B78) pile sur le bord
            // haut — les « diagonales blanches » que le founder avait vues.
            // Ancrer en bas garde la courbe des tribunes et jette la barre
            // des mâts.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 170,
              child: IgnorePointer(
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    Opacity(
                      opacity: 0.5,
                      child: SvgPicture.asset(
                        'assets/stadiums/stadium_cyan.svg',
                        fit: BoxFit.cover,
                        alignment: Alignment.bottomCenter,
                        excludeFromSemantics: true,
                        placeholderBuilder: (_) =>
                            const ColoredBox(color: AppColors.background),
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: <double>[0, 0.92],
                          colors: <Color>[
                            Color(0x26050E12), // .15
                            AppColors.background,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 44, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EliteMemberCardWidget.fromProfile(profile),
              const SizedBox(height: 12),
              // S120 — c'était `profile?.id`, un champ que `TipsterProfile`
              // n'a pas : l'identifiant s'appelle `userId`. Le rail de
              // badges du profil ne s'affichait donc jamais — il levait un
              // NoSuchMethodError qui emportait tout l'en-tête.
              if (profile != null)
                BadgeRail(
                  userId: profile!.userId,
                  size: 22,
                  alignment: MainAxisAlignment.center,
                ),
                ],
              ),
            ),
          ],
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

  final TipsterProfile? profile;

  /// Les paliers de promotion, RECOPIÉS DU SERVEUR.
  ///
  /// L'autorité est `recompute_division()` (migration
  /// `0032_critical_fixes.sql:204-218`), et elle exige DEUX conditions :
  /// un nombre de victoires ET un taux de réussite minimum. Ce panneau
  /// n'affichait que la première — un joueur à 45 victoires et 30 % de
  /// réussite lisait « objectif atteint » et n'était jamais promu.
  ///
  /// Le seuil ICON est ici à 300 comme sur le serveur (il était à 500 côté
  /// client : un joueur à 350 victoires aurait vu son écran lui réclamer
  /// 150 victoires de plus alors qu'il était déjà ICON).
  ///
  /// Si le serveur change, cette table change. Ce n'est pas une source, c'est
  /// un miroir — et un miroir qui ment est pire que pas de miroir.
  static const List<_DivisionMilestone> _milestones = [
    _DivisionMilestone(
        id: 'rookie', label: 'STARTER', winsRequired: 5, winRateRequired: 30),
    _DivisionMilestone(
        id: 'starter', label: 'CAPTAIN', winsRequired: 15, winRateRequired: 40),
    _DivisionMilestone(
        id: 'captain', label: 'ULTRA', winsRequired: 35, winRateRequired: 45),
    _DivisionMilestone(
        id: 'ultra', label: 'ELITE', winsRequired: 75, winRateRequired: 50),
    _DivisionMilestone(
        id: 'elite', label: 'LEGEND', winsRequired: 150, winRateRequired: 55),
    _DivisionMilestone(
        id: 'legend', label: 'ICON', winsRequired: 300, winRateRequired: 60),
  ];

  @override
  Widget build(BuildContext context) {
    final division = (profile?.division ?? 'rookie').toLowerCase();
    final wins = profile?.picksWon ?? 0;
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
    final nextDivisionKey = nextMilestone.label.toLowerCase();
    // S120 — l'XP ne détermine PAS la division. Le serveur promeut sur
    // victoires + taux de réussite (`recompute_division`, migration 0032) ;
    // `AppConstants.divisionThresholds` est une table d'XP que personne
    // d'autre ne lit. Ce panneau affichait donc « 0 XP jusqu'à ULTRA » juste
    // sous « 9 victoires jusqu'à ULTRA » : deux critères contradictoires
    // pour une seule promotion, dont un que le serveur ignore.
    final winRate = profile?.winRateLifetime;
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
          // S120 — « 0 VICTOIRES JUSQU'À ULTRA » : l'arithmétique était juste,
          // la phrase ne voulait rien dire. Et ce n'est pas un cas théorique —
          // un joueur franchit le seuil au moment où son prono est réglé, mais
          // la promotion est appliquée côté serveur : entre les deux, il lit
          // qu'il lui reste zéro victoire pour une division qu'il a déjà.
          // On dit alors ce qui est vrai : c'est acquis, ça arrive.
          Text(
            // Acquis seulement si les DEUX conditions tiennent. Si le taux
            // n'est pas connu, on ne prétend pas qu'il est atteint : on
            // retombe sur la ligne des victoires, qui elle est certaine.
            (winsToNext == 0 &&
                    winRate != null &&
                    winRate >= nextMilestone.winRateRequired)
                ? 'profile.division_panel.promotion_earned'.tr(
                    namedArgs: {
                      'label': 'profile.division_names.$nextDivisionKey'.tr(),
                    },
                  )
                : 'profile.division_panel.wins_to'.tr(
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
          // La seconde condition. Absente du modèle → on ne dit rien plutôt
          // que d'annoncer un taux qu'on n'a pas mesuré (LAW-28).
          if (winRate != null) ...[
            const SizedBox(height: 8),
            Text(
              'profile.division_panel.win_rate_needed'.tr(
                namedArgs: {
                  'current': winRate.toStringAsFixed(0),
                  'target': '${nextMilestone.winRateRequired}',
                },
              ),
              style: BrandTypography.mono(
                color: winRate >= nextMilestone.winRateRequired
                    ? AppColors.profit
                    : AppColors.mutedForeground,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ProfileRecentFormPanel extends StatelessWidget {
  const ProfileRecentFormPanel({super.key, required this.profile});

  final TipsterProfile? profile;

  @override
  Widget build(BuildContext context) {
    final rawForm = profile?.recentForm?.trim() ?? '';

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
    required this.winRateRequired,
  });

  final String id;
  final String label;
  final int winsRequired;

  /// Taux de réussite minimum, en pourcentage (0-100), tel que le serveur
  /// l'exige en plus du nombre de victoires.
  final int winRateRequired;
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
      RivalaSnackbar.warning(context, 'profile.referral.unavailable'.tr());
      return;
    }
    // Deuxième texte de PARTAGE trouvé en français en dur (après celui des
    // badges, S120). C'est la copie la plus coûteuse à laisser passer : elle
    // sort de l'app et atterrit chez des gens qui ne l'ont pas installée.
    // La livrer en français à un anglophone, c'est rater exactement
    // l'acquisition qu'elle vise.
    await RivalaShareAction.share(
      context,
      ref,
      subject: 'profile.referral.share_subject'.tr(),
      text: 'profile.referral.share_text'.tr(namedArgs: {'code': code}),
      errorFallback: 'profile.referral.share_failed'.tr(),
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
