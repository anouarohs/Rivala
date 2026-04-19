import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';

/// Data class representing an Avatar available in the shop/system
class AvatarMetadata {
  const AvatarMetadata({
    required this.id,
    required this.name,
    required this.category, // 'mena', 'eu', 'latam', 'classic'
    required this.price,
    required this.rarity, // 'common', 'rare', 'epic', 'iconic'
  });

  final String id;
  final String name;
  final String category;
  final int price;
  final String rarity;
}

class AvatarRepository {
  AvatarRepository(this._client);
  final SupabaseClient _client;

  /// Fetch the list of all available avatars in the system
  /// (In a real app, this might come from a DB table, here we hardcode the 18 concepts)
  List<AvatarMetadata> getAvailableAvatars() {
    return [
      // MENA
      const AvatarMetadata(id: 'referee', name: 'L''Arbitre', category: 'mena', price: 0, rarity: 'common'),
      const AvatarMetadata(id: 'ultra_fan', name: 'Ultra Fan', category: 'mena', price: 500, rarity: 'rare'),
      const AvatarMetadata(id: 'lion_atlas', name: 'Lion de l''Atlas', category: 'mena', price: 2000, rarity: 'epic'),
      
      // EU
      const AvatarMetadata(id: 'gentleman_uk', name: 'Gentleman UK', category: 'eu', price: 1000, rarity: 'rare'),
      const AvatarMetadata(id: 'icarus_it', name: 'Icarus IT', category: 'eu', price: 1000, rarity: 'rare'),
      const AvatarMetadata(id: 'panzer_de', name: 'Panzer DE', category: 'eu', price: 1000, rarity: 'rare'),
      const AvatarMetadata(id: 'matador_es', name: 'Matador ES', category: 'eu', price: 1000, rarity: 'rare'),
      const AvatarMetadata(id: 'coq_fr', name: 'Coq FR', category: 'eu', price: 1500, rarity: 'epic'),
      
      // LATAM
      const AvatarMetadata(id: 'samba_boy', name: 'Samba Boy', category: 'latam', price: 1500, rarity: 'epic'),
      const AvatarMetadata(id: 'gaucho', name: 'Gaucho AR', category: 'latam', price: 1500, rarity: 'epic'),
      const AvatarMetadata(id: 'magician_mx', name: 'Magicien MX', category: 'latam', price: 1000, rarity: 'rare'),
      
      // Special
      const AvatarMetadata(id: 'wall_keeper', name: 'Wall Keeper', category: 'classic', price: 5000, rarity: 'iconic'),
    ];
  }

  /// Fetch user's owned avatar IDs
  Future<List<String>> getOwnedAvatars(String userId) async {
    final response = await _client
        .from('avatar_inventory')
        .select('avatar_id')
        .eq('user_id', userId);
    
    return (response as List).map((e) => e['avatar_id'] as String).toList();
  }

  /// Unlock an avatar using coins via Supabase RPC
  Future<void> unlockAvatar({
    required String userId,
    required String avatarId,
    required int price,
  }) async {
    await _client.rpc('unlock_avatar', params: {
      'u_id': userId,
      'a_id': avatarId,
      'a_price': price,
    });
  }

  /// Update active avatar in profile
  Future<void> setActiveAvatar(String userId, String avatarId) async {
    await _client.from('profiles').update({
      'avatar_id': avatarId,
    }).eq('id', userId);
  }
}

final avatarRepositoryProvider = Provider<AvatarRepository>((ref) {
  return AvatarRepository(ref.watch(supabaseClientProvider));
});

final ownedAvatarsProvider = FutureProvider.family<List<String>, String>((ref, userId) {
  return ref.watch(avatarRepositoryProvider).getOwnedAvatars(userId);
});

final profileProvider = FutureProvider.family<dynamic, String>((ref, userId) {
  return ref.watch(tipsterRepositoryProvider).getTipsterProfile(userId);
});
