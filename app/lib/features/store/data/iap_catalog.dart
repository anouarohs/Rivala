/// D4.001 / D4.002 / D4.003 / v16 CDC-032 - IAP catalog product IDs.
///
/// Single source of truth for the SKUs that must be configured on
/// App Store Connect AND Google Play Console. Keep this file in sync
/// with the catalog rows seeded in `coin_packs` (Supabase) and with
/// the localized pricing matrix in `docs/PRICING_MATRIX.md`.
///
/// SKU naming convention:
///   coin packs    : rivala.coins.<amount>
///   subscriptions : rivala.pro.<period>
///   stand packs   : rivala.stand.<duration>
///
/// Premium tier targets:
///   monthly  9.99 USD  / 99.00 MAD  / 8.99 EUR
///   yearly  59.99 USD  / 599.00 MAD / 54.99 EUR  (-50% blended)
///
/// Stand pack targets (v16 CDC-032; chat unlimited tier):
///   day      1.99 USD  / 19 MAD     / 1.99 EUR
///   week     7.99 USD  / 79 MAD     / 7.99 EUR  (best value vs day×7)
///   month   19.99 USD  / 199 MAD    / 19.99 EUR
///   lifetime: bundled into Premium yearly subscription, no separate SKU.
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
  // v17 P0-7 adds weekly tier per RevenueCat 2026 / Trophy.so finding:
  // weekly $0.99-$1.99 captures 28% of MENA mobile sub conversions.
  static const String premiumWeekly = 'rivala.pro.weekly';
  static const String premiumMonthly = 'rivala.pro.monthly';
  static const String premiumYearly = 'rivala.pro.yearly';

  static const Set<String> premiumSkus = <String>{
    premiumWeekly,
    premiumMonthly,
    premiumYearly,
  };

  // ── Stand packs (v16 CDC-032 / CDC-034 / PRC-013) ─────────────────────
  // Cross-Apple-3.1.1-compliant in-app purchase for chat unlimited tier.
  // Day/Week/Month consumable products; Lifetime is bundled into the
  // Premium subscription (premiumYearly grants Stand-Lifetime privileges
  // server-side, no separate SKU). Pricing pending Anouar lock per
  // CDC-032: $1.99 / $7.99 / $19.99 USD baseline; localized via Apple
  // / Google price tiers. See docs/PRICING_MATRIX.md.
  static const String standDay = 'rivala.stand.day';
  static const String standWeek = 'rivala.stand.week';
  static const String standMonth = 'rivala.stand.month';

  static const Set<String> standSkus = <String>{
    standDay,
    standWeek,
    standMonth,
  };

  // ── Battle Pass (v17 P1-4) ────────────────────────────────────────────
  // Seasonal one-shot consumable IAP for the WC2026 60-tier reward track.
  // $9.99 per Battlefield 6 / Pokemon Champions BP standards (sim §14.3.3).
  // Server-side: verify-receipt EF calls unlock_battle_pass_premium RPC
  // which sets user_battle_pass.is_premium=true.
  static const String passWc2026 = 'rivala.pass.wc2026';

  static const Set<String> battlePassSkus = <String>{
    passWc2026,
  };

  // ── Ad-Free Standalone (v17 P1-1, Discord Nitro Basic style) ──────────
  // Removes interstitial + tab-change ads but does NOT include premium
  // content (expert picks, advanced stats). Standalone tier captures
  // users who reject \$9.99 Premium but accept \$2.99 ad-free-only.
  // Per Adapty 2026 finding : adding 7d trial doubles 12-month LTV.
  static const String adFreeMonthly = 'rivala.adfree.monthly';

  static const Set<String> adFreeSkus = <String>{
    adFreeMonthly,
  };

  // ── Match-Day Power Pack LTO (v17 P1-3) ───────────────────────────────
  // \$1.99 consumable IAP shown 30min before kickoff on marquee matches
  // (Maroc-Brésil, derbies, KO games). Pack contents:
  //   - 200 R-Coins flat reward (no chance per Apple 5.3.4)
  //   - 1× free amplification 6h token
  //   - 1× live pick boost token (1.5x reward on next live pick)
  // Idempotent per (user_id, match_id) via 0109 unique constraint.
  // Client must pass match_id in verify-receipt body.
  static const String matchdayPowerPack = 'rivala.matchday.power_pack';

  static const Set<String> matchdayLtoSkus = <String>{
    matchdayPowerPack,
  };

  // ── Chat Unlimited Day micro-tier (v17 P1-2) ──────────────────────────
  // \$0.99 sub-Stand-Day tier for chat-heavy users who don't want full Stand.
  // 24h chat unlimited only, no other premium content. Triggered by
  // upsell modal after 5 R-Coin bypass purchases in 24h (catches Amine/Ali
  // pattern from sim2 §14.3.5). Anchors Stand Day \$1.99 perceived value.
  static const String chatUnlimitedDay = 'rivala.chat.unlimited.day';

  static const Set<String> chatUnlimitedDaySkus = <String>{
    chatUnlimitedDay,
  };

  // ── Helpers ──────────────────────────────────────────────────────────
  static const Set<String> allSkus = <String>{
    ...coinPackSkus,
    ...premiumSkus,
    ...standSkus,
    ...battlePassSkus,
    ...adFreeSkus,
    ...matchdayLtoSkus,
    ...chatUnlimitedDaySkus,
  };

  static bool isCoinPack(String sku) => coinPackSkus.contains(sku);
  static bool isPremium(String sku) => premiumSkus.contains(sku);
  static bool isStandPack(String sku) => standSkus.contains(sku);
  static bool isBattlePass(String sku) => battlePassSkus.contains(sku);
  static bool isAdFreeOnly(String sku) => adFreeSkus.contains(sku);
  static bool isMatchdayLto(String sku) => matchdayLtoSkus.contains(sku);
  static bool isChatUnlimitedDay(String sku) =>
      chatUnlimitedDaySkus.contains(sku);

  /// Maps a Stand SKU to its bypass duration in seconds.
  /// Used by the receipt verification EF to compute the bypass_until
  /// timestamp when crediting the entitlement.
  static int standDurationSeconds(String sku) {
    switch (sku) {
      case standDay:
        return 86400; // 24h
      case standWeek:
        return 604800; // 7d
      case standMonth:
        return 2592000; // 30d
      default:
        return 0;
    }
  }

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
