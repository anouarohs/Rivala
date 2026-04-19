import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/features/tipsters/presentation/widgets/tipster_card.dart';
import 'package:rivala/shared/widgets/stat_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

class TipstersScreen extends ConsumerWidget {
  const TipstersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ArenaScaffold(
      body: DefaultTabController(
        length: 4,
        child: Column(
          children: [
            _HallOfFameHeader(),
            Expanded(
              child: TabBarView(
                children: [
                   _TipsterList(filter: 'verified'),
                   _TipsterList(filter: 'top_7d'),
                   _TipsterList(filter: 'top_30d'),
                   _TipsterList(filter: 'trending'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HallOfFameHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 16),
          decoration: BoxDecoration(
            color: AppColors.background.withOpacity(0.7),
            border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'HALL OF FAME'.toUpperCase(),
                      style: const TextStyle(color: AppColors.foreground, fontWeight: FontWeight.w900, fontSize: 22, fontFamily: 'SpaceGrotesk', letterSpacing: 2),
                    ),
                    _LiveExpertsBadge(),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    StatCard(
                      label: 'stat_card.win_rate'.tr(),
                      value: '78%',
                      subLabel: 'Weekly Best',
                      color: AppColors.profit,
                      icon: Icons.trending_up,
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      label: 'stat_card.total_picks'.tr(),
                      value: '4.2K',
                      subLabel: 'Live Predictions',
                      color: AppColors.primary,
                      icon: Icons.bolt,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TabBar(
                isScrollable: true,
                dividerColor: Colors.transparent,
                indicatorColor: AppColors.primary,
                indicatorWeight: 4,
                indicatorPadding: const EdgeInsets.symmetric(horizontal: 8),
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.mutedForeground.withOpacity(0.7),
                labelStyle: const TextStyle(fontFamily: 'SpaceGrotesk', fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1),
                tabs: [
                  Tab(text: 'tipsters.verified'.tr().toUpperCase()),
                  Tab(text: 'tipsters.top_7d'.tr().toUpperCase()),
                  Tab(text: 'tipsters.top_30d'.tr().toUpperCase()),
                  Tab(text: 'tipsters.trending'.tr().toUpperCase()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveExpertsBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.primary.withOpacity(0.3))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1.seconds),
          const SizedBox(width: 8),
          const Text('12 EXPERTS LIVE', style: TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1, fontFamily: 'JetBrainsMono')),
        ],
      ),
    );
  }
}

class _TipsterList extends ConsumerWidget {
  const _TipsterList({required this.filter});
  final String filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = _getProvider(filter);
    final asyncTipsters = ref.watch(provider);

    return asyncTipsters.when(
      data: (tipsters) {
        if (tipsters.isEmpty) {
          return Center(child: Text('tipsters.empty'.tr(), style: const TextStyle(color: AppColors.mutedForeground)));
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(provider),
          color: AppColors.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => TipsterCard(tipster: tipsters[index])
                        .animate()
                        .fadeIn(delay: (index * 50).ms, duration: 400.ms)
                        .slideX(begin: 0.1, end: 0, curve: Curves.easeOutCubic),
                    childCount: tipsters.length,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: AppColors.foreground))),
    );
  }

  FutureProvider<List<TipsterProfile>> _getProvider(String filter) {
    switch (filter) {
      case 'verified': return verifiedTipstersProvider;
      case 'top_7d': return top7dTipstersProvider;
      case 'top_30d': return top30dTipstersProvider;
      case 'trending': return trendingTipstersProvider;
      default: return verifiedTipstersProvider;
    }
  }
}
