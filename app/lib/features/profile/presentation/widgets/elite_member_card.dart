import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:rivala/shared/widgets/statmuse_stat_card.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';
import 'package:rivala/core/models/tipster_profile.dart';

/// v18.0.5 — Profile hero card.
///
/// Replaces the previous 3D tilt + holographic shimmer card. Linear /
/// Things3 / Stripe-grade minimalism: one glass tile, one avatar, one
/// wordmark, one division ribbon, three KPI tiles. No effects competing
/// for attention.
///
/// Reads consume balance / xp / division off the profile dynamic so the
/// card doubles as the "stats at a glance" surface — no need for a
/// secondary stats grid below.
/// S120 — LA CARTE PREND CE QU'ELLE AFFICHE, pas un objet deviné.
///
/// Elle recevait un `dynamic` et lisait sept getters dessus. Deux appelants
/// lui passaient DEUX TYPES DIFFÉRENTS :
///   · `profile_panels` → `TipsterProfile`
///   · `hall_of_fame_screen:157` → `LeaderboardEntry`
///
/// Les deux partagent six champs sur sept. Le septième, `xp`, n'existe QUE
/// sur `TipsterProfile` : la carte du champion du Hall of Fame levait donc
/// un `NoSuchMethodError` à l'affichage. Personne ne pouvait le voir — c'est
/// exactement ce que `dynamic` demande au compilateur.
///
/// Quatrième bug de cette famille dans le même sprint (après `referralCode`,
/// `id` et `globalRank`). Le remède n'est pas de deviner mieux : c'est que
/// la carte déclare ses besoins et que chaque appelant fasse la traduction.
/// Un champ absent devient alors un `null` explicite, pas une exception.
class EliteMemberCardWidget extends ConsumerWidget {
  const EliteMemberCardWidget({
    required this.displayNameRaw,
    required this.username,
    required this.divisionRaw,
    super.key,
    this.avatarId,
    this.avatarUrl,
    this.xp,
  });

  /// Depuis le profil complet d'un joueur ou d'un tipster.
  factory EliteMemberCardWidget.fromProfile(TipsterProfile? p, {Key? key}) =>
      EliteMemberCardWidget(
        key: key,
        displayNameRaw: p?.displayName,
        username: p?.username ?? '',
        divisionRaw: p?.division,
        avatarId: p?.avatarId,
        avatarUrl: p?.avatarUrl,
        xp: p?.xp,
      );

  /// Depuis une ligne de classement. `xp` reste NUL : `LeaderboardEntry` ne
  /// le porte pas, et inventer un zéro afficherait « 0 XP » à un champion.
  factory EliteMemberCardWidget.fromLeaderboard(
    LeaderboardEntry e, {
    Key? key,
  }) =>
      EliteMemberCardWidget(
        key: key,
        displayNameRaw: e.displayName,
        username: e.username,
        divisionRaw: e.division,
        avatarId: e.avatarId,
        avatarUrl: e.avatarUrl,
      );

  final String? displayNameRaw;
  final String username;
  final String? divisionRaw;
  final String? avatarId;
  final String? avatarUrl;
  final int? xp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final displayName = (displayNameRaw?.isNotEmpty ?? false)
        ? displayNameRaw!
        : 'RIVAL';
    final division = (divisionRaw ?? 'rookie').toLowerCase();
    // S120 — `profile?.globalRank` était un CHAMP FANTÔME : ni
    // `TipsterProfile` ni la table `tipster_profiles` ne l'ont jamais eu.
    // `profileProvider` étant typé `dynamic`, le compilateur ne disait rien
    // et l'accès levait un NoSuchMethodError à l'exécution — la carte
    // d'identité du joueur, en haut du hub Profil, ne rendait pas du tout
    // pour quiconque possède une ligne `tipster_profiles`.
    //
    // Le rang existe bien, mais dans `LeaderboardEntry`, et il dépend d'une
    // PORTÉE (mondial / pays / semaine) que cette carte ne choisit pas.
    // Choisir à sa place afficherait un chiffre dont personne ne saurait
    // dire ce qu'il mesure. On rend donc l'em-dash — l'état honnête — en
    // attendant que la portée soit tranchée côté produit.
    const int? globalRank = null;
    final divisionColor = AppColors.divisionColor(division);

    final balanceAsync = ref.watch(watchCoinBalanceProvider);
    final coins = balanceAsync.valueOrNull ?? 0;

    // S120 — la carte d'identité était un aplat : un dégradé
    // `surface3` à 85 % vers `surface2` à 95 %, donc presque opaque. Deux
    // conséquences.
    //
    // D'abord elle ne portait AUCUN verre, alors que c'est la surface la
    // plus regardée du hub Profil — celle où le joueur lit qui il est.
    //
    // Ensuite, et c'est ce qui se voit : le prototype ouvre le profil sur une
    // bannière de stade et pose l'identité PAR-DESSUS. Reposée derrière une
    // carte à 95 %, la bannière ne traversait pas — on l'ajoutait pour rien.
    // La recette v4 « card » est à 55 % avec flou saturé : le stade lit à
    // travers, exactement comme dans le proto.
    //
    // Le halo teinté par la division reste, mais sort de la carte : il vit
    // derrière le verre, sinon le flou le mangerait.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: divisionColor.withValues(alpha: 0.08),
            blurRadius: 32,
            spreadRadius: -8,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: V4GlassSurface(
        recipe: V4Glass.card.copyWith(radius: 20),
        borderColor: divisionColor.withValues(alpha: 0.18),
        width: double.infinity,
        padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 18),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RivalaAvatar(
                size: 56,
                avatarId: avatarId,
                avatarUrl: avatarUrl,
                seed: displayName,
                division: division,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      displayName.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BrandTypography.display(
                        color: AppColors.foreground,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        height: 1.05,
                      ),
                    ),
                    if (username.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        '@$username',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BrandTypography.mono(
                          color: AppColors.foregroundSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _DivisionRibbon(division: division, color: divisionColor),
            ],
          ),
          const SizedBox(height: 18),
          // v18.2.11 P1.9 — StatMuseStatCard premium row replaces the
          // legacy 3 _MiniStat + _Divider pattern. Data-first hierarchy
          // (CountUp big number + label small caps + container border)
          // makes the profile hero feel like a real sport-data poster.
          Row(
            children: [
              Expanded(
                child: StatMuseStatCard(
                  value: coins.toInt(),
                  label: 'profile.stats.coins'.tr(),
                  accentColor: AppColors.warning,
                  bigSize: 22,
                  compact: true,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: StatMuseStatCard(
                  // `xp` nul (ligne de classement) → 0 → l'em-dash, comme
                  // le rang. On n'invente pas un zéro.
                  value: xp ?? 0,
                  label: 'profile.stats.xp'.tr(),
                  formatter: xp == null ? (v) => '—' : null,
                  accentColor: AppColors.primary,
                  bigSize: 22,
                  compact: true,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: StatMuseStatCard(
                  value: globalRank ?? 0,
                  label: 'profile.stats.rank'.tr(),
                  accentColor: divisionColor,
                  bigSize: 22,
                  // Null rank surfaces as 0 → fallback to em-dash.
                  // Non-null: render with leading "#".
                  formatter: (v) => v == 0 ? '—' : '#$v',
                ),
              ),
            ],
          ),
          ],
        ),
      ),
    );
  }

  // v18.2.11 P1.9 — _compactNumber helper removed: StatMuseStatCard
  // provides its own compact k/M formatting via the compact:true flag.
}

// v18.2.11 P1.9 — _Divider removed: StatMuseStatCard renders its own
// surface2 background + border, vertical dividers no longer needed.

class _DivisionRibbon extends StatelessWidget {
  const _DivisionRibbon({required this.division, required this.color});
  final String division;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.34), width: 1),
      ),
      child: Text(
        'profile.division_names.$division'.tr().toUpperCase(),
        style: BrandTypography.mono(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

// v18.2.11 P1.9 — _MiniStat removed (replaced by 3 StatMuseStatCard
// instances inline above). Rollback path = git revert this commit.
