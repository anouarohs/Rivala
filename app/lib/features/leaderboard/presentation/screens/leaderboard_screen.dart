import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui';
import 'dart:math' as math;

import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import '../widgets/tournament_banner.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: ArenaScaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(color: AppColors.background.withOpacity(0.5)),
            ),
          ),
          title: Text(
            'leaderboard.title'.tr().toUpperCase(),
            style: const TextStyle(
              color: AppColors.foreground,
              fontWeight: FontWeight.w900,
              fontSize: 20,
              fontFamily: 'SpaceGrotesk',
              letterSpacing: 2,
            ),
          ),
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            indicatorWeight: 4,
            dividerColor: Colors.transparent,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.mutedForeground.withOpacity(0.5),
            labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.5, fontFamily: 'JetBrainsMono'),
            tabs: [
              Tab(text: 'leaderboard.weekly'.tr().toUpperCase()),
              Tab(text: 'leaderboard.global'.tr().toUpperCase()),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _LeaderboardList(scope: 'weekly', isTournament: true),
            _LeaderboardList(scope: 'global', isTournament: false),
          ],
        ),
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

    return asyncEntries.when(
      data: (entries) {
        if (entries.isEmpty) {
          return Center(
            child: Text(
              'leaderboard.empty'.tr(),
              style: const TextStyle(color: AppColors.mutedForeground),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(leaderboardProvider(scope)),
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              const SliverPadding(padding: EdgeInsets.only(top: 130)),
              
              if (isTournament)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: TournamentBanner(),
                  ),
                ),

              // Top 3 Header (UHD Podium)
              if (entries.length >= 3) 
                SliverToBoxAdapter(
                  child: _TopThree(entries: entries.take(3).toList())
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic),
                ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final startIndex = entries.length >= 3 ? index + 3 : index;
                      if (startIndex >= entries.length) return null;
                      final entry = entries[startIndex];
                      return _LeaderboardTile(entry: entry, index: index);
                    },
                    childCount: entries.length > 3 ? entries.length - 3 : entries.length,
                  ),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 150)),
            ],
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (err, stack) => Center(
        child: Text('Error: $err', style: const TextStyle(color: AppColors.foreground)),
      ),
    );
  }
}

class _TopThree extends StatelessWidget {
  const _TopThree({required this.entries});
  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    final first = entries[0];
    final second = entries.length > 1 ? entries[1] : null;
    final third = entries.length > 2 ? entries[2] : null;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (second != null) _PodiumItem(entry: second, rank: 2),
          _PodiumItem(entry: first, rank: 1),
          if (third != null) _PodiumItem(entry: third, rank: 3),
        ],
      ),
    );
  }
}

class _PodiumItem extends StatelessWidget {
  const _PodiumItem({required this.entry, required this.rank});
  final LeaderboardEntry entry;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final double size = rank == 1 ? 100 : 75;
    final color = rank == 1 ? AppColors.primary : (rank == 2 ? const Color(0xFFC0C0C0) : const Color(0xFFCD7F32));
    
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.5)),
          ),
          child: Text(
            '#$rank',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 12,
              fontFamily: 'JetBrainsMono',
            ),
          ),
        ),
        const SizedBox(height: 12),
        Stack(
          alignment: Alignment.center,
          children: [
            if (rank == 1)
              Container(
                width: size + 20,
                height: size + 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [AppColors.primary.withOpacity(0.2), Colors.transparent],
                  ),
                ),
              ).animate(onPlay: (c) => c.repeat()).scale(duration: 2.seconds, begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2), curve: Curves.easeInOut),
            RivalaAvatar(
              size: size,
              avatarId: entry.avatarId,
              division: entry.division ?? 'rookie',
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          entry.displayName.toUpperCase(),
          style: TextStyle(
            color: AppColors.foreground,
            fontWeight: rank == 1 ? FontWeight.w900 : FontWeight.w700,
            fontSize: rank == 1 ? 16 : 13,
            fontFamily: 'SpaceGrotesk',
            letterSpacing: 0.5,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          '${entry.points.toStringAsFixed(0)} ${'leaderboard.points_unit'.tr()}',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: rank == 1 ? 14 : 12,
            fontWeight: FontWeight.w900,
            fontFamily: 'JetBrainsMono',
          ),
        ),
      ],
    );
  }
}

class _LeaderboardTile extends StatelessWidget {
  const _LeaderboardTile({required this.entry, required this.index});
  final LeaderboardEntry entry;
  final int index;

  @override
  Widget build(BuildContext context) {
    // Simulated rank difference for visual intensity
    final int rankDiff = (index % 5 == 0) ? 1 : (index % 7 == 0 ? -1 : 0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ArenaCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(
              width: 45,
              child: Column(
                children: [
                  Text(
                    '${entry.rank}',
                    style: TextStyle(
                      color: entry.rank <= 10 ? AppColors.primary : AppColors.mutedForeground.withOpacity(0.5),
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      fontFamily: 'JetBrainsMono',
                    ),
                  ),
                  _RankTrendIndicator(diff: rankDiff),
                ],
              ),
            ),
            const SizedBox(width: 8),
            RivalaAvatar(
              size: 45,
              avatarId: entry.avatarId,
              division: entry.division ?? 'rookie',
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        entry.displayName,
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          fontFamily: 'SpaceGrotesk',
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(entry.flag, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  Text(
                    '${entry.picksCount} ${'leaderboard.picks_abbr'.tr()} · WR ${entry.winRate.toStringAsFixed(0)}%',
                    style: const TextStyle(color: AppColors.mutedForeground, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${entry.points.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
                Text(
                  'leaderboard.points_unit'.tr().toUpperCase(),
                  style: const TextStyle(color: AppColors.mutedForeground, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (50 * (index % 10)).ms).slideX(begin: 0.1, end: 0);
  }
}

class _RankTrendIndicator extends StatelessWidget {
  const _RankTrendIndicator({required this.diff});
  final int diff;

  @override
  Widget build(BuildContext context) {
    if (diff == 0) return const SizedBox.shrink();

    final isUp = diff > 0;
    final color = isUp ? AppColors.profit : AppColors.loss;
    final icon = isUp ? Icons.arrow_drop_up : Icons.arrow_drop_down;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 16),
        Text(
          '${math.abs(diff)}',
          style: TextStyle(
            color: color,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            fontFamily: 'JetBrainsMono',
          ),
        ),
      ],
    );
  }
}
