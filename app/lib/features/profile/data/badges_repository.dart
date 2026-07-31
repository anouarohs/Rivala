import 'package:rivala/core/demo/demo_mode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/config/local_view.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/shared/primitives/rivala_badge.dart' as primitives;
import 'package:supabase_flutter/supabase_flutter.dart';

/// v17.BADGE — extended with category / displayPriority / iconEmoji / isShowcased
/// to power the rail widget (X/Twitter-style stackable verification badges).
///
/// S118 — carries the three raw locale columns instead of resolving FR-first
/// at parse time. That old shape leaked French to every English and Arabic
/// user across the badge grid, detail sheet, share text, tooltips and
/// semantics labels. Call sites resolve via [nameFor] / [descriptionFor],
/// which mirror `LocalizationContext.getLocalizedName` (0 → active locale →
/// EN → FR — EN is the primary marketing language).
class RivalaBadge {
  RivalaBadge({
    required this.id,
    required this.code,
    required this.rarity,
    this.nameFr,
    this.nameEn,
    this.nameAr,
    this.descriptionFr,
    this.descriptionEn,
    this.descriptionAr,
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
      nameFr: json['name_fr'] as String?,
      nameEn: json['name_en'] as String?,
      nameAr: json['name_ar'] as String?,
      descriptionFr: json['description_fr'] as String?,
      descriptionEn: json['description_en'] as String?,
      descriptionAr: json['description_ar'] as String?,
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
  final String? nameFr;
  final String? nameEn;
  final String? nameAr;
  final String? descriptionFr;
  final String? descriptionEn;
  final String? descriptionAr;
  final String rarity;
  final String? iconUrl;
  final bool isEarned;
  final DateTime? earnedAt;
  final String? category;
  final String? iconEmoji;
  final String? colorHex;
  final int displayPriority;
  final bool isShowcased;

  /// Returns the badge name for [languageCode] with EN → FR fallback.
  /// EN is the primary marketing language, so it fronts the fallback chain
  /// (matches `LocalizationContext.getLocalizedName`). Never returns null:
  /// worst case the badge `code` bubbles up, so the UI is never blank.
  String nameFor(String languageCode) {
    final byLocale = switch (languageCode) {
      'ar' => nameAr,
      'fr' => nameFr,
      _ => nameEn,
    };
    if (byLocale != null && byLocale.isNotEmpty) return byLocale;
    return nameEn?.isNotEmpty == true
        ? nameEn!
        : nameFr?.isNotEmpty == true
            ? nameFr!
            : code;
  }

  /// Same fallback chain as [nameFor]. Returns null if no locale has copy —
  /// the detail sheet then renders its own hardcoded fallback line.
  String? descriptionFor(String languageCode) {
    final byLocale = switch (languageCode) {
      'ar' => descriptionAr,
      'fr' => descriptionFr,
      _ => descriptionEn,
    };
    if (byLocale != null && byLocale.isNotEmpty) return byLocale;
    if (descriptionEn?.isNotEmpty == true) return descriptionEn;
    if (descriptionFr?.isNotEmpty == true) return descriptionFr;
    return null;
  }
}

class BadgesRepository {
  BadgesRepository(this._client);
  // S120 — c'était `dynamic`. Le type existe (`SupabaseClient`), il n'était
  // simplement pas écrit : 18 des 44 avertissements `avoid_dynamic_calls` de
  // l'app venaient de ces deux lignes. Un client non typé, c'est chaque
  // `.from(...).select(...)` hors du regard du compilateur.
  final SupabaseClient _client;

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
        nameFr: m['name_fr'] as String?,
        nameEn: m['name_en'] as String?,
        nameAr: m['name_ar'] as String?,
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
    FutureProvider.family<List<RivalaBadge>, String>((ref, userId) async {
  // S112 — LOCAL_VIEW demo: no real session → serve the demo catalog
  // DIRECTLY (the Supabase client pointed at the dev fallback never
  // throws on web, it hangs — so don't even try). With a session, try
  // the network but never hang the screen past 4s.
  if (kLocalView) {
    final session =
        ref.read(supabaseClientProvider).auth.currentSession;
    if (session == null) return _demoCatalog();
    try {
      return await ref
          .watch(badgesRepositoryProvider)
          .getAllBadgesWithStatus(userId)
          .timeout(const Duration(seconds: 4));
    } catch (_) {
      return _demoCatalog();
    }
  }
  return ref.watch(badgesRepositoryProvider).getAllBadgesWithStatus(userId);
});

/// Demo catalog built from the client badge registry — display only.
List<RivalaBadge> _demoCatalog() {
  const heroEarned = {
    'battle_pass_holder', 'derby_night', 'exact_score_master',
    'founding_supporter', 'hot_streak_10', 'premium_holder',
    'recruiter_25', 'recruiter_5', 'signup_og', 'streak_365',
    'tipster_verified', 'viral_share_10', 'wc2026_participant',
    'wc2026_pioneer',
  };
  String pretty(String code) => code
      .split('_')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
  return [
    for (final code in primitives.RivalaBadge.allCodes)
      RivalaBadge(
        id: 'demo_$code',
        code: code,
        // Demo catalog only has one locale — the pretty english name;
        // `nameFor` falls back on nameEn regardless of active locale.
        nameEn: pretty(code),
        rarity: heroEarned.contains(code) ? 'epic' : 'common',
        isEarned: heroEarned.contains(code),
        earnedAt: heroEarned.contains(code) ? DateTime(2026, 6, 1) : null,
      ),
  ];
}

/// v17.BADGE-RAIL — top 6 showcased badges, used by profile + chat avatars.
///
/// S120 — le CATALOGUE avait une couverture démo, pas le RAIL. Or c'est le
/// rail qu'on voit sur le profil et à côté des avatars en chat : sans backend
/// il restait vide, et le profil semblait appartenir à quelqu'un qui n'a
/// jamais rien gagné. On sert les mêmes badges obtenus que le catalogue —
/// deux sources différentes pour le même joueur auraient été pire que rien.
final userBadgeRailProvider =
    FutureProvider.family<List<RivalaBadge>, String>((ref, userId) {
  return ref.demoData(
    demo: () => _demoCatalog().where((b) => b.isEarned).take(6).toList(),
    live: () => ref.watch(badgesRepositoryProvider).getRail(userId),
  );
});
