import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/features/missions/presentation/widgets/missions_views.dart';
import 'package:rivala/shared/primitives/hologrid_backdrop.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/coin_balance_chip.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

class MissionsScreen extends ConsumerWidget {
  const MissionsScreen({super.key});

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
              filter: V4Glass.chrome,
              child: Container(
                color: AppColors.background.withValues(alpha: 0.5),
              ),
            ),
          ),
          title: Text(
            'missions.title'.tr(),
            style: BrandTypography.display(
              color: AppColors.foreground,
              fontWeight: FontWeight.w900,
              fontSize: 24,
              letterSpacing: 1,
            ),
          ),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 12),
              child: Center(child: CoinBalanceChip()),
            ),
          ],
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            indicatorWeight: 4,
            dividerColor: Colors.transparent,
            labelColor: AppColors.primary,
            unselectedLabelColor:
                AppColors.mutedForeground.withValues(alpha: 0.5),
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 13,
              letterSpacing: 1,
            ),
            tabs: [
              Tab(text: 'missions.tab_missions'.tr()),
              Tab(text: 'missions.tab_quizzes'.tr()),
            ],
          ),
        ),
        body: const Stack(
          children: [
            // S118 Claude Design v4 — hologrid floor under the games hub.
            // .55 (not .7): the mission cards scroll over it, so the grid
            // stays an horizon and never fights the list copy.
            Positioned.fill(
              child: HologridBackdrop(opacity: 0.55, maxHeightFraction: 0.34),
            ),
            TabBarView(
              children: [
                MissionsListUhd(),
                QuizzesListUhd(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


// ─── Missions views ────────────────────────────────────────────────────

// 8 widgets (_MissionsListUhd, _WorldCupPromoBanner, _MissionCardUhd(+State),
// _UhdProgressBar, _UhdRewardChip, _QuizzesListUhd, _QuizCardUhd, _QuizHeroUhd)
// extracted to features/missions/presentation/widgets/missions_views.dart in v18.0.23.
// Public: MissionsListUhd, QuizzesListUhd.
