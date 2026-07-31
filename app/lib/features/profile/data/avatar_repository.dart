import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/core/demo/demo_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rivala/core/models/tipster_profile.dart';

/// Data class representing a Booster Pack in the marketplace
class BoosterPack {
  const BoosterPack({
    required this.id,
    required this.name,
    required this.price,
    required this.imageAsset,
    required this.rarity, // 'classic', 'elite', 'legend'
    required this.description,
  });

  final String id;
  final String name;
  final int price;
  final String imageAsset;
  final String rarity;
  final String description;
}

/// Data class representing an Avatar available in the shop/system
class AvatarMetadata {
  const AvatarMetadata({
    required this.id,
    required this.name,
    required this.category, // 'mena', 'eu', 'latam', 'classic'
    required this.price,
    required this.rarity, // 'common', 'rare', 'epic', 'iconic'
    required this.description,
  });

  final String id;
  final String name;
  final String category;
  final int price;
  final String rarity;
  final String description;

  Color get auraColor {
    return switch (rarity) {
      'mythic' => AppColors.rarityMythicPink, // Neon Pink/Purple
      'iconic' => AppColors.goldIconic, // Gold
      'epic' => AppColors.rarityEpicAlt, // Purple
      'rare' => AppColors.rarityRare, // Blue
      _ => AppColors.rarityCommon, // Common
    };
  }
}

class AvatarRepository {
  AvatarRepository(this._client);
  final SupabaseClient _client;

  /// Fetch the list of all available avatars in the system.
  ///
  /// S114 (D11) — the prices below are a DISPLAY MIRROR of the server
  /// catalog (`cosmetics`, seeded in migration 0157 with these exact
  /// values). The server debits its catalog price and ignores the client's;
  /// before 0157, `referee` displayed FREE but the price floor debited 500.
  /// Change a price → change it in a migration first, then here.
  List<AvatarMetadata> getAvailableAvatars() {
    return [
      // MENA
      const AvatarMetadata(
          id: 'referee',
          name: 'L' 'Arbitre',
          category: 'mena',
          price: 0,
          rarity: 'common',
          description: 'Le gardien des règles de l' 'Arène.'),
      const AvatarMetadata(
          id: 'ultra_fan',
          name: 'Ultra Fan',
          category: 'mena',
          price: 500,
          rarity: 'rare',
          description: 'Le cœur battant des tribunes Rivala.'),
      const AvatarMetadata(
          id: 'lion_atlas',
          name: 'Lion de l' 'Atlas',
          category: 'mena',
          price: 2000,
          rarity: 'epic',
          description: 'La puissance et la fierté du Maghreb.'),

      // EU
      const AvatarMetadata(
          id: 'gentleman_uk',
          name: 'Gentleman UK',
          category: 'eu',
          price: 1000,
          rarity: 'rare',
          description: 'L' 'élégance tactique à l' 'anglaise.'),
      const AvatarMetadata(
          id: 'coq_fr',
          name: 'Coq FR',
          category: 'eu',
          price: 1500,
          rarity: 'epic',
          description: 'Le prestige et le panache tricolore.'),

      // Special
      const AvatarMetadata(
          id: 'wall_keeper',
          name: 'Wall Keeper',
          category: 'classic',
          price: 5000,
          rarity: 'iconic',
          description: 'Le protecteur légendaire du temple Rivala.'),
      const AvatarMetadata(
          id: 'arena_oracle',
          name: 'L' 'Oracle d' 'Or',
          category: 'classic',
          price: 10000,
          rarity: 'mythic',
          description: 'Celui qui voit l' 'issue de chaque bataille.'),
    ];
  }

  /// Fetch available booster packs
  List<BoosterPack> getAvailablePacks() {
    return [
      const BoosterPack(
        id: 'starter_pack',
        name: 'STARTER PACK',
        price: 250,
        rarity: 'classic',
        imageAsset: 'assets/images/packs/pack_starter.png',
        description: 'Idéal pour débuter votre collection.',
      ),
      const BoosterPack(
        id: 'elite_pack',
        name: 'ELITE PACK',
        price: 750,
        rarity: 'elite',
        imageAsset: 'assets/images/packs/pack_elite.png',
        description: 'Chances accrues d' 'obtenir des items Epic.',
      ),
      const BoosterPack(
        id: 'mythic_chest',
        name: 'MYTHIC CHEST',
        price: 2500,
        rarity: 'legend',
        imageAsset: 'assets/images/packs/pack_mythic.png',
        description:
            'Contient obligatoirement un item Rare+ et 5% de chance de MYTHIC.',
      ),
    ];
  }

  /// Open a pack using coins via Supabase RPC (P62 Ground Truth)
  Future<AvatarMetadata> openPack({
    required String userId,
    required String packId,
    required int price,
  }) async {
    final response = await _client.rpc<Map<String, dynamic>>(
      'open_pack',
      params: {
        'u_id': userId,
        'pack_id': packId,
        'p_cost': price,
      },
    );

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Échec de l' 'ouverture du pack');
    }

    final winId = response['avatar_id'] as String;
    return getAvailableAvatars().firstWhere((a) => a.id == winId);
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
    await _client.rpc<void>(
      'unlock_avatar',
      params: {
        'u_id': userId,
        'a_id': avatarId,
        'a_price': price,
      },
    );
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

final ownedAvatarsProvider =
    FutureProvider.family<List<String>, String>((ref, userId) {
  // S120 — sans session, la requête pendait et la boutique d'avatars restait
  // en chargement perpétuel. La démo ne possède rien : c'est l'état de départ
  // honnête d'un nouveau joueur, et il rend la boutique lisible (tout est à
  // débloquer) au lieu de la laisser vide.
  return ref.demoData(
    demo: () => const <String>[],
    live: () => ref.watch(avatarRepositoryProvider).getOwnedAvatars(userId),
  );
});

/// S120 — le hub Profil ne montrait RIEN sans backend.
///
/// Ce provider interrogeait `tipster_profiles` en direct. Sans session la
/// requête ne renvoie pas une erreur : elle PEND (piège documenté dans
/// `core/demo/demo_mode.dart`). Division, badges, avatar, trophées, stats —
/// tout l'écran où le joueur regarde son identité restait donc en spinner.
///
/// `profileById` renvoie `null` pour un identifiant inconnu plutôt qu'un
/// profil de repli : afficher les statistiques de quelqu'un d'autre sous le
/// nom demandé serait exactement le mensonge que LAW-28 interdit.
/// S120 — TYPÉ, plus `dynamic`.
///
/// Le `dynamic` n'était pas un raccourci anodin : il a laissé passer QUATRE
/// getters inexistants jusqu'en production — `referralCode`, `id`,
/// `globalRank`, et un `xp` lu sur un `LeaderboardEntry` dans le Hall of
/// Fame. Chacun levait un `NoSuchMethodError` qui emportait son écran. Le
/// compilateur ne pouvait rien dire : c'est exactement ce que `dynamic` lui
/// demande.
///
/// Le lint `avoid_dynamic_calls` existe pour cette classe de bug et
/// n'appartient à AUCUN preset Dart — ni core, ni recommended, ni flutter.
/// Il faut l'activer à la main. Activé, il pointait 12 avertissements dans
/// les deux fichiers exacts où les bugs avaient vécu.
final profileProvider =
    FutureProvider.family<TipsterProfile?, String>((ref, userId) {
  return ref.demoData<TipsterProfile?>(
    demo: () => DemoFixtures.profileById(userId),
    live: () => ref.watch(tipsterRepositoryProvider).getTipsterProfile(userId),
  );
});
