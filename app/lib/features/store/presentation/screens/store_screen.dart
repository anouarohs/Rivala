import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/utils/performance_utils.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/store/data/store_repository.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:flutter_animate/flutter_animate.dart';

class StoreScreen extends ConsumerWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: ArenaScaffold(
        showFieldPattern: false,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.background.withOpacity(0.82),
                  border: Border(
                    bottom: BorderSide(color: Colors.white.withOpacity(0.06)),
                  ),
                ),
              ),
            ),
          ),
          title: Row(
            children: [
              Text(
                'ARENA STORE',
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                  fontFamily: 'SpaceGrotesk',
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              _CoinsDisplay(),
            ],
          ),
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            indicatorWeight: 2,
            dividerColor: Colors.transparent,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.mutedForeground,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              fontFamily: 'Inter',
              letterSpacing: 0.5,
            ),
            tabs: const [
              Tab(text: 'COINS'),
              Tab(text: 'BADGES'),
              Tab(text: 'BOOSTERS'),
            ],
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

// ─── Coins tab ────────────────────────────────────────────────────────────────

class _CoinsTab extends StatelessWidget {
  const _CoinsTab();

  static const _packs = [
    _CoinPack(
      name: 'STARTER PACK',
      coins: 500,
      price: '\$0.99',
      badge: null,
      color: Color(0xFF78848F),
    ),
    _CoinPack(
      name: 'PRO PACK',
      coins: 3000,
      price: '\$4.99',
      badge: 'POPULAR',
      color: AppColors.primary,
    ),
    _CoinPack(
      name: 'ELITE PACK',
      coins: 10000,
      price: '\$14.99',
      badge: null,
      color: AppColors.neonPurple,
    ),
    _CoinPack(
      name: 'LEGEND PACK',
      coins: 30000,
      price: '\$39.99',
      badge: 'BEST VALUE',
      color: AppColors.divElite,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 100, 16, 120),
      itemCount: _packs.length,
      itemBuilder: (context, i) => _CoinPackCard(pack: _packs[i])
          .animate(delay: (i * 60).ms)
          .fadeIn(duration: 350.ms)
          .slideY(begin: 0.06, end: 0),
    );
  }
}

class _CoinPack {
  const _CoinPack({
    required this.name,
    required this.coins,
    required this.price,
    required this.badge,
    required this.color,
  });
  final String name;
  final int coins;
  final String price;
  final String? badge;
  final Color color;
}

class _CoinPackCard extends StatelessWidget {
  const _CoinPackCard({required this.pack});
  final _CoinPack pack;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface2.withOpacity(0.75),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: pack.color.withOpacity(0.3)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  pack.color.withOpacity(0.06),
                  Colors.transparent,
                ],
              ),
            ),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: pack.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: pack.color.withOpacity(0.25)),
                  ),
                  child: Icon(Icons.bolt_rounded, color: pack.color, size: 26),
                ),
                const SizedBox(width: 16),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            pack.name,
                            style: const TextStyle(
                              color: AppColors.foreground,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'SpaceGrotesk',
                            ),
                          ),
                          if (pack.badge != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: pack.color.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                    color: pack.color.withOpacity(0.4)),
                              ),
                              child: Text(
                                pack.badge!,
                                style: TextStyle(
                                  color: pack.color,
                                  fontSize: 7,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'JetBrainsMono',
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${pack.coins.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} COINS',
                        style: TextStyle(
                          color: AppColors.warning,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'JetBrainsMono',
                        ),
                      ),
                    ],
                  ),
                ),
                // Buy button
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pack.color,
                    foregroundColor: AppColors.background,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                  ),
                  child: Text(
                    pack.price,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                      fontFamily: 'SpaceGrotesk',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Badges tab ───────────────────────────────────────────────────────────────

class _BadgesTab extends ConsumerWidget {
  const _BadgesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncItems = ref.watch(storeItemsProvider);
    return asyncItems.when(
      data: (items) {
        final badges =
            items.where((i) => i['item_type'] == 'customization').toList();
        if (badges.isEmpty) {
          return const Center(
            child: Text(
              'Badge packs coming soon',
              style: TextStyle(color: AppColors.mutedForeground),
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 100, 16, 120),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.82,
          ),
          itemCount: badges.length,
          itemBuilder: (context, i) => _BadgePackCard(item: badges[i])
              .animate(delay: (i * 50).ms)
              .fadeIn(duration: 350.ms)
              .scale(begin: const Offset(0.95, 0.95)),
        );
      },
      loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary)),
      error: (e, _) => Center(
          child:
              Text('$e', style: const TextStyle(color: AppColors.foreground))),
    );
  }
}

class _BadgePackCard extends ConsumerWidget {
  const _BadgePackCard({required this.item});
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rarity =
        (item['metadata'] as Map<String, dynamic>?)?['rarity'] as String? ??
            'common';
    final color = _rarityColor(rarity);
    final isShimmer =
        rarity == 'epic' || rarity == 'legendary' || rarity == 'mythic';

    Widget card = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface2.withOpacity(0.75),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.4), width: 1.5),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.08), Colors.transparent],
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.12),
                blurRadius: 16,
                spreadRadius: -4,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Rarity chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  rarity.toUpperCase(),
                  style: TextStyle(
                    color: color,
                    fontSize: 7,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'JetBrainsMono',
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const Spacer(),
              Icon(Icons.auto_awesome, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                context.getLocalizedName(item, 'name').toUpperCase(),
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  fontFamily: 'SpaceGrotesk',
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _purchase(context, ref),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: AppColors.background,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 34),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.bolt_rounded, size: 13),
                      const SizedBox(width: 4),
                      Text(
                        '${item['price_coins']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          fontFamily: 'JetBrainsMono',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (isShimmer) {
      card = card.animate(onPlay: (c) => c.repeat()).shimmer(
            duration: rarity == 'mythic' ? 2.seconds : 3.seconds,
            color: color.withOpacity(0.2),
          );
    }

    return card;
  }

  Color _rarityColor(String rarity) {
    return switch (rarity.toLowerCase()) {
      'common' => const Color(0xFF78848F),
      'rare' => AppColors.accent,
      'epic' => AppColors.neonPurple,
      'legendary' => AppColors.divElite,
      'mythic' => const Color(0xFFFF6B9D),
      _ => AppColors.primary,
    };
  }

  Future<void> _purchase(BuildContext context, WidgetRef ref) async {
    try {
      final result = await ref
          .read(storeRepositoryProvider)
          .purchaseItem(item['id'] as String);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Purchased: ${result['item_name']} 🎉'),
            backgroundColor: AppColors.primary,
          ),
        );
        ref.invalidate(userInventoryProvider);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}

// ─── Boosters tab ─────────────────────────────────────────────────────────────

class _BoostersTab extends ConsumerWidget {
  const _BoostersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncItems = ref.watch(storeItemsProvider);
    return asyncItems.when(
      data: (items) {
        final boosters =
            items.where((i) => i['item_type'] == 'booster').toList();
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 100, 16, 120),
          itemCount: boosters.length,
          itemBuilder: (context, i) => _StoreItemCard(item: boosters[i])
              .animate(delay: (i * 60).ms)
              .fadeIn(duration: 350.ms)
              .slideY(begin: 0.06, end: 0),
        );
      },
      loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary)),
      error: (e, _) => Center(
          child:
              Text('$e', style: const TextStyle(color: AppColors.foreground))),
    );
  }
}

class _StoreItemCard extends ConsumerWidget {
  const _StoreItemCard({required this.item});
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = item['item_type'] as String;
    final rarity =
        (item['metadata'] as Map<String, dynamic>?)?['rarity'] as String? ??
            'common';
    final icon = type == 'booster' ? Icons.bolt_rounded : Icons.auto_awesome;
    final color = _rarityColor(rarity);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface2.withOpacity(0.75),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.3)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color.withOpacity(0.07), Colors.transparent],
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withOpacity(0.25)),
                  ),
                  child: Icon(icon, color: color, size: 22),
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
                          fontSize: 13,
                          fontFamily: 'SpaceGrotesk',
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        context.getLocalizedName(item, 'description'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () => _purchase(context, ref),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: AppColors.background,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bolt_rounded, size: 13),
                      const SizedBox(width: 3),
                      Text(
                        '${item['price_coins']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          fontFamily: 'JetBrainsMono',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _rarityColor(String rarity) {
    return switch (rarity.toLowerCase()) {
      'common' => const Color(0xFF78848F),
      'rare' => AppColors.accent,
      'epic' => AppColors.neonPurple,
      'legendary' => AppColors.divElite,
      'mythic' => const Color(0xFFFF6B9D),
      _ => AppColors.primary,
    };
  }

  Future<void> _purchase(BuildContext context, WidgetRef ref) async {
    try {
      final result = await ref
          .read(storeRepositoryProvider)
          .purchaseItem(item['id'] as String);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Purchased: ${result['item_name']} 🎉'),
            backgroundColor: AppColors.primary,
          ),
        );
        ref.invalidate(userInventoryProvider);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}

class _CoinsDisplay extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(watchCoinBalanceProvider);
    final balance = balanceAsync.valueOrNull ?? 0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.warning.withOpacity(0.10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.warning.withOpacity(0.25)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.bolt_rounded,
                  color: AppColors.warning, size: 15),
              const SizedBox(width: 5),
              Text(
                '$balance',
                style: const TextStyle(
                  color: AppColors.warning,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
