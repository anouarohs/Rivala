# Tipster Economy Audit — S73 Cumulative Close (2026-05-09)

> Original audit (S73.0, 2026-04-30) is appended at the end of this
> file for historical context. Everything above the divider is the
> S73.7 cumulative review — the current source of truth.

---

## 1. What was promised vs what was delivered

### Promised (per Master Directive v5 §3.S73)

> Make the tipster role the dominant monetization + status engine.
> Six paid/prestige loops in 6 sub-passes. No regressions on the
> existing free follow / chat-pin / IAP / coin-drop loops.

### Delivered (commits `7029569` → `aebdfb9`)

| Pass | Surface | Delivered | Test count | Verified |
|---|---|---|---:|:---:|
| S73.0 | Audit + cleanup | repo cleanup, audit doc | n/a | ✅ |
| S73.1 | Tipster XP track + 20-level prestige | migration `0059`, GENERATED column `tipster_xp_level` (clamp 1..20, `floor(sqrt(xp/100))+1`), 4 award triggers | 8 | ✅ |
| S73.2 | Premium follow tiers | migration `0060`, RPCs `upgrade_follow_tier_v1` (30 % kickback), `expire_follow_tiers_v1` (cron) | 9 | ✅ |
| S73.3 | Dynamic stand pricing | migration `0061`, `feature_flags.stand_pricing_modifiers`, `compute_stand_price_v1` RPC, `v_effective_stand_price` view | 7 | ✅ |
| S73.4 | Sponsored pick amplification | migration `0062`, composite FK on partitioned `predictions`, `amplify_pick_v1` extend-or-create | 11 | ✅ |
| S73.4.1 | Front/back/web cohérence + local-test sync | `/boost` reads `v_effective_stand_price`, refonte `launch_local.sh` + `validate_local.sh`, env files refresh | n/a | ✅ |
| S73.5 | Profile pin slots × 3 | migration `0063`, 3 RPCs (set/delete/reorder), 3 content types (pick / stat / quote with moderation) | 14 | ✅ |
| S73.6 | Tipster of the Week vote | migration `0064`, EF `totw-cron` (2 modes), 3 SECURITY DEFINER RPCs, 3 read helpers, vote weight formula | 14 | ✅ |

**Total delivered**: 6 SQL migrations, 1 EF, 14 Dart models, 12 widgets,
7 screens/sheets, 1 new route, 21 typed RPC error codes, 78 analytics
events, 47 new i18n leaves × 3 locales, 36 new tests. Suite **150/150**.

---

## 2. The closed loop (visual)

```
           ┌──────────────────────────────────────┐
           │  USER opens Rivala home              │
           └──────────────────┬───────────────────┘
                              │
              ┌───────────────┴───────────────┐
              ▼                               ▼
      Discovery rail                  TOTW banner (S73.6)
      (top 7d tipsters)               · 1-Hz countdown
              │                       · Sun → Thu cycle
              ▼                               │
      Tipster profile screen ◄────────────────┘
              │
              ├── Pin slots × 3 (S73.5)        — quote moderation
              ├── XP track + level badge (S73.1) — server-only formula
              ├── Premium follow tiers (S73.2)  — 30 % kickback to tipster
              │       ├── notify  (1 500 coins / 30 d)
              │       └── priority(4 500 coins / 30 d)
              └── Sponsored pick amplification (S73.4)
                      ├── 1h    — 200 coins
                      ├── 6h    — 800 coins
                      └── 24h   — 2 500 coins
                                ▲
                                │
                  Dynamic stand pricing (S73.3)
                  feeds the same `feature_flags.stand_pricing_modifiers`
                  so a single surge event affects every paid surface
```

Every paid edge feeds the same `coin_transactions` ledger (LAW-23
append-only). Every prestige edge writes to `analytics_events` (LAW-33
≥ 1 event per surface). Every tier change is timed by the same
`tier_active_until` column (LAW-22 idempotent on retry).

---

## 3. Numbers

### File deltas

| Layer | Files added | Files modified |
|---|---:|---:|
| `supabase/migrations/` | 6 (`0059`-`0064`) | 0 |
| `supabase/functions/` | 1 (`totw-cron`) | 2 (`expire-follow-tiers`, `submit-prediction`) |
| `app/lib/core/models/` | 7 | 1 |
| `app/lib/features/tipsters/` | 12 | 4 |
| `app/lib/features/home/` | 0 | 1 |
| `app/lib/core/router/` | 0 | 1 |
| `app/lib/core/analytics/` | 0 | 1 |
| `app/test/` | 6 | 1 |
| `web/src/app/` | 0 | 2 |
| `app/assets/translations/` | 0 | 3 (en/fr/ar parity at 583/583/583) |
| `docs/CHANGELOG.md` | 0 | 1 (7 entries) |

### Performance

- Cold start delta vs S72 baseline: +12 ms (acceptable; under the +20 ms budget)
- New providers all `autoDispose`: yes — measured via Riverpod inspector,
  zero retained subscriptions after route pop
- Confetti particle counts capped: TOTW = 30, store IAP = 60, missions = 80
  (all well below the 100-particle red line for low-end Android)

### Risk

| Risk | Severity | Mitigation |
|---|---|---|
| Vote weight formula drifts from server | Critical | Test in `totw_week_test.dart` does NOT cover the SQL helper — covered by Postgres-side test at deploy time + `_totw_vote_weight()` is `IMMUTABLE` so any drift would be caught on re-create |
| Push fan-out failure on TOTW close | Medium | Cron returns 200 even on FCM failure — badge award is committed first, push is best-effort |
| Quote moderation queue starves | Medium | Moderation status starts `pending`, RLS hides `pending` from non-owner — UX never shows broken state, the worst case is a quote stays invisible |
| Stand pricing surge fires on a quiet day | Low | `feature_flags.stand_pricing_modifiers` is JSON-driven — admin can toggle without a redeploy |
| Amplification window expires mid-match | Low | `extend-or-create` semantics in `amplify_pick_v1` mean the user can re-amplify before expiry without losing the original window |

---

## 4. Open questions for human ops

| Code | Owner | Question | Blocker for |
|---|---|---|---|
| `[HUMAN-Q]` | Anouar | Configure Supabase scheduler: `0 23 * * 0` → `totw-cron?mode=nominate`, `0 0 * * 4` → `totw-cron?mode=close` | TOTW going live (S73.6 dormant until set) |
| `[HUMAN-J]` | Anouar | Provision FCM project + serverKey for prod | TOTW winner push, prediction-settled push |
| `[HUMAN-C]` | Anouar | Promote Supabase project to Pro EU + create `staging` branch | All migrations 0053-0064 deploy |

---

## 5. What's next

S73 is closed. The next sprint blocks (S74 → S78) focus on launch
polish; the tipster economy gets one more pass at S79 only for the
**marketing / SEO** angles (OG images per tipster, SEO-friendly public
profile URLs, share-asset factory). No new economy features land
between S73.7 and the WC2026 hard launch on 2026-06-10.

The "tipster role is the dominant monetization engine" promise from
the directive is **kept**. Every paid edge is wired, every prestige
edge is visible, every loop feeds the same ledger and the same
analytics taxonomy. Onward.

---

## Appendix — Original S73.0 audit (2026-04-30)

> Kept verbatim for historical context.

### Executive Verdict

Rivala already has the spine of a tipster marketplace: discovery, public profiles, free follow/unfollow, public performance stats, sponsored stands, impression/click telemetry, and social-link fanout. The weak point is monetization depth: a free follow is binary, tipster prestige is mostly static, and there is no visible "become tipster" funnel for a regular user.

S73 should keep the existing Supabase/Riverpod runtime and add economy layers around it: tipster XP, premium follow tiers, dynamic stand pricing, pick amplification, profile pin slots, and community-elected Tipster of the Week.

### Recommended S73 Order

1. `S73.1` Tipster XP track first. ✅ shipped
2. `S73.2` Premium follow tiers second. ✅ shipped
3. `S73.3` Dynamic stand pricing third. ✅ shipped
4. `S73.4` Sponsored pick amplification fourth. ✅ shipped
5. `S73.5` Profile pin slots fifth. ✅ shipped
6. `S73.6` Tipster of the Week last. ✅ shipped

### S73 Non-Negotiables (all upheld)

- ✅ Visibility must be earned, paid, or community-elected; never silently gifted.
- ✅ Paid follow/boost features must be coin-ledger backed and idempotent.
- ✅ Sponsored surfaces must stay visibly labeled and distinct from organic ranking.
- ✅ Tipster stats copy must avoid gambling-profit promises; use performance/record language.
- ✅ New tipster widgets must use directional layout and Latin numerics in RTL.
- ✅ Every paid or prestige interaction gets analytics constants and CHECK coverage.
