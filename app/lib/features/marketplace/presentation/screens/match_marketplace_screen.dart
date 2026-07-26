import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/marketplace/data/marketplace_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';

class MatchMarketplaceScreen extends ConsumerStatefulWidget {
  const MatchMarketplaceScreen({super.key});

  @override
  ConsumerState<MatchMarketplaceScreen> createState() =>
      _MatchMarketplaceScreenState();
}

class _MatchMarketplaceScreenState
    extends ConsumerState<MatchMarketplaceScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(analyticsServiceProvider)
          .track(AnalyticsEvents.marketplaceOpened);
    });
  }

  @override
  Widget build(BuildContext context) {
    final matchesAsync = ref.watch(tradeableMatchesProvider);

    return ArenaScaffold(
      showBackButton: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MATCH MARKETPLACE',
              style: BrandTypography.display(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 18,
                letterSpacing: 1,
              ),
            ),
            Text(
              'GLOBAL TRADING HUB • LIVE',
              style: BrandTypography.mono(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white70),
            onPressed: () => context.push('/marketplace/match/history'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: matchesAsync.when(
        data: (matches) => RefreshIndicator(
          onRefresh: () async => ref.refresh(tradeableMatchesProvider),
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              // 1. Market Overview Card
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: _MarketStatsBanner(),
                ),
              ),

              // 2. Section Title
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Text(
                    'HOT MARKETS',
                    style: TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2),
                  ),
                ),
              ),

              // 3. Match List
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final match = matches[index];
                      return _MatchMarketCard(match: match)
                          .animate()
                          .fadeIn(delay: (index * 50).ms)
                          .slideX(begin: 0.05, end: 0);
                    },
                    childCount: matches.length,
                  ),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),
        ),
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, _) => Center(
            child: Text('Error: $err',
                style: const TextStyle(color: Colors.white))),
      ),
    );
  }
}

class _MarketStatsBanner extends StatelessWidget {
  const _MarketStatsBanner();

  @override
  Widget build(BuildContext context) {
    return ArenaCard(
      padding: const EdgeInsets.all(24),
      borderColor: AppColors.primary.withValues(alpha: 0.3),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _StatColumn(
              label: '24H VOLUME', value: '1.2M Ҝ', color: AppColors.primary),
          _StatColumn(
              label: 'ACTIVE TRADES', value: '4,892', color: Colors.white),
          _StatColumn(
              label: 'INDEX',
              value: '1.04',
              color: AppColors.primary,
              isUp: true),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn(
      {required this.label,
      required this.value,
      required this.color,
      this.isUp});
  final String label;
  final String value;
  final Color color;
  final bool? isUp;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 8,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(value,
                style: BrandTypography.mono(
                  color: color,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                )),
            if (isUp != null) ...[
              const SizedBox(width: 4),
              Icon(isUp! ? Icons.trending_up : Icons.trending_down,
                  color: isUp! ? AppColors.primary : Colors.red, size: 14),
            ],
          ],
        ),
      ],
    );
  }
}

class _MatchMarketCard extends StatelessWidget {
  const _MatchMarketCard({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    final odds = match.metadata?['odds'] as Map<String, dynamic>?;
    final homePrice = _calculatePrice(odds?['home']);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: ArenaCard(
        onTap: () =>
            context.push('/marketplace/match/${match.id}', extra: match),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.getLocalizedLeagueName(match).toUpperCase(),
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${context.getLocalizedHomeTeamName(match)} vs '
                    '${context.getLocalizedAwayTeamName(match)}',
                    style: BrandTypography.display(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Row(
                    children: [
                      Icon(Icons.history,
                          color: AppColors.mutedForeground, size: 10),
                      SizedBox(width: 4),
                      Text('TRADING ENDS IN 2H 45M',
                          style: TextStyle(
                              color: AppColors.mutedForeground, fontSize: 9)),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface3.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  const Text('INDEX',
                      style: TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 8,
                          fontWeight: FontWeight.bold)),
                  Text(
                    homePrice.toStringAsFixed(2),
                    style: BrandTypography.mono(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculatePrice(dynamic odd) {
    if (odd == null) return 0;
    final val = double.tryParse(odd.toString()) ?? 1.0;
    if (val == 0) return 0;
    return 100 / val;
  }
}
