import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/store/data/store_repository.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncInventory = ref.watch(userInventoryProvider);

    // S100 Floodlight Material — aurora + grain via ArenaScaffold; the
    // app bar goes transparent so the backdrop reads through the chrome.
    return ArenaScaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'inventory.title'.tr(),
          style: const TextStyle(
              color: AppColors.foreground, fontWeight: FontWeight.bold),
        ),
      ),
      body: asyncInventory.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.inventory_2_outlined,
                      color: AppColors.mutedForeground, size: 64),
                  const SizedBox(height: 16),
                  Text(
                    'inventory.empty'.tr(),
                    style: const TextStyle(
                        color: AppColors.mutedForeground, fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => context.pushReplacement('/profile/store'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.black),
                    child: Text('inventory.go_to_store'.tr()),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final inv = items[index];
              final item = inv['store_items'] as Map<String, dynamic>;
              final type = item['item_type'] as String;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.surfaceHover),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (type == 'booster' ? AppColors.roleVerified : AppColors.goldBrand)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        type == 'booster' ? Icons.bolt : Icons.auto_awesome,
                        color: type == 'booster' ? AppColors.roleVerified : AppColors.goldBrand,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.getLocalizedName(item, 'name'),
                            style: const TextStyle(
                                color: AppColors.foreground,
                                fontWeight: FontWeight.bold),
                          ),
                          Text(
                            context.getLocalizedName(item, 'description'),
                            style: const TextStyle(
                                color: AppColors.mutedForeground, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surface3,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'x${inv['quantity']}',
                        style: const TextStyle(
                            color: AppColors.foreground,
                            fontWeight: FontWeight.bold,
                            fontSize: 13),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, _) => const EmptyStateWidget(
            icon: Icons.inventory_2_outlined,
            title: 'Oops!',
            subtitle: 'Unable to load inventory. Pull to retry.'),
      ),
    );
  }
}
