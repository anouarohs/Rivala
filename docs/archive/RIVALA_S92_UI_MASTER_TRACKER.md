# RIVALA — S92 UI / Design Master Tracker (nothing forgotten)

> Founder asked: reconcile the **whole** thread so no UI pass is dropped — we'd
> started UI passes before the asset work. This is the single source of truth
> for every visual/UX thread: what's **done** (with commit evidence), what's
> **backend-done / UI-pending**, what's **not started**, and what's **human**.
> Cross-references: S90 economy sim, S91 fair-economy blueprint, S92 asset
> strategy v2, the S92 Claude-Design `Design_Delta_Report` + `Repo_Truth_Map`.

Legend: ✅ done · 🔧 backend done / UI pending · ⏳ not started · 🧑 human/designer · ⚪ proto-only (no app work needed)

---

## A. Visual identity pass (this session — SHIPPED)

| Item | Status | Evidence |
|---|---|---|
| Real country flags (premium SVG + iOS-26 sheen/border) — replaced ugly emoji boxes on home/leaderboard/tipster/chat | ✅ | `country_flag.dart`, `ca16fe3` (v18.3.9) |
| Real club logos (licensed API CDN, cached) — `TeamCrest` cascade; **match cards pass `match.homeTeamLogo`** (hero/featured/standard) so they light up when API is live | ✅ | `team_crest.dart` + `hero_match_card_v18.dart:315/330/361`, `match_card.dart:80`, `featured_match_hero_card.dart:97` |
| DiceBear premium avatars (deterministic, cached) — 7 surfaces: leaderboard list+podium, country-war, profile elite card, tipster hero, chat messages+preview, referral, TOTW vote+winner | ✅ | `rivala_avatar.dart`, `c6b4b8a`/`08a3f6a`/`145c2b9` (v18.3.10/12/13) |
| `PremiumChip` primitive (gradient + specular + glow + glyph) | ✅ | `premium_chip.dart`, `7f49e71` |
| Premium badges via the recipe: **level**, **streak**, **division**, **stand-surge** | ✅ | `tipster_level_badge.dart`, `streak_multiplier_badge.dart`, `division_badge_widget.dart`, `stand_surge_badge.dart` (`7f49e71`/`145c2b9`) |
| Chat avatars: flat initial → DiceBear + role ring | ✅ | `chat_message_views.dart` `7f49e71` |
| Arabic font (IBM Plex Sans Arabic, 4 weights) bundled + pubspec live + theme fallback — AR typography unblocked | ✅ | `app/assets/fonts/`, `pubspec.yaml`, `app_theme.dart`, `145c2b9` |
| Purple "BAR" crest | ⚪ proto-only — Flutter `club_brand_colors` is clean (Barça = garnet+blue) |
| Prototype text-overlap bugs (WC "2026"/pill, cosmetic tier labels) | ⚪ proto CSS only — not in Flutter |

## B. Premium UX component passes (earlier sprint — SHIPPED)

| Item | Status | File |
|---|---|---|
| Chrome-ring crest system (gold/silver/diamond tiers) | ✅ | `club_crest_premium.dart` |
| StatMuse-grade data stat card | ✅ | `statmuse_stat_card.dart` |
| Derby of the Day card (6-state) + **Double-Down ×2** | ✅ | `derby_of_the_day_card.dart` (+ `0134`) |
| MyClub FC card (halving UI, network-boost badge, mascot, roster) | ✅ | `my_club_card.dart` |
| Mining ledger / Match Log UI | ✅ | `match_log_screen.dart`, `mining_ledger_repository.dart` |
| Prediction sheet pre-fill (1X2 side) | ✅ | `prediction_sheet.dart` |
| Referral card + mining-boost (Security Circle) banner | ✅ | `referral_card.dart` |
| Elite member card (StatMuse stats) | ✅ | `elite_member_card.dart` |
| Tipster card / match card chrome framing | ✅ | `tipster_card.dart`, `match_card.dart` |
| Onboarding premium (club/username/skip modal) | ✅ | `onboarding_*_screen.dart` |
| i18n: referral dialog, avatar_shop (spin-off `884d75e`) | ✅ | — |

## C. S92 prototype-proposed screens → repo truth → status

> The Claude-Design `Design_Delta_Report` proposed these UI passes. Mapped to
> what actually exists + whether the backend is ready. **These are the "UI
> passes we started" — most are still deltas.**

### Core loop
| Screen | Proto tag | Backend | UI status | Note |
|---|---|---|---|---|
| Derby ×2 Double-Down | UPGRADE | ✅ `0134` | ✅ **done** | shipped end-to-end |
| Home (live-border cards, country-war, missions teaser) | UPGRADE | ✅ | 🔧 partial | cards + country-war exist (flags fixed); live-border sweep + skeletons not confirmed |
| Match detail (tabs, momentum, sticky glass predict) | UPGRADE | ✅ | 🔧 exists | momentum bar + goal-flash polish pending |
| Prediction sheet ("odds"→"multiplier" relabel) | UPGRADE | ✅ | ⏳ check | confirm anti-gambling relabel done in UI |
| **History · ROI · Cash-out** | NEW surface | partial (`MatchMarketplace`/trade) | ⏳ not built | ROI/accuracy summary + early cash-out UI |

### Competition & social
| Screen | Proto tag | Backend | UI status |
|---|---|---|---|
| Leaderboard multi-axis (ROI/accuracy/streak · friends/country tabs) | UPGRADE→NEW | single-axis exists | ⏳ tabs not built |
| Tipster track record (verified W/L·ROI, form strip, copy-picks) | UPGRADE | partial | ⏳ transparent record + Copy Picks not fully surfaced |
| **Head-to-Head duels** | NEW | none | ⏳ not built |
| **Private leagues** (friends) | NEW | none | ⏳ not built |
| **Activity feed + share card** | NEW | `GlobalActivity` (global, not social) | ⏳ not built |

### WC2026 + economy + account
| Screen | Proto tag | Backend | UI status |
|---|---|---|---|
| **WC2026 hub** (groups/bracket/winner/country boards) | NEW | generic `TournamentHub` only | ⏳ dedicated hub not built |
| **Cosmetic ladder UI** (1k/5k/15k/40k) | NEW UI | ✅ **`0135` catalog + `unlock_cosmetic` + secure `unlock_avatar`** | ✅ **done (v18.3.14)** — `/profile/cosmetics` (Buy/Owned, premium rarity framing, "expression never rank"). Equip + designer frame art = follow-up |
| Wallet (balance hero, 7-day earned/spent, ledger) | UPGRADE | ✅ | 🔧 exists, polish pending |
| Mining + Security Circle (+12% boost tiles) | UPGRADE/FIX | ✅ `0131` fix | 🔧 boost now non-zero; tiles UI polish pending |
| Store ("gift not power" framing, pack-opening) | UPGRADE | ✅ `0133` flags | 🔧 reposition flags set; UI copy pending |
| **Guest play** (no-account first pick, soft wall) | NEW | account-first today | ⏳ not built |
| Settings **numerals toggle** (Western/Eastern) | NEW | — | ⏳ not built |
| Skill-not-gambling explainer | UPGRADE | — | ✅ `ResponsiblePlayScreen` exists |

### Global chrome (cross-cutting UI passes)
| Item | Status | Note |
|---|---|---|
| Liquid-glass nav discipline (glass on chrome only, ≤2 layers) | ⏳ partial | flags/badges now use iOS-26 sheen; full nav/app-bar glass audit pending |
| Coin count-up odometer (`CoinChip`) | ⏳ check | confirm exists / build |
| Reusable state system (Shimmer skeletons / empty / error / offline) | 🔧 partial | `ShimmerCard` exists (54 uses); some screens still use `CircularProgressIndicator` for content (S88 finding — 16 screens) |
| RTL mirroring full audit | 🔧 partial | AR font now bundled; per-screen RTL QA pending (runtime) |
| Zero violet bleed | ✅ | verified clean in Flutter |

## D. Pending UI close-outs (ranked, no new backend needed)

1. ✅ **DONE (v18.3.14)** — Cosmetic Ladder shipped (`/profile/cosmetics`: catalog, Buy/Owned, premium rarity framing, fairness banner). **Remaining:** equip mechanism (set an owned frame active on `RivalaAvatar` — needs an equip column/RPC) + designer raster/Lottie frame art.
2. **Loading-pattern sweep** — replace `CircularProgressIndicator` with `ShimmerCard` skeletons on the 16 content screens (S88 list: wallet, notifications, search, badges, prediction_history, profile, match_log, inventory, tipster_dashboard, tipster_profile, marketplace×2, chat rooms×2, admin).
3. **Twemoji emoji wiring** — run `scripts/fetch_premium_assets.py`, declare `assets/emoji/`, swap the ~17 UI emoji (🔥⚽🏆…) to `SvgPicture.asset` for cross-platform consistency.
4. **Prediction sheet relabel check** — ensure "odds" → "multiplier" everywhere (Apple 5.3.4).
5. **i18n**: confirm tipster_dashboard spin-off landed; sweep any remaining hardcoded strings.

## E. Human / designer assets (can't be code-generated)

| Item | Owner |
|---|---|
| App icon: dedupe 3 versions → 1 cinematic 3D 1024² | 🧑 designer |
| Division artifact **Elite (G5) MISSING** + re-grade ramp | 🧑 designer |
| Division **mascots: rookie + starter MISSING** | 🧑 designer |
| WC/hero banner photographic composite (no real faces/crests) | 🧑 designer |
| Cosmetic-frame raster/Lottie set (1k/5k/15k/40k tiers, animated high tiers) | 🧑 designer |
| Self-host DiceBear (privacy, optional) | 🧑 infra |

## F. Backend/economy passes done this session (context — not UI)
`0130` integrity (digest/double-credit/IDOR/derby-gap) · `0131` referral boost revived · `0132` referral anti-farm · `0133` fair-economy calibration · `0134` Derby Double-Down · `0135` cosmetics catalog + `unlock_avatar` security fix. Docs: S90 sim+QA+anti-abuse, S91 fair-economy blueprint, S92 asset strategy, HUMAN actions report.

---

### The one-line truth
**Identity visuals (flags/logos/avatars/badges/fonts) = DONE.** The remaining UI work is (1) the **avatar_shop cosmetic-ladder screen** (backend ready), (2) the **loading-skeleton sweep**, and (3) the **prototype's [NEW] screens** (guest play, WC2026 hub, history/cash-out, duels, private leagues, activity feed, multi-axis leaderboard, numerals toggle) — all tracked above so none is forgotten.
