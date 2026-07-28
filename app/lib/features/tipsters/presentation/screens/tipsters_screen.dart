import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/features/tipsters/presentation/widgets/tipster_card.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/coin_balance_chip.dart';
import 'package:rivala/shared/widgets/empty_state_premium.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

class TipstersScreen extends ConsumerStatefulWidget {
  const TipstersScreen({super.key});

  @override
  ConsumerState<TipstersScreen> createState() => _TipstersScreenState();
}

class _TipstersScreenState extends ConsumerState<TipstersScreen> {
  TipsterFilter _selectedFilter = TipsterFilter.verified;

  @override
  Widget build(BuildContext context) {
    final tipstersAsync = ref.watch(tipstersByFilterProvider(_selectedFilter));

    return ArenaScaffold(
      showFieldPattern: false,
      body: Column(
        children: [
          const _TipstersHeader(),
          _TipsterFilterBar(
            selectedFilter: _selectedFilter,
            onSelected: (filter) {
              if (filter == _selectedFilter) return;
              setState(() => _selectedFilter = filter);
            },
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.surface2,
              onRefresh: () async {
                ref.invalidate(tipstersByFilterProvider(_selectedFilter));
              },
              child: tipstersAsync.when(
                data: (tipsters) => _TipsterListContent(
                  tipsters: tipsters,
                  filter: _selectedFilter,
                ),
                loading: () => const _TipstersLoadingState(),
                error: (_, __) => _TipstersErrorState(
                  onRetry: () {
                    ref.invalidate(tipstersByFilterProvider(_selectedFilter));
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipstersHeader extends StatelessWidget {
  const _TipstersHeader();

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: V4Glass.chrome,
        child: Container(
          padding: EdgeInsetsDirectional.fromSTEB(
            16,
            MediaQuery.of(context).padding.top + 16,
            16,
            14,
          ),
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.82),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'home.tipsters_section'.tr().toUpperCase(),
                      style: BrandTypography.display(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.foreground,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'tipsters.screen_subtitle'.tr(),
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  CoinBalanceChip(),
                  SizedBox(height: 8),
                  _LiveExpertsBadge(),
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
  const _LiveExpertsBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.24),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ).animate(onPlay: (controller) => controller.repeat()).fade(
                begin: 0.35,
                end: 1,
                duration: 950.ms,
              ),
          const SizedBox(width: 8),
          Text(
            'tipsters.live_badge'.tr().toUpperCase(),
            style: BrandTypography.mono(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _TipsterFilterBar extends StatelessWidget {
  const _TipsterFilterBar({
    required this.selectedFilter,
    required this.onSelected,
  });

  final TipsterFilter selectedFilter;
  final ValueChanged<TipsterFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: ListView.separated(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final filter = TipsterFilter.values[index];
          final isSelected = filter == selectedFilter;

          return GestureDetector(
            onTap: () => onSelected(filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.14)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Center(
                child: Text(
                  _labelForFilter(context, filter),
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.mutedForeground,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemCount: TipsterFilter.values.length,
      ),
    );
  }

  String _labelForFilter(BuildContext context, TipsterFilter filter) {
    switch (filter) {
      case TipsterFilter.verified:
        return 'tipsters.verified'.tr().toUpperCase();
      case TipsterFilter.top7d:
        return 'tipsters.top_7d'.tr().toUpperCase();
      case TipsterFilter.top30d:
        return 'tipsters.top_30d'.tr().toUpperCase();
      case TipsterFilter.trending:
        return 'tipsters.trending'.tr().toUpperCase();
      case TipsterFilter.myCountry:
        return 'tipsters.my_country'.tr().toUpperCase();
    }
  }
}

class _TipsterListContent extends StatelessWidget {
  const _TipsterListContent({
    required this.tipsters,
    required this.filter,
  });

  final List<TipsterProfile> tipsters;
  final TipsterFilter filter;

  @override
  Widget build(BuildContext context) {
    if (tipsters.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.10),
          EmptyStatePremium(
            svgAsset: 'assets/badges/glyphs/users.svg',
            headline: 'tipsters.empty_title'.tr(),
            subline: filter == TipsterFilter.myCountry
                ? 'tipsters.empty_my_country'.tr()
                : 'tipsters.empty_subtitle'.tr(),
            primaryCta: 'tipsters.empty_cta_become'.tr(),
            onPrimary: () => context.push('/explore/dashboard'),
          ),
        ],
      );
    }

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 120),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final tipster = tipsters[index];
                return TipsterCard(tipster: tipster)
                    .animate()
                    .fadeIn(
                      delay: Duration(milliseconds: index * 45),
                      duration: 320.ms,
                    )
                    .slideY(
                      begin: 0.06,
                      end: 0,
                      delay: Duration(milliseconds: index * 45),
                      duration: 320.ms,
                      curve: Curves.easeOutCubic,
                    );
              },
              childCount: tipsters.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _TipstersLoadingState extends StatelessWidget {
  const _TipstersLoadingState();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 120),
      children: const [
        ShimmerCard(height: 188, borderRadius: 20),
        ShimmerCard(height: 188, borderRadius: 20),
        ShimmerCard(height: 188, borderRadius: 20),
        ShimmerCard(height: 188, borderRadius: 20),
      ],
    );
  }
}

class _TipstersErrorState extends StatelessWidget {
  const _TipstersErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.12),
        EmptyStatePremium(
          svgAsset: 'assets/badges/glyphs/globe.svg',
          headline: 'common.connection_error'.tr(),
          subline: 'common.error_generic'.tr(),
          primaryCta: 'common.retry'.tr(),
          onPrimary: onRetry,
        ),
      ],
    );
  }
}
