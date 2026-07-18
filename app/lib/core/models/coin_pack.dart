import 'package:in_app_purchase/in_app_purchase.dart';

/// Domain model for a purchasable coin pack.
///
/// Merges two sources of truth:
///   1. `coin_packs` row from Supabase (coins, bonus_coins, is_active, ordering).
///   2. [ProductDetails] from the store (localized title/description/price).
///
/// The server is authoritative for coin amounts and SKU validity; the store is
/// authoritative for localized presentation and the formatted price string.
class CoinPack {
  const CoinPack({
    required this.sku,
    required this.coins,
    required this.bonusCoins,
    required this.title,
    required this.description,
    required this.price,
    required this.currencyCode,
    required this.rawPrice,
    required this.productDetails,
    this.ordering = 0,
    this.isPopular = false,
    this.isBestValue = false,
  });

  /// Store SKU, e.g. `rivala.coins.100`. Must exist in both `coin_packs` and
  /// the platform store listing.
  final String sku;

  /// Base coin amount credited server-side (from `coin_packs.coins`).
  final int coins;

  /// Bonus coins credited in the same ledger entry (from `coin_packs.bonus_coins`).
  final int bonusCoins;

  /// Localized title from the store listing.
  final String title;

  /// Localized description from the store listing.
  final String description;

  /// Formatted, localized price (e.g. `0,99 €`, `$0.99`, `٠٫٩٩ ر.س`).
  final String price;

  /// ISO 4217 currency code (e.g. `EUR`).
  final String currencyCode;

  /// Raw price as returned by the store, in micros-ish units. Used for analytics,
  /// never for display.
  final double rawPrice;

  /// The underlying store product, needed to build a [PurchaseParam].
  final ProductDetails productDetails;

  /// Display order coming from `coin_packs.sort_order`. Lower = shown first.
  final int ordering;

  /// S114 — no `is_popular` / `is_best_value` column exists on `coin_packs`
  /// (0007:46-55 + 0071 only added the label_* trio), so these are always
  /// false today and the merchandising ribbons never show. Restoring them
  /// needs a migration, not a client change.
  final bool isPopular;
  final bool isBestValue;

  /// Total coins the user will receive on successful purchase.
  int get totalCoins => coins + bonusCoins;

  /// Whether this pack carries a bonus credit.
  bool get hasBonus => bonusCoins > 0;
}
