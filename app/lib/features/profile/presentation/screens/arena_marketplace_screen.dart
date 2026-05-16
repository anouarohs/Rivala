import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/data/avatar_repository.dart';
import 'package:rivala/features/profile/presentation/widgets/pack_opening_dialog.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';

final marketTabProvider = StateProvider<int>((ref) => 0);

class ArenaMarketplaceScreen extends ConsumerWidget {
  const ArenaMarketplaceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(marketTabProvider);
    final balanceAsync = ref.watch(watchCoinBalanceProvider);
    final balance = balanceAsync.valueOrNull ?? 0;

    return ArenaScaffold(
      showBackButton: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'ARENA MARKETPLACE',
          style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 18,
              fontFamily: 'SpaceGrotesk',
              letterSpacing: 2),
        ),
        actions: [
          _MarketCoinChip(balance: balance),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          // Tab Selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _MarketTabItem(
                    label: 'PACKS', index: 0, activeIndex: activeTab),
                const SizedBox(width: 16),
                _MarketTabItem(
                    label: 'LIMITED', index: 1, activeIndex: activeTab),
              ],
            ),
          ),

          Expanded(
            child: activeTab == 0
                ? const _BoosterPacksGrid()
                : const _LimitedSeriesGrid(),
          ),
        ],
      ),
    );
  }
}

class _BoosterPacksGrid extends ConsumerWidget {
  const _BoosterPacksGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packs = ref.watch(avatarRepositoryProvider).getAvailablePacks();

    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1,
        childAspectRatio: 2.2,
        mainAxisSpacing: 20,
      ),
      itemCount: packs.length,
      itemBuilder: (context, index) {
        final pack = packs[index];
        return _BoosterPackCard(pack: pack)
            .animate()
            .fadeIn(delay: (index * 100).ms)
            .slideY(begin: 0.1, end: 0);
      },
    );
  }
}

class _BoosterPackCard extends ConsumerWidget {
  const _BoosterPackCard({required this.pack});
  final BoosterPack pack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _getPackColor(pack.rarity);

    return GestureDetector(
      onTap: () => _openPack(context, ref, pack),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface2.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.4)),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.05), blurRadius: 20)
          ],
        ),
        child: Row(
          children: [
            // Pack Image / Icon
            Container(
              width: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withValues(alpha: 0.2), Colors.transparent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Icon(Icons.inventory_2, size: 48, color: color)
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                        duration: 2.seconds,
                        begin: const Offset(1, 1),
                        end: const Offset(1.1, 1.1)),
              ),
            ),
            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      pack.rarity.toUpperCase(),
                      style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                          fontFamily: 'JetBrainsMono'),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pack.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'SpaceGrotesk'),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      pack.description,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 11),
                      maxLines: 2,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(Icons.toll,
                            color: AppColors.primary, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          '${pack.price}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              fontFamily: 'JetBrainsMono'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getPackColor(String rarity) {
    return switch (rarity) {
      'legend' => AppColors.goldIconic,
      'elite' => AppColors.rarityEpicAlt,
      _ => AppColors.primary,
    };
  }

  Future<void> _openPack(
      BuildContext context, WidgetRef ref, BoosterPack pack) async {
    unawaited(
      showDialog<void>(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.95),
        builder: (context) => PackOpeningDialog(pack: pack),
      ),
    );
  }
}

class _LimitedSeriesGrid extends ConsumerWidget {
  const _LimitedSeriesGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avatars = ref.watch(avatarRepositoryProvider).getAvailableAvatars();
    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: avatars.length,
      itemBuilder: (context, index) => _LimitedItemCard(avatar: avatars[index]),
    );
  }
}

class _LimitedItemCard extends StatelessWidget {
  const _LimitedItemCard({required this.avatar});
  final AvatarMetadata avatar;

  @override
  Widget build(BuildContext context) {
    return ArenaCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_circle,
              size: 48, color: avatar.auraColor.withValues(alpha: 0.5)),
          const SizedBox(height: 12),
          Text(avatar.name,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.toll, size: 12, color: AppColors.primary),
              const SizedBox(width: 4),
              Text('${avatar.price}',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}

// Support Widgets
class _MarketTabItem extends ConsumerWidget {
  const _MarketTabItem(
      {required this.label, required this.index, required this.activeIndex});
  final String label;
  final int index;
  final int activeIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = index == activeIndex;
    return GestureDetector(
      onTap: () => ref.read(marketTabProvider.notifier).state = index,
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.white24,
              fontWeight: FontWeight.w900,
              fontSize: 12,
              letterSpacing: 2,
              fontFamily: 'SpaceGrotesk',
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 2,
            decoration: BoxDecoration(
              color: isActive ? AppColors.primary : Colors.transparent,
              boxShadow: isActive
                  ? [
                      BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          blurRadius: 4)
                    ]
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketCoinChip extends StatelessWidget {
  const _MarketCoinChip({required this.balance});
  final int balance;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.toll, color: AppColors.primary, size: 14),
          const SizedBox(width: 8),
          Text(
            '$balance',
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 13,
                fontFamily: 'JetBrainsMono'),
          ),
        ],
      ),
    );
  }
}
