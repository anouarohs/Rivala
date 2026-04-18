import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          title: Text(
            'leaderboard.title'.tr(),
            style: TextStyle(
              color: AppColors.foreground,
              fontWeight: FontWeight.w800,
              fontSize: 22,
            ),
          ),
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.mutedForeground,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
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
              style: TextStyle(color: AppColors.mutedForeground),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(leaderboardProvider(scope)),
          color: AppColors.primary,
          child: Column(
            children: [
              // Top 3 Header (Optional, but looks premium)
              if (entries.length >= 3) _TopThree(entries: entries.take(3).toList()),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: entries.length > 3 ? entries.length - 3 : entries.length,
                  itemBuilder: (context, index) {
                    final startIndex = entries.length >= 3 ? index + 3 : index;
                    if (startIndex >= entries.length) return const SizedBox.shrink();
                    final entry = entries[startIndex];
                    return _LeaderboardTile(entry: entry);
                  },
                ),
              ),
              _MeRankFooter(scope: scope),
            ],
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (err, stack) => Center(
        child: Text('Erreur: $err', style: const TextStyle(color: AppColors.foreground)),
      ),
    );
  }
}

class _TopThree extends StatelessWidget {
  const _TopThree({required this.entries});
  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    // Reorder to 2nd, 1st, 3rd for visual podium
    final first = entries[0];
    final second = entries.length > 1 ? entries[1] : null;
    final third = entries.length > 2 ? entries[2] : null;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      color: AppColors.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (second != null) _PodiumItem(entry: second, rank: 2, height: 100),
          _PodiumItem(entry: first, rank: 1, height: 130),
          if (third != null) _PodiumItem(entry: third, rank: 3, height: 90),
        ],
      ),
    );
  }
}

class _PodiumItem extends StatelessWidget {
  const _PodiumItem({required this.entry, required this.rank, required this.height});
  final LeaderboardEntry entry;
  final int rank;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(entry.rankMedal, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 8),
        _Avatar(entry: entry, size: rank == 1 ? 70 : 54),
        const SizedBox(height: 8),
        Text(
          entry.displayName,
          style: TextStyle(
            color: AppColors.foreground,
            fontWeight: rank == 1 ? FontWeight.bold : FontWeight.w600,
            fontSize: rank == 1 ? 14 : 12,
          ),
        ),
        Text(
          '${entry.points.toStringAsFixed(0)} ${'leaderboard.points_unit'.tr()}',
          style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold),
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
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '#${entry.rank}',
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          _Avatar(entry: entry, size: 40),
          const SizedBox(width: 12),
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
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.workspace_premium,
                      color: _divisionColor(entry.division),
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(entry.flag),
                  ],
                ),
                Text(
                  '${entry.picksCount} ${'leaderboard.picks_abbr'.tr()} · ${'leaderboard.win_rate_abbr'.tr()} ${entry.winRate.toStringAsFixed(0)}%',
                  style: const TextStyle(color: AppColors.mutedForeground, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            '${entry.points.toStringAsFixed(0)} ${'leaderboard.points_unit'.tr()}',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Color _divisionColor(String? division) {
    switch (division) {
      case 'rookie': return AppColors.divRookie;
      case 'starter': return AppColors.divStarter;
      case 'captain': return AppColors.divCaptain;
      case 'ultra': return AppColors.divUltra;
      case 'elite': return AppColors.divElite;
      case 'legend': return AppColors.divLegend;
      case 'icon': return AppColors.primary;
      default: return AppColors.divRookie;
    }
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.entry, required this.size});
  final LeaderboardEntry entry;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: entry.rank <= 3 ? AppColors.primary : AppColors.surface3,
          width: entry.rank == 1 ? 2 : 1,
        ),
        image: entry.avatarUrl != null
            ? DecorationImage(
                image: NetworkImage(entry.avatarUrl!),
                fit: BoxFit.cover,
              )
            : null,
        color: AppColors.surface3,
      ),
      alignment: Alignment.center,
      child: entry.avatarUrl == null
          ? Text(
              entry.username[0].toUpperCase(),
              style: TextStyle(
                color: AppColors.foreground,
                fontSize: size * 0.4,
                fontWeight: FontWeight.bold,
              ),
            )
          : null,
    );
  }
}

class _MeRankFooter extends ConsumerWidget {
  const _MeRankFooter({required this.scope});
  final String scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(currentUserProvider)?.id;
    if (currentUserId == null) return const SizedBox.shrink();

    final asyncEntries = ref.watch(leaderboardProvider(scope));

    return asyncEntries.when(
      data: (entries) {
        final myIndex = entries.indexWhere((e) => e.userId == currentUserId);
        if (myIndex == -1) return const SizedBox.shrink();
        
        // Only show footer if I'm not in the top 3 (already prominent)
        if (myIndex < 3) return const SizedBox.shrink();

        final me = entries[myIndex];

        return Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12 + 80), // Offset for bottom nav
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: const Border(top: BorderSide(color: AppColors.surface3, width: 1)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10)],
          ),
          child: Row(
            children: [
              Text(
                '#${me.rank}',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 12),
              _Avatar(entry: me, size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'leaderboard.you'.tr(),
                  style: const TextStyle(color: AppColors.foreground, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              Text(
                '${me.points.toStringAsFixed(0)} ${'leaderboard.points_unit'.tr()}',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
