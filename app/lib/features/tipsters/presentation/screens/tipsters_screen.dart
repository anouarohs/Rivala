import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/features/tipsters/presentation/widgets/tipster_card.dart';

import 'package:rivala/shared/widgets/stat_card.dart';

class TipstersScreen extends ConsumerWidget {
  const TipstersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            _TipsterHeader(),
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

class _TipsterHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 16, bottom: 8),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'TIPSTERS',
              style: const TextStyle(
                fontFamily: 'SpaceGrotesk',
                color: AppColors.foreground,
                fontWeight: FontWeight.w900,
                fontSize: 28,
                letterSpacing: 2,
              ),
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
                  subLabel: 'Community Picks',
                  color: AppColors.primary,
                  icon: Icons.bolt,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TabBar(
            isScrollable: true,
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.mutedForeground,
            labelStyle: const TextStyle(
              fontFamily: 'SpaceGrotesk',
              fontWeight: FontWeight.w800,
              fontSize: 13,
              letterSpacing: 1,
            ),
            tabs: [
              Tab(text: 'tipsters.verified'.tr().toUpperCase()),
              Tab(text: 'tipsters.top_7d'.tr().toUpperCase()),
              Tab(text: 'tipsters.top_30d'.tr().toUpperCase()),
              Tab(text: 'tipsters.trending'.tr().toUpperCase()),
            ],
          ),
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
          return Center(
            child: Text(
              'tipsters.empty'.tr(),
              style: const TextStyle(color: AppColors.mutedForeground),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(provider),
          color: AppColors.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.only(top: 16, bottom: 32),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => TipsterCard(tipster: tipsters[index]),
                    childCount: tipsters.length,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (err, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppColors.loss, size: 40),
            const SizedBox(height: 16),
            Text(
              'Erreur de chargement',
              style: TextStyle(color: AppColors.foreground.withOpacity(0.7)),
            ),
            TextButton(
              onPressed: () => ref.invalidate(provider),
              child: const Text('Réessayer', style: TextStyle(color: AppColors.primary)),
            ),
          ],
        ),
      ),
    );
  }

  // Helper to map filters to providers
  FutureProvider<List<TipsterProfile>> _getProvider(String filter) {
    switch (filter) {
      case 'verified':
        return verifiedTipstersProvider;
      case 'top_7d':
        return top7dTipstersProvider;
      case 'top_30d':
        return top30dTipstersProvider;
      case 'trending':
        return trendingTipstersProvider;
      default:
        return verifiedTipstersProvider;
    }
  }
}
