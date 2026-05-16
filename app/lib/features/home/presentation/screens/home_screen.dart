import 'dart:async';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/chat_room.dart';
import 'package:rivala/core/models/country_war_entry.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/providers/profile_provider.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/number_format.dart';
import 'package:rivala/features/auth/presentation/widgets/rivala_logo.dart';
import 'package:rivala/features/chat/data/chat_repository.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/features/home/presentation/widgets/activity_feed.dart';
import 'package:rivala/features/home/presentation/widgets/featured_picks_rail.dart';
import 'package:rivala/features/home/presentation/widgets/featured_match_hero_card.dart';
import 'package:rivala/features/home/presentation/widgets/active_predictions_rail.dart';
import 'package:rivala/features/home/presentation/widgets/underdog_banner.dart';
import 'package:rivala/features/home/presentation/widgets/match_card.dart';
import 'package:rivala/features/home/presentation/widgets/section_header.dart';
import 'package:rivala/features/stands/data/stand_repository.dart';
import 'package:rivala/features/stands/presentation/widgets/stand_widgets.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/features/tipsters/presentation/widgets/tipster_card.dart';
import 'package:rivala/features/tipsters/presentation/widgets/totw_banner.dart';
import 'package:rivala/shared/dopamine/streak_multiplier_badge.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_map_widget.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/arena_streak_banner.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';
import 'package:rivala/shared/widgets/native_ad_card.dart';
import 'package:rivala/shared/widgets/notification_permission_banner.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final countryWarProvider = StreamProvider<List<CountryWarEntry>>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  final controller = StreamController<List<CountryWarEntry>>.broadcast();

  Future<void> refresh() async {
    try {
      final entries = await _fetchCountryWarEntries(supabase);
      if (!controller.isClosed) controller.add(entries);
    } on Object {
      if (!controller.isClosed) controller.add(const <CountryWarEntry>[]);
    }
  }

  final channel = supabase
      .channel('country_war:global')
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'leaderboard_snapshots',
        callback: (_) => unawaited(refresh()),
      )
      .subscribe();

  unawaited(refresh());

  ref.onDispose(() {
    supabase.removeChannel(channel);
    unawaited(controller.close());
  });

  return controller.stream;
});

Future<List<CountryWarEntry>> _fetchCountryWarEntries(
  SupabaseClient supabase,
) async {
  try {
    final response = await supabase
        .from('mv_country_leaderboard_24h')
        .select()
        .order('rank', ascending: true)
        .limit(5);

    return (response as List<dynamic>)
        .map((row) => CountryWarEntry.fromJson(row as Map<String, dynamic>))
        .toList();
  } on Object {
    return _fetchLegacyCountryWarEntries(supabase);
  }
}

Future<List<CountryWarEntry>> _fetchLegacyCountryWarEntries(
  SupabaseClient supabase,
) async {
  final response = await supabase.from('leaderboard_snapshots').select('''
        points,
        profiles!inner (
          country_code
        )
      ''').eq('scope', 'weekly').limit(200);

  final data = response as List<dynamic>;
  final countryPoints = <String, int>{};
  final activeUsers = <String, int>{};

  for (final entry in data) {
    final row = entry as Map<String, dynamic>;
    final profile = row['profiles'] as Map<String, dynamic>?;
    final country = (profile?['country_code'] as String?)?.toUpperCase();
    if (country == null || country.isEmpty) continue;
    countryPoints[country] =
        (countryPoints[country] ?? 0) + ((row['points'] as num?) ?? 0).toInt();
    activeUsers[country] = (activeUsers[country] ?? 0) + 1;
  }

  final sorted = countryPoints.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return sorted
      .asMap()
      .entries
      .map(
        (entry) => CountryWarEntry(
          rank: entry.key + 1,
          countryCode: entry.value.key,
          points24h: entry.value.value,
          delta24h: 0,
          activeUsers: activeUsers[entry.value.key] ?? 0,
        ),
      )
      .take(5)
      .toList();
}

final countryWarTopUsersProvider =
    FutureProvider.family<List<LeaderboardEntry>, String>((ref, countryCode) {
  final supabase = ref.watch(supabaseClientProvider);
  return _fetchCountryWarTopUsers(supabase, countryCode);
});

Future<List<LeaderboardEntry>> _fetchCountryWarTopUsers(
  SupabaseClient supabase,
  String countryCode,
) async {
  try {
    final response = await supabase.rpc<List<dynamic>>(
      'get_country_war_top_users_v1',
      params: {
        'p_country_code': countryCode,
        'p_limit': 10,
      },
    );
    return response
        .cast<Object>()
        .map(_leaderboardEntryFromCountryRow)
        .toList();
  } on Object {
    final response = await supabase
        .from('leaderboard_snapshots')
        .select('''
          rank,
          points,
          win_rate,
          picks_count,
          user_id,
          profiles!inner (
            username,
            display_name,
            avatar_url,
            country_code,
            role,
            division
          )
        ''')
        .eq('scope', 'weekly')
        .eq('profiles.country_code', countryCode)
        .order('rank', ascending: true)
        .limit(10);

    return (response as List<dynamic>)
        .cast<Object>()
        .map(_leaderboardEntryFromCountryRow)
        .toList();
  }
}

LeaderboardEntry _leaderboardEntryFromCountryRow(Object row) {
  final json = row as Map<String, dynamic>;
  final profile = json['profiles'] as Map<String, dynamic>?;
  final merged = {
    ...json,
    if (profile != null) ...profile,
  };
  return LeaderboardEntry(
    rank: (merged['rank'] as num?)?.toInt() ?? 0,
    userId: merged['user_id'] as String? ?? '',
    username: merged['username'] as String? ?? '',
    displayName: merged['display_name'] as String? ??
        merged['username'] as String? ??
        '',
    avatarUrl: merged['avatar_url'] as String?,
    countryCode: merged['country_code'] as String?,
    division: merged['division'] as String?,
    role: merged['role'] as String?,
    points: ((merged['points'] as num?) ?? 0).toDouble(),
    winRate: ((merged['win_rate'] as num?) ?? 0).toDouble(),
    picksCount: ((merged['picks_count'] as num?) ?? 0).toInt(),
  );
}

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
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: _RivalaAppBar()),
            // App Review surface: when notification authorization is denied
            // or provisional, show a localized banner so users know
            // prediction-settled and match-start alerts are off. Hidden
            // when authorized or while the status read is in flight.
            SliverToBoxAdapter(
              child: NotificationPermissionBanner(
                onTap: () => context.push('/profile/settings'),
              ),
            ),
            const SliverToBoxAdapter(child: _HomeHero()),
            const SliverToBoxAdapter(child: TotwBanner()),
            SliverToBoxAdapter(
              child: ArenaStreakBanner(
                onTap: () => context.push('/missions'),
              ),
            ),
            const SliverToBoxAdapter(child: FeaturedMatchHeroCard()),
            const SliverToBoxAdapter(child: ActivePredictionsRail()),
            const SliverPadding(padding: EdgeInsets.only(top: 12)),
            const SliverToBoxAdapter(child: _CountryWarSection()),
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
                            style: const TextStyle(
                              color: AppColors.loss,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'JetBrainsMono',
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
                child: _ErrorState(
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
            const SliverToBoxAdapter(child: UnderdogBanner()),
            const SliverToBoxAdapter(child: _TopTipsterBar()),
            const SliverToBoxAdapter(child: FeaturedPicksRail()),
            const SliverToBoxAdapter(child: _ActiveRoomsRow()),
            const SliverToBoxAdapter(child: _MiniGameBanner()),
            const SliverToBoxAdapter(child: ActivityFeed()),
            const SliverToBoxAdapter(child: StandHeroBanner()),
            const SliverPadding(padding: EdgeInsets.only(bottom: 150)),
          ],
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
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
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

class _RivalaAppBar extends ConsumerWidget {
  const _RivalaAppBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(coinBalanceProvider);
    final balance = balanceAsync.valueOrNull ?? 0;
    final liveMatchesAsync = ref.watch(watchLiveMatchesProvider);
    final hasLive = liveMatchesAsync.valueOrNull?.isNotEmpty ?? false;
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 20, 12, 10),
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.85),
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
            ),
          ),
          child: Row(
            children: [
              Row(
                children: [
                  const RivalaLogo(size: 22),
                  if (hasLive) ...[
                    const SizedBox(width: 10),
                    const _LiveBadge(),
                  ],
                ],
              ),
              const Spacer(),
              _CoinBalanceChip(balance: balance),
              const SizedBox(width: 6),
              const StreakMultiplierBadge(dense: true),
              const SizedBox(width: 6),
              _NotificationBellButton(
                unreadCount: unreadCount,
                onTap: () => context.push('/notifications'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationBellButton extends StatelessWidget {
  const _NotificationBellButton({
    required this.unreadCount,
    required this.onTap,
  });

  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: const Icon(
            Icons.notifications_outlined,
            color: AppColors.mutedForeground,
            size: 22,
          ),
          onPressed: onTap,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        ),
        if (unreadCount > 0)
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.loss,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppColors.background,
                  width: 1.5,
                ),
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Center(
                child: Text(
                  unreadCount > 99 ? '99+' : '$unreadCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.loss.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppColors.loss.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.loss,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.loss.withValues(alpha: 0.6),
                  blurRadius: 4,
                ),
              ],
            ),
          ).animate(onPlay: (controller) => controller.repeat()).fade(
                begin: 0.4,
                end: 1,
                duration: 900.ms,
              ),
          const SizedBox(width: 5),
          const Text(
            'LIVE',
            style: TextStyle(
              color: AppColors.loss,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              fontFamily: 'JetBrainsMono',
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideX(begin: -0.15);
  }
}

class _CoinBalanceChip extends StatelessWidget {
  const _CoinBalanceChip({required this.balance});

  final int balance;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/profile/store'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface2.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  color: AppColors.warning,
                  size: 15,
                ),
                const SizedBox(width: 5),
                TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: balance),
                  duration: const Duration(milliseconds: 600),
                  builder: (context, animatedBalance, _) {
                    return Text(
                      NumberFormatRivala.compactCoins(animatedBalance),
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        fontFamily: 'JetBrainsMono',
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeHero extends ConsumerWidget {
  const _HomeHero();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveAsync = ref.watch(liveMatchesProvider);
    final upcomingAsync = ref.watch(upcomingMatchesProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: liveAsync.when(
        loading: () => const ShimmerCard(
          height: 208,
          margin: EdgeInsets.zero,
          borderRadius: 24,
        ),
        error: (_, __) => _HeroFallback(
          match: switch (upcomingAsync.valueOrNull) {
            final matches? when matches.isNotEmpty => matches.first,
            _ => null,
          },
        ),
        data: (liveMatches) {
          final heroMatch = liveMatches.isNotEmpty
              ? liveMatches.first
              : switch (upcomingAsync.valueOrNull) {
                  final matches? when matches.isNotEmpty => matches.first,
                  _ => null,
                };
          return _HeroFallback(match: heroMatch);
        },
      ),
    );
  }
}

class _HeroFallback extends StatelessWidget {
  const _HeroFallback({required this.match});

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
              style: const TextStyle(
                color: AppColors.foreground,
                fontWeight: FontWeight.w900,
                fontSize: 24,
                fontFamily: 'SpaceGrotesk',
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
        : heroMatch.leagueName.toUpperCase();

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
                  style: TextStyle(
                    color: isLive ? AppColors.loss : AppColors.mutedForeground,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'JetBrainsMono',
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                heroMatch.leagueName.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'JetBrainsMono',
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            heroMatch.homeTeamName,
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              fontFamily: 'SpaceGrotesk',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            heroMatch.awayTeamName,
            style: const TextStyle(
              color: AppColors.secondaryForeground,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: 'SpaceGrotesk',
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                scoreLabel,
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'JetBrainsMono',
                  height: 1,
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  subLabel,
                  style: TextStyle(
                    color:
                        isLive ? AppColors.primary : AppColors.mutedForeground,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'JetBrainsMono',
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
                style: const TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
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

class _TopTipsterBar extends ConsumerWidget {
  const _TopTipsterBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tipstersAsync = ref.watch(top7dTipstersProvider);
    final sponsoredStandAsync =
        ref.watch(activeStandsProvider('homepage_hero'));
    final sponsoredStand = switch (sponsoredStandAsync.valueOrNull) {
      final stands? when stands.isNotEmpty => stands.first,
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          'home.tipsters_section'.tr(),
          onAction: () => context.push('/explore'),
        ),
        SizedBox(
          height: 240,
          child: tipstersAsync.when(
            data: (tipsters) {
              if (tipsters.isEmpty) {
                if (sponsoredStand == null) {
                  return const SizedBox.shrink();
                }
              }

              // S80.5: Enforce 30% max sponsored ratio (1 sponsored : 3 organic)
              final visibleTipsters =
                  tipsters.take(sponsoredStand == null ? 4 : 3).toList();
              final itemCount =
                  visibleTipsters.length + (sponsoredStand == null ? 0 : 1);

              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: itemCount,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  if (sponsoredStand != null && index == 0) {
                    return SizedBox(
                      width: 280,
                      child: StandFeedCard(
                        stand: sponsoredStand,
                        onImpression: () {
                          ref.read(standsRepositoryProvider).trackImpression(
                                sponsoredStand.id,
                                source: 'home_tipster_bar',
                              );
                        },
                        onTap: () => showStandLinksSheet(
                          context,
                          ref,
                          sponsoredStand,
                        ),
                      ),
                    );
                  }

                  final tipsterIndex =
                      sponsoredStand == null ? index : index - 1;
                  return SizedBox(
                    width: 280,
                    child: TipsterCard(
                      tipster: visibleTipsters[tipsterIndex],
                      onTap: () => context.push(
                        '/explore/tipster/${visibleTipsters[tipsterIndex].userId}',
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: const [
                ShimmerCard(
                  width: 280,
                  height: 220,
                  margin: EdgeInsets.zero,
                  borderRadius: 20,
                ),
                SizedBox(width: 12),
                ShimmerCard(
                  width: 280,
                  height: 220,
                  margin: EdgeInsets.zero,
                  borderRadius: 20,
                ),
              ],
            ),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}

class _ActiveRoomsRow extends ConsumerWidget {
  const _ActiveRoomsRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomsAsync = ref.watch(permanentRoomsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          'home.rooms_section'.tr(),
          onAction: () => context.push('/chat'),
        ),
        roomsAsync.when(
          data: (rooms) {
            if (rooms.isEmpty) {
              return const SizedBox.shrink();
            }

            final activeRooms = [...rooms]
              ..sort((a, b) => b.memberCount.compareTo(a.memberCount));

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: activeRooms.take(2).map((room) {
                  final isLast = room == activeRooms.take(2).last;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: isLast ? 0 : 12),
                      child: _ActiveRoomCard(room: room),
                    ),
                  );
                }).toList(),
              ),
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: ShimmerCard(
                    height: 106,
                    margin: EdgeInsets.zero,
                    borderRadius: 18,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ShimmerCard(
                    height: 106,
                    margin: EdgeInsets.zero,
                    borderRadius: 18,
                  ),
                ),
              ],
            ),
          ),
          error: (_, __) => const SizedBox.shrink(),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _ActiveRoomCard extends StatelessWidget {
  const _ActiveRoomCard({required this.room});

  final ChatRoom room;

  @override
  Widget build(BuildContext context) {
    return ArenaCard(
      level: ArenaCardLevel.subtle,
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      borderColor: AppColors.border,
      onTap: () => context.push('/chat/room/${room.id}', extra: room),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            room.displayName.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              fontFamily: 'SpaceGrotesk',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'chat.online_count'.tr(namedArgs: {'count': '${room.memberCount}'}),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              fontFamily: 'JetBrainsMono',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            room.scope.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              fontFamily: 'JetBrainsMono',
            ),
          ),
        ],
      ),
    );
  }
}

class _CountryWarSection extends ConsumerWidget {
  const _CountryWarSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final warAsync = ref.watch(countryWarProvider);
    // D5.023: narrow rebuild scope — only re-render when country_code changes.
    final userCountry = ref
        .watch(currentUserProfileProvider.select(
          (async) => async.valueOrNull?['country_code'] as String?,
        ))
        ?.toUpperCase();

    return warAsync.when(
      data: (countries) {
        if (countries.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              'home.country_war'.tr(),
              trailing: Text(
                'home.country_war_live'.tr().toUpperCase(),
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: () {
                  ref.read(analyticsServiceProvider).track(
                        AnalyticsEvents.leaderboardCountryWarOpened,
                      );
                  context.push('/global-activity');
                },
                child: const ArenaMapWidget(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 124,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: countries.length,
                itemBuilder: (context, index) {
                  return _CountryWarItem(
                    country: countries[index],
                    isUserCountry: countries[index].countryCode == userCountry,
                    onTap: () => _openCountryDrilldown(
                      context,
                      ref,
                      countries[index],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
      loading: () => const SizedBox(height: 100),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  void _openCountryDrilldown(
    BuildContext context,
    WidgetRef ref,
    CountryWarEntry country,
  ) {
    ref.read(analyticsServiceProvider).track(
      AnalyticsEvents.leaderboardCountryDrilldownOpened,
      props: {
        'country_code': country.countryCode,
        'rank': country.rank,
      },
    );

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => _CountryWarDrilldown(country: country),
    );
  }
}

class _CountryWarItem extends StatelessWidget {
  const _CountryWarItem({
    required this.country,
    required this.isUserCountry,
    required this.onTap,
  });

  final CountryWarEntry country;
  final bool isUserCountry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final code = country.countryCode;
    final points = country.points24h;
    final isLeader = country.rank == 1;

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: SizedBox(
        width: 172,
        child: ArenaCard(
          level: ArenaCardLevel.subtle,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          onTap: onTap,
          borderColor: isUserCountry
              ? AppColors.warning.withValues(alpha: 0.65)
              : isLeader
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.surfaceHover,
          glowColor: isUserCountry
              ? AppColors.warning.withValues(alpha: 0.08)
              : isLeader
                  ? AppColors.primary.withValues(alpha: 0.05)
                  : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Text(country.flag, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _countryNameForCode(code).toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.foreground,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'SpaceGrotesk',
                            letterSpacing: 0.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${_formatSpaced(points)} pts',
                          style: TextStyle(
                            color: isLeader
                                ? AppColors.primary
                                : AppColors.mutedForeground,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'JetBrainsMono',
                          ),
                        ),
                        Text(
                          'leaderboard.country.active_users'.tr(
                            namedArgs: {
                              'count': country.activeUsers.toString(),
                            },
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.mutedForeground,
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '#${country.rank}',
                    style: const TextStyle(
                      color: Colors.white24,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'JetBrainsMono',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    country.isRising
                        ? Icons.trending_up_rounded
                        : Icons.trending_flat_rounded,
                    color: country.isRising
                        ? AppColors.profit
                        : AppColors.mutedForeground,
                    size: 12,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'leaderboard.country.delta'.tr(
                        namedArgs: {
                          'delta': _formatSigned(country.delta24h),
                        },
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Stack(
                children: [
                  Container(
                    height: 3,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Container(
                    height: 3,
                    width: (points / 20000).clamp(0.1, 1.0) * 138,
                    decoration: BoxDecoration(
                      color: isLeader
                          ? AppColors.primary
                          : AppColors.mutedForeground.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: isLeader
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 4,
                              ),
                            ]
                          : null,
                    ),
                  ).animate().scaleX(
                        begin: 0,
                        duration: 1.seconds,
                        curve: Curves.easeOutCubic,
                      ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatSigned(int value) {
    if (value > 0) return '+${_formatSpaced(value)}';
    if (value < 0) return '-${_formatSpaced(value.abs())}';
    return '0';
  }

  String _formatSpaced(int value) {
    return value.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]} ',
        );
  }
}

String _countryNameForCode(String code) {
  final names = <String, String>{
    'MA': 'Morocco',
    'DZ': 'Algeria',
    'FR': 'France',
    'TN': 'Tunisia',
    'SA': 'Saudi Arabia',
    'EG': 'Egypt',
    'QA': 'Qatar',
    'GB': 'England',
    'ES': 'Spain',
    'DE': 'Germany',
    'IT': 'Italy',
    'PT': 'Portugal',
    'BR': 'Brazil',
    'AR': 'Argentina',
  };
  return names[code.toUpperCase()] ?? code.toUpperCase();
}

class _CountryWarDrilldown extends ConsumerWidget {
  const _CountryWarDrilldown({required this.country});

  final CountryWarEntry country;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync =
        ref.watch(countryWarTopUsersProvider(country.countryCode));
    final countryName = _countryNameForCode(country.countryCode);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 18, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(country.flag, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'leaderboard.country.top_users'.tr(
                      namedArgs: {'country': countryName},
                    ),
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            usersAsync.when(
              data: (users) {
                if (users.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'leaderboard.country.empty'.tr(),
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  );
                }
                return ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 360),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: users.length,
                    separatorBuilder: (_, __) => Divider(
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                    itemBuilder: (context, index) {
                      final user = users[index];
                      return _CountryUserRow(entry: user);
                    },
                  ),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
              error: (_, __) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'common.connection_error'.tr(),
                  style: const TextStyle(color: AppColors.mutedForeground),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountryUserRow extends StatelessWidget {
  const _CountryUserRow({required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 34,
          child: Text(
            '#${entry.rank}',
            style: const TextStyle(
              color: AppColors.primary,
              fontFamily: 'JetBrainsMono',
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        RivalaAvatar(
          avatarUrl: entry.avatarUrl,
          avatarId: entry.avatarId,
          size: 34,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            entry.displayName.isEmpty ? entry.username : entry.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          entry.points.toStringAsFixed(0),
          style: const TextStyle(
            color: AppColors.warning,
            fontFamily: 'JetBrainsMono',
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry, this.error});

  final VoidCallback onRetry;
  final Object? error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          const Icon(
            Icons.wifi_off,
            color: AppColors.mutedForeground,
            size: 40,
          ),
          const SizedBox(height: 16),
          Text(
            'common.connection_error'.tr(),
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (kDebugMode && error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.loss.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.loss.withValues(alpha: 0.2),
                ),
              ),
              child: Text(
                'DEBUG: ${error.runtimeType}\n${error.toString()}',
                style: const TextStyle(
                  color: AppColors.loss,
                  fontSize: 11,
                  fontFamily: 'JetBrainsMono',
                ),
                textAlign: TextAlign.center,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'common.retry'.tr(),
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniGameBanner extends StatelessWidget {
  const _MiniGameBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: _MiniGameTile(
              icon: Icons.sports_soccer_rounded,
              title: 'missions.shootout_title'.tr(),
              subtitle: 'missions.shootout_subtitle'.tr(),
              color: AppColors.primary,
              onTap: () => context.push('/missions/shootout'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _MiniGameTile(
              icon: Icons.rotate_right_rounded,
              title: 'wheel.title'.tr(),
              subtitle: 'missions.wheel_subtitle'.tr(),
              color: AppColors.neonPurple,
              onTap: () => context.push('/missions/wheel'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _MiniGameTile(
              icon: Icons.style_rounded,
              title: 'SCRATCH',
              subtitle: 'Gratte & gagne',
              color: AppColors.warning,
              onTap: () => context.push('/missions/scratch'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniGameTile extends StatelessWidget {
  const _MiniGameTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface2.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withValues(alpha: 0.25)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: 0.08),
                  Colors.transparent,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'SpaceGrotesk',
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
