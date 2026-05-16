/// D4.001 / D4.002 / D4.003 - IAP catalog product IDs.
///
/// Single source of truth for the SKUs that must be configured on
/// App Store Connect AND Google Play Console. Keep this file in sync
/// with the catalog rows seeded in `coin_packs` (Supabase) and with
/// the localized pricing matrix in `docs/PRICING_MATRIX.md`.
///
/// SKU naming convention:
///   coin packs   : rivala.coins.<amount>
///   subscriptions : rivala.pro.<period>
///
/// Premium tier targets:
///   monthly  9.99 USD  / 99.00 MAD  / 8.99 EUR
///   yearly  59.99 USD  / 599.00 MAD / 54.99 EUR  (-50% blended)
///
/// Coin packs targets (USD baseline, localized per ProductDetails):
///   starter  100 R-Coins  0.99 USD
///   popular  500 R-Coins  4.99 USD
///   best   1500 R-Coins  12.99 USD
///   whale  5000 R-Coins  39.99 USD
///   wc2026 10000 R-Coins  79.99 USD (limited window June-July only)
class IapCatalog {
  IapCatalog._();

  // ── Coin packs ───────────────────────────────────────────────────────
  static const String coinsStarter = 'rivala.coins.100';
  static const String coinsPopular = 'rivala.coins.500';
  static const String coinsBestValue = 'rivala.coins.1500';
  static const String coinsWhale = 'rivala.coins.5000';
  static const String coinsWc2026 = 'rivala.coins.10000.wc2026';

  static const Set<String> coinPackSkus = <String>{
    coinsStarter,
    coinsPopular,
    coinsBestValue,
    coinsWhale,
    coinsWc2026,
  };

  // ── Premium subscriptions ────────────────────────────────────────────
  static const String premiumMonthly = 'rivala.pro.monthly';
  static const String premiumYearly = 'rivala.pro.yearly';

  static const Set<String> premiumSkus = <String>{
    premiumMonthly,
    premiumYearly,
  };

  // ── Helpers ──────────────────────────────────────────────────────────
  static const Set<String> allSkus = <String>{
    ...coinPackSkus,
    ...premiumSkus,
  };

  static bool isCoinPack(String sku) => coinPackSkus.contains(sku);
  static bool isPremium(String sku) => premiumSkus.contains(sku);

  /// Apple subscription management deeplink (universal, opens Settings
  /// > Apple ID > Subscriptions). Used by the Restore Purchases footer
  /// and the paywall manage-subscription button.
  static const String appleManageSubscriptions =
      'https://apps.apple.com/account/subscriptions';

  /// Google Play subscription management deeplink. Requires the
  /// package name to be appended at use site:
  ///   '$googlePlayManageSubscriptionsBase&package=app.rivala.mobile&sku=$sku'
  static const String googlePlayManageSubscriptionsBase =
      'https://play.google.com/store/account/subscriptions';
}
