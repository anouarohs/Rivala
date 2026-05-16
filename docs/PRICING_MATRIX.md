# Rivala — IAP Pricing Matrix MENA + EU/US (D4.028 / D9.045)

Generated 2026-05-16 — pre-launch.

This document is the financial source-of-truth for IAP pricing across
markets. App Store Connect + Google Play Console must reflect these
prices manually per product, per country.

The client always displays `ProductDetails.price` from the platform
(already localized + currency-aware), so this matrix is for finance
audit + store config only — never for runtime price string building.

## Tier 1 — Coin packs (rivala.coins.\*)

| SKU                       | USD   | EUR   | MAD   | DZD  | EGP  | TND   | SAR   | AED   |
| ------------------------- | ----- | ----- | ----- | ---- | ---- | ----- | ----- | ----- |
| rivala.coins.100          | 0.99  | 0.99  | 9.99  | 119  | 39   | 2.99  | 3.99  | 3.99  |
| rivala.coins.500          | 4.99  | 4.99  | 49.99 | 599  | 199  | 14.99 | 19.99 | 19.99 |
| rivala.coins.1500         | 12.99 | 12.99 | 129   | 1499 | 499  | 39.99 | 49.99 | 49.99 |
| rivala.coins.5000         | 39.99 | 39.99 | 399   | 4499 | 1499 | 119   | 149   | 149   |
| rivala.coins.10000.wc2026 | 79.99 | 79.99 | 799   | 8999 | 2999 | 239   | 299   | 299   |

Bonus coins (server-side credit, additive on top of base):

- coins.100 → 0 bonus
- coins.500 → +50 bonus
- coins.1500 → +250 bonus (BEST VALUE label)
- coins.5000 → +1000 bonus
- coins.10000.wc2026 → +3000 bonus (limited window June 1 – July 14 2026)

## Tier 2 — Premium subscriptions (rivala.pro.\*)

| SKU                | USD   | EUR   | MAD | DZD  | EGP  |
| ------------------ | ----- | ----- | --- | ---- | ---- |
| rivala.pro.monthly | 9.99  | 8.99  | 99  | 1199 | 399  |
| rivala.pro.yearly  | 59.99 | 54.99 | 599 | 6999 | 2399 |

Yearly = ~50% blended discount vs 12× monthly. App Store Connect
"introductory offer" = 7-day free trial on first subscription.

## Country availability

Available at launch (all 8 markets above plus default international):
MA, DZ, TN, EG, SA, AE, FR, ES, IT, DE, BE, NL, GB, US, CA.

Deferred to v1.1: KW, OM, BH, JO, LB, MR, IQ.

## Localization notes

- Display in MAD by default for Moroccan IPs (handled by Apple/Google
  storefront resolution; we only configure prices, not detection).
- Arabic locale uses Eastern Arabic numerals (٠-٩) automatically via
  `Intl.NumberFormat` — see `app/lib/core/utils/number_format.dart`.
- Never display USD on a MENA storefront — Apple/Google handle the
  currency injection from the storefront, not from us.

## Audit checklist (per release)

- [ ] All 7 SKUs configured on App Store Connect
- [ ] All 7 SKUs configured on Google Play Console
- [ ] Pricing matches this document for every country in the table
- [ ] Tax category correct (digital goods → 20% VAT MA, 19% TN, 14% EG)
- [ ] In-app purchase reviewer notes filled (mention Apple 5.3.3
      compliance + virtual coins non-redeemable language)

## Anti-fraud

- Family Sharing: enabled for premium subscriptions only (coin packs
  excluded — virtual currency must be account-locked per Apple guidance).
- Promo codes: disabled at launch; enable on a per-campaign basis only.
- Refund handling: server-side webhook (next sprint) will REVOKE
  premium_until + DEBIT coins on refund event from Apple ASS API v2.

## Operational links

- App Store Connect IAP: https://appstoreconnect.apple.com/apps
- Google Play Billing: https://play.google.com/console
- Apple Sandbox testers: maintained in 1Password (Anouar)
- Google Play closed-track testers: same vault
