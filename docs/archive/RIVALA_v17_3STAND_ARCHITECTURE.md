# RIVALA — 3-Stand System Architecture

**Date** : 2026-05-23 · v17 design doc
**Status** : Brainstorm → migration draft → ship pre-launch
**Source rails** : `0010_stands.sql` + `0016_seed_stand_slots.sql` + `0061_dynamic_stand_pricing.sql` + `0077_stand_visibility_metrics.sql`

---

## 1. THREE STAND TYPES — Conceptual Map

Anouar's directive : 3 categories of stand placements with distinct economics, distinct attribution, and distinct UI surfaces.

```
┌─────────────────────────────────────────────────────────────────┐
│                     STAND ECOSYSTEM                              │
│                                                                  │
│  ┌──────────────────┐  ┌──────────────────┐  ┌────────────────┐│
│  │ 1. LEADERBOARD   │  │ 2. PURCHASED     │  │ 3. PARTNER     ││
│  │    (free reward) │  │    (R-Coin/IAP)  │  │    (B2B deal)  ││
│  ├──────────────────┤  ├──────────────────┤  ├────────────────┤│
│  │ Cycle: weekly    │  │ Cycle: 24h/7d/30d│  │ Cycle: custom  ││
│  │ Cost: $0         │  │ Cost: scaled     │  │ Cost: contract ││
│  │ Source: top-N    │  │ Source: tipsters │  │ Source: brands ││
│  │ Selection: cron  │  │ Selection: book  │  │ Selection: ops ││
│  │ Payout: prestige │  │ Payout: visibility│ │ Payout: revenue│
│  └──────────────────┘  └──────────────────┘  └────────────────┘│
│                                                                  │
│         ALL THREE share: stand_slots zones + visibility metrics │
│         + impression/click tracking + RLS audit                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## 2. STAND #1 — Leaderboard Stands (Best of the Week)

### 2.1 Concept

Top performers from `leaderboard_entries` get **automatic promotion** in dedicated stand slots for **1 week** (Monday 00:00 UTC → Sunday 23:59 UTC). Zero cost. Pure prestige reward.

### 2.2 Why this matters

- **Engagement loop** : non-payers grind harder for 7-day visibility (validated by Hamster Kombat / Pi Network "top users" patterns)
- **Aspirational fuel** : free farmers see "Karim Pi-grinder" featured this week, motivates climb
- **Unblocks K-factor** : winners share their featured-stand status (extra share surface)
- **Off-app commerce neutral** : doesn't interfere with paid stands (different zones)

### 2.3 Slots dedicated to leaderboard winners

These zones are **reserved** and never appear in the `stand_bookings` paid pool:

| Slot code                     | Zone                    | Selection criteria                 | Refresh       |
| ----------------------------- | ----------------------- | ---------------------------------- | ------------- |
| `leaderboard_top1_global`     | homepage_top_global     | Rank #1 weekly global leaderboard  | Mon 00:00 UTC |
| `leaderboard_top3_country_MA` | homepage_top_country_MA | Rank #1-3 Maroc weekly             | Mon 00:00 UTC |
| `leaderboard_top3_country_DZ` | homepage_top_country_DZ | Rank #1-3 Algérie weekly           | Mon 00:00 UTC |
| `leaderboard_top3_country_TN` | homepage_top_country_TN | Rank #1-3 Tunisie weekly           | Mon 00:00 UTC |
| `leaderboard_top3_country_EG` | homepage_top_country_EG | Rank #1-3 Égypte weekly            | Mon 00:00 UTC |
| `leaderboard_tipster_week`    | homepage_tipster_otw    | TOTW winner (existing 0064 system) | Mon 00:00 UTC |
| `leaderboard_underdog_week`   | homepage_underdog       | User with most upset wins last 7d  | Mon 00:00 UTC |
| `leaderboard_streak_week`     | homepage_streak         | Longest active streak this week    | Mon 00:00 UTC |
| `leaderboard_climber_week`    | homepage_climber        | Biggest rank delta this week       | Mon 00:00 UTC |

**Total leaderboard slots** : 9 dedicated rotating slots.

### 2.4 Schema extension

```sql
-- Add `kind` discriminator to stand_slots
ALTER TABLE stand_slots
  ADD COLUMN IF NOT EXISTS kind text NOT NULL DEFAULT 'purchased'
    CHECK (kind IN ('purchased', 'leaderboard', 'partner'));

-- Leaderboard stand assignments (auto-rotated, no payment)
CREATE TABLE IF NOT EXISTS leaderboard_stands (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slot_id uuid NOT NULL REFERENCES stand_slots,
  user_id uuid NOT NULL REFERENCES profiles,
  rank_position int NOT NULL,
  selection_criterion text NOT NULL,  -- 'global_top1', 'country_top3:MA', 'streak_top1', etc.
  week_start date NOT NULL,
  starts_at timestamptz NOT NULL,
  ends_at timestamptz NOT NULL,
  metadata jsonb,                     -- {streak_days: 22, pick_accuracy: 0.71, etc.}
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(slot_id, week_start)
);
```

### 2.5 Cron flow

`assign-leaderboard-stands` Edge Function (Monday 00:00 UTC):

1. Compute weekly leaderboard from `leaderboard_entries` snapshots
2. Pick winners per criterion (global #1, country top-3, streak top-1, etc.)
3. INSERT into `leaderboard_stands` for the new week (week_start = today)
4. Auto-expire previous week (status='completed' + ends_at < NOW())
5. Push notification to each winner: "🏆 Tu es featured cette semaine sur la home Maroc!"
6. Track in `analytics_events`: `leaderboard_stand_awarded`

### 2.6 Impact on float economy

- **Faucet-side**: non-monetary recognition (no R-Coin emission)
- **Sink-side**: optional badge `featured_this_week` minted (1× lifetime cosmetic)
- **Indirect revenue**: featured users share the achievement → +K-factor 0.05
- **Cost to platform**: ~zero (cron + 9 slots)

---

## 3. STAND #2 — Purchased Stands (Existing, refined)

### 3.1 Concept

The current paid stand system from `0016_seed_stand_slots.sql`. Anyone (verified tipster preferred) rents a slot for 24h/7d/30d via R-Coins + IAP combo.

### 3.2 Existing slots (kept)

23 slots from `0016` already seeded:

- `homepage_hero` ($29 / $149 / $499)
- `homepage_tipster_1/2/3` ($19 / $89 / $299)
- `chat_room_pin_*` ($14 / $69 / $229) for FR/AR/MA/DZ/TN/FR
- `chat_match_pin` ($9 — match window only)
- `league_banner_*` ($9-19 / $49-89 / $149-299) for Botola/Ligue1/Premier League/La Liga/Bundesliga/Serie A/Champions League

### 3.3 Pricing tiers (kept from 0016, with WC2026 surge)

| Slot tier                           | 24h base | 7d base | 30d base | WC2026 ×1.5 30d    |
| ----------------------------------- | -------- | ------- | -------- | ------------------ |
| Premium (homepage_hero)             | $29      | $149    | $499     | **$748**           |
| Mid (homepage*tipster*\*)           | $19      | $89     | $299     | **$448**           |
| Mid (league_banner_premier_league)  | $19      | $89     | $299     | **$448**           |
| Standard (chat_room_pin_FR/AR)      | $14      | $69     | $229     | **$343**           |
| Standard (league_banner_botola)     | $9       | $49     | $149     | **$223**           |
| Standard (chat*room_pin_country*\*) | $9       | $49     | $159     | **$238**           |
| Match-only (chat_match_pin)         | $9       | —       | —        | $13 (during match) |

### 3.4 Schema extension

```sql
-- Mark all existing seeded slots as 'purchased' kind
UPDATE stand_slots
   SET kind = 'purchased'
 WHERE code NOT LIKE 'leaderboard_%'
   AND code NOT LIKE 'partner_%';
```

### 3.5 Billing flow (already implemented)

- **R-Coin path**: tipster spends R-Coins (1500 R-Coins ≈ $1.50 reference)
- **IAP path**: `verify-receipt` EF unlocks coins, then user buys stand
- **Direct USD**: not v1 — Stripe Connect deferred to v1.2 web companion
- **Apple 5.3.4**: stand purchase = paying R-Coins for visibility, virtual-currency consistent ✅

### 3.6 Impact on economy

| Source    | Per-stand annualized | At 100 active tipsters                 |
| --------- | -------------------- | -------------------------------------- |
| 24h stand | $9-29                | ~$2 700/mo via R-Coins (cycled)        |
| 7d stand  | $49-149              | ~$5 900/mo                             |
| 30d stand | $149-499             | ~$10 800/mo                            |
| **Total** |                      | **~$19 400 GMV / mo** (R-Coins backed) |

---

## 4. STAND #3 — Partner Stands (B2B negotiated)

### 4.1 Concept

External brands (sport apparel, food/beverage in MENA, telco operators) pay **negotiated B2B rates** for fixed-duration placements. Examples:

- **Adidas** during WC2026 → "Predict every match. Adidas presents Rivala"
- **Inwi** (telco MA) → operator-branded match push notifications
- **Pepsi** → match-day banner on Maroc fixtures
- **OneFootball / API-Football** → cross-promotion swap

### 4.2 Why partners are NEEDED

- **Tipster ROI ladder**: even at $499/mo for `homepage_hero`, the GMV cap of paid stands = ~$19k/mo. **Partner deals scale this 10×** ($50k-$500k contracts).
- **Brand legitimacy**: a Pepsi banner signals "Rivala is real" to skeptical MA users (who treat all unknown apps as scam-suspect)
- **CAC offset**: a partner contract that funds 50% of Apple Search Ads = $5k/mo savings
- **WC2026 window**: brands have **massive discretionary marketing budgets** for WC2026 — Rivala captures slice
- **Off-app retention**: partner-branded push (e.g. Inwi promo) keeps users engaged outside Rivala notification fatigue

### 4.3 Dedicated partner zones

These are **NEW** zones, separate from existing 23 paid slots:

| Slot code                       | Zone                    | Surface                                                       |
| ------------------------------- | ----------------------- | ------------------------------------------------------------- |
| `partner_homepage_banner`       | homepage_partner_top    | Top of home, full-width 16:5 banner                           |
| `partner_match_sponsor_marquee` | match_marquee_sponsor   | Match detail screen header (only for partner-flagged matches) |
| `partner_match_room_sponsor`    | chat_match_partner      | Chat room sponsor strip during match                          |
| `partner_push_sponsor`          | push_partner_inline     | Inline ad in push (e.g. "Rivala + Inwi")                      |
| `partner_onboarding_welcome`    | onboarding_partner      | Welcome screen sponsor (1× per session)                       |
| `partner_wallet_promo`          | wallet_partner_offer    | Wallet screen "Offre Inwi : 100 R-Coins gratuits"             |
| `partner_leaderboard_sponsor`   | leaderboard_top_sponsor | "Top 10 powered by Adidas"                                    |

**Total partner slots** : 7 new zones reserved for B2B.

### 4.4 Schema extension

```sql
-- Partner contracts (negotiated, not auto-priced)
CREATE TABLE IF NOT EXISTS partner_stand_contracts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slot_id uuid NOT NULL REFERENCES stand_slots,
  partner_name text NOT NULL,                    -- 'Adidas', 'Inwi', 'Pepsi MENA'
  partner_logo_url text,
  partner_destination_url text,                  -- click destination
  contract_amount_usd numeric NOT NULL,
  contract_currency text NOT NULL DEFAULT 'USD',
  starts_at timestamptz NOT NULL,
  ends_at timestamptz NOT NULL,
  status text NOT NULL DEFAULT 'active'
    CHECK (status IN ('draft','pending','active','expired','cancelled')),
  insertion_order_url text,                      -- signed PDF / PO
  contact_email text,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  approved_by uuid REFERENCES profiles
);
```

### 4.5 Operations flow

1. Anouar negotiates contract (offline / email) with brand
2. Admin enters contract via Retool/Supabase Studio:
   - INSERT into `partner_stand_contracts` with all metadata
   - Mark `slot.kind = 'partner'`
   - Set `status = 'active'` + dates
3. Front-end queries `v_active_partner_stands` view (server is truth, LAW-26)
4. Impressions/clicks tracked in same `stand_impressions` + `stand_clicks` tables (with `source = 'partner:<contract_id>'`)
5. Monthly reconciliation : ops sends partner CSV report from `stand_visibility_metrics`

### 4.6 Pricing rationale (negotiated, not fixed)

| Partner type                                         | 30d range  | Example                              |
| ---------------------------------------------------- | ---------- | ------------------------------------ |
| Tier-1 brand (FIFA, Adidas, Coca-Cola)               | $50k-$200k | "WC2026 official prediction partner" |
| Tier-2 regional (Inwi, Maroc Telecom, Etisalat)      | $5k-$25k   | Telco co-branded campaign            |
| Tier-3 vertical (OneFootball, API-Football, Sportec) | $1k-$5k    | Cross-promo swap (no cash)           |
| Tier-4 micro (local cafés, sport stores MA)          | $200-$1k   | Hyper-local stand_room_country_MA    |

### 4.7 Apple 5.3.4 compliance

Partner stands are **NOT** payment instruments. They are **advertising** that:

- Does not prompt the user to leave Apple's StoreKit billing
- Cannot promise real-money rewards
- Must use Apple's standard `SafariViewController` for external destinations
- Must declare in App Privacy if tracking pixels are used (likely yes for analytics swap)

### 4.8 Revenue projection

| Scenario         | Partners signed pre-launch               | Revenue 30d |
| ---------------- | ---------------------------------------- | ----------- |
| **Conservative** | 1 telco (Inwi) Tier-2                    | $8 000      |
| **Realistic**    | 1 telco + 1 sport brand + 2 cross-promos | $22 000     |
| **Optimistic**   | + 1 Tier-1 official sponsor              | $120 000+   |

---

## 5. SHARED INFRASTRUCTURE (all 3 types use it)

### 5.1 Reused tables

| Table                             | Used by all 3? | Purpose                                             |
| --------------------------------- | -------------- | --------------------------------------------------- |
| `stand_slots`                     | ✅             | Zone definitions + base prices + kind discriminator |
| `stand_impressions`               | ✅             | Partition by month, telemetry                       |
| `stand_clicks`                    | ✅             | Partition by month, click attribution               |
| `stand_visibility_metrics` (0077) | ✅             | Aggregated impressions/clicks per booking           |

### 5.2 Type-specific tables

| Table                     | Stand type          | Why separate                                    |
| ------------------------- | ------------------- | ----------------------------------------------- |
| `stand_bookings`          | #2 Purchased only   | Tipster-owned bookings with R-Coin/IAP audit    |
| `leaderboard_stands`      | #1 Leaderboard only | Auto-rotated, weekly snapshot, criterion-driven |
| `partner_stand_contracts` | #3 Partner only     | B2B contract metadata + approver chain          |

### 5.3 Unified read path

A single view `v_active_stands` joins all 3 sources:

```sql
CREATE VIEW v_active_stands AS
SELECT
  s.id AS slot_id, s.code, s.zone, s.kind,
  COALESCE(b.tipster_user_id, l.user_id) AS user_id,
  pc.partner_name, pc.partner_logo_url, pc.partner_destination_url,
  COALESCE(b.starts_at, l.starts_at, pc.starts_at) AS starts_at,
  COALESCE(b.ends_at, l.ends_at, pc.ends_at) AS ends_at,
  CASE
    WHEN s.kind = 'purchased' THEN b.id
    WHEN s.kind = 'leaderboard' THEN l.id
    WHEN s.kind = 'partner' THEN pc.id
  END AS booking_ref_id
FROM stand_slots s
LEFT JOIN stand_bookings b
  ON s.id = b.slot_id AND b.status = 'active'
  AND b.starts_at <= NOW() AND b.ends_at > NOW()
LEFT JOIN leaderboard_stands l
  ON s.id = l.slot_id AND l.starts_at <= NOW() AND l.ends_at > NOW()
LEFT JOIN partner_stand_contracts pc
  ON s.id = pc.slot_id AND pc.status = 'active'
  AND pc.starts_at <= NOW() AND pc.ends_at > NOW()
WHERE s.is_active = true;
```

This single view powers the Flutter `StandRepository.getActiveStandsForZone(zone)` call regardless of stand kind.

---

## 6. UX SURFACES BY KIND

| Visual treatment | Kind 1 leaderboard               | Kind 2 purchased         | Kind 3 partner                    |
| ---------------- | -------------------------------- | ------------------------ | --------------------------------- |
| Border           | Gold + "TOP 1 SEMAINE" badge     | Subtle teal border       | Branded ribbon "PRESENTED BY X"   |
| Avatar/logo      | User avatar (RivalaAvatar)       | User avatar              | Partner logo (svg)                |
| CTA              | "Voir le profil" → /tipster/[id] | "Suivre" → follow flow   | "Découvrir" → external SafariView |
| Tap analytics    | `leaderboard_stand_clicked`      | `stand_click` (existing) | `partner_stand_clicked`           |
| FOMO copy        | "Cette semaine seulement"        | "Stand vérifié"          | none / partner copy               |

---

## 7. MIGRATION PLAN

3 incremental migrations:

| Migration                          | Purpose                                                                                  | Status           |
| ---------------------------------- | ---------------------------------------------------------------------------------------- | ---------------- |
| `0102_stand_kinds.sql`             | Add `stand_slots.kind` column + leaderboard_stands table + partner_stand_contracts table | TO SHIP          |
| `0103_seed_leaderboard_slots.sql`  | Seed 9 leaderboard zones                                                                 | TO SHIP          |
| `0104_seed_partner_slots.sql`      | Seed 7 partner zones (no contracts yet)                                                  | TO SHIP          |
| `0105_assign_leaderboard_cron.sql` | Cron `assign-leaderboard-stands` schedule (pg_cron Monday 00:01)                         | TO SHIP after EF |
| `assign-leaderboard-stands` EF     | Computes weekly winners + INSERT leaderboard_stands                                      | TO SHIP          |

---

## 8. WHAT TO SHIP NOW vs LATER

### 8.1 Pre-launch (D-18 → D-0)

- ✅ Migration 0102 (kind discriminator + 2 new tables)
- ✅ Migration 0103 (leaderboard slots seed)
- ✅ Migration 0104 (partner slots seed)
- ⚠️ EF `assign-leaderboard-stands` — needed for week 1 reward
- ⚠️ Flutter UI : single `StandWidget` that handles all 3 kinds via `v_active_stands`
- ⚠️ Anouar : sign 1 partner contract before launch (Inwi or local sport brand)

### 8.2 Post-launch v1.1

- Tipster ROI dashboard (`/tipsters/me/roi`)
- Partner self-serve portal (`/admin/partners`)
- Stripe Connect web for direct partner payments

### 8.3 v1.2 / WC2026 wrap-up

- Tipster Patreon-like subscription (P2-1 from sim)
- $RIV tipping for partner cross-promo (W3S-014)

---

## 9. RISKS & MITIGATIONS

| Risk                                                  | Mitigation                                                                  |
| ----------------------------------------------------- | --------------------------------------------------------------------------- |
| Leaderboard winner gets 0 follow-through (no profile) | Add minimum profile completeness check (avatar + bio) before featuring      |
| Partner contract dispute over impression count        | All metrics source-of-truth in `stand_visibility_metrics` (read-only audit) |
| Bot inflates leaderboard for stand-grabbing           | Sybil score (W3S-006 deferred) + manual review for top winners              |
| Apple rejects partner_push_sponsor as spam            | Use only opt-in push channels + clear "Présenté par X" labeling             |
| Leaderboard dominated by same user every week         | Add "winner cooldown" : skip rank #1 if they won last 4 weeks straight      |

---

_End of 3-Stand brainstorm · 2026-05-23 · Kiro CTO Master_
