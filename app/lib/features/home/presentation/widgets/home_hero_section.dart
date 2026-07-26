import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/features/home/presentation/widgets/hero_match_card_v18.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

/// Hero section of the Home tab. Picks the first live match if any,
/// otherwise the next upcoming match. Renders [HeroMatchCardV18] when
/// data is present, [HeroFallback] otherwise.
///
/// Extracted from home_screen.dart in v18.0.10 (pure cut — no behavioural
/// change). Companion: [HeroFallback].
class HomeHero extends ConsumerWidget {
  const HomeHero({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveAsync = ref.watch(liveMatchesProvider);
    final upcomingAsync = ref.watch(upcomingMatchesProvider);

    RivalaMatch? pickHero(List<RivalaMatch> live) {
      if (live.isNotEmpty) return live.first;
      final upcoming = upcomingAsync.valueOrNull;
      if (upcoming != null && upcoming.isNotEmpty) return upcoming.first;
      return null;
    }

    return liveAsync.when(
      loading: () => const Padding(
        padding: EdgeInsetsDirectional.fromSTEB(16, 10, 16, 8),
        child: ShimmerCard(
          height: 340,
          margin: EdgeInsets.zero,
          borderRadius: 20,
        ),
      ),
      error: (_, __) {
        final fallback = upcomingAsync.valueOrNull?.firstOrNull;
        if (fallback == null) {
          return const Padding(
            padding: EdgeInsetsDirectional.fromSTEB(16, 10, 16, 8),
            child: HeroFallback(match: null),
          );
        }
        return HeroMatchCardV18(
          match: fallback,
          onTap: () => context.push('/match/${fallback.id}'),
          onPredict: () => context.push('/match/${fallback.id}/predict'),
        );
      },
      data: (liveMatches) {
        final hero = pickHero(liveMatches);
        if (hero == null) {
          return const Padding(
            padding: EdgeInsetsDirectional.fromSTEB(16, 10, 16, 8),
            child: HeroFallback(match: null),
          );
        }
        return HeroMatchCardV18(
          match: hero,
          onTap: () => context.push('/match/${hero.id}'),
          onPredict: () => context.push('/match/${hero.id}/predict'),
        );
      },
    );
  }
}

/// Lightweight fallback hero rendered when no live/upcoming match is
/// available, or when the hero stream errors. Two states:
///   - `match == null` → editorial "Welcome to the arena" copy block
///   - `match != null` → minimal match summary (league chip + teams + score
///     + Predict CTA) styled as an [ArenaCard].
class HeroFallback extends StatelessWidget {
  const HeroFallback({super.key, required this.match});

  final RivalaMatch? match;

  @override
  Widget build(BuildContext context) {
    if (match == null) {
      return ArenaCard(
        padding: const EdgeInsets.all(24),
        borderRadius: 24,
        borderColor: AppColors.primary.withValues(alpha: 0.16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'home.hero_title'.tr().toUpperCase(),
              style: BrandTypography.display(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppColors.foreground,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'home.hero_subtitle'.tr(),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      );
    }

    final heroMatch = match!;
    final isLive = heroMatch.isLive;
    final scoreLabel = isLive
        ? '${heroMatch.homeScore ?? 0} - ${heroMatch.awayScore ?? 0}'
        : DateFormat('HH:mm').format(heroMatch.kickoffAt.toLocal());
    final subLabel = isLive
        ? "${heroMatch.minute ?? 0}'"
        : context.getLocalizedLeagueName(heroMatch).toUpperCase();

    return ArenaCard(
      padding: const EdgeInsets.all(24),
      borderRadius: 24,
      borderColor: isLive
          ? AppColors.primary.withValues(alpha: 0.24)
          : Colors.white.withValues(alpha: 0.08),
      glowColor: isLive ? AppColors.primary.withValues(alpha: 0.08) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: isLive
                      ? AppColors.loss.withValues(alpha: 0.16)
                      : AppColors.surface3,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isLive
                        ? AppColors.loss.withValues(alpha: 0.28)
                        : AppColors.border,
                  ),
                ),
                child: Text(
                  isLive
                      ? 'home.live_section'.tr()
                      : 'home.upcoming_section'.tr(),
                  style: BrandTypography.mono(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: isLive ? AppColors.loss : AppColors.mutedForeground,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                context.getLocalizedLeagueName(heroMatch).toUpperCase(),
                style: BrandTypography.mono(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedForeground,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            context.getLocalizedHomeTeamName(heroMatch),
            style: BrandTypography.display(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.foreground,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.getLocalizedAwayTeamName(heroMatch),
            style: BrandTypography.display(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.secondaryForeground,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                scoreLabel,
                style: BrandTypography.mono(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: AppColors.foreground,
                ).copyWith(height: 1),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  subLabel,
                  style: BrandTypography.mono(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color:
                        isLive ? AppColors.primary : AppColors.mutedForeground,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              onPressed: () => context.push('/match/${heroMatch.id}'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'predict.cta'.tr(),
                style: BrandTypography.display(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.97, 0.97));
  }
}
