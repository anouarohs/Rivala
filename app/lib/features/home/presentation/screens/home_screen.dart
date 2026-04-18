import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/matches_repository.dart';
import '../widgets/match_card.dart';
import '../widgets/section_header.dart';
import '../../../live/presentation/screens/match_detail_screen.dart';
import '../../../stands/presentation/widgets/stand_widgets.dart';
import '../widgets/activity_feed.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveAsync = ref.watch(liveMatchesProvider);
    final upcomingAsync = ref.watch(upcomingMatchesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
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
                          title: '🔴  En direct',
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
                  final grouped = _groupByDate(matches);
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final dateKey = grouped.keys.elementAt(index);
                        final dayMatches = grouped[dateKey]!;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionHeader(title: dateKey),
                            ...dayMatches.map((m) => MatchCard(
                                  match: m,
                                  onTap: () => _openDetail(context, m.id),
                                )),
                          ],
                        );
                      },
                      childCount: grouped.length,
                    ),
                  );
                },
              ),

              const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
            ],
          ),
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, String matchId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MatchDetailScreen(matchId: matchId),
      ),
    );
  }

  /// Group matches by localized date label
  Map<String, List<dynamic>> _groupByDate(List matches) {
    final now = DateTime.now();
    final grouped = <String, List<dynamic>>{};

    for (final m in matches) {
      final kickoff = m.kickoffAt.toLocal();
      final String label;
      final diff = DateTime(kickoff.year, kickoff.month, kickoff.day)
          .difference(DateTime(now.year, now.month, now.day))
          .inDays;

      if (diff == 0) {
        label = "Aujourd'hui";
      } else if (diff == 1) {
        label = 'Demain';
      } else {
        final weekdays = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
        final months = [
          'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin',
          'Juil', 'Août', 'Sep', 'Oct', 'Nov', 'Déc'
        ];
        label =
            '${weekdays[kickoff.weekday - 1]} ${kickoff.day} ${months[kickoff.month - 1]}';
      }

      grouped.putIfAbsent(label, () => []).add(m);
    }
    return grouped;
  }
}

// ─── App bar ─────────────────────────────────────────────────────────────────

class _RivalaAppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Text(
            'RIVALA',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: AppColors.primary,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.foreground),
            onPressed: () {}, // P3: search
          ),
          IconButton(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined,
                    color: AppColors.foreground),
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            onPressed: () {}, // P5: notifications
          ),
        ],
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
          const Text(
            'Aucun match à venir',
            style: TextStyle(
              color: AppColors.foreground,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Les fixtures du prochain cycle seront synchronisées bientôt.',
            style: TextStyle(color: AppColors.mutedForeground, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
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
          const Text(
            'Erreur de connexion',
            style: TextStyle(color: AppColors.foreground, fontSize: 16),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.background,
            ),
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }
}
