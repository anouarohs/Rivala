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
      child: Stack(
        children: [
          // 1. Stadium Glow Background
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.5,
                colors: [Color(0xFF03101C), Color(0xFF010810)],
              ),
            ),
          ),

          ArenaScaffold(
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
    final currentUser = ref.watch(currentUserProvider);

    return asyncEntries.when(
      data: (entries) {
        if (entries.isEmpty) {
          return Center(child: Text('leaderboard.empty'.tr(), style: const TextStyle(color: AppColors.mutedForeground)));
        }

        // Find my entry in the first 100
        final myEntry = entries.firstWhere(
          (e) => e.userId == currentUser?.id, 
          orElse: () => LeaderboardEntry(userId: '', points: 0, rank: 999, displayName: 'ME', avatarId: null, division: 'rookie', picksCount: 0, winRate: 0, flag: '')
        );

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: () async => ref.invalidate(leaderboardProvider(scope)),
              color: AppColors.primary,
              child: CustomScrollView(
                slivers: [
                  const SliverPadding(padding: EdgeInsets.only(top: 20)),
                  
                  if (isTournament)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        child: TournamentBanner(),
                      ),
                    ),

                  // Top 3 Header
                  if (entries.length >= 3) 
                    SliverToBoxAdapter(
                      child: _TopThree(entries: entries.take(3).toList())
                          .animate()
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.1, end: 0),
                    ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final startIndex = entries.length >= 3 ? index + 3 : index;
                          if (startIndex >= entries.length) return null;
                          final entry = entries[startIndex];
                          return _LeaderboardTile(entry: entry, index: index, isMe: entry.userId == currentUser?.id);
                        },
                        childCount: entries.length > 3 ? entries.length - 3 : entries.length,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Floating My Rank Bar
            if (myEntry.userId.isNotEmpty)
              Align(
                alignment: Alignment.bottomCenter,
                child: _StickyMyRankBar(entry: myEntry),
              ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: AppColors.foreground))),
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
            borderColor: AppColors.primary.withOpacity(0.6),
            glowColor: AppColors.primary.withOpacity(0.1),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('MON RANG', style: TextStyle(color: AppColors.mutedForeground, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    Text('#${entry.rank}', style: const TextStyle(color: AppColors.primary, fontSize: 20, fontWeight: FontWeight.w900, fontFamily: 'JetBrainsMono')),
                  ],
                ),
                const SizedBox(width: 20),
                const RivalaAvatar(size: 40, avatarId: null, division: 'rookie'),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('VOUS', style: TextStyle(color: AppColors.foreground, fontWeight: FontWeight.w900, fontSize: 13, fontFamily: 'SpaceGrotesk')),
                      Text('${entry.points.toStringAsFixed(0)} POINTS', style: const TextStyle(color: AppColors.mutedForeground, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    ],
                  ),
                ),
                const Icon(Icons.keyboard_arrow_up, color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
    ).animate().slideY(begin: 1, end: 0, duration: 800.ms, curve: Curves.easeOutCubic);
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
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Text('#$rank', style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 11, fontFamily: 'JetBrainsMono')),
        ),
        const SizedBox(height: 12),
        Stack(
          alignment: Alignment.center,
          children: [
            if (rank == 1)
              Container(
                width: size + 30,
                height: size + 30,
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [color.withOpacity(0.15), Colors.transparent])),
              ).animate(onPlay: (c) => c.repeat()).scale(duration: 2.seconds, begin: const Offset(0.8, 0.8), curve: Curves.easeInOut),
            RivalaAvatar(size: size, avatarId: entry.avatarId, division: entry.division ?? 'rookie'),
          ],
        ),
        const SizedBox(height: 12),
        Text(entry.displayName.toUpperCase(), style: TextStyle(color: AppColors.foreground, fontWeight: FontWeight.w900, fontSize: rank == 1 ? 14 : 11, fontFamily: 'SpaceGrotesk', letterSpacing: 0.5)),
        Text('${entry.points.toStringAsFixed(0)} PTS', style: TextStyle(color: color, fontSize: rank == 1 ? 12 : 10, fontWeight: FontWeight.w900, fontFamily: 'JetBrainsMono')),
      ],
    );
  }
}

class _LeaderboardTile extends StatelessWidget {
  const _LeaderboardTile({required this.entry, required this.index, this.isMe = false});
  final LeaderboardEntry entry;
  final int index;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ArenaCard(
        padding: const EdgeInsets.all(12),
        borderColor: isMe ? AppColors.primary.withOpacity(0.5) : AppColors.surfaceHover,
        glowColor: isMe ? AppColors.primary.withOpacity(0.05) : null,
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Text('#${entry.rank}', style: TextStyle(color: entry.rank <= 10 ? AppColors.primary : AppColors.mutedForeground.withOpacity(0.3), fontWeight: FontWeight.w900, fontSize: 16, fontFamily: 'JetBrainsMono')),
            ),
            const SizedBox(width: 8),
            RivalaAvatar(size: 44, avatarId: entry.avatarId, division: entry.division ?? 'rookie'),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(entry.displayName, style: const TextStyle(color: AppColors.foreground, fontWeight: FontWeight.w800, fontSize: 14, fontFamily: 'SpaceGrotesk')),
                      if (entry.flag.isNotEmpty) ...[const SizedBox(width: 6), Text(entry.flag, style: const TextStyle(fontSize: 11))],
                    ],
                  ),
                  Text('WR ${entry.winRate.toStringAsFixed(0)}% · ${entry.picksCount} PRONOS', style: const TextStyle(color: AppColors.mutedForeground, fontSize: 10, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${entry.points.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 18, fontFamily: 'JetBrainsMono')),
                const Text('POINTS', style: TextStyle(color: AppColors.mutedForeground, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1)),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (30 * (index % 10)).ms).slideX(begin: 0.05, end: 0);
  }
}
