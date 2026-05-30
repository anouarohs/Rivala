import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/features/leaderboard/presentation/widgets/arena_podium_widget.dart';
import 'package:rivala/features/leaderboard/presentation/widgets/tournament_banner.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/country_flag.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/coin_balance_chip.dart';
import 'package:rivala/shared/widgets/division_badge_widget.dart';
import 'package:rivala/shared/widgets/empty_state_premium.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Stack(
        children: [
          // 1. Stadium Glow Background
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.5,
                colors: [
                  AppColors.leaderboardRadialOuter,
                  AppColors.leaderboardRadialInner
                ],
              ),
            ),
          ),

          ArenaScaffold(
            showFieldPattern: false,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    color: AppColors.background.withValues(alpha: 0.5),
                  ),
                ),
              ),
              title: Text(
                'leaderboard.title'.tr().toUpperCase(),
                style: BrandTypography.display(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  letterSpacing: 2,
                ),
              ),
              actions: [
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Center(child: CoinBalanceChip()),
                ),
                IconButton(
                  onPressed: () => context.push('/hall-of-fame'),
                  icon: const Icon(
                    Icons.emoji_events_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              bottom: TabBar(
                indicatorColor: AppColors.primary,
                indicatorWeight: 4,
                dividerColor: Colors.transparent,
                labelColor: AppColors.primary,
                unselectedLabelColor:
                    AppColors.mutedForeground.withValues(alpha: 0.5),
                labelStyle: BrandTypography.mono(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 1.5,
                ),
                tabs: [
                  Tab(text: 'leaderboard.weekly'.tr().toUpperCase()),
                  Tab(text: 'leaderboard.global'.tr().toUpperCase()),
                ],
              ),
            ),
            body: const TabBarView(
              children: [
                _LeaderboardList(
                  scope: 'weekly',
                  isTournament: true,
                ),
                _LeaderboardList(scope: 'global'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderboardList extends ConsumerWidget {
  const _LeaderboardList({required this.scope, this.isTournament = false});
  final String scope;
  final bool isTournament;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEntries = ref.watch(leaderboardProvider(scope));
    // D5.023: only rebuild when user id changes, not on every auth state update.
    final currentUserId = ref.watch(currentUserProvider.select((u) => u?.id));
    final tournamentEndDate =
        isTournament ? ref.watch(tournamentEndDateProvider).valueOrNull : null;

    return asyncEntries.when(
      data: (entries) {
        if (entries.isEmpty) {
          return EmptyStatePremium(
            svgAsset: 'assets/badges/glyphs/trophy.svg',
            headline: 'leaderboard.empty_title'.tr(),
            subline: 'leaderboard.empty_subtitle'.tr(),
            primaryCta: 'leaderboard.empty_cta'.tr(),
            onPrimary: () => context.go('/'),
          );
        }

        final myEntry = entries.firstWhere(
          (e) => e.userId == currentUserId,
          orElse: () => const LeaderboardEntry(
            rank: 999,
            userId: '',
            username: 'me',
            displayName: 'ME',
            points: 0,
            winRate: 0,
            picksCount: 0,
            division: 'rookie',
          ),
        );

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: () async => ref.invalidate(leaderboardProvider(scope)),
              color: AppColors.primary,
              child: CustomScrollView(
                slivers: [
                  const SliverPadding(padding: EdgeInsets.only(top: 20)),
                  if (isTournament && tournamentEndDate != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: TournamentBanner(endDate: tournamentEndDate),
                      ),
                    ),
                  if (entries.length >= 3)
                    SliverToBoxAdapter(
                      child:
                          ArenaPodiumWidget(entries: entries.take(3).toList())
                              .animate()
                              .fadeIn(duration: 600.ms)
                              .slideY(begin: 0.1, end: 0),
                    ),
                  SliverPadding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 120),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final startIndex =
                              entries.length >= 3 ? index + 3 : index;
                          if (startIndex >= entries.length) return null;
                          final entry = entries[startIndex];
                          return _LeaderboardTile(
                            entry: entry,
                            index: index,
                            isMe: entry.userId == currentUserId,
                          );
                        },
                        childCount: entries.length > 3
                            ? entries.length - 3
                            : entries.length,
                        // D5.020: leaderboard rows are stateless, no need to
                        // keep them alive when scrolled out  saves memory
                        // on long lists (1000+ entries).
                        addAutomaticKeepAlives: false,
                        addRepaintBoundaries: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (myEntry.userId.isNotEmpty)
              Align(
                alignment: Alignment.bottomCenter,
                child: _StickyMyRankBar(entry: myEntry),
              ),
          ],
        );
      },
      loading: () => ListView.builder(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 120),
        itemCount: 7,
        itemExtent:
            84, // D2.006: fixed height (72 + 12 margin) skips per-child layout
        itemBuilder: (context, index) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const _ShimmerRow(),
        ),
      ),
      error: (err, stack) => Center(
        child: Text(
          'Error: $err',
          style: const TextStyle(color: AppColors.foreground),
        ),
      ),
    );
  }
}

class _StickyMyRankBar extends StatelessWidget {
  const _StickyMyRankBar({required this.entry});
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: ArenaCard(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            borderColor: AppColors.primary.withValues(alpha: 0.6),
            glowColor: AppColors.primary.withValues(alpha: 0.1),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'MON RANG',
                      style: TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      '#${entry.rank}',
                      style: BrandTypography.mono(
                        color: AppColors.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                const RivalaAvatar(size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'VOUS',
                            style: BrandTypography.display(
                              color: AppColors.foreground,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 6),
                          DivisionBadgeWidget(
                            division: entry.division ?? 'rookie',
                            size: 14,
                          ),
                        ],
                      ),
                      Text(
                        '${entry.points.toStringAsFixed(0)} POINTS',
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.keyboard_arrow_up, color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .slideY(begin: 1, end: 0, duration: 800.ms, curve: Curves.easeOutCubic);
  }
}

class _LeaderboardTile extends StatelessWidget {
  const _LeaderboardTile({
    required this.entry,
    required this.index,
    this.isMe = false,
  });
  final LeaderboardEntry entry;
  final int index;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ArenaCard(
        padding: const EdgeInsets.all(12),
        borderColor: isMe
            ? AppColors.primary.withValues(alpha: 0.5)
            : AppColors.surfaceHover,
        glowColor: isMe ? AppColors.primary.withValues(alpha: 0.05) : null,
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Text(
                '#${entry.rank}',
                style: BrandTypography.mono(
                  color: entry.rank <= 10
                      ? AppColors.primary
                      : AppColors.mutedForeground.withValues(alpha: 0.3),
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(width: 8),
            RivalaAvatar(
              size: 44,
              avatarId: entry.avatarId,
              seed: entry.username,
              division: entry.division ?? 'rookie',
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        entry.displayName,
                        style: BrandTypography.display(
                          color: AppColors.foreground,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      if ((entry.countryCode ?? '').isNotEmpty) ...[
                        const SizedBox(width: 6),
                        CountryFlag(code: entry.countryCode!, size: 12),
                      ],
                      const SizedBox(width: 8),
                      DivisionBadgeWidget(
                        division: entry.division ?? 'rookie',
                        size: 16,
                      ),
                    ],
                  ),
                  Text(
                    'WR ${entry.winRate.toStringAsFixed(0)}% · ${entry.picksCount} PRONOS',
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  entry.points.toStringAsFixed(0),
                  style: BrandTypography.mono(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const Text(
                  'POINTS',
                  style: TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (30 * (index % 10)).ms)
        .slideX(begin: 0.05, end: 0);
  }
}

class _ShimmerRow extends StatefulWidget {
  const _ShimmerRow();
  @override
  State<_ShimmerRow> createState() => _ShimmerRowState();
}

class _ShimmerRowState extends State<_ShimmerRow>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final c = AppColors.surface3.withValues(alpha: _anim.value);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              Container(
                  width: 32,
                  height: 16,
                  decoration: BoxDecoration(
                      color: c, borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 12),
              Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                        height: 12,
                        width: 120,
                        decoration: BoxDecoration(
                            color: c, borderRadius: BorderRadius.circular(4))),
                    const SizedBox(height: 6),
                    Container(
                        height: 10,
                        width: 80,
                        decoration: BoxDecoration(
                            color: c, borderRadius: BorderRadius.circular(4))),
                  ],
                ),
              ),
              Container(
                  width: 48,
                  height: 20,
                  decoration: BoxDecoration(
                      color: c, borderRadius: BorderRadius.circular(4))),
            ],
          ),
        );
      },
    );
  }
}
