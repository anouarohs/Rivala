# Tipster Economy Audit - S73.0

## Executive Verdict

Rivala already has the spine of a tipster marketplace: discovery, public profiles, free follow/unfollow, public performance stats, sponsored stands, impression/click telemetry, and social-link fanout. The weak point is monetization depth: a free follow is binary, tipster prestige is mostly static, and there is no visible "become tipster" funnel for a regular user.

S73 should keep the existing Supabase/Riverpod runtime and add economy layers around it: tipster XP, premium follow tiers, dynamic stand pricing, pick amplification, profile pin slots, and community-elected Tipster of the Week.

## Current Runtime Surface Map

| Surface | File / Table | Current state | Monetization value | S73 decision |
|---|---|---|---|---|
| Tipster discovery list | `app/lib/features/tipsters/presentation/screens/tipsters_screen.dart` | Filtered tabs: verified, top 7d, top 30d, trending, my country. Pull-to-refresh, shimmer, empty states. | Medium: directs users to profiles and free follows. | ADAPT: add XP/level and premium tier hints after S73.1/S73.2. |
| Tipster card | `app/lib/features/tipsters/presentation/widgets/tipster_card.dart` | Shows avatar, verified badge, role, follow button, win rate, picks, streak, form. Uses direct `Image.network`. | High: primary conversion card. | ADAPT: add level badge, replace raw network image with cached image, localize hardcoded labels. |
| Follow button | `app/lib/features/tipsters/presentation/widgets/follow_button.dart` | Optimistic free follow/unfollow via RPC. Error snackbar leaks `Error: ...`. | Low today; high after premium tiers. | PORT/EXTEND: keep as free tier control, add upgrade entry point separately. |
| Tipster profile | `app/lib/features/tipsters/presentation/screens/tipster_profile_screen.dart` | Analytics hub with hero, stats, charts, heatmap, follow CTA, share sheet, recent form. Many hardcoded EN labels and raw error copy. | High: conversion page, share asset source. | ADAPT: highest-priority S73 UI surface; add XP, premium follow cards, profile pins, localization. |
| Share sheet | `TipsterProfileScreen._showShareSheet` | In-app share sheet for profile performance summary. No public OG/deep-link image yet. | Medium: organic acquisition. | DEFER to S73/S78: generate OG image later; keep current share path working. |
| Home tipster rail | `app/lib/features/home/presentation/screens/home_screen.dart` | Shows top 7d tipsters plus sponsored stand card. | High: top-of-funnel visibility. | ADAPT: add XP/level once model exists; keep stand blend distinct from organic cards. |
| Sponsored stands | `app/lib/features/stands/*`, `stand_slots`, `stand_bookings` | Active stand fetch, hero/chat/feed cards, impression/click tracking, social-link bottom sheet. | High: existing paid visibility primitive. | EXTEND: S73.3 dynamic pricing, S73.4 pick amplification should not replace stands. |
| Stand telemetry | `get_active_stands`, `track_stand_impression`, `track_stand_click` | RPC-backed impression/click count and partitioned telemetry. | Medium: KPI dashboard foundation. | KEEP: pricing and analytics can build on these counters. |
| Database tipster profile | `supabase/migrations/0009_tipsters.sql` | Stats, links, verification, follower count, trust snapshot. | High: canonical tipster identity. | EXTEND: S73.1 adds XP/level; S73.5 profile pins reference this owner. |
| Database follows | `tipster_follows`, `follow_tipster`, `unfollow_tipster` | Free follow table + atomic follower count update. | Low today. | EXTEND: S73.2 adds tier, active-until, paid lifetime, and tier history. |

## Funnel Audit

| Question | Answer | Evidence | Risk |
|---|---|---|---|
| "Become tipster" taps <= 3? | No visible funnel found. | Search found no runtime `Become tipster` / activation CTA in profile/settings. `tipster_profiles_insert_self` exists at RLS level, but app UI does not expose activation. | High: creator supply depends on users discovering tipster mode manually or externally. |
| Public profile shareable? | Partially. | `TipsterProfileScreen` has an in-app share sheet, but no public URL/OG image generator is wired. | Medium: organic acquisition is weaker than the business model assumes. |
| Lifetime stats visible after 1 settled pick? | Mostly yes. | Card/profile show win rate, ROI, total picks, followers, streak, recent form; model supports lifetime metrics. | Medium: stats are visible but labels are hardcoded EN and empty/low-volume states are flat. |
| Verified trust clear to users? | Partially. | Verified badge exists; trust score remains internal, which matches policy. | Low: badge semantics are okay, but XP will improve prestige clarity. |
| Paid visibility available mobile-first? | Partially. | Stands display in app, but booking/payment remains web/Stripe-side and not a mobile coin flow. | High: S73.4 sponsored pick amplification should become the mobile-first coin loop. |

## Frictions And Bugs

| Severity | Issue | Evidence | Fix owner |
|---|---|---|---|
| High | No user-facing tipster activation funnel. | No app route/CTA writes to `tipster_profiles` insert path. | S73.0 follow-up or S73.1 setup. |
| High | Tipster profile has hardcoded English labels and raw error copy. | `ANALYTICS HUB`, `ROI 30D`, `WIN RATE`, `FOLLOWERS`, `PROFIT EVOLUTION`, `Error: $e`. | S73 UI/localization sweep. |
| High | Free follow is the only follow tier. | `tipster_follows` has only follower/tipster/date today. | S73.2 premium follow tiers. |
| Medium | Tipster card uses raw `Image.network`. | `tipster_card.dart` avatar path. | S77 image cache or S73 card refactor if touched. |
| Medium | Stand booking is not discoverable from mobile tipster profile. | Stands display but no "book stand" CTA found in profile/edit. | S73.3/S73.4. |
| Medium | `follow_tipster` counter increment logic is brittle around idempotent conflict timing. | RPC inserts `ON CONFLICT DO NOTHING` then updates based on `NOT EXISTS created_at < now() - 1 second`. | S73.2 should replace with explicit inserted-row detection. |
| Medium | Tipster profile links include `website_url` in schema/model, while current stand policy says social links only. | `tipster_profiles.website_url`, `SocialLinksBottomSheet` mostly avoids open website. | Keep web links hidden for self-serve tipsters unless founder-curated. |
| Low | Tipster list empty state has no CTA. | EmptyStateWidget has no `ctaLabel` on tipsters empty path. | S76 empty-state sweep or S73 discovery polish. |

## Backend Readiness

| Need | Existing support | Gap |
|---|---|---|
| Tipster XP | None. Player/profile XP exists, but no tipster-specific XP. | Add `tipster_xp`, generated level, and immutable `tipster_xp_transactions`. |
| Premium follow tiers | Free `tipster_follows` table and RPCs. | Add `tier`, `tier_active_until`, paid lifetime, wallet debit, tipster kickback, expiry cron. |
| Dynamic stand pricing | `stand_slots` static prices and `stand_bookings`. | Add effective price view/function and UI explanation. |
| Sponsored pick amplification | Predictions exist; chat pins exist. | Add amplified picks table/RPC and Home/room distribution. |
| Profile pin slots | Tipster profile exists. | Add pin table with 3 slots and moderation path for quote content. |
| Community vote | Trust/stats exist. | Add nomination/vote tables and weekly cron. |

## Recommended S73 Order

1. `S73.1` Tipster XP track first. It is the least commercially risky prestige layer and can render on cards/profile/chat identity without changing paid behavior.
2. `S73.2` Premium follow tiers second. It touches coins and recurring expiry, so it needs the strongest RPC/test pass.
3. `S73.3` Dynamic stand pricing third. Keep it isolated to pricing/read paths before adding new paid boost surfaces.
4. `S73.4` Sponsored pick amplification fourth. It reuses coins and chat visibility, but must not blur organic vs sponsored labeling.
5. `S73.5` Profile pin slots fifth. It benefits from XP/tier status already being visible.
6. `S73.6` Tipster of the Week last. It is community/social and should not block the core paid loops.

## S73 Non-Negotiables

- Visibility must be earned, paid, or community-elected; never silently gifted.
- Paid follow/boost features must be coin-ledger backed and idempotent.
- Sponsored surfaces must stay visibly labeled and distinct from organic ranking.
- Tipster stats copy must avoid gambling-profit promises; use performance/record language.
- New tipster widgets must use directional layout and Latin numerics in RTL.
- Every paid or prestige interaction gets analytics constants and CHECK coverage.

