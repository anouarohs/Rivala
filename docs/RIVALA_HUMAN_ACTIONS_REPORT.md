# RIVALA — HUMAN ACTIONS REPORT (everything only YOU can do)

> **Purpose:** the single, exhaustive checklist of actions that **require a human**
> (accounts, money, secrets, legal, content, physical devices, product decisions).
> Everything code-side that the agents could fix has been fixed (see end §9).
> Nothing here can be done by Claude — these are *your* keys, cards, and calls.
>
> **Launch target:** 13 June 2026 (WC2026). **Today:** 2026-05-29 → **~2 weeks**.
> Sources: S88 master audit, `RIVALA_TODO_HUMAN.md`, `RIVALA_v18_TODO_BLOCKERS_FINAL.md`,
> S90 economy simulation, multi-agent stack review (this pass).
>
> Legend: 🔴 critical-path (blocks launch) · 🟠 needed for launch · 🟡 soon-after ·
> ⏱ lead time · 💰 cost.

---

## 0. THE 2-WEEK CRITICAL PATH (if you do nothing else, do these in order)

| Day | Action | Why it's on the critical path |
|---|---|---|
| **D0 (today)** | **HUMAN-CARD** — get a virtual USD card (Wise/Revolut). | Moroccan cards are refused by Apple/Google/Vercel. Blocks A, B, E. |
| **D0** | **HUMAN-A** — enrol Apple Developer Program ($99/yr). | 3–5 day review. Blocks TestFlight, App Store, the `TEAM_ID` in deep-links. **Longest pole.** |
| **D0** | **HUMAN-B** — create Google Play Console ($25). | Blocks Android release + the `assetlinks.json` fingerprint. |
| **D0** | **HUMAN-E** — buy `rivala.app` + point DNS at Vercel. | Blocks privacy URL, deep links, OG images, store listing URLs. |
| **D1** | **HUMAN-C** — Supabase Pro (EU Frankfurt) + sign DPA. | Prod DB + secrets home. Everything server-side depends on it. |
| **D1** | **HUMAN-D** — API-Football subscription + key. | **No fixtures = no matches = no Derby, no predictions, no live scores. The app is empty without this.** |
| **D2** | **HUMAN-J** — Firebase project + FCM service files. | Push (retention engine) + the H+18/D+3 win-back cron. |
| **D2** | **HUMAN-K** — Sentry project + DSN. | You are blind to prod crashes without it. |
| **D3** | **HUMAN-H/I** — create IAP products (Apple + Google). | No monetization until live. Needs A+B done first. |
| **D4** | **DECISION-1 + DECISION-2** (economy rebalance + referral anti-farm). | See §6 — these are *yours to approve*; anti-farm is a launch blocker. |
| **D5–D10** | Screenshots, ASO metadata, privacy/terms publish, store submission. | Apple review takes days — submit by **~D-7**. |

---

## 1. ACCOUNTS & MONEY (provision these first)

| ID | Action | 💰 | ⏱ | Blocks | Status |
|---|---|---|---|---|---|
| **HUMAN-CARD** | Virtual USD card (Wise/Revolut/Payoneer). | ~$0 | 1–2d | A, B, E | ☐ |
| **HUMAN-A** | Apple Developer Program enrolment. | $99/yr | 3–5d review | TestFlight, App Store, `TEAM_ID` | ☐ |
| **HUMAN-B** | Google Play Console account. | $25 once | 1–2d | Android release, `assetlinks.json` SHA-256 | ☐ |
| **HUMAN-C** | Supabase Pro, **EU (Frankfurt)**, sign DPA. | $25/mo | 1h | all server-side | ☐ |
| **HUMAN-D** | API-Football subscription (Pro $19/mo; consider **Ultra $79/mo for WC2026 volume**). | $19–79/mo | 1h | **fixtures/scores/Derby** | ☐ |
| **HUMAN-E** | Domain `rivala.app` + DNS → Vercel. | ~$12/yr | 1–24h DNS | deep links, privacy URL, OG | ☐ |
| **HUMAN-J** | Firebase project + FCM (Cloud Messaging). | $0 | 1h | push, win-back cron | ☐ |
| **HUMAN-K** | Sentry project + DSN. | $0–26/mo | 30m | crash visibility | ☐ |
| **HUMAN-PostHog** | PostHog project + key (`NEXT_PUBLIC_POSTHOG_KEY`). | $0 start | 30m | product analytics | ☐ |
| **HUMAN-G** *(post-launch)* | Stripe Atlas LLC for web payments. | ~$500+$30/mo | weeks | web checkout | ☐ |

**Running cost after setup:** ~$70–140/mo (Supabase + API-Football + Sentry + domain). One-time ~$130 + Apple $99/yr.

---

## 2. SECRETS TO SEED (after the accounts exist)

Set these in **Supabase → Project Settings → Edge Functions secrets** (server) and **`--dart-define`** / CI secrets (client). None can be guessed — they come from the accounts above.

### 2.1 Supabase Edge Function secrets
- `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY` (from HUMAN-C)
- `API_FOOTBALL_KEY` (HUMAN-D) — **without this, `sync-fixtures` + `sync-live-scores` return empty; the whole app has no matches.**
- `FIREBASE_SERVICE_ACCOUNT` (JSON, HUMAN-J) — for `send-push-notification`
- **IAP receipt-verification vault** (7 secrets, for `verify-receipt`):
  `APPLE_PRIVATE_KEY_P8`, `APPLE_ISSUER_ID`, `APPLE_KEY_ID`, `APPLE_BUNDLE_ID`, `APPLE_STORE_ENV`, `GOOGLE_SERVICE_ACCOUNT_JSON`, `GOOGLE_PACKAGE_NAME`
- `INTERNAL_ADMIN_TOKEN` (random secret; gates internal-admin EFs)
- *(if used)* `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`

### 2.2 Client / CI
- `SENTRY_DSN` (HUMAN-K) → `--dart-define=SENTRY_DSN=...`
- `NEXT_PUBLIC_POSTHOG_KEY`, web `NEXT_PUBLIC_SUPABASE_URL/ANON_KEY` (Vercel env)
- Move the **placeholder Supabase creds out of `flutter-ci.yml apk-debug`** into GitHub repo secrets when you build the release pipeline.

### 2.3 Replace placeholders in committed files (search-and-replace, then commit)
- `supabase/migrations/0105_*.sql` & `0113_reactivation_push_cron.sql` → replace **`YOUR_PROJECT_REF`** with the real Supabase project ref (needed for the pg_cron HTTP calls to fire).
- `web/public/.well-known/apple-app-site-association` → replace **`TEAM_ID`** with your Apple Team ID (from HUMAN-A).
- `web/public/.well-known/assetlinks.json` → replace **`SHA256_FINGERPRINT_PRODUCTION_KEYSTORE`** and **`..._DEBUG_KEYSTORE`** with the real signing fingerprints (from HUMAN-B keystore).
- `app/android/app/src/main/AndroidManifest.xml:56` & `app/ios/Runner/Info.plist:79` → replace the **AdMob *test* app IDs** (`ca-app-pub-3940256099942544~...`) with your **production AdMob app IDs** (create at AdMob console; reuse HUMAN-J Firebase). **Shipping test IDs risks an AdMob policy strike.**

---

## 3. STORE SETUP (needs §1 done)

| ID | Action | Notes | Status |
|---|---|---|---|
| **HUMAN-H** | Create **Apple** IAP products. | ☐ |
| **HUMAN-I** | Create **Google Play** IAP products (same SKUs). | needs APK in internal testing first | ☐ |
| **DECISION-SKU** | **Reconcile the IAP SKU naming** — the two planning docs disagree: `RIVALA_TODO_HUMAN.md` lists `rivala_starter/explorer/rival/elite/icon`; `BH-H` lists `rivala.coins.starter/popular/fan/pro/legend`. **The code is authoritative:** `coin_packs` seed (`0017:33-37`) uses **`rivala.coins.starter / popular / fan / pro / legend`** at **$0.99 / $4.99 / $9.99 / $19.99 / $49.99**. Create *those* SKUs. Plus premium: `rivala.pro.weekly` (~$1.49) + `rivala.pass.wc2026` (~$9.99). | ⚠️ decide | ☐ |
| **HUMAN-M** | Store screenshots — 96 PNG (4 device sizes × 3 locales FR/EN/AR × 8 surfaces). | biggest content lift | ☐ |
| **ASO metadata** | Title/subtitle/keywords/description in **FR + EN + AR**. | ☐ |
| **Store URLs → web** | Once listings are live, update the Play/App Store links in `web/src/app/page.tsx`, `install/page.tsx`, `r/[code]/page.tsx`. **Note:** web currently links `id=com.rivala.app` but the native package is **`app.rivala.mobile`** — use the real package when you paste the live URL. | ☐ |

---

## 4. LEGAL & COMPLIANCE

| ID | Action | Notes | Status |
|---|---|---|---|
| **HUMAN-N** | Publish **Privacy Policy + Terms** on `rivala.app/privacy` & `/terms`. | Pages are drafted in `web/`. Confirm GDPR + Moroccan law 09-08 coverage. (Two docs disagree on whether these are "published" — verify live.) | ☐ |
| **BH-13** | Apple **Privacy Nutrition label** + Google **Data Safety** form. | Do after SDK list is frozen. Declare: analytics (PostHog), crash (Sentry), ads (AdMob/ATT), push (FCM). | ☐ |
| **iOS Privacy Manifest** | `PrivacyInfo.xcprivacy` for required-reason APIs. | needed for App Store acceptance 2024+ | ☐ |
| **Apple 5.3.4 framing** | Confirm store copy uses **no** "bet/wager/cashout/odds-as-money" language; coins are explicitly virtual & non-redeemable. | banned-keyword list already enforced in-app (`0017:21`) | ☐ |
| **Age gate** | Confirm 17+ (or local) rating + age-gate copy. | ☐ |

---

## 5. CONTENT & DATA SEEDING (human-curated)

| ID | Action | Notes | Status |
|---|---|---|---|
| **BH-15** | Curate the **5 marquee WC2026 matches** → `feature_flags.marquee_match_ids`. | feeds Derby selection + `is_featured`. **Now that `sync-fixtures` no longer clobbers `is_featured` (fixed), your curation will stick.** | ☐ |
| **HUMAN-L** | **Arabic native-speaker QA** on `ar.json` (~$40 Fiverr). | 1,160 keys; check RTL phrasing + football idioms. | ☐ |
| **BH-16** | B2B partner / stand-advertiser contract template (PDF). | for the stand revenue line (~70% of projected ARPU). | ☐ |
| **Stand pricing sign-off** | Confirm the $9–$499 stand ladder (`0016`) + WC2026 ×1.3 before going live. | this is your main revenue lever | ☐ |

---

## 6. PRODUCT DECISIONS ONLY YOU CAN MAKE (surfaced by the S90 economy sim)

> These are **not bugs** — they are calls that change real money/retention and need the founder. Full analysis in `RIVALA_S90_ECONOMY_SIMULATION_QA.md`.

| ID | Decision | Recommendation | Urgency |
|---|---|---|---|
| **DECISION-1** | **Economy rebalance** — an optimizing free user earns **~2,300c/day vs the 200/day design target** (6–11× inflation). Coin packs are economically dead for engaged users. | Cut power/derby faucets ~40% (all feature-flag, no migration), bring the mining halving closer (250k blocks), and **reposition coins as soft currency — monetize premium ×1.5 + cosmetics + stands, not coin packs.** A/B the faucet vs retention/ARPU in week 1. | 🟠 before scale |
| **DECISION-2** | **Referral anti-farm (now LIVE).** The Security Circle network boost was silently dead and is now fixed — which means the multi-account farm is **fully rewarding** ( up to **25,000c + permanent 1.6× boost** per farmer, no device/IP/phone block today). | **Ship before public launch:** (a) device+IP de-dup at reward time, (b) velocity cap 5 refs/24h, (c) phone-verify gate for the *referrer* payout. (a)+(b) are code I can implement on your go; (c) needs the Telegram/WhatsApp verify bot (BH-O/BH-F). | 🔴 **launch blocker** |
| **DECISION-3** | **Coin-pack repositioning vs keep-as-is.** Given DECISION-1, decide whether coin packs stay (gifting only) or are de-emphasized. | Keep as gifting SKUs; lead monetization with premium + stands. | 🟠 |
| **DECISION-4** | **Halving period** `mining_halving_period_blocks` = 1,000,000 (no near-term brake on inflation). | Lower to ~250,000 so inflation self-corrects within season 1. | 🟡 |

---

## 7. RUNTIME QA YOU MUST DO ON A REAL DEVICE (code can't verify these)

These passed *code review* but need a human on a real phone with prod data (esp. once API-Football is live):

1. **Q7** — Derby card with fixtures loaded (it's dark until HUMAN-D provides the API key).
2. **Q12** — 5 accounts betting the same favourite → confirm the **market-concentration ×0.7** penalty actually fires in the leaderboard scorer.
3. **Q15** — **Paid stand checkout → live placement → expiry** (the revenue-critical path; the sim assumes it works end-to-end).
4. **Q10** — confirm the 30-picks/day cap is enforced server-side, not just UI.
5. **Q21** — AR (RTL) layout on the new Derby / MyClub / mining cards — no overflow, correct mirroring.
6. **Push** — receive an H+18 + D+3 reactivation push on iOS + Android (after FCM).
7. **IAP** — full sandbox purchase + receipt verification + coin credit on both stores.
8. **Universal Links** — tap a `rivala.app/r/CODE` link → app opens to referral (after TEAM_ID + SHA-256).

---

## 8. FULL BLOCKER INDEX (cross-ref to legacy IDs, nothing dropped)

| Legacy ID | Topic | Section here |
|---|---|---|
| BH-01 / HUMAN-AD | AdMob prod unit IDs + reward amount | §2.3 |
| BH-03 | Stand pricing sign-off | §5 |
| BH-04 | Rive animations (polish) | post-launch 🟡 |
| BH-05 | RevenueCat (optional IAP wrapper) | §3 (or native `in_app_purchase`) |
| BH-06 / HUMAN-B | Play Console | §1 |
| BH-07 / HUMAN-A | Apple Developer | §1 |
| BH-08 / HUMAN-E | Domain + DNS | §1 |
| BH-09 | Impeller render QA | §7 |
| BH-10 / HUMAN-L | Arabic QA | §5 |
| BH-11 / HUMAN-J | Firebase/FCM | §1/§2 |
| BH-12 / HUMAN-C | Supabase Pro | §1 |
| BH-13 | Privacy labels | §4 |
| BH-14 | `YOUR_PROJECT_REF` in 0105/0113 | §2.3 |
| BH-D / HUMAN-D | API-Football | §1 |
| BH-D2 | Receipt-verify vault (7 secrets) | §2.1 |
| BH-H / HUMAN-H | Apple IAP SKUs | §3 |
| BH-I / HUMAN-I | Google IAP SKUs | §3 |
| BH-M / HUMAN-M | Screenshots | §3 |
| BH-N / HUMAN-N | Privacy/Terms publish | §4 |
| BH-O / HUMAN-O | Telegram verify bot | §6 DECISION-2 |
| BH-F / HUMAN-F | WhatsApp/Twilio verify | §6 DECISION-2 |
| HUMAN-K | Sentry DSN | §1 |
| HUMAN-PostHog / BH-08(analytics) | PostHog key | §1 |
| HUMAN-G | Stripe Atlas (web pay) | §1 post-launch |
| HUMAN-P | Logo polish | post-launch 🟡 |

---

## 9. WHAT WAS ALREADY FIXED FOR YOU (no human action — informational)

This audit pass shipped these code fixes (migrations `0130`–`0131`, 3 Edge Functions, 1 Flutter provider). Detail in `RIVALA_S90_ECONOMY_SIMULATION_QA.md` §11:

- 🔴 POWER mining **double-credit** (coin inflation on every claim) — fixed.
- 🔴 Mining ledger / Match Log **silently dead** (`digest()` schema) — fixed.
- 🟠 Security Circle network boost **silently dead** (`completed_at` never set) — fixed (note: this *activates* DECISION-2 above).
- 🟠 **IDOR** on the mining dashboard — fixed.
- 🟠 Derby streak **false-active** on skipped days — fixed.
- 🟡 Two cron Edge Functions had **no auth gate** — fixed.
- 🟡 `sync-fixtures` **reset editorial Derby curation** every hour — fixed.
- 🟡 Provider **memory leak** on match views — fixed.

**Still open & needing YOU:** everything in §1–§7 above, plus the engineering follow-ups in the S90 doc that I can implement on your go-ahead (referral anti-farm code for DECISION-2, the i18n gaps in `avatar_shop`/`tipster_dashboard`, and the economy-rebalance flag values once you approve DECISION-1).

---

### TL;DR for the founder
1. **Today:** virtual card → Apple + Google + domain + Supabase + **API-Football** (the app is empty without fixtures).
2. **This week:** Firebase, Sentry, IAP products, swap AdMob test→prod IDs, fill `TEAM_ID`/SHA-256/`YOUR_PROJECT_REF`.
3. **Two calls are yours and urgent:** approve the **economy rebalance** (DECISION-1) and the **referral anti-farm** (DECISION-2 — *launch blocker*, now live).
4. **Submit to Apple by ~D-7** (review lag). Screenshots + privacy + ASO are the long content lift.

---

## §8 — S97 de-WC2026 (2026-07-02) — 3 nouvelles actions humaines
Le lancement glisse après la WC2026 → tout le user-facing est passé evergreen
(voir `RIVALA_S97_IA_REMAP.md`). Trois choses ne peuvent PAS être faites depuis
le code :
1. 👤 **SKUs IAP stores** : `rivala.coins.10000.wc2026` + `rivala.pass.wc2026`
   à renommer/remplacer dans App Store Connect + Play Console (les IDs sont
   immuables côté store — créer les nouveaux SKUs evergreen, désactiver les WC).
2. 👤 **Battle pass** : créer la ligne `battle_passes` de la vraie saison
   (fenêtre `starts_at`/`ends_at`) quand la date de launch est fixée.
3. 👤 **Flag `wc2026_mode`** : confirmer OFF en prod (le multiplicateur streak
   "match du Maroc" est gated dessus).
