import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/supabase_provider.dart';

class RivalaBadge {
  final String id;
  final String code;
  final String name;
  final String? description;
  final String rarity;
  final String? iconUrl;
  final bool isEarned;
  final DateTime? earnedAt;

  RivalaBadge({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.rarity,
    this.iconUrl,
    this.isEarned = false,
    this.earnedAt,
  });

  factory RivalaBadge.fromJson(Map<String, dynamic> json, {bool isEarned = false, DateTime? earnedAt}) {
    return RivalaBadge(
      id: json['id'],
      code: json['code'],
      name: json['name_fr'] ?? json['name_en'] ?? '',
      description: json['description_fr'] ?? json['description_en'],
      rarity: json['rarity'] ?? 'common',
      iconUrl: json['icon_url'],
      isEarned: isEarned,
      earnedAt: earnedAt,
    );
  }
}

class BadgesRepository {
  BadgesRepository(this._client);
  final dynamic _client;

  Future<List<RivalaBadge>> getAllBadgesWithStatus(String userId) async {
    // 1. Fetch all active badges
    final badgesRes = await _client.from('badges').select('*').eq('is_active', true);
    final List<dynamic> allBadgesData = badgesRes as List<dynamic>;

    // 2. Fetch user's earned badges
    final earnedRes = await _client.from('user_badges').select('badge_id, earned_at').eq('user_id', userId);
    final List<dynamic> earnedData = earnedRes as List<dynamic>;
    
    final Map<String, DateTime> earnedMap = {
      for (var e in earnedData) e['badge_id']: DateTime.parse(e['earned_at'])
    };

    return allBadgesData.map((json) {
      final badgeId = json['id'];
      final isEarned = earnedMap.containsKey(badgeId);
      return RivalaBadge.fromJson(json, isEarned: isEarned, earnedAt: earnedMap[badgeId]);
    }).toList();
  }
}

final badgesRepositoryProvider = Provider<BadgesRepository>((ref) {
  return BadgesRepository(ref.watch(supabaseClientProvider));
});

final userBadgesProvider = FutureProvider.family<List<RivalaBadge>, String>((ref, userId) {
  return ref.watch(badgesRepositoryProvider).getAllBadgesWithStatus(userId);
});
