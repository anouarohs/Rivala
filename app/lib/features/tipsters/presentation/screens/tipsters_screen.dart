import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';

import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/features/tipsters/presentation/widgets/tipster_card.dart';

class TipstersScreen extends ConsumerWidget {
  const TipstersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          title: const Text(
            'Tipsters',
            style: TextStyle(
              color: AppColors.foreground,
              fontWeight: FontWeight.w800,
              fontSize: 22,
            ),
          ),
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.mutedForeground,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: [
              Tab(text: 'tipsters.verified'.tr()),
              Tab(text: 'tipsters.top_7d'.tr()),
              Tab(text: 'tipsters.top_30d'.tr()),
              Tab(text: 'tipsters.trending'.tr()),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _TipsterList(filter: 'verified'),
            _TipsterList(filter: 'top_7d'),
            _TipsterList(filter: 'top_30d'),
            _TipsterList(filter: 'trending'),
          ],
        ),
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
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            itemCount: tipsters.length,
            itemBuilder: (context, index) {
              return TipsterCard(
                tipster: tipsters[index],
                onTap: () {
                  // TODO: Navigate to Tipster Profile details
                },
              );
            },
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
