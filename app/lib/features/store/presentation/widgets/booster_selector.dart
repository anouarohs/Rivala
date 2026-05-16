import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/store/data/store_repository.dart';

class BoosterSelector extends ConsumerWidget {
  const BoosterSelector(
      {required this.selectedItemId, required this.onSelected, super.key});
  final String? selectedItemId;
  final void Function(String? itemId, double multiplier) onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncInventory = ref.watch(userInventoryProvider);

    return asyncInventory.when(
      data: (items) {
        final boosters = items
            .where((i) => i['store_items']['item_type'] == 'booster')
            .toList();

        if (boosters.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'store.booster_empty'.tr(),
              style: const TextStyle(
                  color: AppColors.mutedForeground, fontSize: 11),
            ),
          );
        }

        return SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: boosters.length,
            itemBuilder: (context, index) {
              final inv = boosters[index];
              final item = inv['store_items'];
              final itemId = inv['id']; // inventory item id
              final isSelected = selectedItemId == itemId;
              final multiplier =
                  (item['metadata']['multiplier'] as num).toDouble();

              return GestureDetector(
                onTap: () {
                  if (isSelected) {
                    onSelected(null, 1);
                  } else {
                    onSelected(itemId as String?, multiplier);
                  }
                },
                child: Container(
                  width: 80,
                  margin: const EdgeInsetsDirectional.only(end: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : AppColors.surface2,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.surfaceHover,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bolt,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.mutedForeground),
                      const SizedBox(height: 4),
                      Text(
                        'x$multiplier',
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.foreground,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Qte: ${inv['quantity']}',
                        style: const TextStyle(
                            color: AppColors.mutedForeground, fontSize: 9),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const SizedBox(
          height: 100, child: Center(child: CircularProgressIndicator())),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
