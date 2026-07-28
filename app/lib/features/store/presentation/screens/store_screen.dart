import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/store/presentation/widgets/store_widgets.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

class StoreScreen extends ConsumerWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: ArenaScaffold(
        showFieldPattern: false,
        appBar: AppBar(
          toolbarHeight: 76,
          backgroundColor: Colors.transparent,
          elevation: 0,
          titleSpacing: 16,
          flexibleSpace: ClipRect(
            child: BackdropFilter(
              filter: V4Glass.chrome,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.background.withValues(alpha: 0.82),
                  border: Border(
                    bottom:
                        BorderSide(color: Colors.white.withValues(alpha: 0.06)),
                  ),
                ),
              ),
            ),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'store.title'.tr(),
                style: BrandTypography.display(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'store.hero_subtitle'.tr(),
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 12,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
          actions: const [
            Padding(
              padding: EdgeInsetsDirectional.only(end: 16),
              child: Center(child: StoreCoinsDisplay()),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TabBar(
                indicatorColor: AppColors.primary,
                dividerColor: Colors.transparent,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.mutedForeground,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  fontFamily: 'Inter',
                  letterSpacing: 0.5,
                ),
                tabs: [
                  Tab(text: 'store.tab.coins'.tr()),
                  Tab(text: 'store.tab.badges'.tr()),
                  Tab(text: 'store.tab.boosters'.tr()),
                ],
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            StoreCoinsTab(),
            StoreBadgesTab(),
            StoreBoostersTab(),
          ],
        ),
      ),
    );
  }
}


// ─── Widgets ──────────────────────────────────────────────────────────────

// 14 widgets (3 tab content + 1 coins display + 10 internal helpers)
// previously inlined here extracted to
// features/store/presentation/widgets/store_widgets.dart in v18.0.14
// (pure cut, no behavioural change). Public classes now:
// StoreCoinsTab, StoreBadgesTab, StoreBoostersTab, StoreCoinsDisplay.
