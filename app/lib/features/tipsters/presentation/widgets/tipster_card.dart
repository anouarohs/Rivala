import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';
import 'package:rivala/features/tipsters/presentation/widgets/follow_button.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/tipster_level_badge.dart';
import 'package:rivala/shared/widgets/country_flag.dart';
import 'package:rivala/shared/widgets/verification_badge.dart';

class TipsterCard extends StatelessWidget {
  const TipsterCard({
    required this.tipster,
    super.key,
    this.onTap,
  });

  final TipsterProfile tipster;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isVerified = tipster.isVerified;
    final winRate = tipster.winRateLifetime ?? 0;
    final isElite = isVerified || winRate >= 0.75;

    final borderColor = isElite
        ? AppColors.divElite.withValues(alpha: 0.6)
        : Colors.white.withValues(alpha: 0.07);
    final glowColor =
        isElite ? AppColors.divElite.withValues(alpha: 0.12) : null;

    return GestureDetector(
      onTap: onTap ??
          () => context.push(
                '/explore/tipster/${tipster.userId}',
                extra: tipster,
              ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (glowColor != null)
              BoxShadow(
                color: glowColor,
                blurRadius: 24,
                spreadRadius: -4,
              ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          // S119 — ce verre était fait main : `blur(12)` SANS saturation, sur
          // `surface2 .75`. C'est le hub Explore entier qui sortait terne
          // pendant que la nav et l'accueil passaient au matériau v4.
          // Recette `V4Glass.identity` (carte d'identité tipster) : la
          // saturation est l'ingrédient qui manquait — sans elle tout ce qui
          // passe derrière le verre se délave.
          child: BackdropFilter(
            filter: V4Glass.filter(
              blurPx: V4Glass.identity.blurPx,
              saturate: V4Glass.identity.saturate,
            ),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: V4Glass.identity.fill,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: isElite ? 0.06 : 0.03),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Column(
                children: [
                  _Header(tipster: tipster, isElite: isElite),
                  const SizedBox(height: 16),
                  _Stats(tipster: tipster),
                  const SizedBox(height: 14),
                  _WldRow(record: tipster.recentForm),
                ],
              ),
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(
          begin: 0.04,
          end: 0,
          duration: 350.ms,
          curve: Curves.easeOutCubic,
        );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.tipster,
    required this.isElite,
  });

  final TipsterProfile tipster;
  final bool isElite;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Avatar(
          tipster: tipster,
          isElite: isElite,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tipster.displayName.toUpperCase(),
                      style: BrandTypography.display(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.foreground,
                        letterSpacing: 0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // v18.3.37 S94-P1 — the bespoke gold 'VERIFIED' box was one
                  // of the 3 divergent verified visuals the audit flagged
                  // (and hardcoded EN on all locales). Same shared inline
                  // badge as leaderboard + chat now.
                  if (tipster.isVerified || tipster.isPremium)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 6),
                      child: VerificationBadgeInline(
                        isVerified: tipster.isVerified,
                        isPremium: tipster.isPremium,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  if ((tipster.countryCode ?? '').isNotEmpty) ...[
                    CountryFlag(code: tipster.countryCode!, size: 12),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      tipster.roleLabel.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BrandTypography.mono(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.mutedForeground,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  if (tipster.tipsterXp != null) ...[
                    const SizedBox(width: 6),
                    TipsterLevelBadge(
                      xp: tipster.tipsterXp,
                      serverLevel: tipster.tipsterLevel,
                      compact: true,
                      showProgress: false,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        FollowButton(tipster: tipster),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.tipster});

  final TipsterProfile tipster;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.04)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Stat(
            label: 'stat_card.win_rate'.tr(),
            value: tipster.winRateDisplay,
            color: AppColors.profit,
          ),
          const _Divider(),
          _Stat(
            label: 'stat_card.total_picks'.tr(),
            value: '${tipster.totalPicks}',
            color: AppColors.foreground,
          ),
          const _Divider(),
          _Stat(
            label: 'stat_card.streak'.tr(),
            value: '${tipster.currentStreak}',
            color: AppColors.warning,
          ),
        ],
      ),
    );
  }
}

class _WldRow extends StatelessWidget {
  const _WldRow({required this.record});

  final String? record;

  @override
  Widget build(BuildContext context) {
    final rawRecord = record?.trim() ?? '';
    final normalizedRecord = rawRecord.isEmpty ? '----------' : rawRecord;

    return Row(
      children: [
        Text(
          'stat_card.form'.tr(),
          style: BrandTypography.mono(
            fontSize: 8,
            fontWeight: FontWeight.w900,
            color: AppColors.mutedForeground,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(width: 10),
        ...normalizedRecord.split('').take(10).map((char) {
          final color = switch (char) {
            'W' => AppColors.profit,
            'L' => AppColors.loss,
            '-' => AppColors.mutedForeground,
            _ => AppColors.warning,
          };

          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 3),
            child: Text(
              char,
              style: BrandTypography.mono(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          );
        }),
      ],
    );
  }
}

/// v18.2.11 P1.10 — Premium avatar frame (same visual language as
/// ClubCrestPremium chrome ring). Elite tipsters get a gold gradient
/// ring + halo; non-elite get a subtle silver gradient. Fallback
/// initial uses Anton display for a more premium typography touch.
class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.tipster,
    required this.isElite,
  });

  final TipsterProfile tipster;
  final bool isElite;

  @override
  Widget build(BuildContext context) {
    const size = 52.0;
    const ringWidth = 2.5;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // Chrome ring gradient — gold for elite, silver for default.
        // Matches ClubCrestPremium aesthetic from the asset strategy.
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isElite
              ? const [
                  AppColors.goldMid,
                  AppColors.goldHi,
                  AppColors.goldDeep,
                  AppColors.goldMid,
                ]
              : [
                  Colors.white.withValues(alpha: 0.22),
                  Colors.white.withValues(alpha: 0.10),
                  Colors.white.withValues(alpha: 0.18),
                ],
          stops: isElite ? const [0.0, 0.35, 0.65, 1.0] : null,
        ),
        boxShadow: isElite
            ? [
                BoxShadow(
                  color: AppColors.divElite.withValues(alpha: 0.30),
                  blurRadius: 14,
                  spreadRadius: -2,
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(ringWidth),
        child: ClipOval(
          child: tipster.avatarUrl != null
              ? CachedNetworkImage(
                  imageUrl: tipster.avatarUrl!,
                  fit: BoxFit.cover,
                  memCacheWidth: 156, // 52 * 3 DPR cap
                  memCacheHeight: 156,
                  fadeInDuration: const Duration(milliseconds: 220),
                  errorWidget: (_, __, ___) =>
                      _FallbackAvatar(name: tipster.displayName),
                  placeholder: (_, __) =>
                      Container(color: AppColors.surface3),
                )
              : _FallbackAvatar(name: tipster.displayName),
        ),
      ),
    );
  }
}

class _FallbackAvatar extends StatelessWidget {
  const _FallbackAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    // v18.2.11 P1.10 — Premium fallback with subtle radial gradient
    // (matches the depth language elsewhere) + Anton initial in display
    // weight 900 for a "club emblem" feel.
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.3, -0.3),
          radius: 1.1,
          colors: [
            AppColors.surface2,
            AppColors.surface3.withValues(alpha: 0.85),
          ],
        ),
      ),
      child: Center(
        child: Text(
          name.isEmpty ? 'R' : name[0].toUpperCase(),
          style: BrandTypography.display(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: AppColors.foreground.withValues(alpha: 0.92),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: BrandTypography.mono(
            fontSize: 8,
            fontWeight: FontWeight.w700,
            color: AppColors.mutedForeground,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          // S100 Scoreboard Numerals — win rate / picks / streak KPIs.
          style: BrandTypography.speed(
            fontSize: 16,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: Colors.white.withValues(alpha: 0.06),
    );
  }
}

Widget buildWLDRecord(String record) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: record.split('').map((char) {
      final color = switch (char) {
        'W' => AppColors.profit,
        'L' => AppColors.loss,
        '-' => AppColors.mutedForeground,
        _ => AppColors.warning,
      };

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1.5),
        child: Text(
          char,
          style: BrandTypography.mono(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      );
    }).toList(),
  );
}
