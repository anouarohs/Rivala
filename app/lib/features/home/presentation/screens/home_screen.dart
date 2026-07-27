import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/chat/data/chat_repository.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/features/home/presentation/widgets/activity_feed.dart';
import 'package:rivala/features/home/presentation/widgets/featured_picks_rail.dart';
import 'package:rivala/features/home/presentation/widgets/active_predictions_rail.dart';
import 'package:rivala/features/home/presentation/widgets/active_rooms_row.dart';
import 'package:rivala/features/home/presentation/widgets/country_war_section.dart';
import 'package:rivala/features/home/presentation/widgets/derby_of_the_day_card.dart';
import 'package:rivala/features/home/presentation/widgets/home_app_bar.dart';
import 'package:rivala/features/home/presentation/widgets/home_error_state.dart';
import 'package:rivala/features/home/presentation/widgets/home_hero_section.dart';
import 'package:rivala/features/home/presentation/widgets/mini_game_banner.dart';
import 'package:rivala/features/home/presentation/widgets/top_tipster_bar.dart';
import 'package:rivala/features/home/presentation/widgets/underdog_banner.dart';
import 'package:rivala/features/home/presentation/widgets/match_card.dart';
import 'package:rivala/features/home/presentation/widgets/quick_access_row.dart';
import 'package:rivala/features/home/presentation/widgets/section_header.dart';
import 'package:rivala/features/stands/data/stand_repository.dart';
import 'package:rivala/features/stands/presentation/widgets/stand_widgets.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/features/tipsters/presentation/widgets/totw_banner.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/features/home/presentation/widgets/my_club_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/arena_streak_banner.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';
import 'package:rivala/shared/widgets/native_ad_card.dart';
import 'package:rivala/shared/widgets/notification_permission_banner.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

// countryWarProvider / countryWarTopUsersProvider and the related fetch
// helpers (_fetchCountryWarEntries, _fetchLegacyCountryWarEntries,
// _fetchCountryWarTopUsers, _leaderboardEntryFromCountryRow) were
// extracted to features/home/presentation/widgets/country_war_section.dart
// in v18.0.11 — they are exported alongside the CountryWarSection widget
// because nothing else in the app consumes them directly.

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveAsync = ref.watch(liveMatchesProvider);
    final upcomingAsync = ref.watch(upcomingMatchesProvider);
    final homepageStands = ref.watch(activeStandsProvider('homepage_hero'));
    final homepageStand = switch (homepageStands.valueOrNull) {
      final stands? when stands.isNotEmpty => stands.first,
      _ => null,
    };

    return ArenaScaffold(
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface2,
        onRefresh: () async {
          ref
            ..invalidate(liveMatchesProvider)
            ..invalidate(upcomingMatchesProvider)
            ..invalidate(countryWarProvider)
            ..invalidate(top7dTipstersProvider)
            ..invalidate(permanentRoomsProvider)
            ..invalidate(activeStandsProvider('homepage_hero'))
            ..invalidate(currentTotwWeekProvider);
        },
        // S119.4 — un seul flou pour tout le contenu qui défile.
        //
        // L'accueil empile 10-15 surfaces de verre (cartes, bulles, boutons
        // de prono). Sans groupe, c'est 10-15 captures du fond ET 10-15
        // passes de flou — le poste le plus cher de l'écran sur un Android
        // milieu de gamme, qui est le cœur de cible.
        //
        // `BackdropGroup` mutualise la capture, et comme les recettes ont
        // été ramenées à deux identités de filtre en S119.2, le moteur
        // mutualise aussi le FLOU (`all_filters_equal`). L'un sans l'autre
        // n'aurait rien donné.
        //
        // La nav n'est PAS dans ce groupe, volontairement : elle flotte
        // AU-DESSUS du contenu, et la doc interdit à deux backdrops qui se
        // recouvrent de partager une clé — la zone commune ne serait
        // filtrée qu'une fois et la pilule paraîtrait vide.
        child: BackdropGroup(
          child: CustomScrollView(
          slivers: [
            // ═══ FIRST VIEWPORT (S97 §2) — identity → THE match → my picks →
            // ONE promo. Never more than one promo above the fold. ═══
            const SliverToBoxAdapter(child: RivalaAppBar()),
            // App Review surface: when notification authorization is denied
            // or provisional, show a localized banner so users know
            // prediction-settled and match-start alerts are off. Hidden
            // when authorized or while the status read is in flight.
            SliverToBoxAdapter(
              child: NotificationPermissionBanner(
                onTap: () => context.push('/profile/settings'),
              ),
            ),
            // THE match hero — single hero on the screen (S97 killed the
            // duplicate FeaturedMatchHeroCard, which selected the same match).
            // S119 — la rangée « accès rapide » du prototype (SPECS §10) :
            // 5 bulles de verre à 1 tap, juste sous le header. C'était la
            // section n°1 du proto et elle manquait entièrement.
            const SliverToBoxAdapter(child: QuickAccessRow()),
            const SliverToBoxAdapter(child: HomeHero()),
            // My skin in the game, immediately under the hero.
            const SliverToBoxAdapter(child: ActivePredictionsRail()),
            // The ONE above-the-fold promo: Derby of the Day (flagship daily
            // skill anchor). Hides itself when no match qualifies.
            const SliverToBoxAdapter(child: DerbyOfTheDayCard()),
            const SliverPadding(padding: EdgeInsets.only(top: 12)),
            liveAsync.when(
              loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
              error: (_, __) =>
                  const SliverToBoxAdapter(child: SizedBox.shrink()),
              data: (liveMatches) {
                if (liveMatches.isEmpty) {
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                }
                return SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        'home.live_section'.tr(),
                        // S119 — le motif du proto : chaque section porte un
                        // « TOUT VOIR → » vers sa liste complète.
                        onSeeAll: () => context.push('/explore'),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.loss.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${liveMatches.length}',
                            style: BrandTypography.mono(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.loss,
                            ),
                          ),
                        ),
                      ),
                      ...liveMatches.map(
                        (match) => MatchCard(
                          match: match,
                          onTap: () => _openDetail(context, match.id),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            upcomingAsync.when(
              loading: () => const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: ShimmerCard(height: 110),
                ),
              ),
              error: (error, stack) => SliverToBoxAdapter(
                child: HomeErrorState(
                  error: error,
                  onRetry: () {
                    ref.invalidate(upcomingMatchesProvider);
                  },
                ),
              ),
              data: (matches) {
                if (matches.isEmpty) {
                  return SliverToBoxAdapter(
                    child: EmptyStateWidget(
                      icon: Icons.sports_soccer_rounded,
                      title: 'home.empty_matches_title'.tr(),
                      subtitle: 'home.empty_matches_subtitle'.tr(),
                    ),
                  );
                }

                final groupedMatches = _groupByDate(context, matches);
                return _buildUpcomingSliver(
                  context,
                  ref,
                  groupedMatches,
                  sponsorStand: homepageStand,
                );
              },
            ),
            // ═══ Below the fold — coherent zones (S97 §2) ═══
            // Pick nudge, right after browsing the match list.
            const SliverToBoxAdapter(child: UnderdogBanner()),
            // Tipster zone: weekly event + leaders + their picks.
            const SliverToBoxAdapter(child: TotwBanner()),
            const SliverToBoxAdapter(child: TopTipsterBar()),
            const SliverToBoxAdapter(child: FeaturedPicksRail()),
            // Social zone: rooms + country war + live activity.
            const SliverToBoxAdapter(child: ActiveRoomsRow()),
            const SliverToBoxAdapter(child: CountryWarSection()),
            const SliverToBoxAdapter(child: ActivityFeed()),
            // My club & rewards zone: identity card, streak, farming games.
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: MyClubCard(),
              ),
            ),
            SliverToBoxAdapter(
              child: ArenaStreakBanner(
                onTap: () => context.push('/missions'),
              ),
            ),
            const SliverToBoxAdapter(child: MiniGameBanner()),
            // Sponsor stand closes the scroll.
            const SliverToBoxAdapter(child: StandHeroBanner()),
            const SliverPadding(padding: EdgeInsets.only(bottom: 150)),
          ],
          ),
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, String matchId) {
    context.push('/match/$matchId');
  }

  Map<String, List<RivalaMatch>> _groupByDate(
    BuildContext context,
    List<RivalaMatch> matches,
  ) {
    final now = DateTime.now();
    final grouped = <String, List<RivalaMatch>>{};

    for (final match in matches) {
      final kickoff = match.kickoffAt.toLocal();
      final diff =
          kickoff.difference(DateTime(now.year, now.month, now.day)).inDays;

      final label = switch (diff) {
        0 => 'home.today'.tr().toUpperCase(),
        1 => 'home.tomorrow'.tr().toUpperCase(),
        _ => DateFormat(
            'E d MMM',
            EasyLocalization.of(context)!.locale.languageCode,
          ).format(kickoff).toUpperCase(),
      };

      grouped.putIfAbsent(label, () => <RivalaMatch>[]).add(match);
    }

    return grouped;
  }

  SliverList _buildUpcomingSliver(
    BuildContext context,
    WidgetRef ref,
    Map<String, List<RivalaMatch>> groupedMatches, {
    Stand? sponsorStand,
  }) {
    final dateKeys = groupedMatches.keys.toList();
    final sectionOffsets = <String, int>{};
    var totalMatchesSeen = 0;

    for (final key in dateKeys) {
      sectionOffsets[key] = totalMatchesSeen;
      totalMatchesSeen += groupedMatches[key]!.length;
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final dateKey = dateKeys[index];
          final dayMatches = groupedMatches[dateKey]!;
          final sectionStart = sectionOffsets[dateKey] ?? 0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(dateKey),
              ...dayMatches.asMap().entries.map((entry) {
                final globalMatchIndex = sectionStart + entry.key;
                final shouldInsertAd = sponsorStand != null &&
                    globalMatchIndex > 0 &&
                    globalMatchIndex % 6 == 0;

                return Column(
                  children: [
                    if (shouldInsertAd)
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
                        child: NativeAdCard(
                          adId: sponsorStand.id,
                          title: sponsorStand.title.isNotEmpty
                              ? sponsorStand.title
                              : sponsorStand.tipsterName,
                          description: sponsorStand.headline.isNotEmpty
                              ? sponsorStand.headline
                              : 'Official partner spotlight',
                          ctaLabel: sponsorStand.ctaText.isNotEmpty
                              ? sponsorStand.ctaText
                              : 'View',
                          fallbackLabel: sponsorStand.tipsterName,
                          avatarUrl: sponsorStand.tipsterAvatar,
                          onImpression: () {
                            ref.read(standsRepositoryProvider).trackImpression(
                                  sponsorStand.id,
                                  source: 'home_native_feed',
                                );
                          },
                          onTap: () => showStandLinksSheet(
                            context,
                            ref,
                            sponsorStand,
                          ),
                        ),
                      ),
                    MatchCard(
                      match: entry.value,
                      onTap: () => _openDetail(context, entry.value.id),
                    ),
                  ],
                );
              }),
            ],
          );
        },
        childCount: dateKeys.length,
      ),
    );
  }
}

// _RivalaAppBar / _NotificationBellButton / _LiveBadge / _CoinBalanceChip
// extracted to features/home/presentation/widgets/home_app_bar.dart in v18.0.9
// (pure cut, zero behavioural change). Public classes now: RivalaAppBar,
// NotificationBellButton, LiveBadge, CoinBalanceChip.

// _HomeHero / _HeroFallback extracted to
// features/home/presentation/widgets/home_hero_section.dart in v18.0.10.
// Public classes now: HomeHero, HeroFallback.

// _TopTipsterBar extracted to
// features/home/presentation/widgets/top_tipster_bar.dart in v18.0.10.
// Public class now: TopTipsterBar.

// _ActiveRoomsRow / _ActiveRoomCard extracted to
// features/home/presentation/widgets/active_rooms_row.dart in v18.0.10.
// Public classes now: ActiveRoomsRow, ActiveRoomCard.

// _CountryWarSection / _CountryWarItem / _CountryWarDrilldown /
// _CountryUserRow + the _countryNameForCode helper extracted to
// features/home/presentation/widgets/country_war_section.dart in v18.0.11
// (together with their countryWar/countryWarTopUsers providers above).
// Public class exported: CountryWarSection.

// _ErrorState extracted to
// features/home/presentation/widgets/home_error_state.dart in v18.0.11.
// Public class now: HomeErrorState.

// _MiniGameBanner / _MiniGameTile extracted to
// features/home/presentation/widgets/mini_game_banner.dart in v18.0.10.
// Public classes now: MiniGameBanner, MiniGameTile.
