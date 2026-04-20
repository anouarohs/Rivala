import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/auth/presentation/widgets/rivala_logo.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/features/home/presentation/widgets/match_card.dart';
import 'package:rivala/features/home/presentation/widgets/section_header.dart';
import 'package:rivala/features/live/presentation/screens/match_detail_screen.dart';
import 'package:rivala/features/stands/presentation/widgets/stand_widgets.dart';
import 'package:rivala/features/home/presentation/widgets/activity_feed.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/features/predict/data/prediction_repository.dart';
import 'package:rivala/core/models/match.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_map_widget.dart';

// -- Country War Provider --
final countryWarProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  
  // Query leaderboard_snapshots JOINed with profiles to aggregate by country
  final response = await supabase
      .from('leaderboard_snapshots')
      .select('''
        points,
        profiles!inner (
          country_code
        )
      ''')
      .eq('scope', 'weekly')
      .limit(200); // Sample top 200 players for aggregation

  final List<dynamic> data = response as List<dynamic>;
  final Map<String, double> countryPoints = {};
  
  for (var entry in data) {
    final country = entry['profiles']['country_code'] as String?;
    if (country == null) continue;
    countryPoints[country] = (countryPoints[country] ?? 0) + (entry['points'] as num).toDouble();
  }

  final sorted = countryPoints.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return sorted.map((e) => {
    'country_code': e.key,
    'points': e.value.toInt(),
  }).take(5).toList();
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveAsync = ref.watch(liveMatchesProvider);
    final upcomingAsync = ref.watch(upcomingMatchesProvider);

    return ArenaScaffold(
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface2,
        onRefresh: () async {
          ref.invalidate(liveMatchesProvider);
          ref.invalidate(upcomingMatchesProvider);
        },
        child: CustomScrollView(
          slivers: [
            // App bar
            SliverToBoxAdapter(
              child: _RivalaAppBar(),
            ),
            const SliverToBoxAdapter(
              child: ActivityFeed(),
            ),
            const SliverToBoxAdapter(
              child: _CountryWarSection(),
            ),
            const SliverToBoxAdapter(
              child: _MiniGameBanner(),
            ),

            // Hero Banner
            const SliverToBoxAdapter(
              child: _HomeHero(),
            ),

            // Sponsored Hero Stand
            const SliverToBoxAdapter(
              child: StandHeroBanner(),
            ),

            // Live matches section
            liveAsync.when(
              loading: () => const SliverToBoxAdapter(
                child: SizedBox(height: 0),
              ),
              error: (_, __) => const SliverToBoxAdapter(child: SizedBox()),
              data: (liveMatches) {
                if (liveMatches.isEmpty) return const SliverToBoxAdapter(child: SizedBox());
                return SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        '🔴  ' + 'home.live_section'.tr(),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.loss.withOpacity(0.15),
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
                      ...liveMatches.map((m) => MatchCard(
                            match: m,
                            onTap: () => _openDetail(context, m.id),
                          )),
                    ],
                  ),
                );
              },
            ),

            // Upcoming matches section
            upcomingAsync.when(
              loading: () => const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                      strokeWidth: 2,
                    ),
                  ),
                ),
              ),
              error: (err, _) => SliverToBoxAdapter(
                child: _ErrorState(onRetry: () {
                  ref.invalidate(upcomingMatchesProvider);
                }),
              ),
              data: (matches) {
                if (matches.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: _EmptyState(),
                  );
                }
                // Group by date
                final groupedMatches = _groupByDate(context, matches);
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final dateKey = groupedMatches.keys.elementAt(index);
                      final dayMatches = groupedMatches[dateKey]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionHeader(dateKey),
                          ...dayMatches.map((m) => MatchCard(
                                match: m,
                                onTap: () => _openDetail(context, m.id),
                              )),
                        ],
                      );
                    },
                    childCount: groupedMatches.length,
                  ),
                );
              },
            ),

            const SliverPadding(padding: EdgeInsets.only(bottom: 150)),
          ],
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, String matchId) {
    context.push('/match/$matchId');
  }

  /// Group matches by localized date label
  Map<String, List<RivalaMatch>> _groupByDate(BuildContext context, List<RivalaMatch> matches) {
    final now = DateTime.now();
    final grouped = <String, List<RivalaMatch>>{};

    for (final m in matches) {
      final kickoff = m.kickoffAt.toLocal();
      final String label;
      final diff = kickoff.difference(DateTime(now.year, now.month, now.day)).inDays;

      if (diff == 0) {
        label = 'home.today'.tr().toUpperCase();
      } else if (diff == 1) {
        label = 'home.tomorrow'.tr().toUpperCase();
      } else {
        label = DateFormat('E d MMM', EasyLocalization.of(context)!.locale.languageCode).format(kickoff).toUpperCase();
      }

      grouped.putIfAbsent(label, () => []).add(m);
    }
    return grouped;
  }
}

// ─── App bar ─────────────────────────────────────────────────────────────────

class _RivalaAppBar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(watchCoinBalanceProvider);
    final balance = balanceAsync.valueOrNull ?? 0;
    final liveMatchesAsync = ref.watch(watchLiveMatchesProvider);
    final hasLive = liveMatchesAsync.valueOrNull?.isNotEmpty ?? false;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 20, 12, 10),
          decoration: BoxDecoration(
            color: AppColors.background.withOpacity(0.85),
            border: Border(
              bottom: BorderSide(color: Colors.white.withOpacity(0.05)),
            ),
          ),
          child: Row(
            children: [
              // Logo
              Row(
                children: [
                  RivalaLogo(size: 22, showTagline: false),
                  if (hasLive) ...[
                    const SizedBox(width: 10),
                    _LiveBadge(),
                  ],
                ],
              ),
              const Spacer(),
              // Coin balance chip
              _CoinBalanceChip(balance: balance),
              const SizedBox(width: 6),
              // Notification bell
              IconButton(
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: AppColors.mutedForeground,
                  size: 22,
                ),
                onPressed: () {},
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.loss.withOpacity(0.12),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppColors.loss.withOpacity(0.3)),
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
                BoxShadow(color: AppColors.loss.withOpacity(0.6), blurRadius: 4),
              ],
            ),
          )
              .animate(onPlay: (c) => c.repeat())
              .fade(begin: 0.4, end: 1.0, duration: 900.ms),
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
      onTap: () => context.push('/store'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.10),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.warning.withOpacity(0.25)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bolt_rounded, color: AppColors.warning, size: 15),
                const SizedBox(width: 5),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.4),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Text(
                    '$balance',
                    key: ValueKey(balance),
                    style: const TextStyle(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      fontFamily: 'JetBrainsMono',
                    ),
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

// ─── Empty / error states ─────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          const Text('⚽', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text(
            'home.empty_matches_title'.tr(),
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              fontFamily: 'SpaceGrotesk',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'home.empty_matches_subtitle'.tr(),
            style: const TextStyle(color: AppColors.mutedForeground, fontSize: 13, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        image: const DecorationImage(
          image: AssetImage('assets/images/home_hero.png'),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.bottomRight,
            end: Alignment.topLeft,
            colors: [
              AppColors.background.withOpacity(0.8),
              Colors.transparent,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'home.hero_title'.tr().toUpperCase(),
              style: const TextStyle(color: AppColors.foreground, fontWeight: FontWeight.w900, fontSize: 24, fontFamily: 'SpaceGrotesk', letterSpacing: 1),
            ),
            Text(
              'home.hero_subtitle'.tr(),
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.95, 0.95));
  }
}

class _CountryWarSection extends ConsumerWidget {
  const _CountryWarSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final warAsync = ref.watch(countryWarProvider);

    return warAsync.when(
      data: (countries) {
        if (countries.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              '📊  ' + 'home.country_war'.tr(),
              trailing: Text(
                'home.weekly_ranking'.tr().toUpperCase(),
                style: const TextStyle(color: AppColors.mutedForeground, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1, fontFamily: 'JetBrainsMono'),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: () => context.push('/global-activity'),
                child: ArenaMapWidget(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: countries.length,
                itemBuilder: (context, index) {
                  return _CountryWarItem(
                    country: countries[index],
                    rank: index + 1,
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
}

class _CountryWarItem extends StatelessWidget {
  const _CountryWarItem({required this.country, required this.rank});
  final Map<String, dynamic> country;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final code = country['country_code'] as String;
    final points = country['points'] as int;
    final flag = _getEmojiFlag(code);
    final isLeader = rank == 1;

    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      child: ArenaCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        borderColor: isLeader ? AppColors.primary.withOpacity(0.5) : AppColors.surfaceHover,
        glowColor: isLeader ? AppColors.primary.withOpacity(0.05) : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Text(flag, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getCountryName(code).toUpperCase(),
                        style: const TextStyle(color: AppColors.foreground, fontSize: 11, fontWeight: FontWeight.w900, fontFamily: 'SpaceGrotesk', letterSpacing: 0.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${points.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]} ')} pts',
                        style: TextStyle(color: isLeader ? AppColors.primary : AppColors.mutedForeground, fontSize: 9, fontWeight: FontWeight.w900, fontFamily: 'JetBrainsMono'),
                      ),
                    ],
                  ),
                ),
                Text('#$rank', style: const TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.w900, fontFamily: 'JetBrainsMono')),
              ],
            ),
            const SizedBox(height: 10),
            // Micro Progress Bar
            Stack(
              children: [
                Container(height: 3, width: double.infinity, decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(2))),
                Container(
                  height: 3,
                  width: (points / 20000).clamp(0.1, 1.0) * 130, // Mock scaling
                  decoration: BoxDecoration(
                    color: isLeader ? AppColors.primary : AppColors.mutedForeground.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: isLeader ? [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 4)] : null,
                  ),
                ).animate().scaleX(begin: 0, duration: 1.seconds, curve: Curves.easeOutCubic),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getEmojiFlag(String code) {
    return code.toUpperCase().replaceAllMapped(
      RegExp(r'[A-Z]'),
      (m) => String.fromCharCode(m.group(0)!.codeUnitAt(0) + 127397),
    );
  }

  String _getCountryName(String code) {
    final names = {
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
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          const Icon(Icons.wifi_off, color: AppColors.mutedForeground, size: 40),
          const SizedBox(height: 16),
          Text(
            'common.connection_error'.tr(),
            style: const TextStyle(color: AppColors.foreground, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('common.retry'.tr(), style: const TextStyle(fontWeight: FontWeight.w900)),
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
              title: 'SHOOTOUT',
              subtitle: '5 shots · Win coins',
              color: AppColors.primary,
              onTap: () => context.push('/missions/shootout'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _MiniGameTile(
              icon: Icons.rotate_right_rounded,
              title: 'RIVAL WHEEL',
              subtitle: 'Spin · Win 1000 coins',
              color: AppColors.neonPurple,
              onTap: () => context.push('/missions/wheel'),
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
              color: AppColors.surface2.withOpacity(0.75),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.25)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withOpacity(0.08),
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
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: TextStyle(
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
