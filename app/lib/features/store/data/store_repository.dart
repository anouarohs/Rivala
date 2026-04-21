import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StoreRepository {
  StoreRepository(this._supabase);
  final SupabaseClient _supabase;

  // -- STORE --

  Future<List<Map<String, dynamic>>> getStoreItems() async {
    final response = await _supabase
        .from('store_items')
        .select()
        .eq('is_active', true)
        .order('sort_order');

    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>> purchaseItem(String itemId) async {
    final response = await _supabase.rpc<Map<String, dynamic>>(
      'purchase_store_item_v1',
      params: {
        'p_item_id': itemId,
      },
    );
    return response;
  }

  // -- INVENTORY --

  Future<List<Map<String, dynamic>>> getInventory(String userId) async {
    final response = await _supabase
        .from('user_inventory')
        .select('*, store_items(*)')
        .eq('user_id', userId)
        .order('acquired_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>> applyBooster(
    String predictionId,
    String inventoryItemId,
  ) async {
    final response = await _supabase.rpc<Map<String, dynamic>>(
      'apply_booster_v1',
      params: {
        'p_prediction_id': predictionId,
        'p_inventory_item_id': inventoryItemId,
      },
    );
    return response;
  }
}

final storeRepositoryProvider = Provider<StoreRepository>((ref) {
  return StoreRepository(ref.watch(supabaseClientProvider));
});

final storeItemsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(storeRepositoryProvider).getStoreItems();
});

final userInventoryProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(storeRepositoryProvider).getInventory(user.id);
});

