import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/models/coin_pack.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/iap_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/store/data/iap_repository.dart';
import 'package:rivala/features/store/data/store_repository.dart';
import 'package:rivala/features/store/presentation/widgets/purchase_overlay.dart';
import 'package:rivala/features/store/presentation/widgets/store_pack_opening_dialog.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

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
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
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
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                  fontFamily: 'SpaceGrotesk',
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
              child: Center(child: _CoinsDisplay()),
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
            _CoinsTab(),
            _BadgesTab(),
            _BoostersTab(),
          ],
        ),
      ),
    );
  }
}

class _CoinsTab extends ConsumerWidget {
  const _CoinsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packsAsync = ref.watch(coinPacksProvider);

    return packsAsync.when(
      data: (packs) {
        if (packs.isEmpty) return const _CoinsUnavailable();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
          children: [
            _StoreIntro(
              eyebrow: 'store.section_coins'.tr(),
              title: 'store.coin_intro_title'.tr(),
              subtitle: 'store.coin_intro_subtitle'.tr(),
              note: 'store.virtual_disclaimer'.tr(),
              icon: Icons.flash_on_rounded,
              accent: AppColors.warning,
            ),
            const SizedBox(height: 20),
            ...List.generate(
              packs.length,
              (index) => _CoinPackCard(pack: packs[index])
                  .animate(delay: (index * 70).ms)
                  .fadeIn(duration: 350.ms)
                  .slideY(begin: 0.05, end: 0, duration: 350.ms),
            ),
            const SizedBox(height: 20),
            const _RestoreFooter(),
          ],
        );
      },
      loading: () => ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
        children: [
          _StoreIntro(
            eyebrow: 'store.section_coins'.tr(),
            title: 'store.coin_intro_title'.tr(),
            subtitle: 'store.coin_intro_subtitle'.tr(),
            note: 'store.virtual_disclaimer'.tr(),
            icon: Icons.flash_on_rounded,
            accent: AppColors.warning,
          ),
          const SizedBox(height: 20),
          ...List.generate(
            4,
            (_) => const Padding(
              padding: EdgeInsets.only(bottom: 14),
              child: ShimmerCard(height: 132),
            ),
          ),
        ],
      ),
      error: (_, __) => const _CoinsUnavailable(),
    );
  }
}

class _CoinsUnavailable extends StatelessWidget {
  const _CoinsUnavailable();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
      children: [
        _StoreIntro(
          eyebrow: 'store.section_coins'.tr(),
          title: 'store.coin_intro_title'.tr(),
          subtitle: 'store.coin_intro_subtitle'.tr(),
          note: 'store.virtual_disclaimer'.tr(),
          icon: Icons.flash_on_rounded,
          accent: AppColors.warning,
        ),
        const SizedBox(height: 24),
        EmptyStateWidget(
          icon: Icons.storefront_outlined,
          title: 'store.unavailable.title'.tr(),
          subtitle: 'store.unavailable.subtitle'.tr(),
        ),
        const SizedBox(height: 20),
        const _RestoreFooter(),
      ],
    );
  }
}

class _RestoreFooter extends ConsumerWidget {
  const _RestoreFooter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: TextButton.icon(
        onPressed: () async {
          await HapticFeedback.selectionClick();
          await ref.read(iapServiceProvider).restorePurchases();
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('store.restore.success'.tr())),
          );
        },
        icon: const Icon(
          Icons.restore_rounded,
          color: AppColors.mutedForeground,
          size: 18,
        ),
        label: Text(
          'store.restore.cta'.tr(),
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
          ),
        ),
      ),
    );
  }
}

enum _CoinPackBadge { popular, bestValue }

class _CoinPackCard extends ConsumerWidget {
  const _CoinPackCard({required this.pack});

  final CoinPack pack;

  _CoinPackBadge? get _badge {
    if (pack.isBestValue) return _CoinPackBadge.bestValue;
    if (pack.isPopular) return _CoinPackBadge.popular;
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badge = _badge;
    final borderColor = switch (badge) {
      _CoinPackBadge.popular => AppColors.warning.withValues(alpha: 0.32),
      _CoinPackBadge.bestValue => AppColors.divElite.withValues(alpha: 0.32),
      null => AppColors.border,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.20),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showOfferSheet(context, ref),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.26),
                      ),
                    ),
                    child: const Icon(
                      Icons.bolt_rounded,
                      color: AppColors.warning,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              pack.title.toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.foreground,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'SpaceGrotesk',
                              ),
                            ),
                            if (badge != null)
                              _StoreBadgeChip(
                                label: badge == _CoinPackBadge.popular
                                    ? 'store.popular_badge'.tr()
                                    : 'store.best_value_badge'.tr(),
                                color: badge == _CoinPackBadge.popular
                                    ? AppColors.warning
                                    : AppColors.divElite,
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${_formatNumber(pack.totalCoins)} COINS',
                          style: const TextStyle(
                            color: AppColors.warning,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'JetBrainsMono',
                            letterSpacing: -0.6,
                          ),
                        ),
                        if (pack.hasBonus) ...[
                          const SizedBox(height: 4),
                          Text(
                            'store.bonus_label'.tr(
                              namedArgs: {'n': '${pack.bonusCoins}'},
                            ),
                            style: const TextStyle(
                              color: AppColors.profit,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Text(
                          pack.description,
                          style: const TextStyle(
                            color: AppColors.mutedForeground,
                            fontSize: 13,
                            height: 1.35,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        pack.price,
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'JetBrainsMono',
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Icon(
                        Icons.arrow_outward_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'store.virtual_disclaimer'.tr(),
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 10,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showOfferSheet(BuildContext context, WidgetRef ref) async {
    await HapticFeedback.lightImpact();
    if (!context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => _CoinPackInfoSheet(pack: pack),
    );
  }
}

class _CoinPackInfoSheet extends ConsumerWidget {
  const _CoinPackInfoSheet({required this.pack});

  final CoinPack pack;

  Future<void> _onBuy(BuildContext context, WidgetRef ref) async {
    final iap = ref.read(iapServiceProvider);
    Navigator.of(context).pop();

    final overlayFuture = PurchaseOverlay.show(
      context,
      updates: iap.updates,
      expectedCoins: pack.totalCoins,
    );

    await iap.buyConsumable(pack.productDetails);

    final result = await overlayFuture;
    if (!context.mounted) return;

    if (result?.status == IapPurchaseStatus.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('store.purchase_success'.tr())),
      );
    } else if (result?.status == IapPurchaseStatus.error) {
      final msg =
          result?.error?.localizedMessage ?? 'store.purchase.error_retry'.tr();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            decoration: BoxDecoration(
              color: AppColors.surface3.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.30),
                          ),
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: AppColors.warning,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pack.title.toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.foreground,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'SpaceGrotesk',
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_formatNumber(pack.totalCoins)} COINS',
                              style: const TextStyle(
                                color: AppColors.warning,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'JetBrainsMono',
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        pack.price,
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'JetBrainsMono',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    pack.description,
                    style: const TextStyle(
                      color: AppColors.secondaryForeground,
                      fontSize: 14,
                      height: 1.45,
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'store.virtual_disclaimer'.tr(),
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 10,
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.background,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => _onBuy(context, ref),
                      child: Text(
                        'store.buy_for'.tr(namedArgs: {'price': pack.price}),
                        style: const TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgesTab extends ConsumerWidget {
  const _BadgesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(storeItemsProvider);

    return itemsAsync.when(
      data: (items) {
        final badges = items
            .where((item) => item['item_type'] == 'customization')
            .toList(growable: false);

        if (badges.isEmpty) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
            children: [
              _StoreIntro(
                eyebrow: 'store.section_badges'.tr(),
                title: 'store.badges_intro_title'.tr(),
                subtitle: 'store.badges_intro_subtitle'.tr(),
                note: 'store.virtual_disclaimer'.tr(),
                icon: Icons.workspace_premium_rounded,
                accent: AppColors.divElite,
              ),
              const SizedBox(height: 24),
              EmptyStateWidget(
                icon: Icons.workspace_premium_outlined,
                title: 'store.badge_empty_title'.tr(),
                subtitle: 'store.badge_empty_subtitle'.tr(),
              ),
            ],
          );
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                child: _StoreIntro(
                  eyebrow: 'store.section_badges'.tr(),
                  title: 'store.badges_intro_title'.tr(),
                  subtitle: 'store.badges_intro_subtitle'.tr(),
                  note: 'store.collection_note'.tr(),
                  icon: Icons.workspace_premium_rounded,
                  accent: AppColors.divElite,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _BadgePackCard(item: badges[index])
                      .animate(delay: (index * 60).ms)
                      .fadeIn(duration: 320.ms)
                      .scale(
                        begin: const Offset(0.97, 0.97),
                        end: const Offset(1, 1),
                        duration: 320.ms,
                      ),
                  childCount: badges.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
              ),
            ),
          ],
        );
      },
      loading: () => ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
        children: [
          _StoreIntro(
            eyebrow: 'store.section_badges'.tr(),
            title: 'store.badges_intro_title'.tr(),
            subtitle: 'store.badges_intro_subtitle'.tr(),
            note: 'store.collection_note'.tr(),
            icon: Icons.workspace_premium_rounded,
            accent: AppColors.divElite,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(
              4,
              (_) => const SizedBox(
                width: 160,
                child: ShimmerCard(height: 212),
              ),
            ),
          ),
        ],
      ),
      error: (_, __) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
        children: [
          _StoreIntro(
            eyebrow: 'store.section_badges'.tr(),
            title: 'store.badges_intro_title'.tr(),
            subtitle: 'store.badges_intro_subtitle'.tr(),
            note: 'store.collection_note'.tr(),
            icon: Icons.workspace_premium_rounded,
            accent: AppColors.divElite,
          ),
          const SizedBox(height: 24),
          EmptyStateWidget(
            icon: Icons.wifi_off_rounded,
            title: 'store.badge_empty_title'.tr(),
            subtitle: 'store.error_generic'.tr(),
          ),
        ],
      ),
    );
  }
}

class _BadgePackCard extends ConsumerWidget {
  const _BadgePackCard({required this.item});

  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rarity = _StoreRarity.fromItem(item);
    final localizedName = context.getLocalizedName(item, 'name');
    final localizedDescription = _storeDescription(context, item);
    final priceCoins = (item['price_coins'] as num? ?? 0).toInt();
    final content = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _StoreBadgeChip(
                label: rarity.label.toUpperCase(),
                color: rarity.color,
              ),
              const Spacer(),
              if (item['is_limited'] == true)
                const _StoreBadgeChip(
                  label: 'LIMITED',
                  color: AppColors.loss,
                ),
            ],
          ),
          const Spacer(),
          Center(
            child: Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: rarity.color.withValues(alpha: 0.12),
                border: Border.all(
                  color: rarity.color.withValues(alpha: 0.28),
                ),
              ),
              child: Icon(
                Icons.workspace_premium_rounded,
                color: rarity.color,
                size: 32,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            localizedName.toUpperCase(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.foreground,
              fontWeight: FontWeight.w700,
              fontSize: 13,
              height: 1.2,
              fontFamily: 'SpaceGrotesk',
            ),
          ),
          const SizedBox(height: 6),
          Text(
            localizedDescription,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 11,
              height: 1.35,
              fontFamily: 'Inter',
            ),
          ),
          const Spacer(),
          Row(
            children: [
              const Icon(
                Icons.bolt_rounded,
                color: AppColors.warning,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                _formatNumber(priceCoins),
                style: const TextStyle(
                  color: AppColors.warning,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                minimumSize: const Size.fromHeight(40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => _purchase(context, ref, rarity, localizedName),
              child: Text(
                'store.unlock'.tr(),
                style: const TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'store.virtual_disclaimer'.tr(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 9,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );

    final wrapped = _RarityFrame(rarity: rarity, child: content);

    if (rarity == _StoreRarity.epic) {
      return wrapped
          .animate(onPlay: (controller) => controller.repeat())
          .shimmer(
            duration: 4.seconds,
            color: AppColors.neonPurple.withValues(alpha: 0.18),
          );
    }

    if (rarity == _StoreRarity.legendary) {
      return wrapped
          .animate(onPlay: (controller) => controller.repeat())
          .shimmer(
            duration: 2.seconds,
            color: AppColors.divElite.withValues(alpha: 0.22),
          );
    }

    return wrapped;
  }

  Future<void> _purchase(
    BuildContext context,
    WidgetRef ref,
    _StoreRarity rarity,
    String localizedName,
  ) async {
    await HapticFeedback.mediumImpact();

    try {
      final result = await ref
          .read(storeRepositoryProvider)
          .purchaseItem(item['id'] as String);

      ref
        ..invalidate(userInventoryProvider)
        ..invalidate(coinBalanceProvider);

      if (!context.mounted) return;

      await showDialog<void>(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.55),
        builder: (_) => StorePackOpeningDialog(
          title: localizedName,
          rarityLabel: rarity.label.toUpperCase(),
          description: _storeDescription(context, item),
          priceCoins: (item['price_coins'] as num? ?? 0).toInt(),
          accentColor: rarity.color,
          icon: Icons.workspace_premium_rounded,
        ),
      );

      if (!context.mounted) return;

      final itemName = result['item_name'] as String? ?? localizedName;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${'store.purchase_success'.tr()}: $itemName'),
          backgroundColor: AppColors.primary,
        ),
      );
    } on Object catch (error) {
      if (!context.mounted) return;

      final message = error.toString().contains('Insufficient coins')
          ? 'store.error_insufficient'.tr()
          : 'store.error_generic'.tr();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.loss,
        ),
      );
    }
  }
}

class _BoostersTab extends ConsumerWidget {
  const _BoostersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(storeItemsProvider);

    return itemsAsync.when(
      data: (items) {
        final boosters = items
            .where((item) => item['item_type'] == 'booster')
            .toList(growable: false);

        if (boosters.isEmpty) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
            children: [
              _StoreIntro(
                eyebrow: 'store.section_boosters'.tr(),
                title: 'store.boosters_intro_title'.tr(),
                subtitle: 'store.boosters_intro_subtitle'.tr(),
                note: 'store.boosters_note'.tr(),
                icon: Icons.hexagon_rounded,
                accent: AppColors.primary,
              ),
              const SizedBox(height: 24),
              EmptyStateWidget(
                icon: Icons.flash_off_rounded,
                title: 'store.booster_empty_title'.tr(),
                subtitle: 'store.booster_empty'.tr(),
              ),
            ],
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
          itemCount: boosters.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: _StoreIntro(
                  eyebrow: 'store.section_boosters'.tr(),
                  title: 'store.boosters_intro_title'.tr(),
                  subtitle: 'store.boosters_intro_subtitle'.tr(),
                  note: 'store.boosters_note'.tr(),
                  icon: Icons.hexagon_rounded,
                  accent: AppColors.primary,
                ),
              );
            }

            final item = boosters[index - 1];
            return _BoosterCard(item: item)
                .animate(delay: ((index - 1) * 70).ms)
                .fadeIn(duration: 350.ms)
                .slideY(begin: 0.05, end: 0, duration: 350.ms);
          },
        );
      },
      loading: () => ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
        children: [
          _StoreIntro(
            eyebrow: 'store.section_boosters'.tr(),
            title: 'store.boosters_intro_title'.tr(),
            subtitle: 'store.boosters_intro_subtitle'.tr(),
            note: 'store.boosters_note'.tr(),
            icon: Icons.hexagon_rounded,
            accent: AppColors.primary,
          ),
          const SizedBox(height: 16),
          const ShimmerCard(height: 96),
          const ShimmerCard(height: 96),
          const ShimmerCard(height: 96),
        ],
      ),
      error: (_, __) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
        children: [
          _StoreIntro(
            eyebrow: 'store.section_boosters'.tr(),
            title: 'store.boosters_intro_title'.tr(),
            subtitle: 'store.boosters_intro_subtitle'.tr(),
            note: 'store.boosters_note'.tr(),
            icon: Icons.hexagon_rounded,
            accent: AppColors.primary,
          ),
          const SizedBox(height: 24),
          EmptyStateWidget(
            icon: Icons.wifi_off_rounded,
            title: 'store.booster_empty_title'.tr(),
            subtitle: 'store.error_generic'.tr(),
          ),
        ],
      ),
    );
  }
}

class _BoosterCard extends ConsumerWidget {
  const _BoosterCard({required this.item});

  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final multiplier =
        ((item['metadata'] as Map<String, dynamic>?)?['multiplier'] as num?)
                ?.toDouble() ??
            1.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.24),
              ),
            ),
            child: Center(
              child: Text(
                'x${multiplier.toStringAsFixed(multiplier.truncateToDouble() == multiplier ? 0 : 2)}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.getLocalizedName(item, 'name').toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    fontFamily: 'SpaceGrotesk',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _storeDescription(context, item),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                    height: 1.35,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'store.virtual_disclaimer'.tr(),
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 9,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    size: 14,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatNumber((item['price_coins'] as num? ?? 0).toInt()),
                    style: const TextStyle(
                      color: AppColors.warning,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'JetBrainsMono',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  minimumSize: const Size(0, 38),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _purchase(context, ref),
                child: Text(
                  'store.unlock'.tr(),
                  style: const TextStyle(
                    fontFamily: 'SpaceGrotesk',
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _purchase(BuildContext context, WidgetRef ref) async {
    await HapticFeedback.mediumImpact();

    try {
      await ref
          .read(storeRepositoryProvider)
          .purchaseItem(item['id'] as String);
      ref
        ..invalidate(userInventoryProvider)
        ..invalidate(coinBalanceProvider);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('store.purchase_success'.tr()),
          backgroundColor: AppColors.primary,
        ),
      );
    } on Object catch (error) {
      if (!context.mounted) return;
      final message = error.toString().contains('Insufficient coins')
          ? 'store.error_insufficient'.tr()
          : 'store.error_generic'.tr();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.loss,
        ),
      );
    }
  }
}

class _StoreIntro extends StatelessWidget {
  const _StoreIntro({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.note,
    required this.icon,
    required this.accent,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String note;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: TextStyle(
            color: accent,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            fontFamily: 'Inter',
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 24,
                      height: 1.05,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'SpaceGrotesk',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.secondaryForeground,
                      fontSize: 14,
                      height: 1.45,
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    note,
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 10,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: accent.withValues(alpha: 0.25)),
              ),
              child: Icon(icon, color: accent, size: 28),
            ),
          ],
        ),
      ],
    );
  }
}

class _StoreBadgeChip extends StatelessWidget {
  const _StoreBadgeChip({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 8,
          fontWeight: FontWeight.w700,
          fontFamily: 'JetBrainsMono',
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

enum _StoreRarity {
  common,
  rare,
  epic,
  legendary,
  mythic;

  static _StoreRarity fromItem(Map<String, dynamic> item) {
    final metadata = item['metadata'] as Map<String, dynamic>?;
    final raw = (metadata?['rarity'] as String? ?? 'common').toLowerCase();

    return switch (raw) {
      'rare' => _StoreRarity.rare,
      'epic' => _StoreRarity.epic,
      'legendary' => _StoreRarity.legendary,
      'mythic' => _StoreRarity.mythic,
      _ => _StoreRarity.common,
    };
  }

  Color get color => switch (this) {
        _StoreRarity.common => AppColors.divRookie,
        _StoreRarity.rare => AppColors.divStarter,
        _StoreRarity.epic => AppColors.neonPurple,
        _StoreRarity.legendary => AppColors.divElite,
        _StoreRarity.mythic => AppColors.rarityMythicGold,
      };

  String get label => switch (this) {
        _StoreRarity.common => 'COMMON',
        _StoreRarity.rare => 'RARE',
        _StoreRarity.epic => 'EPIC',
        _StoreRarity.legendary => 'LEGENDARY',
        _StoreRarity.mythic => 'MYTHIC',
      };
}

class _RarityFrame extends StatelessWidget {
  const _RarityFrame({
    required this.rarity,
    required this.child,
  });

  final _StoreRarity rarity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (rarity == _StoreRarity.mythic) {
      return _AnimatedGradientFrame(
        radius: 18,
        colors: const [
          AppColors.rarityMythicGold,
          AppColors.divElite,
          AppColors.neonPurple,
          AppColors.rarityMythicGold,
        ],
        child: child,
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: rarity.color.withValues(
            alpha: rarity == _StoreRarity.common ? 0.22 : 0.40,
          ),
          width: rarity == _StoreRarity.rare ? 1.5 : 1.2,
        ),
        boxShadow: rarity == _StoreRarity.legendary
            ? [
                BoxShadow(
                  color: AppColors.divElite.withValues(alpha: 0.12),
                  blurRadius: 18,
                  spreadRadius: -4,
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}

class _AnimatedGradientFrame extends StatefulWidget {
  const _AnimatedGradientFrame({
    required this.child,
    required this.colors,
    required this.radius,
  });

  final Widget child;
  final List<Color> colors;
  final double radius;

  @override
  State<_AnimatedGradientFrame> createState() => _AnimatedGradientFrameState();
}

class _AnimatedGradientFrameState extends State<_AnimatedGradientFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: SweepGradient(
                      colors: widget.colors,
                      transform:
                          GradientRotation(_controller.value * 6.28318530718),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(1.5),
                  child: widget.child,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CoinsDisplay extends ConsumerStatefulWidget {
  const _CoinsDisplay();

  @override
  ConsumerState<_CoinsDisplay> createState() => _CoinsDisplayState();
}

class _CoinsDisplayState extends ConsumerState<_CoinsDisplay> {
  int _from = 0;
  int _to = 0;

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(watchCoinBalanceProvider).valueOrNull ?? 0;
    if (balance != _to) {
      _from = _to;
      _to = balance;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface2.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.warning.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.bolt_rounded,
                color: AppColors.warning,
                size: 15,
              ),
              const SizedBox(width: 5),
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: _from, end: _to),
                duration: const Duration(milliseconds: 600),
                builder: (context, value, _) => Text(
                  _formatNumber(value),
                  style: const TextStyle(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _storeDescription(BuildContext context, Map<String, dynamic> item) {
  final localized = context.getLocalizedName(item, 'description');
  if (localized.isNotEmpty) return localized;

  final metadata = item['metadata'] as Map<String, dynamic>?;
  final type = item['item_type'] as String? ?? '';

  if (type == 'booster') {
    final multiplier = (metadata?['multiplier'] as num?)?.toDouble();
    if (multiplier != null) {
      return 'x${multiplier.toStringAsFixed(multiplier.truncateToDouble() == multiplier ? 0 : 2)} ${'store.booster_fallback'.tr()}';
    }
    return 'store.booster_fallback'.tr();
  }

  if (type == 'customization') {
    return 'store.badge_fallback'.tr();
  }

  return 'store.error_generic'.tr();
}

String _formatNumber(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();

  for (var index = 0; index < digits.length; index++) {
    final char = digits[digits.length - index - 1];
    if (index > 0 && index % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(char);
  }

  final reversed = buffer.toString().split('').reversed.join();
  return value < 0 ? '-$reversed' : reversed;
}
