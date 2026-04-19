import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/utils/performance_utils.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/store/data/store_repository.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

class StoreScreen extends ConsumerWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ArenaScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: AppColors.background.withOpacity(0.5)),
          ),
        ),
        title: Text(
          'store.title'.tr(),
          style: const TextStyle(color: AppColors.foreground, fontWeight: FontWeight.w900, fontSize: 24, fontFamily: 'SpaceGrotesk', letterSpacing: 1),
        ),
        actions: [
          _CoinsDisplay(),
        ],
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final asyncItems = ref.watch(storeItemsProvider);
          return asyncItems.when(
            data: (items) {
              final boosters = items.where((i) => i['item_type'] == 'booster').toList();
              final style = items.where((i) => i['item_type'] == 'customization').toList();

              return CustomScrollView(
                slivers: [
                  const SliverPadding(padding: EdgeInsets.only(top: 100)),
                  const SliverToBoxAdapter(child: _StoreHero()),
                  _SliverHeader(title: 'store.section_boosters'.tr()),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.8,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _StoreItemCard(item: boosters[index]),
                        childCount: boosters.length,
                      ),
                    ),
                  ),
                  _SliverHeader(title: 'store.section_customization'.tr()),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.8,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _StoreItemCard(item: style[index]),
                        childCount: style.length,
                      ),
                    ),
                  ),
                  const SliverPadding(padding: EdgeInsets.only(bottom: 120)),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
            error: (err, _) => Center(child: Text('Erreur: $err', style: const TextStyle(color: AppColors.foreground))),
          );
        },
      ),
    );
  }
}

class _StoreHero extends StatelessWidget {
  const _StoreHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        image: const DecorationImage(
          image: AssetImage('assets/images/store_hero.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [
              AppColors.background.withOpacity(0.9),
              Colors.transparent,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'store.hero_title'.tr().toUpperCase(),
              style: const TextStyle(color: AppColors.foreground, fontWeight: FontWeight.w900, fontSize: 22, fontFamily: 'SpaceGrotesk', letterSpacing: 1),
            ),
            Text(
              'store.hero_subtitle'.tr(),
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliverHeader extends StatelessWidget {
  const _SliverHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
        child: Text(
          title.toUpperCase(),
          style: const TextStyle(color: AppColors.mutedForeground, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 2, fontFamily: 'JetBrainsMono'),
        ),
      ),
    );
  }
}

class _StoreItemCard extends ConsumerWidget {
  const _StoreItemCard({required this.item});
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = item['item_type'] as String;
    final rarity = (item['metadata'] as Map<String, dynamic>?)?['rarity'] as String? ?? 'common';
    
    final icon = type == 'booster' ? Icons.bolt : Icons.auto_awesome;
    final color = _rarityColor(rarity);

    return ArenaCard(
      padding: const EdgeInsets.all(16),
      borderColor: color.withOpacity(0.4),
      glowColor: color.withOpacity(0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [color.withOpacity(0.2), Colors.transparent],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const Spacer(),
          Text(
            context.getLocalizedName(item, 'name').toUpperCase(),
            style: const TextStyle(
              color: AppColors.foreground,
              fontWeight: FontWeight.w900,
              fontSize: 14,
              fontFamily: 'SpaceGrotesk',
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.getLocalizedName(item, 'description'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _purchase(context, ref),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.foreground,
                foregroundColor: AppColors.background,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 38),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   const Icon(Icons.toll, size: 14),
                   const SizedBox(width: 6),
                   Text(
                     '${item['price_coins']}',
                     style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, fontFamily: 'JetBrainsMono'),
                   ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _rarityColor(String rarity) {
    switch (rarity.toLowerCase()) {
      case 'common': return Colors.blueGrey.shade400;
      case 'rare': return AppColors.primary;
      case 'epic': return Colors.purpleAccent;
      case 'legendary': return Colors.amber;
      case 'seasonal': return Colors.cyanAccent;
      default: return AppColors.primary;
    }
  }

  Future<void> _purchase(BuildContext context, WidgetRef ref) async {
    try {
      final result = await ref.read(storeRepositoryProvider).purchaseItem(item['id'] as String);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Achat réussi: ${result['item_name']} ! 🎉'),
            backgroundColor: AppColors.primary,
          ),
        );
        ref.invalidate(userInventoryProvider);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    }
  }
}

class _CoinsDisplay extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(watchCoinBalanceProvider);
    final balance = balanceAsync.valueOrNull ?? 0;

    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.amber.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.toll, color: Colors.amber, size: 16),
              const SizedBox(width: 4),
              Text(
                '$balance',
                style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.w900, fontSize: 13, fontFamily: 'JetBrainsMono'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
