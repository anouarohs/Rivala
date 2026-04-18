import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:ui';

import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBodyBehindAppBar: true,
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
            'leaderboard.title'.tr(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 24,
              fontFamily: 'SpaceGrotesk',
              letterSpacing: 1,
            ),
          ),
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            indicatorWeight: 4,
            dividerColor: Colors.transparent,
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.white60,
            labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1),
            tabs: [
              Tab(text: 'leaderboard.weekly'.tr()),
              Tab(text: 'leaderboard.global'.tr()),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _LeaderboardList(scope: 'weekly'),
            _LeaderboardList(scope: 'global'),
          ],
        ),
      ),
    );
  }
}

class _LeaderboardList extends ConsumerWidget {
  const _LeaderboardList({required this.scope});
  final String scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEntries = ref.watch(leaderboardProvider(scope));

    return asyncEntries.when(
      data: (entries) {
        if (entries.isEmpty) {
          return Center(
            child: Text(
              'leaderboard.empty'.tr(),
              style: const TextStyle(color: Colors.white60),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(leaderboardProvider(scope)),
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              const SliverPadding(padding: EdgeInsets.only(top: 120)),
              
              // Top 3 Header (UHD Podium)
              if (entries.length >= 3) 
                SliverToBoxAdapter(child: _TopThree(entries: entries.take(3).toList())),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final startIndex = entries.length >= 3 ? index + 3 : index;
                      if (startIndex >= entries.length) return null;
                      final entry = entries[startIndex];
                      return _LeaderboardTile(entry: entry);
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
        child: Text('Error: $err', style: const TextStyle(color: Colors.white)),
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
    
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: rank == 1 ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '#$rank',
            style: TextStyle(
              color: rank == 1 ? Colors.black : Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 12),
        RivalaAvatar(
          size: size,
          avatarId: entry.avatarId,
          division: entry.division ?? 'rookie',
        ),
        const SizedBox(height: 12),
        Text(
          entry.displayName,
          style: TextStyle(
            color: Colors.white,
            fontWeight: rank == 1 ? FontWeight.w900 : FontWeight.w700,
            fontSize: rank == 1 ? 16 : 13,
            fontFamily: 'SpaceGrotesk',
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
          ),
        ),
      ],
    );
  }
}

class _LeaderboardTile extends StatelessWidget {
  const _LeaderboardTile({required this.entry});
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 35,
            child: Text(
              '${entry.rank}',
              style: TextStyle(
                color: entry.rank <= 10 ? AppColors.primary : Colors.white38,
                fontWeight: FontWeight.w900,
                fontSize: 16,
                fontFamily: 'JetBrainsMono',
              ),
            ),
          ),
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
                        color: Colors.white,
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
                  style: const TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold),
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
                  fontSize: 18,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
              Text(
                'leaderboard.points_unit'.tr().toUpperCase(),
                style: const TextStyle(color: Colors.white24, fontSize: 9, fontWeight: FontWeight.black, letterSpacing: 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
