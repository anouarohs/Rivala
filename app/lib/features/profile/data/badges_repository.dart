import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

/// v17.BADGE — extended with category / displayPriority / iconEmoji / isShowcased
/// to power the rail widget (X/Twitter-style stackable verification badges).
class RivalaBadge {
  RivalaBadge({
    required this.id,
    required this.code,
    required this.name,
    required this.rarity,
    this.description,
    this.iconUrl,
    this.isEarned = false,
    this.earnedAt,
    this.category,
    this.iconEmoji,
    this.colorHex,
    this.displayPriority = 100,
    this.isShowcased = false,
  });

  factory RivalaBadge.fromJson(
    Map<String, dynamic> json, {
    bool isEarned = false,
    DateTime? earnedAt,
    bool isShowcased = false,
  }) {
    return RivalaBadge(
      id: json['id'] as String,
      code: json['code'] as String,
      name: (json['name_fr'] ?? json['name_en'] ?? '') as String,
      description:
          (json['description_fr'] ?? json['description_en']) as String?,
      rarity: (json['rarity'] ?? 'common') as String,
      iconUrl: json['icon_url'] as String?,
      isEarned: isEarned,
      earnedAt: earnedAt,
      category: json['category'] as String?,
      iconEmoji: json['icon_emoji'] as String?,
      colorHex: json['color_hex'] as String?,
      displayPriority: (json['display_priority'] as int?) ?? 100,
      isShowcased: isShowcased,
    );
  }

  final String id;
  final String code;
  final String name;
  final String? description;
  final String rarity;
  final String? iconUrl;
  final bool isEarned;
  final DateTime? earnedAt;
  final String? category;
  final String? iconEmoji;
  final String? colorHex;
  final int displayPriority;
  final bool isShowcased;
}

class BadgesRepository {
  BadgesRepository(this._client);
  final dynamic _client;

  Future<List<RivalaBadge>> getAllBadgesWithStatus(String userId) async {
    // 1. Fetch all active badges
    final badgesRes =
        await _client.from('badges').select('*').eq('is_active', true);
    final allBadgesData = badgesRes as List<dynamic>;

    // 2. Fetch user's earned badges + showcase flag
    final earnedRes = await _client
        .from('user_badges')
        .select('badge_id, earned_at, is_showcased')
        .eq('user_id', userId);
    final earnedData = earnedRes as List<dynamic>;

    final earnedMap = <String, DateTime>{
      for (final e in earnedData)
        (e as Map)['badge_id'] as String:
            DateTime.parse(e['earned_at'] as String),
    };
    final showcasedSet = <String>{
      for (final e in earnedData)
        if ((e as Map)['is_showcased'] == true) e['badge_id'] as String,
    };

    return allBadgesData.map((json) {
      final badgeId = (json as Map)['id'] as String;
      final isEarned = earnedMap.containsKey(badgeId);
      return RivalaBadge.fromJson(
        json as Map<String, dynamic>,
        isEarned: isEarned,
        earnedAt: earnedMap[badgeId],
        isShowcased: showcasedSet.contains(badgeId),
      );
    }).toList();
  }

  /// v17.BADGE-RAIL — pull the top 6 showcased badges for a user's rail.
  Future<List<RivalaBadge>> getRail(String userId, {int limit = 6}) async {
    final res = await _client
        .from('v_user_badge_rail')
        .select('*')
        .eq('user_id', userId)
        .limit(limit);
    final list = res as List<dynamic>;
    return list.map((row) {
      final m = row as Map<String, dynamic>;
      return RivalaBadge(
        id: m['badge_id'] as String,
        code: m['code'] as String,
        name: (m['name_fr'] ?? m['name_en'] ?? '') as String,
        rarity: (m['rarity'] ?? 'common') as String,
        category: m['category'] as String?,
        iconEmoji: m['icon_emoji'] as String?,
        colorHex: m['color_hex'] as String?,
        displayPriority: (m['display_priority'] as int?) ?? 100,
        isEarned: true,
        earnedAt: m['earned_at'] != null
            ? DateTime.parse(m['earned_at'] as String)
            : null,
        isShowcased: m['is_showcased'] == true,
      );
    }).toList();
  }

  /// v17.BADGE — set the user's showcased badges (max 6 enforced server-side).
  Future<bool> setShowcased(List<String> badgeIds) async {
    final res = await _client.rpc<dynamic>(
      'set_showcased_badges',
      params: <String, dynamic>{'p_badge_ids': badgeIds},
    );
    if (res is Map && res['ok'] == true) return true;
    return false;
  }
}

final badgesRepositoryProvider = Provider<BadgesRepository>((ref) {
  return BadgesRepository(ref.watch(supabaseClientProvider));
});

final userBadgesProvider =
    FutureProvider.family<List<RivalaBadge>, String>((ref, userId) {
  return ref.watch(badgesRepositoryProvider).getAllBadgesWithStatus(userId);
});

/// v17.BADGE-RAIL — top 6 showcased badges, used by profile + chat avatars.
final userBadgeRailProvider =
    FutureProvider.family<List<RivalaBadge>, String>((ref, userId) {
  return ref.watch(badgesRepositoryProvider).getRail(userId);
});
