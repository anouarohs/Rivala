import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rivala/core/errors/failure.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// v18.3.14 — Cosmetic ladder (the S91 fair-economy coin sink).
///
/// Reads the server-authoritative `cosmetics` catalog (migration 0135) +
/// the caller's `avatar_inventory` (ownership), and buys via the secure
/// `unlock_cosmetic(p_cosmetic_id)` RPC (price lives server-side — the client
/// never sends a price). "Expression, never rank."
class Cosmetic {
  const Cosmetic({
    required this.id,
    required this.kind,
    required this.rarity,
    required this.price,
    required this.nameFr,
    required this.nameEn,
    required this.nameAr,
    this.assetRef,
    this.sortOrder = 100,
    this.owned = false,
  });

  final String id;

  /// 'frame' | 'avatar' | 'badge' | 'banner' | 'mascot'.
  final String kind;

  /// 'common' | 'rare' | 'epic' | 'legendary'.
  final String rarity;

  /// Coin price (server-authoritative).
  final int price;

  final String nameFr;
  final String nameEn;
  final String nameAr;

  /// Client-side visual key (frame asset / glyph). May be null.
  final String? assetRef;

  final int sortOrder;

  /// Whether the caller already owns this (in `avatar_inventory`).
  final bool owned;

  factory Cosmetic.fromJson(Map<String, dynamic> j, {required bool owned}) {
    return Cosmetic(
      id: j['id'] as String,
      kind: (j['kind'] as String?) ?? 'frame',
      rarity: (j['rarity'] as String?) ?? 'common',
      price: (j['price'] as num?)?.toInt() ?? 0,
      nameFr: (j['name_fr'] as String?) ?? '',
      nameEn: (j['name_en'] as String?) ?? '',
      nameAr: (j['name_ar'] as String?) ?? '',
      assetRef: j['asset_ref'] as String?,
      sortOrder: (j['sort_order'] as num?)?.toInt() ?? 100,
      owned: owned,
    );
  }

  /// Localized display name for the active locale (falls back FR → EN).
  String localizedName(BuildContext context) {
    switch (context.locale.languageCode) {
      case 'ar':
        return nameAr.isNotEmpty ? nameAr : nameEn;
      case 'en':
        return nameEn.isNotEmpty ? nameEn : nameFr;
      default:
        return nameFr.isNotEmpty ? nameFr : nameEn;
    }
  }

  Cosmetic copyWith({bool? owned}) => Cosmetic(
        id: id,
        kind: kind,
        rarity: rarity,
        price: price,
        nameFr: nameFr,
        nameEn: nameEn,
        nameAr: nameAr,
        assetRef: assetRef,
        sortOrder: sortOrder,
        owned: owned ?? this.owned,
      );
}

/// The catalog + ownership snapshot, sorted by sort_order. Fail-soft to an
/// empty list so the screen renders an empty state, never crashes.
final cosmeticsCatalogProvider =
    FutureProvider.autoDispose<List<Cosmetic>>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final uid = supabase.auth.currentUser?.id;

  // Owned ids (empty for a logged-out/anon caller).
  final owned = <String>{};
  if (uid != null) {
    final inv = await supabase
        .from('avatar_inventory')
        .select('avatar_id')
        .eq('user_id', uid);
    for (final row in (inv as List<dynamic>)) {
      final id = (row as Map<String, dynamic>)['avatar_id'] as String?;
      if (id != null) owned.add(id);
    }
  }

  final rows = await supabase
      .from('cosmetics')
      .select()
      .eq('is_active', true)
      .order('sort_order');

  return (rows as List<dynamic>)
      .map(
        (r) => Cosmetic.fromJson(
          Map<String, dynamic>.from(r as Map),
          owned: owned.contains((r)['id']),
        ),
      )
      .toList();
});

/// Repository for the cosmetic purchase action.
class CosmeticsRepository {
  CosmeticsRepository(this._client);
  final SupabaseClient _client;

  /// Buy a cosmetic. Price + auth are enforced server-side by
  /// `unlock_cosmetic` (0135). Returns the new balance on success.
  ///
  /// Server raises: COSMETIC_NOT_AUTHENTICATED / COSMETIC_NOT_FOUND /
  /// COSMETIC_INSUFFICIENT_COINS.
  Future<Either<Failure, int?>> unlock(String cosmeticId) async {
    try {
      final res = await _client.rpc<dynamic>(
        'unlock_cosmetic',
        params: {'p_cosmetic_id': cosmeticId},
      );
      final map = res is Map ? Map<String, dynamic>.from(res) : null;
      return right((map?['new_balance'] as num?)?.toInt());
    } on PostgrestException catch (e) {
      return left(_mapError(e));
    } on Object catch (e) {
      return left(Failure.fromAny(e));
    }
  }

  Failure _mapError(PostgrestException e) {
    final msg = e.message;
    if (msg.contains('COSMETIC_INSUFFICIENT_COINS') ||
        msg.contains('COSMETIC_NOT_FOUND')) {
      return ValidationFailure(msg, code: e.code);
    }
    if (msg.contains('COSMETIC_NOT_AUTHENTICATED')) {
      return AuthFailure(msg, code: e.code);
    }
    return Failure.fromPostgrest(e);
  }
}

final cosmeticsRepositoryProvider = Provider<CosmeticsRepository>((ref) {
  return CosmeticsRepository(ref.watch(supabaseClientProvider));
});
