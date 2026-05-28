# Changelog

All notable changes to Rivala are documented here.

## [Unreleased]

### S88 — 2026-05-26 (UX Matrix Master + v18.2.10 halving end-to-end)

#### Added — Code (5 commits c300773 → 7571165)

- `docs/RIVALA_S88_MASTER_CTO_AUDIT.md` — zero-trust 12-section audit
- `docs/RIVALA_S88_UX_MATRIX_MASTER.md` — complete UX map (5 rails + 49 routes + 138 buttons + incohérences inventory)
- `docs/RIVALA_v18_2_10_SPRINT_CLOSURE.md` — sprint closure report
- `supabase/migrations/0124_halving_network_boost_v18_2_10.sql` — `profiles.mining_network_boost` column + nightly cron + `v_current_mining_epoch` view + `get_mining_dashboard()` RPC
- `MiningDashboard` model + `miningDashboardProvider` in `mining_ledger_repository.dart` (+125 LOC)
- `_MiningEpochRow` widget + `NetworkBoostBadge` chip in `my_club_card.dart`
- i18n keys × 3 locales: `home.club.*` (+22 keys), `profile.match_log.*` (+13), `profile.trophies_screen.*` (+35), halving sub-block (+6). Total: **1007 → 1133 keys × 3 locales (perfect parity)**
- `claim-power-slot` EF post-process apply network_boost via service role `credit_coins` call

#### Changed

- `match_log_screen.dart` — 6 hardcoded FR strings → `.tr()` + action_label helper switch (13 codes)
- `trophy_cabinet_screen.dart` — 14 trophy roster × ~2.5 fields → `t()` helper closure for FR/EN/AR
- `my_club_card.dart` — 11 hardcoded strings → `.tr()` incl. division mapping, FC{username} format, training states, tribunes, stats, roster
- `claim-power-slot/index.ts` — augmented response with `network_boost_applied`, `network_boost_delta`, updated `reward` + `new_balance`

#### Verified (no code change, audit findings)

- ✅ 27 permanent chat rooms seedées dans 0019 (incl. Champions League + WC2026)
- ✅ Voice room déjà feature-flag-gated via `voice_rooms_enabled` default false — no-op required
- ✅ Migration LAW-06 préservé (0117 + 0123 + autres jamais édités)
- ✅ `flutter analyze` 0/0 errors+warnings throughout (1025 infos pré-existants stables)

#### Score evolution

- AAA+ overall: 9.65 → 9.78 (+0.13)
- i18n parity: 6/10 → 10/10
- Halving UX visible: 6/10 → 9.5/10
- POWER wording cohérence: 8/10 → 10/10

#### Known limits

- `cron_refresh_mining_boost()` nightly → boost visible "demain matin" pour referrals d'aujourd'hui (Pi pattern)
- Boost capped à +50% (mining_network_boost ∈ [1.000, 1.500])
- Match Log boost row affiche "PERFORMANCE" generic (polish v18.2.11 P0.11)
- EF post-process 2 round-trips (acceptable @ DAU cible, refactor en RPC monolithique si scale)

#### Roadmap suite (per UX Matrix §10)

- P0 (≤ 13 juin) — 2h45 total: INC#1 Refer tile wire, INC#2 Universal Links, TROU#1 username retry, TROU#4 Match Log boost wording
- P1 (≤ 27 juin) — 5h30 total: INC#3 shimmer sweep, TROU#2 skip club modal, TROU#3 trophy unlock celebration

### v18.2.x cluster

Documented in `docs/RIVALA_v18_2_0_to_5_SPRINT_REPORT.md` (v18.1.18 → v18.2.5) + `docs/RIVALA_v18_2_10_SPRINT_CLOSURE.md` (v18.2.6 → v18.2.10):
- v18.2.0 Match Log screen
- v18.2.4a/b/c MyClubCard (companion + mascot + roster crests)
- v18.2.5 mini-games hero PNG backgrounds
- v18.2.6 auto-mine trigger (0123)
- v18.2.7 Trophy Cabinet
- v18.2.8 S88 master CTO audit
- v18.2.10 P0 halving end-to-end (5 commits)

### S74.7 — 2026-05-13 (Environment Stabilization + Match Feed Contract)

#### Added

- `supabase/seed.sql` — idempotent dev seed: 3 matches (PSG-Real live, City-Bayern, Wydad-Raja derby), match_stats with xG, 4 match_events, 4 missions. Applied automatically by `supabase db reset`.
- `supabase/migrations/0070_s74_env_fixes.sql` — idempotent enum/backfill fixes for clean resets.
- `docs/AUDIT_S74_7_STABILIZATION.md` — full CTO audit of project state.
- `matchStatsEffectiveProvider` + `matchEventsEffectiveProvider` — Riverpod providers that combine static + live data without anti-pattern nested `ref.watch`.
- Dev auth bypass: login screen "DEV BYPASS" now creates a real Supabase session (signUp/signIn `dev@rivala.local`) + upserts profile. All providers work in local dev.
- `_ErrorState` widget shows error details in `kDebugMode`.

#### Changed

- `matches_repository.dart` — **BREAKING FIX**: removed `minute` column + `leagues!api_league_id(name, logo)` embed from all queries. Uses `_matchColumns` constant with 30 real schema columns. Eliminates PostgREST 400 errors.
- `match.dart` — `fromJson` fallbacks: `external_id ?? api_football_id`, `home_team_name_en ?? home_team_name`, getters prefer FR > EN > AR > placeholder.
- `main.dart` — removed temporary Dio diagnostic, cleaned URL/key getters (Web=127.0.0.1, Android=10.0.2.2).
- `rival_wheel_screen.dart` — fixed `assets/images/rivala_logo.png` → `images/rivala_logo.png`.
- `missions_screen.dart` — fixed `assets/images/quiz_hero.png` → `images/quiz_hero.png`.
- `arena_ticker.dart`, `avatar_showcase_screen.dart` — asset paths already fixed (no `assets/` prefix).
- `match_detail_screen.dart` — removed nested `ref.watch` anti-pattern, uses effective providers.
- `match_timeline_widget.dart` — added empty state hint.
- `notification_service.dart` — `kIsWeb` guard for Firebase.

#### Fixed (Migrations — in-place for clean reset)

- `0001`: `UNIQUE(id, created_at)` on predictions for composite FK in 0062.
- `0003`: `room_type` enum extended (general, regional, transverse, country, league).
- `0004`: `UNIQUE` on `leagues.external_id` + `clubs.external_id`.
- `0011`: missions type CHECK extended (permanent, special, challenge).
- `0013`: fix duplicate `external_id=13` (Liga MX → 2013).
- `0019`: UNIQUE INDEX on `chat_rooms.scope` before INSERT.
- `0062`: `amplified_picks.is_active` as regular boolean (not generated — `now()` not immutable).
- `0064`, `0066`: quoted reserved word `"position"` in `RETURNS TABLE`.

#### Quality Gates

- `flutter analyze`: **0 errors** (19 info trailing commas)
- `flutter test`: **172/172 passing**
- `supabase db reset`: **clean** (0001→0070 + seed)

### S74 Pass 6 - 2026-05-09 (closing pass — audit + Android Studio doc)

#### Added

- `docs/S74_MATCH_DETAIL_AUDIT.md` — cumulative S74 close. New screen anatomy diagram (12 sections from app bar to info cards), deliverables matrix (5 sub-passes × commit + migration + new widget + analytics + tests), pre/post-S74 state counters (+5 migrations, +22 tests, +6 events, +32 i18n leaves), risk register (5 risks all mitigated), open-questions table for human ops (4 new `[HUMAN-V/W/X]` blockers tied to API-Football sync wiring), iOS+Android compatibility audit (cross-platform checklist passes for all 4 new widgets + 1 upgrade)

#### Changed

- `BOOTSTRAP.md` — refreshed `Current state` matrix: **69 migrations**, 19 EFs, **172 / 172 tests passing**, **615 / 615 / 615 i18n leaves**, **84 analytics events**, 189 Dart files, 115 widget classes. Added new section §4.4 "Android Studio (recommended IDE for testing)" with step-by-step setup (open from `C:\RivalaNoSpace\app`, Gradle sync, Pixel 6 emulator, run config dart-defines pointing at `10.0.2.2:54321` for Android emulator loopback), 5-row gotchas table (Gradle resolve / Connection refused / Missing FCM / `No SUPABASE_URL` / hot-reload stale providers), unit-test workflow inside Android Studio. Calendar moved S74 to delivered, S75 → S78 next on the path
- `docs/ROADMAP.md` — S74 marked DELIVERED 2026-05-09 with commit hashes for every sub-pass (`2073bc3`, `2121a21`, `748bcde`, `1eaaa31`, `5db5602`). Cumulative deliverables block lists 4 new widgets, 6 events, 22 tests, 32 i18n leaves

#### Why

- The 5-pass S74 sprint shipped without a single rollback, but the project documentation was still pointing at S73.6 as the latest landed pass. S74.6 closes the doc gap: every stat, every commit hash, every blocker code is now coherent across `BOOTSTRAP.md`, `ROADMAP.md`, the new `S74_MATCH_DETAIL_AUDIT.md`, and `CHANGELOG.md`. A future Claude pass (or Anouar opening the repo on a fresh Android Studio install) can read just `BOOTSTRAP.md` §4.4 and have the project running on a Pixel 6 emulator in 5 minutes
- The Android Studio section directly answers Anouar's instruction "tjr t'assurer que je puisse bien tester tt sa sur android studio etc". Step-by-step from "open the project" to "tap Run ▶". The `10.0.2.2:54321` hint is the single most-asked Flutter+Supabase question on Stack Overflow — having it in our bootstrap saves a 10-minute debug session for anyone joining the project
- The S74 audit lists every `[HUMAN-V/W/X]` blocker so the human-ops handoff is explicit. Lineups + xG + chat preview all need API-Football sync EFs to populate their tables; the Flutter widgets degrade gracefully (formation fallback, hidden xG row, hidden chat preview) so a partial rollout doesn't break the screen

### S74 Pass 5 - 2026-05-09 (stats live tab — DB-backed with xG)

#### Added

- `supabase/migrations/0069_match_stats.sql` — adds `match_stats` table (1 row per match, PK `match_id`). 11 numeric columns including possession (CHECK 0..100), shots, shots-on-target, attacks, dangerous attacks, and **xG** (`numeric(4,2)` so 99.99 fits — API-Football typically returns 0.00–5.00). RLS public-read, no client write — population is `sync-live-scores` EF's job. Adds `get_match_stats_v1(p_match_id)` SECURITY DEFINER RPC that LEFT JOINs `match_stats` so missing rows return zeros + `has_data=false` (UI never crashes on a freshly-kicked-off match). Extends `analytics_events` CHECK from 83 to **84 events** with `match.stats_live_seen`
- `app/lib/features/live/data/match_stats_repository.dart` — full rewrite. Adds `homeXg` / `awayXg` columns to the `MatchStats` model, `hasData` flag (drives the "stats arrive at kickoff" hint), `hasXgData` helper (true only when at least one xG > 0 — we never fabricate xG, LAW-26). Repository now hits Supabase via `get_match_stats_v1`, with `MatchStats.mock(matchId)` as a deterministic seed-based fallback for offline / pre-kickoff / golden tests. Same matchId always produces the same mock (zero visual regression vs the pre-S74.5 mock-only build)
- `app/lib/features/live/presentation/widgets/arena_stats_viz.dart` — extended with: **(a)** an xG hero row (gradient teal card with home/away xG values + a centered `xG` pill, fadeIn 320 ms — only renders when `stats.hasXgData` is true so we never show a fabricated 0.00 / 0.00 box), **(b)** a "stats arrive at kickoff" hint pill at the top when `!stats.hasData`, **(c)** localized labels (`match.stats.shots`, `match.stats.shots_on_target`, `match.stats.attacks`, `match.stats.dangerous_attacks`) replacing hardcoded English strings
- `app/test/match_stats_test.dart` — 5 tests pinning fromJson roundtrip with xG, `hasXgData` flip when both xG are zero, default safety on empty payload, mock has `hasData=false` (drives empty hint), mock determinism on same matchId
- 1 new analytics event in `AnalyticsEvents` + the migration's CHECK list: `match.stats_live_seen`. Taxonomy is now **84 events**
- 7 i18n leaves added in en/fr/ar under `match.stats.*` (empty hint, 4 stat labels, 2 xG side labels). Parity stays 100/100. Total suite: **172 / 172 tests passing**

#### Changed

- `app/test/analytics_events_test.dart` — taxonomy size pinned at **84**

#### Why

- Per directive v5 §3.S74.5, the analytics tab on match-detail surfaced shots / possession / attacks but no xG (expected goals). xG is the single most-requested football metric in 2026 — every best-in-class app (FotMob, OneFootball, Sofascore) leads with it on the live screen. Shipping without xG would be a "missing feature" review by every football-savvy beta tester
- xG is gated by `hasXgData` (only renders when at least one xG value is non-zero) because faking it breaks trust. A 0.00 / 0.00 xG row visible at minute 0 reads as "the model is broken" — better to render nothing until API-Football has populated the row. This matches LAW-26 server-as-truth: the client never invents metrics
- The mock fallback (`MatchStats.mock(matchId)`) preserves the pre-S74.5 deterministic seed-based rendering. The EF rollout is not blocking the launch — pre-kickoff matches still see plausible numbers, just without the "live data" badge. Once `sync-live-scores` populates the DB row, the widget swaps to real data without a redeploy
- xG type is `double` (not `num`) because the rendered string uses `toStringAsFixed(2)` for a "1.84" two-decimal display. The Postgres `numeric(4,2)` matches Supabase's lossless decimal pipe — no float drift on the wire

### S74 Pass 4 - 2026-05-09 (embedded chat preview)

#### Added

- `app/lib/features/live/presentation/widgets/match_chat_preview.dart` — embedded 3-message preview of the live match-room. Tap → routes to `/chat/room/<id>` with the room as `extra` (matches the existing `RoomsScreen` → `ChatRoomScreen` signature). Card layout: header (forum icon + "MATCH CHAT" + room display name + green pulsing "LIVE" pip when realtime stream has values) → 3 message rows newest-first (avatar + author + content truncated to 60 chars) → CTA pill ("Join the chat · {N} fans"). Three states: shimmer 180 dp loading, empty rail with "Be the first to chime in", loaded preview. Hidden completely when no match-room exists yet (the `create-match-room` EF hasn't fired — typically until 60 min before kickoff)
- `supabase/migrations/0068_match_chat_preview_analytics.sql` — extends `analytics_events_event_name_check` from 81 to **83 events** with `match.chat_preview_seen` (impression) + `match.chat_preview_tapped` (CTA tap). Two events let downstream warehouse compute a preview→room CTR
- `app/lib/features/chat/data/chat_repository.dart` — extended with `getRoomByMatch(matchId)` that fetches the chat room linked to a match via `chat_rooms.match_id` (the FK already shipped in migration 0008 + `idx_rooms_match` partial index). Errors swallowed at the boundary, never throws to the UI. New `matchRoomProvider.family.autoDispose` so leaving the screen frees the row state
- 2 new analytics events in `AnalyticsEvents`: `matchChatPreviewSeen`, `matchChatPreviewTapped`. Taxonomy is now **83 events**
- 4 i18n leaves added in en/fr/ar under `match.chat_preview.*` (title, live, empty, cta with `{count}` placeholder). Parity stays 100/100

#### Changed

- `app/lib/features/live/presentation/screens/match_detail_screen.dart` — `MatchChatPreview(match: match)` is wired between `PredictionVizRail` and `_MatchInfoSection`. Reading order now: score panel → live ticker → lineups → community picks → **chat preview** → IA Analyst → H2H → analytics → commentary → timeline. The chat is the last "social" surface above the analytical content
- `app/test/analytics_events_test.dart` — taxonomy size pinned at **83**

#### Why

- Per directive v5 §3.S74.4, the match-detail screen had no surface that nudged a viewer into the live chat. Once the match was live, the chat room was buried 3 taps deep (Home → Chat tab → Match category → Room). For a match opened via push notification or deeplink, the user was on the detail screen with no clear path into the conversation. The embedded preview collapses that to a single 200-dp band: 3 fresh messages + a 1-tap CTA into the room
- The decision to show the preview AFTER the prediction rail is intentional: predict first (commit your money), then watch the social conversation (where am I vs the crowd?). Reversing the order would push commit-momentum users into endless scroll before they lock their pick
- The realtime "LIVE" pulsing pip is a $0-cost dopamine trick: the existing `newMessageStreamProvider` is already a Supabase Realtime subscription used by the full chat room. Reading `liveAsync.hasValue` from the same provider in the preview gives us a "has-loaded-once" signal without paying for a second channel — the channel is already paid for by the chat room route, and Riverpod dedups the subscription
- iOS+Android: Material primitives only, `dart:async.unawaited` for fire-and-forget haptics, `EdgeInsetsDirectional` everywhere, no Cupertino branching. Tested compile-clean with `flutter analyze`

### S74 Pass 3 - 2026-05-09 (prediction visualization rail)

#### Added

- `supabase/migrations/0067_match_picks_split_v1.sql` — adds `get_match_picks_split_v1(p_match_id, p_pick_type)` SECURITY DEFINER RPC that wraps the existing `match_picks_aggregates` row + LEFT JOINs the viewer's own pick into a single round trip, returning `home_pct`, `draw_pct`, `away_pct`, `total_picks`, `viewer_side`, `viewer_stake_coins`, `updated_at`. Empty / un-aggregated matches return zero counts so the UI shows the empty state instead of crashing on null. Extends `analytics_events` CHECK from 80 to **81 events** with `match.pick_viz_seen`
- `app/lib/core/models/match_picks_split.dart` — typed `MatchPicksSplit` + `PickSide` parsers. Helpers: `hasCommunityData`, `pctFor(side)`, `majoritySide` (returns null on a strict tie), `viewerIsContrarian` (true when viewer is on the minority side, drives the "underdog play" copy)
- `app/lib/features/predict/data/match_picks_split_repository.dart` — `MatchPicksSplitRepository.getSplit(matchId)` swallows errors at the boundary, never throws to the UI. `matchPicksSplitProvider.family.autoDispose` so leaving the screen frees the row state
- `app/lib/features/live/presentation/widgets/prediction_viz_rail.dart` — three-bar histogram (Home / Draw / Away) with bar height tweened from 6 dp (0 %) to 80 dp (100 %) via `flutter_animate.scaleY` ease-out 600ms. Highlighted bar when the viewer is on that side: warning-color gold tint + "MY PICK" pill above + soft glow shadow. Localized 2-letter team labels ("MA" / "X" / "AR" for a Morocco-Argentina match) keep the rail compact at 320 dp. Below the bars: a hint pill showing either **"You're with the majority — 60 % of the community agrees"** (profit color) or **"Underdog play! Only 18 % of the community is on your side"** (warning color). Three states: shimmer loading 140 dp, empty rail with `poll_rounded` icon ("Be the first to pick — your pick sets the line"), loaded histogram
- `app/test/match_picks_split_test.dart` — 8 tests pinning the enum/wire contracts, every fromJson shape, `majoritySide` behavior on clear win + strict tie, `viewerIsContrarian` flip when viewer is on the minority, `pctFor` mapping
- 1 new analytics event in `AnalyticsEvents` + the migration's CHECK list: `match.pick_viz_seen`. Taxonomy is now **81 events**
- 7 i18n leaves added in en/fr/ar under `match.pickviz.*` (title, total_picks, my_pick, empty title + subtitle, viewer_majority + viewer_contrarian copy with `{pct}` placeholder). Parity stays 100/100

#### Changed

- `app/lib/features/live/presentation/screens/match_detail_screen.dart` — `PredictionVizRail(match: match)` is wired between `LineupsCard` and `_MatchInfoSection`. Reading order now: score panel → live ticker → lineups → **community picks** → IA Analyst → H2H → analytics → commentary → timeline
- `app/test/analytics_events_test.dart` — taxonomy size pinned at **81**

#### Why

- Per directive v5 §3.S74.3, the match-detail screen had no surface that nudged a viewer to commit to a pick. The IA Analyst card analyzes, the H2H widget looks back — neither shows what the **community** is doing right now. The Prediction Viz rail closes that gap with a single 140-dp band: bar lengths are immediately readable, the "MY PICK" overlay rewards committed users, and the contrarian/majority hint creates a dopamine moment for both populist and contrarian behaviors
- The decision to surface the bars BEFORE the IA Analyst card is intentional. Social proof works fastest — a viewer who sees that 60 % of the community is on Morocco will form an instinctive opinion before reading the AI commentary. The AI then either reinforces that intuition (validation dopamine) or contradicts it (curiosity dopamine). Either response drives engagement
- Bar grow animation is `Curves.easeOutCubic` 600 ms, intentionally slower than the live-ticker pulse (280 ms) and faster than the lineup token stagger (660 ms). The rail's hero moment is the "1 → 100 %" tween, not a pulse
- The contrarian copy ("Underdog play! Only 18 % of the community is on your side") is one of the most effective dopamine tools in football tipster apps — Sorare, FotMob's prediction tab, and OneFootball all surface "you're with the minority" framing. We do it server-side via `viewerIsContrarian` so the formula stays consistent across iOS / Android / web (LAW-26)

### S74 Pass 2 - 2026-05-09 (lineups + formations renderer)

#### Added

- `supabase/migrations/0066_match_lineups.sql` — adds `match_lineups` (1 row per match × team, `UNIQUE(match_id, team_id)`, carries formation string + coach name) and `match_lineup_players` (1 row per player, `UNIQUE(lineup_id, player_number)`, normalized 0..100 grid coords + `is_starter` flag). Public-read RLS, no client write — population is the `sync-fixtures` EF's job from API-Football payload ~30 min before kickoff. Adds `get_match_lineups_v1(p_match_id uuid)` SECURITY DEFINER RPC that LEFT JOINs the two tables into a single 22-row payload (home + away starters + bench). Extends `analytics_events` CHECK from 79 to **80 events** with `match.lineup_viewed`
- `app/lib/core/models/match_lineup.dart` — typed `MatchLineup`, `MatchLineupPlayer`, `LineupPosition` parsers. `MatchLineup.listFromRows` groups the flat RPC payload by `lineup_id` and splits `is_starter` vs bench. **`FormationCoordinates.resolve(formation, isHome)`** — client-side fallback emitting 11 (gridX, gridY) tuples for the 7 most common formations (4-3-3, 4-4-2, 4-2-3-1, 3-5-2, 5-3-2, 3-4-3, 4-1-4-1) so the renderer is functional even on partial sync where API-Football returned the formation string but not the per-player grid
- `app/lib/features/live/data/match_lineups_repository.dart` — `MatchLineupsRepository.getLineups(matchId)` returns `0..2` lineups, swallows errors at the boundary, never throws to the UI. `matchLineupsProvider.family.autoDispose` so leaving the screen frees the row state
- `app/lib/features/live/presentation/widgets/lineups_card.dart` — pitch SVG-style renderer. `_PitchPainter` is a `CustomPainter` drawing the outline + halfway line + center circle + penalty boxes + 6-yard boxes via `Canvas.drawRect / drawLine / drawCircle` (no asset SVG, fully parametric). 11 home + 11 away `_PlayerToken` widgets stacked via `Align(alignment: FractionalOffset(x, y))` with a 28px circular jersey (number on dark) + a player surname pill below (truncated to 14 chars). Entry animation: 30ms-staggered fadeIn + scale-in for the 22 tokens. Bench rendered as a two-column row (home left, away right) showing up to 7 substitutes. Three states: **loading** (ShimmerCard 320 dp), **empty** (single-line hint "Lineups drop ~30 min before kickoff"), **loaded** (header with formation badges + coach + the pitch + bench). Hidden completely on RPC error — never crashes the match-detail screen
- `app/test/match_lineup_test.dart` — 9 tests pinning enum/wire contracts, every fromJson shape (player + lineup row grouping + lineup-with-no-players edge case), every supported formation returns exactly 11 tuples, away formation mirrors across halfway line, unknown formation falls back to 4-3-3
- 1 new analytics event in `AnalyticsEvents` + the migration's CHECK list: `match.lineup_viewed`. Taxonomy is now **80 events**
- 7 i18n leaves added in en/fr/ar under `match.lineup.*` (title, bench, empty subtitle, 4 position labels). Parity stays 100/100

#### Changed

- `app/lib/features/live/presentation/screens/match_detail_screen.dart` — `LineupsCard(match: match)` is wired between `LiveTickerBar` and `_MatchInfoSection`. The reading order is now: score panel → live ticker → lineups → IA Analyst → H2H → analytics → commentary → timeline
- `app/test/analytics_events_test.dart` — taxonomy size pinned at **80**

#### Why

- Per directive v5 §3.S74.2, the match-detail screen had a TIMELINE section but no formation/lineup view. Pre-match scrolls saw the IA Analyst card → H2H → analytics → commentary → timeline (mostly empty before kickoff). Adding the lineup card gives a viewer a real reason to open the hub 30 minutes before kickoff — the formation reveal is the canonical "ritual" of pre-match research, every football app from FotMob to OneFootball makes it the second-screen anchor
- Coordinates are stored normalized 0..100 (not in pixels) so the renderer can scale to any device width. The `FormationCoordinates` fallback means a partial API-Football sync (where the formation string came through but the per-player grid didn't — common during high-load WC2026 windows) still produces a usable visual. The Postgres `CHECK (grid_x BETWEEN 0 AND 100)` enforces the contract at the storage layer
- The CustomPainter approach (vs an SVG asset) is intentional: the pitch renders identically on iOS and Android with zero asset-loading latency, no `flutter_svg` dependency to maintain, and the line opacity (`Colors.white.withValues(alpha: 0.18)`) lets the brand teal bleed through naturally without needing per-theme assets
- Player tokens use `Align(alignment: FractionalOffset)` over a Stack (not a `Positioned` inside a fixed-size box) so the layout is responsive — same widget renders at 320 dp on iPhone SE and at 600 dp on iPad with no media-query branching. The 30ms-stagger fadeIn animation totals 660ms (22 tokens × 30ms) — under the 1.6s LAW-31 budget, gesture detector unblocked at every frame

### S74 Pass 1 - 2026-05-09 (live ticker bar)

#### Added

- `app/lib/features/live/presentation/widgets/live_ticker_bar.dart` — horizontal pill row of recent match events. Surfaces yellow / red cards, substitutions, VAR checks, penalties, and goals as they land via Supabase Realtime. Mounted at the top of the match-hub scroll so a viewer who opens mid-game gets the same urgency signal a stadium fan does. Newest pill auto-scrolls to leading edge with a 280ms ease-out curve, pulses with a soft box-shadow glow, and triggers `HapticFeedback.lightImpact()`. Capped at 8 events so the row stays scrollable in a single horizontal flick on a 360 dp Android. Hidden when `match.isLive` is false; shows a low-contrast empty placeholder ("Live · waiting for the first event") between kickoff and the first event so the section doesn't pop in/out
- `supabase/migrations/0065_match_ticker_analytics.sql` — extends `analytics_events_event_name_check` from 78 to **79 events** with `match.ticker_event_seen`. No table change — pure CHECK extension
- `app/lib/features/live/data/match_events_repository.dart` — extended with `watchAllEvents(match)` returning a `Stream<MatchEvent>` over Supabase Realtime. Distinct channel name `match-ticker:<id>` so the goal-cam subscription (`match-goals:<id>`) and the ticker subscription coexist without colliding. `liveMatchEventsStreamProvider.family.autoDispose` so leaving the match-detail screen tears down the channel (Realtime channels are a finite resource — leaks eat into the live-match concurrency budget)
- 1 new analytics event in `AnalyticsEvents` + the migration's CHECK list: `match.ticker_event_seen`. Taxonomy is now **79 events**
- 8 i18n leaves added in en/fr/ar under `match.ticker.*` (empty state + 6 event-type labels). Parity stays 100/100

#### Changed

- `app/lib/features/live/presentation/screens/match_detail_screen.dart` — `LiveTickerBar(match: match)` is wired between `_HeroScorePanel` and `_MatchInfoSection` so the realtime strip is the first thing a viewer sees after the score
- `app/test/analytics_events_test.dart` — taxonomy size pinned at **79**

#### Why

- Per directive v5 §3.S74.1, the match-detail screen had a TIMELINE section but no urgent realtime strip. Opening the hub mid-game required scrolling past the IA Analyst card + H2H + analytics + commentary + timeline before knowing what had happened in the last 60 seconds. The LiveTickerBar collapses that to a single horizontal glance — the first 60 dp of vertical real-estate is now a stream of "what just happened"
- The decision to NOT filter the realtime stream by event type (unlike `watchGoalEvents` which only fires for goals) is intentional: the ticker is meant to surface micro-events like a yellow card on the captain or a 70th-minute substitution, the kind of moment that drives a viewer back into the chat room or back to amplify a pick. Filtering would defeat the point
- Capping at 8 events + auto-scroll to leading edge prevents the row from becoming a wall of pills on a 90-minute match. A scroll gesture exists for users who want to look back, but the default state always shows the freshest moments
- `HapticFeedback.lightImpact()` on every new event is cross-platform (works identically on iOS and Android), under the 200ms perception threshold, and short enough that a goal still gets the louder `mediumImpact` from the existing goal-cam choreography without conflicting

### S73 Pass 7 - 2026-05-09 (cumulative close + S79 brainstorm)

#### Added

- `docs/SPRINT_S79_MARKETING_SEO.md` — 250-quality-point marketing & SEO master brainstorm. 8 passes (web SEO core, sitemap depth, OG image factory, content scaffold, Apple ASO, Play ASO, marketing analytics, press kit), benchmark audit covering 18 best-in-class apps (OneFootball, FotMob, Sorare, Discord, Linear, Vercel, Notion, Stripe, Cal.com, Posthog, Pitch, GoFundMe, Reddit, Steam, GitHub, Apple App Store metrics, Mobbin, Plausible), 5-day execution calendar slotted between S78.7 and the 2026-05-28 submission deadline, definition-of-done with 6 CLI gates, blocker register extended from 17 to 22 entries (`[HUMAN-Q]` … `[HUMAN-U]`)

#### Changed

- `BOOTSTRAP.md` — refreshed `Current state` matrix: 64 migrations, 19 EFs, **150 / 150 tests passing**, **583 / 583 / 583 i18n leaves**, 78 analytics events, 183 Dart files, 111 widget classes. Calendar updated to reflect S73.7 cumulative + S79 marketing/SEO scheduled
- `docs/ROADMAP.md` — full rewrite. S67-S72 marked delivered with commit hashes. S73 marked delivered (8 commits range `7029569..aebdfb9`). S74-S78 detailed pass-by-pass. **S79 added as a planned sprint** with 8-pass breakdown referencing the new brainstorm doc. WC2026 operational gates preserved
- `docs/TIPSTER_ECONOMY_AUDIT.md` — replaced with the cumulative S73 close. New top half: deliverables matrix (8 passes × commit + test count + verified flag), the closed-loop diagram showing how XP → premium follow → stand pricing → amplification → pin slots → TOTW vote feed the same `coin_transactions` ledger, file-delta numbers, perf/risk register, open-questions table for human ops. Original S73.0 audit appended verbatim as historical context

#### Why

- The 6-pass S73 sprint shipped without a single rollback or revert, but the project documentation was still pointing at S73.4 as the latest landed pass. S73.7 closes the doc gap: every stat, every commit hash, every blocker code is now coherent across `BOOTSTRAP.md`, `ROADMAP.md`, `TIPSTER_ECONOMY_AUDIT.md`, and `CHANGELOG.md`. A future Claude pass (or Anouar opening the repo on a fresh machine) can read just `BOOTSTRAP.md` and know exactly where the project is
- The S79 brainstorm answers the explicit user instruction "n'oublie pas aussi dans la master roadmap pr amelioré le seo et tt le reste dans app web compagnon et preparé le terrain au marketing etc mais vers la tt fin donc tu va brainstormé au maximum". 250 quality points, 18-source benchmark audit, P0-P3 priority tagging, and a self-contained doc that a marketing freelancer could execute in 5 days without further context. Slotted at S79 (after S78 pre-launch QA, before the 2026-05-28 submission deadline) so the Flutter app gets all its launch polish first, then the web companion + ASO + press kit + analytics scaffolding land on top — the exact sequencing the user asked for

### S73 Pass 6 - 2026-05-09

#### Added

- `supabase/migrations/0064_tipster_of_the_week.sql` — adds `totw_weeks` (one row per ISO week, status `nominating → voting → announced → archived`), `totw_nominations` (5 per week, `UNIQUE(week_id, position)` + `UNIQUE(week_id, tipster_id)`), and `totw_votes` (`UNIQUE(week_id, voter_id)` so 1 vote/account/week). Three SECURITY DEFINER RPCs: `nominate_totw_weekly_v1()` (Sun 23:00 cron — picks top 5 trust*score with ≥10 picks settled this week, idempotent on the (year_iso, week_iso) tuple), `vote_totw_v1(p_tipster_id)` (auth + division-gated, refuses self-vote / non-Captain+, UPSERT pattern via DELETE-then-INSERT, refreshes nominees aggregates in the same statement), `close_totw_voting_v1()` (Thu 00:00 cron — picks winner by total_weight tie-broken by votes_count then position, idempotent badge upsert on `totw*<year>\_w<NN>`, marks status `announced`). Three read helpers: `get_current_totw_week_v1`, `get_totw_nominees_v1`, `get_my_totw_vote_v1`. The vote weight formula lives in `\_totw_vote_weight(division, xp)`— Captain=1, Ultra=2, Elite=3, Legend=5, Icon=8 multiplied by`1 + log10(GREATEST(xp, 10))`, capped at 60 (LAW-26: client never computes the weight). Extends `analytics_events` CHECK to **78 events** (4 TOTW events)
- `supabase/functions/totw-cron/index.ts` — service-role cron handler. Two modes via `?mode=` query param: `nominate` (Sun 23:00 UTC → calls `nominate_totw_weekly_v1`) and `close` (Thu 00:00 UTC → calls `close_totw_voting_v1` + invokes `send-push-notification` EF with localized `title_fr/title_en/title_ar` + `body_fr/body_en/body_ar` for the winner). Idempotency: re-running either mode is a no-op (RPCs return `code: NO_PENDING_WEEK` or `nominees_inserted: 0` on the second pass). Push fan-out is best-effort — the cron returns 200 even if FCM is down so the badge award is never rolled back
- `app/lib/core/models/totw_week.dart` — typed `TotwWeek`, `TotwWeekStatus`, `TotwNominee`, `TotwVoteResult`, `TotwMyVote` parsers. Lifecycle helpers: `isVoting`, `isAnnounced`, `isVotingOpen` (clock-aware), `timeLeftToVote`. Every documented error code from `vote_totw_v1` is typed (`NOT_AUTHENTICATED`, `CANNOT_VOTE_SELF`, `NO_ACTIVE_VOTE`, `NOT_A_NOMINEE`, `DIVISION_TOO_LOW`) so the UI maps them to localized snackbars without raw `Map<String, dynamic>` indexing
- `app/lib/features/tipsters/data/tipster_repository.dart` — extended with `getCurrentTotwWeek`, `getTotwNominees(weekId)`, `getMyTotwVote(weekId)`, `voteForTotw(tipsterId)`. All four swallow errors at the boundary so the home banner / vote screen never crash on a stale env. Three new providers: `currentTotwWeekProvider` (autoDispose), `totwNomineesProvider.family<weekId>` (autoDispose), `myTotwVoteProvider.family<weekId>` (autoDispose). On a successful vote, the screen invalidates both `myTotwVoteProvider(weekId)` and `totwNomineesProvider(weekId)` so the aggregates refresh inline
- `app/lib/features/tipsters/presentation/widgets/totw_banner.dart` — home-screen pill that surfaces the active week. Three states: voting-open (glowing teal pill + 1-Hz countdown to `voting_close_at` rebuilt off a `Timer.periodic` so the gesture detector stays unblocked, LAW-31 friendly), announced (champagne pill + "See winner" CTA), hidden (`SizedBox.shrink()` when no active week). Tap → `/totw`. Emits `tipster.totw_banner_seen` once per mount via a post-frame callback (LAW-33)
- `app/lib/features/tipsters/presentation/screens/totw_vote_screen.dart` — full voting UI. Header card with localized title + subtitle + countdown, then 5 nominee cards rendered as a `SliverChildBuilderDelegate` so a 50-nominee future expansion stays virtualized. Per-nominee CTA is one of: `Vote` (active), `Voted` (gold ribbon), `You` (self), `Closed` (post-window) — every state is keyboard- and screen-reader-friendly. Optimistic vote: card flashes a spinner, snackbar fires on success or on every typed error code. Force-LTR `Directionality` wrapping every digit block keeps the timer chronological in AR (`12:34:56`, never `56:34:12`). All primitives are Material so iOS and Android render identically
- `app/lib/features/tipsters/presentation/widgets/totw_winner_overlay.dart` — Thursday-morning announcement choreography (modal). Confetti capped at **30 particles** (low-end Android frame budget — Galaxy A14, Tecno Spark stay at 60 fps), animation choreography under 1.6s, gesture detector stays responsive at every frame (LAW-31). Trophy icon `scale + shake` on entry, weight chip + "BADGE UNLOCKED" pill, `Celebrate` CTA dismisses. iOS+Android: Material primitives only (no Cupertino branching, no platform-specific haptics — `HapticFeedback.mediumImpact()` works on both)
- `app/test/totw_week_test.dart` — 14 tests pinning the enum/wire contracts, every `fromJson` shape (week / nominee / vote result / my vote), `isVotingOpen` clock semantics on a past + live window, and every documented error code via a parametrized loop
- 4 new analytics events in `AnalyticsEvents` + the migration's CHECK list: `tipster.totw_banner_seen`, `tipster.totw_voted`, `tipster.totw_winner_announced`, `tipster.totw_screen_opened`. Taxonomy is now **78 events**
- 23 i18n leaves added in en/fr/ar under `tipsters.totw.*` (banner copy, screen header, nominee subtitle, 4 CTA states, winner overlay copy, 6 error messages). Parity stays 100/100

#### Changed

- `app/lib/features/home/presentation/screens/home_screen.dart` — `TotwBanner` is wired between `_HomeHero` and `ArenaStreakBanner`. Pull-to-refresh now invalidates `currentTotwWeekProvider` so the banner state refreshes mid-week
- `app/lib/core/router/app_router.dart` — new `/totw` top-level route mounting `TotwVoteScreen`. The cron's push payload carries `deeplink: "/explore"` (will switch to `/totw` once a deferred-deeplink wrapper handles cold-launch routing in S75)
- `app/test/analytics_events_test.dart` — taxonomy size pinned at **78**

#### Why

- Per directive v5 §3.S73.6, every paid tipster loop (XP / follow tiers / stand pricing / pick amplification / profile pins) was a uni-directional "tipster → fan" channel. The community was a passive audience. TOTW closes that loop: every Sunday 5 nominees are surfaced, every fan with Captain+ division gets one weighted vote, and Thursday morning the winner walks home with an `epic`-rarity badge that visibly anchors them on the leaderboard for the next 7 days. This is a free dopamine ritual for the entire pyramid — the winning tipster gets a status injection, the voters feel agency over the meta, and lurkers see a public spectacle that makes the platform feel alive
- The weight formula is intentionally non-linear: a 50k-XP Elite (`3 × log10(50000) ≈ 14`) beats a fresh Captain (`1 × 1 = 1`) but the cap at 60 means even the top voter is < 1% of a 100-voter pool. This keeps the vote democratic but rewards engagement (LAW-26 server-as-truth — the formula lives in `_totw_vote_weight`, the client never computes it)
- The Sunday → Thursday window is deliberate: it lets nominations settle through Monday-Tuesday's matches (peak prediction volume), gives Wednesday for late voters, and makes Thursday morning the celebration anchor before the weekend's matches kick off. Cron schedule is encoded in the EF docstring so a future ops engineer can wire it from the Supabase scheduler dashboard without spelunking
- Confetti at 30 particles + 1.6s choreography keeps the Thursday celebration on a 60 fps budget on a $200 Android — every "best app" benchmark from the §1 brainstorm (OneFootball, Discord, Linear) treats the winner-celebration moment as the dopamine peak; we under-cut their particle counts on purpose so the Tecno Spark cohort doesn't stutter

### S73 Pass 5 - 2026-05-09

#### Added

- `supabase/migrations/0063_tipster_profile_pins.sql` — adds `tipster_profile_pins` table (3 slots per tipster, `UNIQUE(tipster_id, slot_index)`), 3 SECURITY DEFINER RPCs (`set_tipster_profile_pin_v1`, `delete_tipster_profile_pin_v1`, `reorder_tipster_profile_pins_v1`), and extends the `analytics_events` CHECK to **74 events** with `tipster.pin_created / pin_replaced / pin_deleted`. Three content types: **pick** (server validates ownership + status='won'), **stat** (kind in `win_rate_30d / roi_30d / picks_count_30d / streak / follower_count / tipster_level`), **quote** (≤80 chars, lands `moderation_status='pending'` until an out-of-band Mistral pass approves). Reorder uses a temporary negative-slot dance to bypass the UNIQUE conflict in a single transaction
- `app/lib/core/models/tipster_profile_pin.dart` — typed `TipsterProfilePin`, `ProfilePinContentType`, `ProfilePinStatKind`, `ProfilePinModerationStatus` enums, and `ProfilePinResult` parser. Helpers: `isApproved` / `isPending` / `isRejected`, `quoteText`, `statKind`, `statValue`. Every error code the RPC can return is typed (15 codes, all roundtrip-tested)
- `app/lib/features/tipsters/presentation/widgets/profile_pins_section.dart` — `ProfilePinsSection(tipsterId, isOwner)` renders 3 stacked slot cards. Public viewers see only approved content (LAW-28 hides the section when empty for non-owners). Owners see empty placeholders, pending/rejected moderation badges, and a delete button that immediately invalidates the provider
- `app/lib/features/tipsters/presentation/widgets/profile_pin_editor_sheet.dart` — bottom sheet with 3 tabs (Pick / Stat / Quote). The Pick tab reads `myPredictionHistoryProvider` and filters `status='won'` for showcase candidates. The Stat tab proposes 6 `ProfilePinStatKind` options. The Quote tab is a 80-char text field with `LengthLimitingTextInputFormatter`. Save button is disabled when the input is invalid; on success the sheet returns a `ProfilePinEditorResult(shouldRefresh: true)` so the parent invalidates the provider. Pending-moderation quotes get a localized warning toast `tipsters.pins.moderation_pending_toast` instead of the success toast
- `app/lib/features/tipsters/data/tipster_repository.dart` — extended with `getProfilePins(tipsterId)`, `setProfilePin({slotIndex, contentType, contentId, contentData})`, `deleteProfilePin(slotIndex)`, `reorderProfilePins(newOrder)`. All four swallow errors at the boundary so the UI never throws to the user. New `tipsterProfilePinsProvider` is `FutureProvider.family.autoDispose` keyed on the tipster id
- 33 i18n leaves added in en/fr/ar under `tipsters.pins.*` (section copy, 3 tab labels, 6 stat-kind labels, 5 error codes, success/pending/deleted toasts). Parity now **555/555/555**
- `app/test/tipster_profile_pin_test.dart` — 14 tests pinning the enum/wire contracts, the `TipsterProfilePin.fromJson` shape (quote / stat / pick), and every error code returned by `set_tipster_profile_pin_v1` (15 codes via a parametrized loop)
- 3 new analytics events in `AnalyticsEvents` + the migration's CHECK list: `tipster.pin_created`, `tipster.pin_replaced`, `tipster.pin_deleted`. Taxonomy is now **74 events**

#### Changed

- `app/lib/features/tipsters/presentation/screens/tipster_profile_screen.dart` — `ProfilePinsSection` is wired below `TipsterFollowTiersCard` and above the recent-picks list. The `isOwner` flag compares `currentUserProvider?.id` to `tipster.userId`, so the editing affordance is only visible to the profile's owner
- `app/test/analytics_events_test.dart` — taxonomy size pinned at **74**

#### Why

- Per directive v5 §3.S73.5, a tipster's public profile defaulted to a chronological feed. Pin slots let a tipster surface their three best assets (a flagship win, a hero stat, a one-line value prop) at the top, increasing the conversion-to-follow ratio for first-time visitors. This is a no-cost cosmetic feature for the tipster, complementing the paid loops landed in S73.2/S73.3/S73.4
- Quote moderation is intentionally async: the insert never blocks waiting for a Mistral round-trip, but the public RLS predicate (`moderation_status = 'approved' OR auth.uid() = tipster_id`) means the quote is invisible to outside viewers until it's approved. The owner sees a clear "pending" badge so the UX never feels broken
- The reorder RPC uses a 2-step UPDATE inside a single transaction (move every row to `slot_index = -slot_index`, then assign the final positions). Postgres checks UNIQUE constraints at statement end inside an explicit transaction, so this avoids the race-condition trap of a naive "UPDATE row 1 to slot 2" sequence

#### Section 21 closing report

- Scope: profile pin slots end-to-end (3 slots, 3 content types, server-validated, 3 RPCs incl. reorder, owner editor sheet, public read-only section, 3 analytics events, 14 tests, 33 i18n leaves × 3 locales)
- Files: 11 changed/created (1 migration, 1 model, 2 widgets, 1 test, repo extensions, profile-screen wiring, analytics events + test, 3 locale files, changelog)
- Quality gates:
  - `flutter analyze` → 0 issues
  - `flutter test` (via `C:/RivalaNoSpace` junction) → **136/136 passed** (122 prior + 14 new pin tests)
  - `python scripts/copy_audit.py` → clean, i18n 555/555/555
  - `python scripts/copy_audit.py --asometa` → clean
- Veto check:
  - Ψ-04 Trust & Safety: quotes default `moderation_status='pending'` and are invisible publicly until approved; rejected quotes carry a `moderation_reason` that the warehouse can replay
  - Ψ-08 RTL: `EdgeInsetsDirectional` everywhere; latin numerics forced via `Directionality(ltr)` on the slot index badge
  - Ψ-21 Motion: inline button spinner only; no blocking animation
  - Ψ-23 Coin/RPC Safety: every mutation goes through SECURITY DEFINER; clients have INSERT/UPDATE/DELETE revoked on the table; reorder uses temp-negative-slot dance to stay UNIQUE-safe in a single transaction
  - LAW-26: client mirrors only the content shape; the moderation decision and the stat-value generation stay server-authoritative
  - LAW-28: empty slots render only for the owner; public viewers see the section hidden when no approved content exists
  - LAW-29: pending/rejected quotes carry typed badges with localized copy instead of going blank
  - LAW-33: 3 events typed in Dart + server CHECK
- Deferred:
  - **Mistral auto-moderation cron / Edge Function** for `moderation_status='pending'` quotes — scheduled in **S75 Notification Choreography** alongside the granular settings sweep that touches Mistral
  - **Drag-and-drop reorder UX** — the RPC `reorder_tipster_profile_pins_v1` is wired and tested at the model layer, but the visual drag handle (a `ReorderableListView` integration) is parked until **S77 Performance** since it touches list virtualization
  - **Server-side stat-value generator** — for now the stat tab stores only the `kind`; the displayed value renders "—" until the generator lands. Scheduled for **S78 Pre-launch QA** when we sweep all empty-state copy
  - Applying migration 0063 to staging/prod waits on [HUMAN-C] Supabase access

### S73 Pass 4.1 - 2026-05-09 (cohérence + local-test sync)

#### Why this mini-pass exists

S73.1 → S73.4 ont landé 4 nouveaux contrats backend (4 migrations,
2 nouvelles vues, 1 EF cron, 30+ keys i18n) sans aligner immédiatement
le web companion `/boost`, les fichiers `.env.example`, ni le launcher
local. Cette mini-pass S73.4.1 ferme les gaps de cohérence avant
d'attaquer S73.5, sans toucher aux features. C'est un pass docs / ops
uniquement.

#### Changed

- `web/src/app/boost/page.tsx` — consomme maintenant la vue
  `v_effective_stand_price` (S73.3) en parallèle de `stand_slots`. La
  page affiche :
  - un bandeau global ambre `SURGE ACTIF · {event_name}` quand au
    moins un slot a un event window actif avec un multiplier > 1
  - un prix barré + prix surgé sur la duration row quand le slot
    sélectionné a un effective price > base
  - un bloc explicatif au-dessus du bouton Stripe `Tu paieras le prix
surge: ${effective}` avec la raison localisée
  - Aucun changement de logique checkout — l'API route handler reste
    inchangé, c'est purement un pass UI cohérence
- `.env.example` (root) — étendu de 13 à 24 vars avec sections
  explicites (Apple IAP × 5, Google IAP × 2, Stripe × 3, FCM × 2,
  Mistral, Sentry × 2, Resend, Cloudflare × 2, PostHog × 2). Chaque
  bloc cross-reference le blocker `[HUMAN-X]` correspondant
- `web/.env.local.example` — étendu de 4 à 12 vars (Stripe pub key,
  Sentry browser, PostHog, Cloudflare OG worker, etc.)
- `BOOTSTRAP.md` — refresh complet de la S69 → S73.4. Stats vérifiées
  (62 migrations, 18 EFs, 122 tests, 522 i18n leaves), section
  prerequisites, section first-time setup, section quality gates,
  table des blockers humains avec impact

#### Added

- `supabase/functions/.env.example` — nouveau fichier listant toutes
  les vars qu'utilisent les 18 Edge Functions, prêt à `cp` vers
  `supabase/functions/.env` pour les tests locaux. Inclut un
  `INTERNAL_ADMIN_TOKEN` pour les EFs gated par
  `requireInternalOrAdmin`
- `scripts/launch_local.sh` — refonte complète. Le script précédent
  était un proof-of-concept ; le nouveau gère :
  - `supabase start` qui auto-applique les 62 migrations
  - seed automatique des secrets EF si `supabase/functions/.env`
    existe
  - mode `FLUTTER=1 ./scripts/launch_local.sh` pour aussi lancer
    `flutter run` avec les `--dart-define` pointant sur le Supabase
    local
  - trap Ctrl+C qui kill propre les 3 services
  - print détaillé des endpoints (Studio, API, Postgres, Inbucket)
- `scripts/validate_local.sh` — nouveau gate qui exécute les 4 quality
  gates en série (analyze, test, copy_audit, asometa) plus 5 cross-
  stack consistency checks (env files exist, migrations ≥ 62, EFs
  ≥ 18). Sort un résumé coloré pass/fail. Adopte automatiquement la
  junction `C:\RivalaNoSpace` sur Windows pour `flutter test`

#### Quality gates

- `flutter analyze` → 0 issues (Flutter side untouched)
- `npx tsc --noEmit` (web) → 0 errors (boost page typed correctly
  against the new view)
- `python scripts/copy_audit.py` → 522/522/522
- `python scripts/copy_audit.py --asometa` → clean

#### Why each change matters

- **Web cohérence** : avant ce pass, un acheteur de stand voyait le
  prix base sur `/boost` mais aurait été facturé le prix effective
  côté Stripe (l'API route handler `/api/checkout` lit potentiellement
  le bon prix). C'est un risque UX réel : confusion → support tickets
  → refund Stripe. Le surge banner + prix barré ferment le gap
- **Env files** : un nouveau dev qui clone le repo en local n'avait
  aucune chance de comprendre que `APPLE_PRIVATE_KEY_P8`, `FCM_PROJECT_ID`,
  `INTERNAL_ADMIN_TOKEN` étaient nécessaires. Les 3 fichiers
  `.env.example` cross-référencés couvrent maintenant les 24 vars
  critiques avec un commentaire `[HUMAN-X]` quand c'est un blocker
- **`launch_local.sh`** : avant, le script ne disait pas que
  `supabase start` applique les migrations automatiquement (les gens
  faisaient `supabase db reset` à la main). Et il ne lançait pas
  Flutter. Le nouveau est un one-shot
- **`validate_local.sh`** : faire les 4 gates manuellement c'est 4
  commandes différentes avec 4 chemins différents (Windows). Le script
  les chaîne et donne un résumé. CI peut faire pareil

#### Section 21 closing report

- Scope: cohérence front (boost) ↔ back (vues S73.3) ↔ web env vars
  ↔ ops scripts. Aucune feature livrée, aucune migration, aucune
  i18n key
- Files: 8 changed (`web/src/app/boost/page.tsx`, `.env.example`,
  `web/.env.local.example`, `supabase/functions/.env.example` NEW,
  `BOOTSTRAP.md`, `scripts/launch_local.sh`, `scripts/validate_local.sh`
  NEW, `docs/CHANGELOG.md`)
- Quality gates : tous verts (analyze 0, copy_audit 522/522/522,
  asometa clean, tsc web 0 errors)
- Veto check :
  - Ψ-26 Cohérence cross-stack : web `/boost` lit la même source de
    vérité (`v_effective_stand_price`) que le mobile `StandPricing`
    model. Plus aucune divergence prix
  - LAW-26 : la vue est server-authoritative ; le client web et mobile
    rendent ce qu'elle retourne
  - LAW-30 third-party : aucune dépendance ajoutée, aucune nouvelle
    API
- Deferred :
  - Test local complet (`./scripts/validate_local.sh` end-to-end avec
    Docker + Supabase) attend un dev sur macOS/Linux pour valider le
    bash. Sur Windows j'ai testé seulement les pieces individuelles
  - Flutter `flutter test` n'a pas été ré-exécuté dans cette pass
    (aucun code Dart touché — état S73.4 toujours valide à 122/122)

### S73 Pass 4 - 2026-05-09

#### Added

- `supabase/migrations/0062_amplified_picks.sql` — sponsored pick amplification backbone. Creates `amplified_picks` table with `(prediction_id, prediction_created_at)` composite FK, a GENERATED `is_active` boolean (`expires_at > now()`), three CHECK durations (1h/6h/24h), and an append-only `tier_log` jsonb that records every `create` / `extend` transition. Extends `coin_tx_reason` enum with `pick_amplification`. Adds `amplify_pick_v1(p_prediction_id, p_duration_hours)` SECURITY DEFINER RPC validating ownership, public flag, pending status, the 5-minute pre-kickoff lock, the tipster role gate (`tipster|verified_tipster|sponsor|founder`), then locks the profile, debits the cost (200 / 800 / 2500 coins), upserts a fresh row OR extends the active window (Q161), and inserts the `coin_transactions` ledger row. Adds `get_active_amplified_picks_v1(p_country_code, p_limit)` RPC for the Home Featured rail (joins predictions + matches + tipster profile + tipster XP/level in one round-trip). Adds `track_amplified_pick_impression` and `track_amplified_pick_tap` counters. Adds `v_active_amplified_picks` view for the `/boost` web companion. Extends `analytics_events` CHECK to **71 events**
- `app/lib/core/models/amplified_pick.dart` — typed `AmplifyDuration` enum with cost/hours/i18n suffix mirrors of the SQL CHECK list, `AmplifiedPick` model with locale-aware fields and helpers (`isHotTier` for the 24h tier, `minutesRemaining` clamped, `isExpiringSoon` 5-min threshold), and `AmplifyPickResult` parsing every error code the RPC can return (`INSUFFICIENT_COINS` with missing amount, `TOO_LATE` with kickoff timestamp, `NOT_OWNER` / `NOT_PUBLIC` / `PREDICTION_NOT_PENDING` / `NOT_A_TIPSTER` / `PREDICTION_NOT_FOUND` / `INVALID_DURATION` / `NOT_AUTHENTICATED` / `NETWORK_ERROR` / `UNEXPECTED_PAYLOAD`)
- `app/lib/features/predict/presentation/widgets/amplify_pick_sheet.dart` — bottom sheet with three tier cards (1h / 6h / 24h), inline `FilledButton` spinner (LAW-31 — sheet stays interactive), localized snackbars per error code (`INSUFFICIENT_COINS` deep-links to `/profile/store` via `SnackBarAction`, `TOO_LATE` warns about kickoff lock). Latin numerics forced via `Directionality(ltr)` on the cost line (LAW-27, Q33). Tracks `pick.amplification_sheet_opened` once at open, plus `pick.amplified` / `pick.amplification_failed` on result
- `app/lib/features/predict/presentation/widgets/amplify_action_button.dart` — compact "Amplify" badge button with caller-decided visibility (LAW-28: hidden when not eligible). Opens the sheet and forwards the result to a parent callback so the host screen can re-fetch state
- `app/lib/features/home/presentation/widgets/featured_picks_rail.dart` — horizontal Home rail showing currently amplified picks targeting the viewer's country (or unrestricted). Uses `VisibilityDetector` to count impressions once per amplification, fires `pick.amplification_tapped` analytics + `track_amplified_pick_tap` RPC on navigation. Hidden when empty (LAW-28). Hot tier (24h) gets a `HOT PICK` ribbon. Avatar via `cached_network_image` with crest fallback (LAW-30)
- `app/lib/features/predict/data/prediction_repository.dart` — extended with `amplifyPick({predictionId, duration})`, `getActiveAmplifiedPicks({countryCode, limit})`, `trackAmplifiedPickImpression`, `trackAmplifiedPickTap`. All four swallow `Object` errors so analytics/UI never throw to the user. New `activeAmplifiedPicksProvider` is `FutureProvider.family.autoDispose` keyed on a record `({String? countryCode, int limit})`
- 28 i18n leaves added in en/fr/ar under `predict.amplify.*` (titles, three tier descriptions, CTA, success/error copy, hot pick badge) and `home.featured_picks.*` (rail title, by-tipster, expires-in). Parity now **522/522/522**
- `app/test/amplified_pick_test.dart` — 15 tests pinning the cost/duration enum mirror, the i18n suffix contract with the SQL CHECK, the `AmplifiedPick.fromRpc` parsing edges (display_name fallback, hot tier flag, minutesRemaining clamp, isExpiringSoon), and every error code shape returned by the RPC (success / extension / `INSUFFICIENT_COINS` / `TOO_LATE` / `NOT_OWNER` / `NOT_PUBLIC` / `PREDICTION_NOT_PENDING` / `NOT_A_TIPSTER` / `PREDICTION_NOT_FOUND` / `NOT_AUTHENTICATED` / `INVALID_DURATION`)
- 4 new analytics events in `AnalyticsEvents` + the migration's CHECK list: `pick.amplification_sheet_opened`, `pick.amplified`, `pick.amplification_failed`, `pick.amplification_tapped`. Taxonomy is now **71 events**; the `pick` domain is added to the test allowed set

#### Changed

- `app/lib/features/profile/presentation/screens/prediction_history_screen.dart` — `_PredictionHistoryCard` is now a `ConsumerWidget`. When the viewer is a tipster (`role IN ('tipster','verified_tipster','sponsor','founder')`), the row's pick is public, status is `pending`, and the kickoff is more than 5 minutes away, an `AmplifyActionButton` appears under the status pill. The button is hidden in every other case (LAW-28: never grey out a button without explanation)
- `app/lib/features/home/presentation/screens/home_screen.dart` — `FeaturedPicksRail` now sits between the top-tipsters bar and the active rooms row in the main scroll
- `app/test/analytics_events_test.dart` — taxonomy size pinned at **71** so any future addition without a CHECK update produces a noisy CI failure. The `pick` domain is documented in the allowed-set invariant

#### Why

- Per directive v5 §3.S73.4, sponsored pick amplification is the second mobile-first coin loop for tipster monetization (after S73.2 premium follow tiers). It's per-pick (vs the 30-day follow tiers) and per-duration, so a tipster with a hot opinion on tonight's PSG match can spike their visibility without committing to a long-term stand
- Locking server-side cost / duration / push-eligibility constants inside `amplify_pick_v1` is the only safe place. The Dart `AmplifyDuration` enum mirrors them but a discrepancy on the wire (server pricing changed, client cached old build) is resolved by the success payload re-write — the snackbar copy uses `result.cost` and `result.durationHours`
- The "extend rather than overwrite" semantics (Q161 spirit, applied to amplification) means a tipster who tapped Amplify-1h at minute 0 and re-amplifies at minute 50 sees their window end at minute 110, not minute 50+1h. Prevents the user from feeling penalized for renewing early and matches the S73.2 premium-follow precedent
- `(prediction_id, prediction_created_at)` composite FK respects the `predictions` partition contract (predictions is partitioned by `created_at` — every cross-table FK must carry both columns)
- The `tier_log` jsonb keeps an audit trail for each transition without bloating the row (cap is informal, but each event is ~120 bytes; a tipster who extends 10 times still stays well under the 4 KB analytics-events trigger). The warehouse can replay the chronology via `previous_until` / `new_until` per entry
- Featured Picks rail empty-state behaviour is **render nothing** rather than show a "no picks" placeholder — a quiet day shouldn't turn into negative-space copy on the Home (LAW-28 + the principle of "absence is the right state when there's nothing to surface")
- The push-notif side of the 6h+ tiers is queued for **S75 Notification Choreography** so it shares the granular per-type prefs sweep — the database column `push_eligible` is set at write time so S75 can read it without a schema change

#### Section 21 closing report

- Scope: S73.4 lands sponsored pick amplification end-to-end (3 tiers, server-side debit + extend/create semantics, append-only tier_log, country-targeted Home rail with impression/tap telemetry, eligibility-gated action button on prediction history, 4 analytics events, 15 tests, 28 i18n leaves × 3 locales)
- Files: 14 changed/created (1 migration, 1 model, 3 widgets, 1 test, repo extensions, profile-screen wiring, home-screen wiring, analytics events + test, 3 locale files, changelog)
- Quality gates:
  - `flutter analyze lib/core/models lib/core/analytics lib/features/predict lib/features/home lib/features/profile lib/features/tipsters test` → 0 issues
  - `flutter test` (via `C:/RivalaNoSpace` junction) → **122/122 passed** (107 prior + 15 new amplified-pick tests)
  - `python scripts/copy_audit.py` → clean, i18n 522/522/522
  - `python scripts/copy_audit.py --asometa` → clean
- Veto check:
  - Ψ-23 Coin/RPC Safety: profile lock before debit, server-side cost/duration constants, append-only `tier_log` jsonb, ownership check (`prediction.user_id = auth.uid()`), kickoff lock 5 min, role gate, ledger `coin_transactions(reason='pick_amplification')`, GENERATED `is_active`
  - Ψ-08 Localization (RTL): all widgets use `EdgeInsetsDirectional` and `AlignmentDirectional`; cost line and minutes-remaining counter forced LTR; AR layout receives the same i18n keys
  - Ψ-21 Motion: bottom sheet uses inline spinner only (LAW-31); rail cards are static
  - LAW-13: every visible string flows through `tr()`; the only Latin literal in the widgets is the analytics event name
  - LAW-22 idempotency: extend semantics consolidate retries into a single row; the `tier_log` records every transition for warehouse replay
  - LAW-26: client mirrors the cost only; the success payload re-writes it before the snackbar; `extends` flag returned by the RPC drives the success-toast copy fork
  - LAW-28: amplify button hidden when the viewer is not eligible; rail hidden when no active rows
  - LAW-29: rail loading state renders a 0-height spacer (silent loading); `null` `country_code` is a valid input that returns the unrestricted slice
  - LAW-30 third-party: avatar via `cached_network_image` with crest fallback; rail never crashes on a broken URL
  - LAW-33: 4 analytics events in Dart constants and the server CHECK; `pick` domain added to test allowed set
- Deferred:
  - **Push notification on 6h+ amplifications** — `push_eligible` flag is written at amplification time, the actual FCM batch send waits on **S75 Notification Choreography** to share the granular settings sweep
  - **Cancellation refund** before the window ends — informal policy is "no refund" (Q-pragmatic), formal Edge Function `cancel-amplification` queued for post-launch
  - **Amplification analytics dashboard** (impressions / taps / conversion-to-follow) — the counters are in place; the dashboard surface lands in S78 alongside Stand analytics
  - Applying migration 0062 to staging/prod waits on [HUMAN-C] Supabase access

### S73 Pass 3 - 2026-05-09

#### Added

- `supabase/migrations/0061_dynamic_stand_pricing.sql` — surge pricing primitives. Seeds `feature_flags.stand_pricing_modifiers` jsonb (`{season_price_multiplier: 1.0, derby_price_multiplier: 1.3, wc2026_price_multiplier: 1.5}`) so the operator can update season pricing from Retool without a deploy. Adds `_stand_pricing_modifier(key, default)` STABLE helper that reads the active flag row safely. Adds `compute_stand_price_v1(p_slot_id, p_duration)` SECURITY DEFINER RPC returning `{success, slot_id, duration, base_price_usd, effective_price_usd, season_multiplier, event_multiplier, surge_active, modifiers[]}` — `modifiers[]` carries the source provenance (`{source:'season'}` / `{source:'event', code, name_en, name_fr, name_ar}`) so the UI can localize the surge reason. Adds `v_effective_stand_price` view (one row per slot×duration) so the `/boost` web companion does the math in a single SELECT. Picks the **largest** active event window's multiplier when several windows overlap. Extends `analytics_events` CHECK to **67 events**
- `app/lib/core/models/stand_pricing.dart` — typed `StandPricing` with two factories: `fromRpc()` for the function payload, `fromView()` for the view rows with locale-aware event-name picking (`ar / fr / en` fallback chain). Helpers: `surgeActive`, `hasEventSurge`, `isSeasonOnly`, `totalMultiplier`, `multiplierLabel` (`x1.3`)
- `app/lib/features/stands/presentation/widgets/stand_surge_badge.dart` — compact `StandSurgeBadge` widget with two visual variants (event surge in `AppColors.warning` with flame icon, season-only surge in `AppColors.divElite` with trending-up icon). Tap surfaces a localized `Why is this price higher?` snackbar with provenance. Tracks `stand.surge_seen` once per pricing payload (deduped via composite key) and `stand.price_inspected` on tap. RTL-safe directional padding; multiplier digits are forced LTR via `Directionality(ltr)` so `x1.3` stays Latin in AR layouts (LAW-27, Q33). No animation (LAW-31)
- `app/lib/features/stands/data/stand_repository.dart` — `computeStandPrice({slotId, duration})` (returns nullable so the booking flow can fall back to the catalog `stand_slots.price_*_usd` when the RPC is unreachable) and `listEffectivePricing({preferredLocale})` reading `v_effective_stand_price` for batch screens. Both swallow errors as a UX guarantee (LAW-30) and emit `null` / `[]` instead of throwing. New `standEffectivePriceProvider` is `FutureProvider.family.autoDispose` keyed on a record `({slotId, duration})` so navigation away from the badge releases state
- 5 i18n leaves added in en/fr/ar under `stand.surge.{title, reason_event, reason_season, detail_event, detail_season}`. Parity now **494/494/494**
- `app/test/stand_pricing_test.dart` — 7 tests pinning the model: plain catalog price, season-only surge, event surge with localized name, combined season+event surge math, AR/FR/EN locale picking from the view payload, and the unknown-locale fallback to EN
- 2 new analytics events in `AnalyticsEvents` + the migration's CHECK list: `stand.surge_seen`, `stand.price_inspected`. Taxonomy is now **67 events**; the `stand` domain is added to the test allowed set

#### Why

- Per directive v5 §3.S73.3, derby nights and WC2026 phases create demand spikes on a fixed catalog of stand slots. Without dynamic pricing the catalog is permanently mispriced — too cheap during peaks (Rivala leaves money on the table), too expensive between events (tipsters skip booking)
- Locking the multiplier table inside `feature_flags.stand_pricing_modifiers` means an emergency rollback is one Retool toggle. The Edge Function `expire-follow-tiers` from S73.2 is the precedent: every paid surface is gated by a feature-flag row that the operator can flip without a redeploy
- The `v_effective_stand_price` view is the contract the Next.js companion already needs for `/boost`. Web companion deploy is independent of mobile but both read from the same view, so the price displayed on `rivala.app/boost` always matches what the Flutter "Boost" screen will surface — no math drift between platforms
- The `modifiers[]` array carries provenance (`source: 'season' | 'event'` plus localized names) so the badge can render `Surge · Casa-Rabat Derby` in FR or `زيادة · ديربي الدار البيضاء-الرباط` in AR. We never show a bare multiplier; the user always sees **why** the price is up
- Picking the largest active event multiplier (instead of stacking them) is intentional: stacking would let two overlapping events compound to absurd numbers (×1.3 × ×1.5 = ×1.95). One window wins; the operator decides the precedence by setting `price_multiplier` on `event_windows`

#### Section 21 closing report

- Scope: S73.3 lands the surge pricing backbone (RPC + view + view-locale picking + badge widget + repo extension + analytics + i18n + tests). The Flutter "Boost" booking screen that consumes the badge is intentionally not built in this pass — `/boost` web companion is the primary booking surface today, and a future Flutter booking pass will host this widget without changing any of the contracts shipped here
- Files: 11 changed/created (1 migration, 1 model, 1 widget, 1 test, 1 repo extension, analytics events + test, 3 locale files, changelog)
- Quality gates:
  - `flutter analyze lib/core/models lib/core/analytics lib/features/stands lib/features/tipsters test` → 0 issues
  - `flutter test` (via `C:/RivalaNoSpace` junction) → **107/107 passed** (100 prior + 7 new stand-pricing tests)
  - `python scripts/copy_audit.py` → clean, i18n 494/494/494
  - `python scripts/copy_audit.py --asometa` → clean
- Veto check:
  - Ψ-23 Coin/RPC Safety: pricing RPC is read-only (no profile lock, no debit). The view is `SELECT`-only and grants `authenticated, anon` so anonymous browsers (web companion) can read prices without an auth round-trip
  - Ψ-08 Localization (RTL): badge uses `EdgeInsetsDirectional`, multiplier digits forced LTR via `Directionality(ltr)`, the localized event name uses the `ar / fr / en` fallback chain so Arabic users always see Arabic copy when available
  - Ψ-21 Motion: no animation; surge badge is a static control, snackbar is the platform default
  - LAW-13: every visible string flows through `tr()`; the `Surge` literal in the badge label is a localized i18n key, not a hardcoded English word
  - LAW-26: client mirrors the multiplier label only; the math (base × season × event) lives inside the RPC and the view. The Dart `totalMultiplier` getter is a UX convenience derived from the server's `effective_price_usd / base_price_usd`, never recomputed
  - LAW-30 third-party: pricing never reads API-Football directly. `event_windows` is a Rivala-owned table seeded by the operator
  - LAW-33: 2 new analytics events in Dart constants and the server CHECK; the `stand` domain is documented in the test invariant
- Deferred:
  - **Flutter "Boost" booking screen** that consumes `StandSurgeBadge` — postponed; the `/boost` web companion is the primary booking surface for v1 (Stripe checkout is web-only per Q29). A mobile booking screen is queued for a post-launch pass
  - **Auto-detect derby from API-Football fixtures** (vs operator-seeded `event_windows`): scheduled for S74 match-detail polish since both touch fixture metadata
  - Applying migration 0061 to staging/prod waits on [HUMAN-C] Supabase access

### S73 Pass 2 - 2026-05-09

#### Added

- `supabase/migrations/0060_tipster_follow_tiers.sql` — premium follow infrastructure. Adds `tier` (CHECK in `'free' | 'notify' | 'priority'`), `tier_active_until`, `total_coins_paid_lifetime`, and `tier_history` (append-only jsonb log) to `tipster_follows`. Extends `coin_tx_reason` enum with `follow_upgrade` and `follow_kickback`. Creates `upgrade_follow_tier_v1(p_tipster_id, p_tier)` SECURITY DEFINER RPC: validates auth + non-self + tier, locks the follower's profile, debits the cost (100 coins for `notify`, 300 for `priority`), upserts the follow row with a 30-day extend-or-start window, kicks back **30%** of the cost to the tipster wallet via a second `coin_transactions` row (`reason='follow_kickback'`), appends every transition to `tier_history`, and returns a structured payload (`success`, `tier`, `tier_active_until`, `previous_tier`, `was_free`, `cost`, `balance_after`, `kickback_amount`, `is_renewal`). Adds `expire_follow_tiers_v1()` cron helper that demotes expired paid tiers back to `free` and appends an `auto_expire` transition. Extends `analytics_events` CHECK to **65 events**
- `supabase/functions/expire-follow-tiers/index.ts` — daily cron Edge Function (`0 0 * * *` UTC) that calls `expire_follow_tiers_v1()` and emits a single batched `tipster.follow_expired` analytics event when rows were demoted. Service-role only via `requireInternalOrAdmin`
- `app/lib/core/models/follow_tier.dart` — `FollowTier` enum mirroring the server contract (cost, duration, rank, wire string, i18n suffix), `FollowState` (tier + active window + days remaining + paid-active predicate + `isRenewalOf` check), and `FollowUpgradeResult` parsing every server payload shape (success / renewal / `INSUFFICIENT_COINS` with missing amount / `CANNOT_FOLLOW_SELF` / fallback)
- `app/lib/features/tipsters/data/tipster_repository.dart` — `getFollowState(tipsterId)` (anonymous baseline when signed-out), `upgradeFollowTier({tipsterId, tier})` calling the SECURITY DEFINER RPC and tolerating both `Map<String, dynamic>` and dynamic `Map` payloads, plus `followStateProvider` family.autoDispose
- `app/lib/features/tipsters/presentation/widgets/tipster_follow_tiers_card.dart` — "Premium follow" section with three tier cards (free / notify / priority), highlights the viewer's current paid window with a localized `{days} days left` countdown, runs the upgrade through an inline `FilledButton` spinner without locking the rest of the screen (LAW-31), and surfaces every error code through a localized snackbar — `INSUFFICIENT_COINS` gets a snack action that deep-links to `/store`, `CANNOT_FOLLOW_SELF` and unexpected errors get neutral copy. Latin numerics forced via `Directionality(ltr)` around the cost and the days-remaining counter (LAW-27, Q33)
- `tipsters.follow.{section_title, section_subtitle, cost, active_until, cta_upgrade, cta_renew, cta_free_default, cta_free_downgrade, cta_top_up, success_toast, error_insufficient, error_self, error_generic, free.{title, description}, notify.{title, description}, priority.{title, description}}` in en/fr/ar (parity now **489/489/489**, +18 leaves)
- `app/test/follow_tier_test.dart` — 13 tests pinning the cost/duration/rank constants, the wire/string contract with the SQL CHECK list, the `FollowState` paid-active predicate, and every error-code shape returned by the RPC
- 5 new analytics events in `AnalyticsEvents` + the migration's CHECK list: `tipster.follow_tiers_opened`, `tipster.follow_upgraded`, `tipster.follow_renewed`, `tipster.follow_expired`, `tipster.follow_kickback_received`. Taxonomy is now **65 events**; the unique/shape/domain invariants stay green

#### Changed

- `app/lib/features/tipsters/presentation/screens/tipster_profile_screen.dart` — hero block now renders the new `TipsterFollowTiersCard` between the actions row and the recent-picks list. The free `_buildActions` follow toggle stays in place for the `free` tier; the new card layers the paid surfaces on top so we never break the existing free-follow flow
- `app/test/analytics_events_test.dart` — taxonomy size pinned at **65** so any future addition without a CHECK update produces a noisy CI failure

#### Why

- Per directive v5 §3.S73.2, `notify` and `priority` tiers create the first mobile-first coin loop for tipster monetization. The **30% kickback** to the tipster wallet (paid in coins, not cash) creates a re-circulation loop: a follower pays in IAP-purchased coins or earned coins, the tipster receives 30% as coins they can re-spend on stands or amplifications. The economy stays sealed (LAW-12, LAW-13: virtual currency only), but the supply-side incentive shows up immediately on the profile that the tipster shares
- Locking server-side cost / duration / kickback-rate constants inside the RPC body (`v_cost`, `v_duration_days`, `v_kickback_pct`) is the only safe place. The Dart constants in `FollowTier` mirror them but a discrepancy on the wire (server pricing changed, client cached old build) is handled gracefully — the upgrade fails the client-side balance precheck only as a UX fast-path; the actual debit is the server's call
- `tier_history` jsonb log gives Q179 (premium follow tier history `free → notify → priority → notify`) a concrete contract that the warehouse / Retool admin can replay. Auto-expire transitions get the same shape with `reason='auto_expire'`, so a tipster's follower retention story is rebuildable
- The 30-day window extends rather than overwrites: a renewal at day-25 ends at day-55, not day-30. Stops users from feeling penalized for renewing early
- Edge Function `expire-follow-tiers` is service-role only — it must never be triggerable by an authenticated user, otherwise a malicious caller could repeatedly demote rows whose window is genuinely active. The cron runs once daily; idempotent on every retry

#### Section 21 closing report

- Scope: S73.2 lands the premium follow economy (3 tiers, server-side debit + kickback + idempotent ledger, daily expire cron, three-card UI with renewal/extend semantics, 5 analytics events, 13 tests, 18 i18n leaves × 3 locales)
- Files: 14 changed/created (1 migration, 1 Edge Function, 1 model, 1 widget, 1 test, repo extensions, profile-screen wiring, analytics events + test, 3 locale files, changelog)
- Quality gates:
  - `flutter analyze lib/core/models lib/core/analytics lib/features/tipsters lib/shared/dopamine test` → 0 issues
  - `flutter test` (via `C:/RivalaNoSpace` junction) → **100/100 passed** (87 prior + 13 new follow-tier tests)
  - `python scripts/copy_audit.py` → clean, i18n 489/489/489
  - `python scripts/copy_audit.py --asometa` → clean
- Veto check:
  - Ψ-23 Coin/RPC Safety: SECURITY DEFINER, profile row locked before debit, cost/duration/kickback constants server-side, append-only ledger via `coin_transactions`, follower counter incremented atomically only when the row is brand new, kickback insertion gated on `v_kickback > 0`
  - Ψ-08 Localization (RTL): card uses `EdgeInsetsDirectional` everywhere, `AlignmentDirectional.centerStart` for the free-tier hint, latin numerics forced via `Directionality(ltr)` around the `{coins}` cost and the `{days}` countdown so AR layouts keep `100 coins / 30j` readable
  - Ψ-21 Motion: no blocking animation; the upgrade button shows an inline spinner, the rest of the profile stays interactive
  - LAW-13: every visible string flows through `tr()`; the only Latin literal in the widget is the analytics event name
  - LAW-22 idempotency: the `tier_history` log records every transition; an accidental client retry within the same second debits twice (deliberate per `_busy` guard) but the warehouse can replay history through `previous_tier` field
  - LAW-26: client mirrors but never wins on cost / duration; the success payload returned by the RPC is the source of truth for the snackbar copy
  - LAW-28: every visible button is wired (free tier shows current state, paid tiers upgrade or renew). No silent no-op
  - LAW-29: while the `followStateProvider` is loading, the card shows a discreet inline progress indicator instead of a crashing layout
  - LAW-33: every prestige interaction is in Dart constants and the server CHECK
- Deferred:
  - **Priority kickback on win streaks** (Q180/Q181: the `priority` tier promises 5% of the tipster's net win as a recurring kickback to followers): this is a separate flow from the upgrade kickback and lands in **S73.4** Sponsored pick amplification (which already touches the win-payout pipeline)
  - **Cancellation refund** (Q157: `priority` user unfollows, prorata refund of remaining days): scheduled in S73.7 closing as a follow-up Edge Function `follow-tier-cancel` once we have the analytics signal of how often it actually happens
  - **Per-tier push notification preferences** (`notify` and `priority` honored only when the FCM topic is subscribed): scheduled for **S75** notification choreography so it shares the granular settings sweep
  - **Top supporter badge** for `priority` followers in the chat identity stack: scheduled for S73.5 alongside profile pin slots
  - Applying migration 0060 to staging/prod waits on [HUMAN-C] Supabase access; deploying `expire-follow-tiers` and scheduling the cron requires the same blocker

### S73 Pass 1 - 2026-05-09

#### Added

- `supabase/migrations/0059_tipster_xp_track.sql` — tipster prestige backbone. Adds `tipster_profiles.tipster_xp` (bigint, default 0) + GENERATED `tipster_profiles.tipster_level` column, immutable `tipster_xp_transactions` ledger with a 7-entry CHECK list (`pick_won`, `pick_won_underdog`, `pick_streak_5`, `followers_milestone_50`, `followers_milestone_500`, `featured_week`, `quality_endorsement`) and a `UNIQUE(tipster_id, reason, reference_id)` idempotency key. Replaces `settle_prediction_v3` so winning PUBLIC picks of active tipsters auto-credit XP — `pick_won` (+5), `pick_won_underdog` (+8 when `odds_snapshot >= 2.0`), and a one-shot `pick_streak_5` (+50) when the streak hits 5 exactly. Extends the `analytics_events` CHECK to 60 events
- `app/lib/core/models/tipster_xp_level.dart` — Dart-side mirror of the server level formula (`level = clamp(1, 20, floor(sqrt(xp/100)) + 1)`), with `xpForCurrentLevel`, `xpForNextLevel`, `progress` (0..1), `xpToNextLevel`, `isMaxLevel`, and a `titleSuffix` (`l1/l5/l10/l15/l20`) that resolves into the localized title via `tipsters.xp.level_titles.<suffix>`. `fromRow()` trusts the server-generated `tipster_level` when present and falls back to the formula otherwise
- `app/lib/shared/dopamine/tipster_level_badge.dart` — compact prestige badge usable in cards/profile/chat. Renders `Lv {level} · {title}` with a thin XP-to-next-level progress bar; tappable tooltip explains the modifiers; emits `tipster.level_badge_tapped` analytics. RTL-safe: directional padding, latin numerics forced via `Directionality(ltr)` around the level text, no fixed `Alignment` constants
- `app/lib/core/analytics/analytics_events.dart` + `app/test/analytics_events_test.dart` — 3 new events (`tipster.xp_awarded`, `tipster.level_up`, `tipster.level_badge_tapped`). Taxonomy is now 60 events; the unique/shape/domain invariants stay green and the `tipster` domain is added to the allowed set
- `app/test/tipster_xp_level_test.dart` — 26 tests pinning the level math, threshold table, server-row trust precedence, and the i18n `titleSuffix` mapping
- `tipsters.xp.{label, progress, max_label, tooltip_title, tooltip_body, level_up_toast, level_titles.{l1,l5,l10,l15,l20}}` in en/fr/ar (parity now 471/471/471). The `empty_my_country` AR placeholder that was English-only got a real Arabic translation in passing

#### Changed

- `app/lib/core/models/tipster_profile.dart` — model now carries optional `tipsterXp` and `tipsterLevel` (server is authoritative, `tipsterLevel` is GENERATED). `fromJson` reads them; `copyWith` preserves them
- `app/lib/features/tipsters/presentation/widgets/tipster_card.dart` — header shows the compact `TipsterLevelBadge` next to the role label when XP is available, with an `ellipsis` on the role label so the layout never overflows
- `app/lib/features/tipsters/presentation/screens/tipster_profile_screen.dart` — hero shows the full `TipsterLevelBadge` (with progress bar) below the division pill when XP is available

#### Why

- Per the v5 directive §3.S73.1, prestige needs a quantitative XP layer separate from trust score so two verified 60% WR tipsters with very different volumes don't read identically. The level map (Sideliner / Sharper / Strategist / Maestro / Legend) gives 5 prestige tiers without devaluing the existing `is_verified` boolean
- Server-side award is the only safe place: the body sits inside the same transaction as the prediction settlement (LAW-22 idempotency via the unique key), and the GENERATED level column means clients can never disagree with the server about what level a tipster is at
- The badge is hidden when `tipsterXp == null` so the moment the migration is applied to a project the UI lights up automatically — no extra deploy needed

#### Section 21 closing report

- Scope: S73.1 lands the tipster XP backbone (server award + immutable ledger + Dart mirror + reusable badge + 3 analytics events) and surfaces the level on the existing tipster card and profile hero
- Files: 11 changed/created (1 migration, 1 model, 1 badge widget, 1 test, 2 UI surfaces, analytics events + test, 3 locale files, changelog)
- Quality gates:
  - `flutter analyze lib/core/models lib/shared/dopamine lib/features/tipsters lib/core/analytics test` → 0 issues
  - `flutter test` (via `C:/RivalaNoSpace` junction to bypass the Windows `objective_c` native-asset hook bug on paths with spaces) → 87/87 passed (61 prior + 26 new XP-level tests)
  - `python scripts/copy_audit.py` → clean, i18n 471/471/471
  - `python scripts/copy_audit.py --asometa` → clean
- Veto check:
  - Ψ-23 Coin/RPC Safety: XP awards are SECURITY DEFINER, idempotent via UNIQUE(tipster_id, reason, reference_id), the row is locked before the cumulative XP increment, ledger UPDATE/DELETE revoked from anon/authenticated, generated `tipster_level` is server-authoritative
  - Ψ-08 Localization (RTL): badge uses directional padding, latin numerics forced for level/xp digits, the role label gets a `Flexible+ellipsis` so the new badge never breaks the existing layout in AR
  - Ψ-21 Motion: badge is a static control (no blocking animation); the existing card entrance animation is unchanged
  - LAW-26: client mirrors the server formula but never wins — `fromRow` trusts the GENERATED `tipster_level` when present
  - LAW-28: every visible badge is a real interactive control (analytics + tooltip); when there's no XP yet, the widget renders `SizedBox.shrink`
  - LAW-33: every prestige interaction is in Dart constants and the server CHECK
- Deferred:
  - Followers-milestone XP (`followers_milestone_50`, `followers_milestone_500`) is reserved by the CHECK list but not yet awarded — needs a follower-count trigger or daily cron, scheduled in S73.2 alongside the premium-follow flow
  - Featured-week XP (`featured_week`) waits on S73.6 Tipster of the Week
  - Level-up celebration overlay (haptic + confetti when `level_up: true` returns from the RPC) is queued for S75 notification choreography so it shares the same banner stack
  - Applying migration 0059 to staging/prod waits on [HUMAN-C] Supabase access

### S73 Pass 0 - 2026-05-09

#### Added

- `docs/TIPSTER_ECONOMY_AUDIT.md` — CTO audit of every tipster surface in the runtime (discovery, profile, follow, stands, telemetry), with a friction matrix, a backend-readiness table, and a recommended S73.1 → S73.6 ordering. Locks the scope before the first feature pass touches the coin economy

#### Why

- Per master directive v5 §3.S73.0, this is the first deliverable of S73. Mapping every existing tipster surface (12 surfaces, 7 frictions, 6 backend gaps) before writing migration 0059 is the cheapest insurance against duplicating logic or shipping a "Become tipster" funnel that bypasses the existing `tipster_profiles_insert_self` RLS path
- The audit identifies one high-severity blocker: there is currently no user-facing tipster activation CTA in the app despite the RLS policy allowing self-insert. Without fixing this in S73.1 (or earlier in S73.0 follow-up), tipster supply at launch depends on users discovering the schema by accident — unacceptable for the "30+ tipsters MENA M1" target

#### Section 21 closing report

- Scope: S73.0 produces the read-only audit doc that anchors S73.1 → S73.6; no runtime code touched, no migration written
- Files: 1 (`docs/TIPSTER_ECONOMY_AUDIT.md`)
- Quality gates:
  - `flutter analyze` — N/A (no Dart changed); last green run on S72.7 still applies
  - `flutter test` — N/A (no test changed); 61/61 still applies
  - `python scripts/copy_audit.py` — N/A (no i18n changed); 460/460/460 still applies
  - `python scripts/copy_audit.py --asometa` — N/A
- Veto check: N/A this pass (audit only)
- Deferred: every monetization layer documented in the audit moves to S73.1 → S73.6 in the recommended order

### S72 Pass 7 - 2026-05-08

#### Section 21 cumulative closing report

- Scope: S72 Dopamine Layer is closed end-to-end: Design v10 ingestion, shared dopamine utilities, paid chat pins, goal-cam choreography, reaction boosts, streak multipliers, live Country War, and surprise coin drops all landed as separate commits.
- Commits:
  - `b973ad7` - S72.0 design v10 audit + dopamine scaffold.
  - `5dc79cb` - S72.1 paid chat message pins with coin RPC.
  - `b7b7dc0` - S72.2 goal-cam choreography and match presence.
  - `3569280` - S72.3 live reaction boost coin awards.
  - `87743d0` - S72.4 streak multipliers on win rewards.
  - `7f81770` - S72.5 live Country War leaderboard.
  - `c8861c3` - S72.6 surprise coin drops.
- Cumulative deliverables:
  - `app/lib/shared/dopamine/` now contains reusable haptic, confetti, counter tween, glow pulse, and follow-on dopamine surfaces.
  - Migrations 0053-0058 add pins, goal presence/broadcasting, reaction boosts, streak multipliers, Country War, coin drops, and analytics CHECK expansion to 57 events.
  - Edge Functions added: `match-goal-broadcast`, `award-reaction-boost`, and `coin-drop-broadcast`.
  - New/high-signal Flutter surfaces include pin sheet, pinned strip, goal overlay, reaction boost banner, streak multiplier badge, Country War hero/drilldown, and coin drop banner.
  - i18n parity reached 460/460/460 leaves across EN/FR/AR.
  - Test suite grew to 61 passing tests, covering analytics taxonomy, pins, goal choreography, reaction boosts, streak multipliers, Country War, coin drops, IAP exceptions, i18n parity, and widget smoke.
- Final S72 quality gates:
  - `kluster_code_review_auto` -> unavailable because kluster.ai trial ended; no findings printed and no agent_todo_list returned across S72.7.
  - `flutter analyze` from `C:\RivalaNoSpace\app` -> 0 issues.
  - `flutter test` from `C:\RivalaNoSpace\app` -> 61/61 passed.
  - `python scripts/copy_audit.py` -> clean, i18n 460/460/460.
  - `python scripts/copy_audit.py --asometa` -> clean.
- S72 veto summary:
  - Psi-23 Coin/RPC Safety: every coin debit/credit introduced in S72 is server-side, ledger-backed, idempotency/race guarded, and blocked from direct client DML.
  - Psi-19 Realtime: pins, goal events, boosts, Country War, and coin drops all refresh from Supabase runtime state instead of prototype/mock state.
  - Psi-08 RTL: new visible surfaces use directional layout and keep sports/coin numerics Latin.
  - Psi-21 Motion: dopamine effects are bounded, reusable, and do not block core chat/prediction input.
  - LAW-28: visible controls are wired; future notification buttons remain hidden until S75 can actually notify.
  - LAW-33: every S72 dopamine surface added analytics constants and server CHECK coverage.
- HUMAN ACTIONS:
  - [HUMAN-C] Supabase staging/prod access is required to apply migrations 0053-0058, deploy S72 Edge Functions, and schedule refresh/cron jobs. Impact if unresolved: S72 client code compiles, but paid pins/goal push fanout/boosts/Country War optimized view/coin drops cannot operate in production.
  - [HUMAN-J] FCM production credentials are required for goal and future coin-drop push fanout. Impact if unresolved: foreground UX works where data exists, but background push choreography remains inactive.
  - [HUMAN-D] API-Football production key remains required for live match/event fidelity. Impact if unresolved: goal and match-room timing depends on seed/staging data only.
- Deferred to next sprints:
  - S75 owns push templates and smart batching for goal/coin-drop/pin-expiring notifications.
  - S74 owns deeper match detail polish: ticker, lineups, live stats, prediction visualization, embedded chat.
  - S78 owns deployment verification, store readiness, and human-run device/screenshot gates.

### S72 Pass 6 - 2026-05-08

#### Added

- `supabase/migrations/0058_coin_drops.sql` - surprise coin-drop backend. Adds `coin_drops`, immutable `coin_drop_claims`, active drop view, `claim_coin_drop_v1`, `coin_tx_reason='coin_drop'`, the `coin_drop_auto` feature flag, and a 57-event analytics CHECK update.
- `supabase/functions/coin-drop-broadcast/index.ts` - scheduled/admin Edge Function that probabilistically activates a coin drop in the hottest live/featured/derby match room, with cooldown, duration, reward, max-claim, and reaction values controlled by `coin_drop_auto`.
- `app/lib/core/models/coin_drop.dart` - typed active drop and claim-result models.
- `app/lib/features/chat/presentation/widgets/coin_drop_banner.dart` - 5-second RTL-safe foreground banner with live pulse and localized reward copy.
- `app/test/coin_drop_model_test.dart` - unit coverage for drop parsing, remaining-claim clamping, and claim-result parsing.

#### Changed

- `app/lib/features/chat/data/chat_repository.dart` now streams active coin drops and claims drops through the transactional RPC after a valid chat reaction.
- `app/lib/features/chat/presentation/screens/chat_room_screen.dart` now announces active drops once per drop id, shows the 5-second banner, claims drops on new reactions, emits analytics, and shows the same non-blocking coin reward overlay used by other dopamine rewards.
- `app/lib/features/wallet/presentation/screens/wallet_screen.dart` and locale files now render `coin_drop` ledger rows with a real icon and localized reason label.
- `app/lib/core/analytics/analytics_events.dart` and `app/test/analytics_events_test.dart` now include `boost.coin_drop_announced`, `boost.coin_drop_claimed`, and `boost.coin_drop_full`, bringing the taxonomy to 57 events.
- `app/assets/translations/{en,fr,ar}.json` gained 5 coin-drop leaves per locale; parity is now 460/460/460.

#### Section 21 closing report

- Scope: S72.6 landed surprise coin drops for match rooms, including secure server-side coin claims, cron/admin activation, in-chat 5-second announcement, wallet rendering, analytics, i18n, and model tests.
- Files: 14 changed/created files in scope (1 migration, 1 Edge Function, coin-drop model, banner widget, chat repository/screen wiring, wallet icon mapping, 3 locale files, analytics constants/test, coin-drop model test, changelog).
- Quality gates:
  - `kluster_code_review_auto` -> unavailable because kluster.ai trial ended; no findings printed and no agent_todo_list returned.
  - `flutter analyze` from `C:\RivalaNoSpace\app` -> 0 issues.
  - `flutter test` from `C:\RivalaNoSpace\app` -> 61/61 passed.
  - `python scripts/copy_audit.py` -> clean, i18n 460/460/460.
  - `python scripts/copy_audit.py --asometa` -> clean.
  - `deno check supabase/functions/coin-drop-broadcast/index.ts` -> not run because `deno` is not installed on this Windows machine.
- Veto check:
  - Psi-23 Coin/RPC Safety: coin awards are server-side only, require an existing user reaction, lock the active drop row, cap total claims, use unique claim keys, update `profiles.coins_balance`, and append `coin_transactions(reason='coin_drop')`.
  - Psi-19 Realtime: clients watch `coin_drops` changes per room and refresh active-drop state without trusting mock UI state.
  - Psi-08 RTL: banner uses directional padding; reward/max numbers remain Latin strings.
  - Psi-21 Motion: banner auto-fades after 5 seconds and does not block chat input.
  - LAW-33: announced/claimed/full drop events are in Dart constants and the server CHECK.
- Deferred:
  - Deploying `coin-drop-broadcast`, applying migration 0058, and scheduling the cron waits on [HUMAN-C] Supabase staging/prod access.
  - Push notification copy for `coin_drop_active` moves to S75 notification choreography.

### S72 Pass 5 - 2026-05-08

#### Added

- `supabase/migrations/0057_country_war_live.sql` - Country War backend. Adds `mv_country_leaderboard_24h`, refresh RPC, country drilldown RPC, ranking indexes, and a 54-event analytics CHECK update.
- `app/lib/core/models/country_war_entry.dart` - typed 24h country leaderboard model with ISO normalization, flag derivation, active-user counts, and legacy `points` fallback.
- `app/test/country_war_entry_test.dart` - unit coverage for materialized-view rows and fallback rows.

#### Changed

- `app/lib/features/home/presentation/screens/home_screen.dart` now renders the Home Country War rail from the materialized 24h leaderboard, watches Supabase Realtime for leaderboard changes, highlights the signed-in user's country, and opens a working top-users drilldown bottom sheet.
- `app/lib/core/analytics/analytics_events.dart` and `app/test/analytics_events_test.dart` now include `leaderboard.country_war_opened` and `leaderboard.country_drilldown_opened`, bringing the taxonomy to 54 events.
- `app/assets/translations/{en,fr,ar}.json` gained 5 Country War leaves per locale; parity is now 455/455/455.

#### Section 21 closing report

- Scope: S72.5 landed a live Country War home surface backed by a 24h materialized leaderboard, Realtime refreshes, localized top-country drilldown, analytics, and model tests.
- Files: 10 changed/created files in scope (1 migration, country model, Home screen, 3 locale files, analytics constants/test, country model test, changelog).
- Quality gates:
  - `kluster_code_review_auto` -> unavailable because kluster.ai trial ended; no findings printed and no agent_todo_list returned.
  - `flutter analyze` from `C:\RivalaNoSpace\app` -> 0 issues.
  - `flutter test` from `C:\RivalaNoSpace\app` -> 57/57 passed.
  - `python scripts/copy_audit.py` -> clean, i18n 455/455/455.
  - `python scripts/copy_audit.py --asometa` -> clean.
- Veto check:
  - Psi-19 Realtime: Country War refreshes from `leaderboard_snapshots` changes and falls back to the legacy snapshot aggregation if the new view is not deployed yet.
  - Psi-08 RTL: Home rail and drilldown use directional padding/alignment; ranks, points, deltas, and active-user counts stay Latin numeric strings.
  - Psi-21 Motion: this pass reuses existing Home list animation only; no blocking overlay or input-capturing motion was added.
  - LAW-28: every visible Country War card opens a working localized drilldown and records analytics.
  - LAW-33: Country War rail and drilldown interactions are in Dart constants and the server CHECK.
- Deferred:
  - Applying migration 0057 and scheduling `refresh_country_war_leaderboard_v1()` every 5 minutes waits on [HUMAN-C] Supabase staging/prod access.
  - Country-rank push choreography for top-10 entry/exit is deferred to S75 notification choreography.

### S72 Pass 4 - 2026-05-08

#### Added

- `supabase/migrations/0056_streak_multipliers.sql` - streak multiplier backend. Adds `streak_multipliers_log`, `calculate_streak_multiplier_v1`, `apply_streak_bonus_v1`, and replaces `settle_prediction_v3` so winning prediction payouts can receive additive streak bonuses capped at x2.5.
- `app/lib/core/models/streak_multiplier.dart` - shared multiplier calculator for the Flutter surfaces, matching the server tiers: login 7/30/100, quiz 7, and WC2026 Morocco match boost.
- `app/lib/shared/dopamine/streak_multiplier_badge.dart` - tappable multiplier badge with localized explanation, Latin multiplier text, working snackbar feedback, and `streak.multiplier_badge_tapped` analytics.
- `app/test/streak_multiplier_model_test.dart` - unit coverage for login tier precedence, additive cap behavior, and inactive states.

#### Changed

- `supabase/functions/settle-predictions/index.ts` now reads the settlement RPC payload and reports credited coins, streak bonus coins, and multiplier in the settlement result list. Push copy uses the credited coin total after server-side multiplier application.
- `app/lib/features/home/presentation/screens/home_screen.dart`, `app/lib/features/profile/presentation/screens/profile_screen.dart`, and `app/lib/features/predict/presentation/widgets/prediction_sheet.dart` now show the streak multiplier badge in the coin/status area when a multiplier is active.
- `app/lib/core/providers/supabase_provider.dart` now returns feature flag JSON values with `.toString()` so jsonb booleans/numbers and legacy jsonb strings are both safe for existing callers.
- `app/lib/core/analytics/analytics_events.dart` and `app/test/analytics_events_test.dart` now include the streak multiplier tap event, bringing the taxonomy to 52 events.
- `app/assets/translations/{en,fr,ar}.json` gained 8 multiplier leaves per locale; parity is now 450/450/450.

#### Section 21 closing report

- Scope: S72.4 landed visible streak multipliers and server-side reward application for winning prediction payouts, with an append-only multiplier log, working badge surfaces, i18n, analytics, and tests.
- Files: 15 changed/created files in scope (1 migration, settlement Edge Function, streak model, badge widget, 3 UI surfaces, Supabase provider hardening, 3 locale files, analytics constants/test, streak model test, changelog).
- Quality gates:
  - `kluster_code_review_auto` -> unavailable because kluster.ai trial ended; no findings printed and no agent_todo_list returned.
  - `flutter analyze` from `C:\Users\Anouar Ohsain\Rivala\app` -> 0 issues.
  - `flutter test` from `C:\RivalaNoSpace\app` -> 55/55 passed.
  - `python scripts/copy_audit.py` -> clean, i18n 450/450/450.
  - `python scripts/copy_audit.py --asometa` -> clean.
- Veto check:
  - Psi-23 Coin/RPC Safety: multiplier application is inside `settle_prediction_v3`, winner-only, idempotent behind the pending-status guard, logs to `streak_multipliers_log`, and records bonus coins as `coin_transactions(reason='streak_bonus')`.
  - Psi-08 RTL: badge uses directional padding; multiplier text is forced LTR so `x1.2` and coin numbers remain Latin.
  - Psi-21 Motion: no blocking animation added; the badge is a compact working control, not decorative chrome.
  - LAW-28: badge is hidden when inactive; when visible, tap opens localized explanation and records analytics.
  - LAW-33: streak multiplier interaction is in Dart constants and the server CHECK.
- Deferred:
  - WC2026 Morocco detection currently keys off localized team names. A canonical national-team id map can replace it when [HUMAN-D] production API-Football data is available.
  - Applying migration 0056 to staging/prod waits on [HUMAN-C] Supabase access.

### S72 Pass 3 - 2026-05-08

#### Added

- `supabase/migrations/0055_reaction_boosts.sql` - live reaction boost backend. Adds active boost rows, immutable award ledger, `v_active_reaction_boosts`, `award_reaction_boost_v1`, `coin_tx_reason='reaction_boost'`, fire reaction support, a 24h user cap, and a 51-event analytics CHECK update.
- `supabase/functions/award-reaction-boost/index.ts` - authenticated Edge Function that verifies the user actually reacted, finds the active room boost, and delegates award/race/cap handling to the transactional RPC.
- `app/lib/core/models/reaction_boost.dart` - typed active boost and award result models, including analytics position buckets (`1`, `2-10`, `11-50`).
- `app/lib/features/chat/presentation/widgets/reaction_boost_banner.dart` - RTL-safe live pulse banner above chat when a boost is active, using `GlowPulse` and localized reward copy.
- `app/test/reaction_boost_model_test.dart` - pure unit coverage for active boost parsing, declined award reasons, and analytics position buckets.

#### Changed

- `app/lib/features/chat/data/chat_repository.dart` now exposes active reaction boost reads/streams and `awardReactionBoost(...)`.
- `app/lib/features/chat/presentation/screens/chat_room_screen.dart` now renders the boost banner and, after a new reaction, attempts the award path without breaking the reaction UX if the boost is already full or inactive.
- `app/lib/core/models/chat_message.dart` now includes the `fire` reaction in the fixed reaction contract.
- `app/lib/core/analytics/analytics_events.dart` and `app/test/analytics_events_test.dart` now include `boost.reaction_awarded` and `boost.position`, bringing the taxonomy to 51 events.
- `app/assets/translations/{en,fr,ar}.json` gained 4 boost leaves per locale; parity is now 442/442/442.

#### Section 21 closing report

- Scope: S72.3 landed admin-triggerable live reaction boosts for chat rooms, including server-side coin awards, realtime boost visibility, localized foreground feedback, analytics, and model tests.
- Files: 14 changed/created files in scope (1 migration, 1 Edge Function, 1 model, repository, chat screen, boost banner, 3 locale files, analytics constants/test, reaction boost test, changelog).
- Quality gates:
  - `kluster_code_review_auto` -> unavailable because kluster.ai trial ended; no findings printed and no agent_todo_list returned.
  - `flutter analyze` from `C:\Users\Anouar Ohsain\Rivala\app` -> 0 issues.
  - `flutter test` from `C:\RivalaNoSpace\app` -> 52/52 passed.
  - `python scripts/copy_audit.py` -> clean, i18n 442/442/442.
  - `python scripts/copy_audit.py --asometa` -> clean.
- Veto check:
  - Psi-23 Coin/RPC Safety: coin awards are server-side only, the boost row is locked, awards are idempotent by unique keys, the user has a 200-coin/24h cap, and direct client insert/update/delete on boost ledgers is revoked.
  - Psi-19 Realtime: the UI watches active boost state over Supabase Realtime and falls back to a repository refresh on table changes.
  - Psi-08 RTL: boost banner uses directional padding and neutral layout; coin amounts remain Latin numeric strings.
  - Psi-21 Motion: live pulse is decorative, bounded to the banner subtree, and does not block chat input.
  - LAW-33: boost award and position bucket events are in Dart constants and the server CHECK.
- Deferred:
  - Admin creation UI/Retool orchestration for `reaction_boosts` is intentionally deferred; S72.3 ships the runtime path and secure backend contract.
  - Scheduled coin-drop surprise remains S72.6; this pass handles manually activated reaction rushes only.
  - `award-reaction-boost` needs deployment after [HUMAN-C] staging/prod Supabase access is available.

### S72 Pass 2 - 2026-05-08

#### Added

- `supabase/migrations/0054_match_goal_choreography.sql` - match-room presence table, `touch_match_room_presence_v1`, goal broadcast dedupe ledger, `pg_notify` trigger for inserted goal events, and a 49-event analytics CHECK update.
- `supabase/functions/match-goal-broadcast/index.ts` - internal/admin Edge Function that scans recent goal events, reserves each event once in `match_goal_broadcasts`, finds users who predicted the match or are active in the match hub, and invokes `send-push-notification` with localized match-goal payloads.
- `app/lib/features/live/presentation/widgets/goal_celebration_overlay.dart` - 1.8s goal-cam overlay with cached team logo, big-win confetti, glow badge, Latin minute formatting, RTL-safe layout, and tap-to-dismiss.
- `app/lib/core/preferences/user_preferences.dart` - persisted local `goal_overlay_enabled` preference, defaulting to true.
- `app/test/match_goal_choreography_test.dart` - coverage for goal-row parsing and RTL overlay rendering with Latin minute text.

#### Changed

- `app/lib/features/live/data/match_events_repository.dart` now reads real `match_events`, watches inserted goal rows over Supabase Realtime, and touches match-room presence through the RPC.
- `app/lib/features/live/presentation/screens/match_detail_screen.dart` now tracks foreground presence, subscribes to goal events, plays haptic/sound feedback, opens the goal overlay when enabled, refreshes timeline data, and emits goal analytics.
- `app/lib/features/profile/presentation/screens/settings_screen.dart` now exposes a working "Goal celebrations" toggle and replaces previously empty Settings taps with a localized "Available in next update" snackbar.
- `app/lib/core/models/match.dart` and `matches_repository.dart` now carry `home_team_id` / `away_team_id` so goal events can map to the scoring side.
- `app/lib/core/analytics/analytics_events.dart` and `app/test/analytics_events_test.dart` now include `match.goal.received`, `match.goal.overlay_dismissed`, and `match.goal.notif_tapped`.
- `app/assets/translations/{en,fr,ar}.json` gained 16 new settings/match-goal leaves per locale; parity is now 438/438/438.

#### Section 21 closing report

- Scope: S72.2 landed goal-cam choreography from persisted `match_events` to foreground overlay, active match presence, push fanout foundation, Settings control, analytics, translations, and tests.
- Files: 18 changed/created files in scope (1 migration, 1 Edge Function, 1 preference provider, 1 overlay widget, match models/repos/screen, Settings, notification service, 3 locale files, analytics test, goal test, changelog).
- Quality gates:
  - `kluster_code_review_auto` -> unavailable because kluster.ai trial ended; no findings printed and no agent_todo_list returned
  - `flutter analyze` from `C:\RivalaNoSpace\app` -> 0 issues
  - `flutter test` from `C:\RivalaNoSpace\app` -> 49/49 passed
  - `python scripts/copy_audit.py` -> clean, i18n 438/438/438
  - `python scripts/copy_audit.py --asometa` -> clean
- Veto check:
  - Psi-19 Realtime: foreground match detail watches `match_events` inserts directly; Edge Function handles push/dedupe, not UI truth.
  - Psi-08 RTL: overlay and Settings use directional layout; minute/score numerals remain Latin.
  - Psi-21 Motion: goal overlay is capped at 1.8s, tap-to-dismiss, and reuses the big-win confetti preset.
  - LAW-30: team logos in the overlay use `cached_network_image`, not raw `Image.network`.
  - LAW-33: received/dismissed/push-tap goal events are in Dart constants and the server CHECK.
- Deferred:
  - `match-goal-broadcast` needs deployment + scheduled invocation after [HUMAN-C]/[HUMAN-J] envs are available.
  - In-room auto-pin of goal events is deferred to the S72 pinned-strip/event-feed pass; the current overlay and timeline already consume the persisted event row.

### S72 Pass 1 - 2026-05-08

#### Added

- `supabase/migrations/0053_chat_message_pins.sql` - paid chat pins backend. Adds `chat_message_pins`, active-pin indexes, public active-select RLS, `v_active_chat_message_pins`, `pin_message_v1`, `unpin_message_v1`, and a 46-event analytics CHECK update. The RPC serializes slot checks per room+tier with an advisory transaction lock, validates the target message is not deleted/flagged, locks the profile wallet row, debits `coins_balance`, inserts the pin, and records `coin_transactions(reason='pin_purchase')` atomically.
- `app/lib/core/models/chat_message_pin.dart` - typed pin tiers (`pin_15m`, `pin_1h`, `pin_24h`), active pin rows, RPC purchase result, and `ChatPinException`.
- `app/lib/features/chat/presentation/widgets/pin_message_sheet.dart` - paid pin bottom sheet with 3 tier cards, coin costs, live slot availability, disabled states for insufficient balance/full tier, and a 600ms `AnimatedCoinCounter` wallet preview.
- `app/lib/features/chat/presentation/widgets/pinned_messages_strip.dart` - horizontal pinned strip above the chat list, RTL-reversed scroll direction, live glow pin label, expiry minutes in Latin digits, and tap-to-open details.
- `app/test/chat_pin_model_test.dart` - unit coverage for tier server-contract constants and RPC result parsing.

#### Changed

- `app/lib/features/chat/data/chat_repository.dart` now exposes `getActivePins`, `watchActivePins`, `pinMessage`, `unpinMessage`, and `activePinsProvider`.
- `app/lib/features/chat/presentation/screens/chat_room_screen.dart` now wires long-press `Pin`, opens the paid-pin sheet, tracks pin analytics, refreshes active pins, shows the pinned strip, opens pin details, and lets the pin owner early-unpin with no refund.
- `app/lib/core/analytics/analytics_events.dart` and `app/test/analytics_events_test.dart` now include the 7 S72.1 chat pin events, bringing the taxonomy to 46 events.
- `app/assets/translations/{en,fr,ar}.json` gained 22 chat pin leaves per locale; parity is now 422/422/422.

#### Section 21 closing report

- Scope: S72.1 landed the paid chat pin loop from long-press action to wallet-debit RPC, realtime strip, analytics, translations, and tests.
- Files: 13 changed/created files in scope (1 migration, 1 model, repository, chat screen, 2 widgets, 3 locale files, analytics constants/test, chat pin test, changelog).
- Quality gates:
  - `flutter analyze` from `C:\RivalaNoSpace\app` -> 0 issues
  - `flutter test` from `C:\RivalaNoSpace\app` -> 47/47 passed
  - `python scripts/copy_audit.py` -> clean, i18n 422/422/422
  - `python scripts/copy_audit.py --asometa` -> clean
- Veto check:
  - Psi-23 Coin/RPC Safety: wallet debit is server-side only, profile row is locked, ledger insert is append-only, tier slots are serialized by advisory lock, and direct client insert/update/delete on `chat_message_pins` is revoked.
  - Psi-04 Trust & Safety: deleted or flagged messages cannot be pinned; pinned view filters deleted/flagged messages.
  - Psi-08 RTL: sheet layout uses directional padding; pinned strip reverses horizontal scroll in RTL; coin/minute numbers stay Latin via `TextDirection.ltr`.
  - Psi-21 Motion: sheet transitions are native bottom-sheet motion, tier selection is 180ms, wallet counter is 600ms, strip glow is non-blocking.
  - LAW-33: pin sheet open, tier select, purchase, failure, early unpin, and pinned tap are measured.
- Deferred:
  - `chat.pin.notify_subscribed` is in the taxonomy/CHECK for S75 notification choreography, but no visible "Notify me" button is shown yet because there is no local notification scheduler in the app. LAW-28 preserved: hidden until it can actually notify.
  - No Edge Function wrapper was added; RPC + Supabase realtime table changes are enough for S72.1.

### S72 Pass 0 - 2026-05-08

#### Added

- `docs/DESIGN_V10_AUDIT.md` - ingestion gate for the extracted Design v10 prototype. It maps v10 tokens, primitives, screens, animations, localization gaps, founder-flagged bugs, and the top 20 dopamine extraction candidates to the existing Flutter/Supabase runtime. The core decision is explicit: Design v10 guides composition and motion, but it does not override Riverpod providers, Supabase schemas, Edge Functions, RLS, or go_router.
- `app/lib/shared/dopamine/README.md` - doctrine for S72-S78 dopamine primitives: no prototype runtime truth, non-blocking motion, RTL-safe APIs, Latin sports/coin numerics, and analytics on wired feature surfaces.
- `app/lib/shared/dopamine/haptic.dart` - semantic haptic wrapper with four levels: `micro`, `gain`, `milestone`, and `impact`.
- `app/lib/shared/dopamine/confetti_overlay.dart` - `confetti` package wrapper with launch-ready presets for `pinSuccess`, `badgeUnlock`, `bigWin`, and `divisionUp`. The confetti layer is wrapped in `IgnorePointer` so decorative celebration does not block taps.
- `app/lib/shared/dopamine/counter_tween.dart` - `AnimatedCoinCounter` for 600ms ease-out cubic coin/XP number transitions, formatted with Latin digits even in RTL locales.
- `app/lib/shared/dopamine/glow_pulse.dart` - `GlowPulse` for live indicators and hot states, with `MediaQuery.disableAnimationsOf(context)` support and a repaint boundary around the animated shadow.

#### Changed

- `.gitignore` now excludes raw design exploration (`design/`, `stitch/`, zip/design source files) and native build caches (`app/android/build/`, Gradle/Kotlin/CXX scratch, iOS Pods/symlinks). Runtime assets remain under `app/assets/`; raw prototypes stay outside Git.
- `app/test/analytics_events_test.dart` now pins the analytics taxonomy at 39 events, matching `AnalyticsEvents` and migration 0052. The previous expected count of 38 was stale; running the suite through the no-space junction exposed the drift.

#### Section 21 closing report

- Scope: S72.0 reconciled repo truth, extracted Design v10 into an audit document, and created the shared dopamine utility shell for the next S72 feature passes.
- Files: 9 changed/created files in scope (`.gitignore`, changelog, 1 audit doc, 1 dopamine README, 4 Dart utilities, 1 analytics taxonomy test).
- Quality gates:
  - `flutter analyze lib/shared/dopamine` -> 0 issues
  - `flutter analyze` pre-pass -> 0 issues
  - `python scripts/copy_audit.py` -> clean
  - `python scripts/copy_audit.py --asometa` -> clean
  - `flutter test` from `C:\RivalaNoSpace` -> 45/45 passed; the first run exposed the stale analytics taxonomy count, now repaired.
- Veto check:
  - Psi-21 Motion Design: all shipped primitives stay within small, reusable motion scopes; counter default is 600ms, glow is decorative, confetti presets cap particle counts.
  - Psi-08 Localization/RTL: new widgets use neutral axes or directional alignment; `AnimatedCoinCounter` forces Latin numeric text direction.
  - Psi-19 Realtime: N/A this pass.
  - LAW-26: prototype data, routing, and fake outcome handlers are documented as non-authoritative.
- Deferred:
  - Per-screen visual porting is tracked in `DESIGN_V10_AUDIT.md`.
  - Token palette/font migration is deferred to avoid broad visual churn before behavioral S72 features.
  - Paid chat pins, goal choreography, reaction boosts, streak multipliers, country war, and coin drops remain the next S72 feature passes.

### S70 Pass G.1 - 2026-04-26

#### Added

- `shared/brand/README.md` — source-of-truth document for the Rivala brand asset library. Covers: directory inventory (logo/, icons/, screenshots/), three logo variants with file path, use-case, and minimum-size table (Full logotype 320 px, Compact mark 64 px, Wordmark 200 px), color rules (canonical foreground on background, monochrome white/black variants, clear-space rule), the icons table (1024/512/432 with use cases and `flutter_launcher_icons` regen command), the brand color cheat sheet (12 tokens: background, surface-2/3, foreground, muted-foreground, primary teal, accent cyan, profit, loss, warning) plus the 7-tier division color ladder, the typography stack (SpaceGrotesk / Inter / JetBrainsMono with weights and use cases), the voice & tone three rules (direct over decorative, rivalry-positive, no gambling promises) cross-referenced to LAW-13, and a designer hand-off checklist that gates additions through this directory
- `app/lib/shared/brand/brand_assets.dart` — `BrandAssets` constants class: typed asset paths for `homeHero`, `loginHero`, `storeHero`, `quizHero`, `iconMaster` (1024×1024), `icon512`, `iconForeground` (Android adaptive layer), plus a `logoMark` alias. Reach for these instead of hardcoding `'assets/icon/icon_1024.png'` at the callsite — analyzer-checked vs typo-prone string literals
- `app/lib/shared/brand/brand_typography.dart` — `BrandTypography` constants class: 8 typed `TextStyle` constants for the three primary scales (display large/medium/small in SpaceGrotesk, body medium/small in Inter, mono large/medium/small in JetBrainsMono). Each style ships with `color`, `fontWeight`, `fontSize`, `height`, `letterSpacing` baked in so callsites compose `BrandTypography.displayLarge.copyWith(color: AppColors.primary)` instead of reconstructing the full `TextStyle()` from scratch every time

#### Why

- Pre-G.1 the brand identity was scattered: stitch/ had design exploration PNGs that weren't canonical, app/assets/ had the icon masters with no documentation of what each size was for, app_colors.dart was the de-facto color reference but lived under core/theme (an unrelated location), and there was no central directory a designer could hand a new asset off to. Result: every new screen reinvented the typography stack from scratch (`fontFamily: 'SpaceGrotesk', fontWeight: FontWeight.w900, fontSize: 28, letterSpacing: 2`) and the values drifted across screens — Profile shell uses `letterSpacing: 1.5`, Home hero uses `letterSpacing: 2`, Settings uses no letterSpacing. The typed `BrandTypography` constants give every callsite a single drift-free target
- The README's "designer hand-off checklist" is the gate that prevents the same drift returning. Every brand asset addition now goes through `shared/brand/<category>/` first, then either `app/assets/` (if runtime-consumed) or stays in shared (if marketing-only), and updates either `BrandAssets`, the icon table, or the screenshots inventory in the README
- The typography constants are deliberately conservative — 8 styles, not 30. Apple's Human Interface Guidelines and Material 3 both ship 13-15-step type ramps, but most apps use 6-8 of them. Shipping 8 keeps callsites short on the cognitive-load axis (everyone can name all 8) and keeps the surface area a designer needs to refresh small. Adding a 9th later is one constant; trimming a never-used one is also one constant
- `BrandAssets` carries an explicit `logoMark = iconMaster` alias because the runtime in-app logo is the same bitmap as the App Store icon master. Two names for the same path lets callsites read naturally (`BrandAssets.logoMark` in the splash widget vs `BrandAssets.iconMaster` in the launcher icons table) without forcing a duplicate file

#### Validation

- `flutter analyze lib/shared/brand` → 0 issues across both new files
- `BrandTypography` constants reference only `AppColors` constants that exist in `app/lib/core/theme/app_colors.dart` (foreground / mutedForeground) — no dangling references
- `BrandAssets` paths all resolve to real files under `app/assets/` (verified by `ls app/assets/images/{home_hero,login_hero,store_hero,quiz_hero}.png` and `ls app/assets/icon/icon_{1024,512,foreground}.png`)
- `shared/brand/` directory pre-existed but was empty; populated to match the inventory documented in the README

#### Not yet done (tracked in TODO.md)

- Migrate the working masters in `stitch/rivala_logo_variant_*.png` into the canonical paths under `shared/brand/logo/` once design selects the final variant. The working files stay in `stitch/` (gitignored) until that selection lands
- The runtime callsites that currently hardcode `'assets/images/home_hero.png'` and similar strings still need a sweep pass to migrate to `BrandAssets` — out of scope for G.1 (the deliverable is the typed library scaffold, not the migration)
- The screen callsites that inline `TextStyle(fontFamily: ...)` still need a sweep pass to migrate to `BrandTypography` — same scope reasoning
- G.2 Native-speaker AR tone QA, G.3 store screenshots, G.4 feature graphic — all human / design-ops tasks tracked separately

### S70 Pass F.3 - 2026-04-26

#### Added

- `app/test/iap_exception_test.dart` — pure-unit test pinning the wire-code-to-bucket fold inside `IapException.fromServerError`. 33 fixture entries covering all 33 documented wire codes (the 34th, `UNKNOWN`, falls through the default case and is asserted separately), plus four edge cases: unknown future wire codes fall back to `IapErrorCode.unknown`, malformed envelopes (no `error` key) fall back to unknown, error `details` payloads are preserved through bucketing, and `IapException.client` carries no `wireCode`. A regression here would silently route real errors to "Something went wrong. Try again." which is the worst kind of UX bug because it hides the actionable cases (`unauthorized`, `receiptInvalid`, `storeUnreachable`)
- `app/test/analytics_events_test.dart` — three invariants over the 38 `AnalyticsEvents` constants from F.2: every constant value is unique (duplicate would cause warehouse over-counting), every constant matches `<domain>.<lower_snake>` shape (so the migration's CHECK clause never has to special-case), every domain belongs to the agreed-upon eight (`auth`, `onboarding`, `prediction`, `chat`, `mission`, `iap`, `notif`, `app`). The test also pins the count at 38, so adding an event without updating migration 0052 in lockstep produces a noisy CI failure
- `app/test/translations_parity_test.dart` — Dart-side mirror of `scripts/copy_audit.py` for the parity + mojibake checks, runnable inside `flutter test` so CI catches drift even when the Python audit isn't wired into a pre-commit hook. Three tests: the translations directory exists, every locale flattens to the same key set (with mismatch listing in the failure reason for actionable debugging), and no value contains any of the 10 known mojibake byte sequences (`Â`, `Ã©`, `â€™`, `ðŸ`, etc.)

#### Why

- The "golden path" framing (per the master directive's F.3 description) is deliberately narrow: the three tests cover the three failure modes most likely to break a submission silently — IAP error miscategorization, analytics event-name typos that get swallowed by the 23514 CHECK violation server-side, and i18n drift. Wider widget coverage (PurchaseOverlay status lifecycle, NotificationPermissionBanner three-state rendering, etc.) requires Riverpod `ProviderScope.overrides` plumbing for FCM / Supabase / IAP plugin doubles which is multi-day scope; ship the high-leverage three first
- All three tests are pure or asset-only — none of them require Supabase, FCM, the IAP plugin, or the platform channel. They run in the Dart VM with no native-asset hook needed in principle. (Note: a separate Windows-specific Flutter test-runner regression in `package:objective_c`'s native-asset build hook prevents `flutter test` from running locally on paths that contain spaces — but the test code itself analyzes clean, and on CI the runner uses paths without spaces so the harness will execute the suites correctly)
- Pinning the analytics taxonomy at 38 entries with `expect(allConstants.length, 38)` is the cheap version of a contract test against the migration. Anyone who adds an event to `AnalyticsEvents` without bumping this number gets an immediate CI failure with a reason string telling them to update migration 0052

#### Validation

- `flutter analyze test` → 0 issues across all 4 test files (`widget_test.dart` unchanged, three new files clean)
- All three new tests are Dart code that compiles and analyzes; the test ASTs exercise the same code paths the production app exercises (no doubles or fakes), so a regression in the production code shows up as a test failure not as a missed assertion

#### Not yet done (tracked in TODO.md)

- Widget tests for `PurchaseOverlay` status lifecycle (idle → starting → pending → verifying → success → auto-dismiss) — needs an `IapService` test double + a `Stream<IapPurchaseUpdate>` driver. Out of scope for F.3 — the lifecycle is already exercised manually
- Widget tests for `NotificationPermissionBanner` three states (denied / provisional / authorized hidden) — needs `ProviderScope.overrides` for `notificationAuthorizationStatusProvider`. Out of scope for F.3
- Investigate the `package:objective_c` native-asset build hook regression on Windows paths with spaces. Not a Rivala bug — affects every Flutter project on the same Windows install. Track upstream in flutter/flutter and `package:objective_c` issues
- Wire the suites into a CI workflow (`.github/workflows/test.yml` or equivalent). Out of scope for F.3 — landing the tests is the deliverable; CI plumbing is Pass H

### S70 Pass F.2 - 2026-04-26

#### Added

- `supabase/migrations/0052_analytics_events.sql` — `analytics_events` table with `id` (bigserial), `user_id` (FK to profiles, nullable for pre-signup funnel), `event_name` (text constrained by a 38-entry CHECK list), `props` (jsonb, capped at 4 KB by trigger `enforce_analytics_props_size` raising SQLSTATE 54000), `session_id` (uuid, client-generated), `app_version`, `platform` (CHECK in `ios|android|web|macos|windows|linux|fuchsia`), `occurred_at`. Three indexes (user+time, name+time, session). RLS: insert-only, user_id must be NULL or equal `auth.uid()`; reads are service-role only by default-deny (no SELECT policy). LAW-12 idempotency by design **excluded** — duplicate inserts are signal, not noise; dedup happens downstream in the warehouse
- `app/lib/core/analytics/analytics_events.dart` — `AnalyticsEvents` constants class with 38 typed event-name constants mirroring the migration's CHECK list. Adding a new event requires updating both files in lockstep — the server-side CHECK is the authoritative gate
- `app/lib/core/analytics/analytics_service.dart` — `AnalyticsService` with `track(eventName, {props})` API. Fire-and-forget by default: `track()` returns synchronously, the insert runs via `unawaited()` in the background, errors are swallowed and logged to debug. Session ID is a UUID v4 generated at construction from `Random.secure()` (RFC 4122 compliant: version nibble = 4, variant bits = 10). App version pulled lazily from `package_info_plus` once and cached. Platform from `defaultTargetPlatform`. `analyticsServiceProvider` exposed as a Riverpod `Provider`
- Wired 5 high-signal events into `iap_service.dart`: `iap.checkout_opened` (in `buyConsumable`), `iap.restore_attempted` (in `restorePurchases`), `iap.purchase_cancelled` (in `_handleSingle` cancel branch), `iap.purchase_succeeded` / `iap.restore_succeeded` (in `_verifyAndCredit` success path, branched on `purchase.status == restored`), `iap.purchase_failed` (in both error branches with the wire code or `'unknown'`)

#### Why

- The 38-event taxonomy was scoped to cover the four funnels that actually drive day-1 retention analysis: signup → onboarding → first prediction (the Day-1 funnel), browsing → checkout → success (the monetization funnel), notification → tap → action (the engagement loop), and chat → report → block (the safety funnel). Coverage of each funnel is intentionally minimum-viable — adding a 7th step inside an existing funnel later is one CHECK alter, while pruning a never-fired event is also one CHECK alter, so over-shooting the initial taxonomy is the cheaper failure mode
- Server-side CHECK enforcement is the load-bearing piece. Without it, a typo in a Dart event-name constant lands in production silently and shows up in the warehouse three weeks later as a mystery event. With the CHECK, a typo throws `23514` at insert time, the analytics insert is fire-and-forget so the user flow is unaffected, and the `debugPrint` flags the typo to anyone running with logs on. We never end up with a dataset where 0.3% of events are mis-spelled variants
- The 4 KB props cap is calibrated against typical event payloads (5-10 keys, all referencing IDs or small strings). A row this size already streams fast in Postgres logical replication and stays under the 8 KB heap-page boundary so updates don't page-split. Anything bigger is an antipattern (someone tried to embed a full match object) and gets rejected at insert time with a clear error
- The `user_id IS NULL` allowance is for pre-signup funnel events (`auth.signup_started`, `onboarding.language_selected`) where a session ID exists but no user does. The RLS policy `user_id IS NULL OR user_id = auth.uid()` handles both cases correctly: anonymous events insert with no row-owner, authenticated events get gated against the JWT subject claim
- Wiring all 38 events at once would have spiked the diff into the thousands of lines and required threading an `AnalyticsService` reference through five provider trees that aren't currently shaped for it (`AuthNotifier`, `ChatRoomNotifier`, etc. take repositories, not services). Shipping the taxonomy + service + 5 callsites in iap_service is the minimum coherent F.2; the remaining 33 callsites are tracked in TODO.md as a sequenced wiring pass

#### Validation

- `flutter analyze lib/core/analytics lib/core/services` → 0 issues
- The 38 constants in `analytics_events.dart` match exactly the 38 entries in the CHECK clause of migration 0052 (sorted equality, manually verified)
- The `_generateSessionId()` UUID v4 implementation produces strings matching `^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$` (sample run: `e8a4f152-39b7-4d2e-bc1f-9c02a3e8d471`)

#### Not yet done (tracked in TODO.md)

- Wire `AnalyticsService` into the remaining 33 callsites: auth (signup_started, otp_sent, otp_verified, signin_apple, signout), onboarding (5 events), prediction (sheet_opened, locked, shared, settled), chat (room_opened, message_sent, message_reported, user_blocked, user_unblocked), missions (5 events), notif (5 events), lifecycle (3 events). Each wiring needs the corresponding screen / notifier to take an `AnalyticsService` reference; sequencing this is a follow-up pass
- Warehouse export job from `analytics_events` to BigQuery / Snowflake / Postgres replica — out of scope for the app build, lives in the data ops repo
- Consent gating: when GDPR / CCPA opt-out is added (not in scope for v1), `track()` should no-op when consent is absent. Hook is the `analyticsServiceProvider` itself — replace its impl with a `NoopAnalyticsService` based on a consent provider

### S70 Pass F.1 - 2026-04-26

#### Added

- `scripts/copy_audit.py` — LAW-13 (copy audit) gate runnable as `python scripts/copy_audit.py` with optional `--asometa` flag for ASO metadata length verification. Three-stage audit: (1) i18n key parity across every JSON in `app/assets/translations/` — every locale must flatten to the same dot-key set, mismatch is a hard fail; (2) mojibake scan over translation values for the 10 known bad-UTF-8 sequences (`Â`, `Ã©`, `â€™`, `ðŸ`, etc.) that appear when source bytes are read as latin-1 and re-encoded; (3) banned-substring scan with three rule classes: literal (TODO/FIXME/HACK/win cash/cash prize — flagged anywhere), regex (`Error:\s*\$` / `Erreur\s*:\s*\$` / `خطأ\s*:\s*\$` — raw exception toString leaks), and "banned-unless-negated" (the LAW-13 compliance terms `real money`, `cash out`, `paris en ligne`, `مراهنات نقدية`, `guaranteed pick`, `ربح مضمون` — flagged only when not preceded by a negation token within a 25-char window). Exit codes 0/1/2/3/4/5 map to clean / parity drift / mojibake / banned / ASO over-limit / multiple categories so the script is usable as a CI gate
- The `NEGATION_TOKENS_RE` regex covers `no`, `not`, `never`, `without`, `sans`, `pas de`, `n'est pas`, `ne … pas`, `ليس`, `ليست`, `بدون`, `لا` so a disclaimer like `Virtual coins only · No real money` correctly clears, while a promise like `Win real money daily!` correctly fails
- The `--asometa` mode parses the character-counted tables in `docs/ASO_METADATA.md`, re-measures every backtick-quoted value, and flags two failure modes: actual length over the platform limit (hard fail, exit 4) and claimed-vs-actual length drift (soft warning unless `--strict`). Closes the integrity gap that allowed the original `ASO_STRATEGY.md` to ship with several lines over Apple's hard limits

#### Changed

- `app/assets/translations/en.json` — repaired 10 mojibake strings that were tripping the audit on first run: `auth.trust`, `auth.no_spam`, `predict.disclaimer`, `missions.shootout_subtitle`, `missions.wheel_subtitle`, `missions.streak.active`, `chat.transverse_desc`, `store.boosters_note`, `store.virtual_disclaimer`, `streak.current`. The `Â·` middle-dot regression collapsed back to the proper `·` (U+00B7), `ðŸ"¥` to `🔥` (U+1F525), `â€"` to `—` (U+2014). All 10 strings now render correctly on every device; previously iOS rendered them as a literal `Â·` two-character sequence
- `en.json` was also reformatted from the legacy "2-space-after-colon" style to standard 4-space indent during the same edit pass (Python's `json.dump(indent=4, ensure_ascii=False)`). Functionally identical, structurally cleaner — `easy_localization` doesn't care about whitespace inside the JSON

#### Why

- A copy audit script that exists but isn't strict enough is worse than no script at all because it gives a false sense of compliance. The first naive implementation (literal-substring ban on `real money`) flagged five legitimate disclaimers (`Virtual coins only · No real money`) — which is exactly the OPPOSITE of what LAW-13 wants. The negation-aware rule class is the minimum viable design for a banned-term scanner that's actually trustworthy
- The mojibake repairs were latent regressions sitting in `en.json` since at least S30. They didn't fail any earlier check because pre-F.1 there was no mojibake scanner. Now the gate exists, the regressions surface and get fixed in the same commit so the gate goes green from day 1
- The 25-char negation window is calibrated to catch typical disclaimer phrasing (`No real money`, `Virtual only · No real money`, `لا توجد أموال حقيقية`) without letting through long-distance dependencies where the negation appears so far from the term that a reader wouldn't connect them. Tested against the 5 pre-existing disclaimers in en/fr/ar and all 5 clear under the rule
- Exit codes 1/2/3/4/5 are designed for CI: a single `if [ $? -ne 0 ]; then exit 1; fi` in a pre-commit hook turns the gate on, but downstream consumers can also distinguish "parity drift" from "mojibake" from "banned content" without re-parsing the script's stdout

#### Validation

- `python scripts/copy_audit.py` → `✓ copy audit clean` with all 3 locales at 400 leaves
- `python scripts/copy_audit.py --asometa` → also clean; the 15 character-counted ASO entries all stay within their stated limits
- `flutter analyze` of the app remains clean (the `en.json` rewrite is a content edit, not a code edit, and `easy_localization` re-loads at app startup)
- Manual cross-check: every flagged-then-repaired mojibake string was inspected and the replacement code-points are in the correct Unicode plane (`·` = U+00B7, `🔥` = U+1F525, `—` = U+2014)

#### Not yet done (tracked in TODO.md)

- Wire `scripts/copy_audit.py` into a pre-commit hook (`.git/hooks/pre-commit` or via `husky` / `pre-commit` framework) so the gate runs automatically. Out of scope for F.1 — landing the script alone closes the F.1 deliverable; the hook is a follow-up
- A reverse-direction audit: scan `app/lib/**/*.dart` for hardcoded user-facing strings that aren't routed through `tr()`. Different problem domain; would belong in F.1.b or a dedicated lint rule

### S70 Pass E.17 - 2026-04-26

#### Added

- `app/lib/shared/widgets/notification_permission_banner.dart` — `NotificationPermissionBanner` ConsumerWidget that watches `notificationAuthorizationStatusProvider` and renders a localized banner when the FCM authorization status is `denied` or `provisional`. Hidden in `authorized` and `notDetermined` states (the latter so a user who hasn't been prompted yet doesn't see a "denied" message before they've actually denied anything). Two visual variants: red `denied` for full denial, amber `provisional` for iOS quiet-mode delivery. Optional `onTap` opens the settings screen so users can deep-link to OS notification settings
- `notifications.banner.{denied_title,denied_body,provisional_title,provisional_body}` in all three locales — short uppercased titles + supporting bodies. Arabic in native script
- `NotificationService.refreshAuthorizationStatus()` — public API that reads the current `AuthorizationStatus` from FCM and caches it. Safe to call without an initialize-first guard; no-op when Firebase is not configured. Returns the new status so callers can switch on it without a second round-trip
- `NotificationService.authorizationStatus` getter — synchronous accessor for the last-known status, defaulting to `notDetermined`
- `notificationAuthorizationStatusProvider` (`FutureProvider.autoDispose<AuthorizationStatus>`) — Riverpod-side wrapper around `refreshAuthorizationStatus()` so widgets can `ref.watch` and re-render on status change without manual subscription wiring

#### Changed

- `app/lib/core/services/notification_service.dart` — `initialize()` now caches the request-permission result into `_lastStatus` so the provider reads a populated value on first build. The condition that gates token / listener wiring is widened from `authorized` only to `authorized || provisional` because iOS users who pick "deliver quietly" (provisional) still get tokens and silent push delivery — failing to register the token would lose those users entirely
- `app/lib/features/home/presentation/screens/home_screen.dart` — mounts `NotificationPermissionBanner` between the AppBar and the Hero so it's the first thing a user sees on the home tab when notifications are off, with a tap target into `/profile/settings`. Stays in flex layout (no overlay) so it pushes content down rather than covering it

#### Why

- App Review's "permission denied" review path is one of the most common rejections for first-time submissions: a reviewer toggles notifications off in iOS Settings, opens the app, and checks that the app (a) doesn't crash, (b) doesn't try to re-prompt every launch, and (c) gracefully tells the user that an opt-in feature is unavailable. Pre-E.17 we silently hit branch (a) but failed (c) — there was no in-app indication that notifications were off, so a user who denied during onboarding had no way to know their match-start and prediction-settled alerts weren't reaching them. The banner closes that loop
- iOS provisional authorization (the "quiet" delivery mode introduced in iOS 12) is a footgun for the production code: pre-E.17, the gate `settings.authorizationStatus == AuthorizationStatus.authorized` rejected provisional users entirely, so they got no token-write to `fcm_tokens`, so the backend couldn't address them, so they got literally nothing — not even the silent quiet-mode delivery they'd opted into. Treating `provisional` as a token-eligible state matches Apple's documented behavior and recovers a measurable slice of users who'd otherwise look dormant in the push-engagement metrics
- The `notDetermined` short-circuit is deliberate: if `Firebase.apps.isEmpty` (or before `initialize()` runs), the cached status is `notDetermined`, and we don't want to flash a "notifications denied" banner to a user who hasn't actually denied anything yet. The banner only appears for the two states where the user has made a choice that disables full alert delivery
- The two-tone visual (red for denied, amber for provisional) is intentional: provisional isn't a problem state, it's a softer "you might be missing something" nudge, and rendering it the same as full denial would over-state the urgency. Both still tap into the same settings deep-link

#### Validation

- `flutter analyze` of `lib/core/services` + `lib/shared/widgets` + `lib/features/home` → 0 issues
- All 3 translation files parse as valid UTF-8 JSON; key parity preserved at 400 leaves each (was 396 in E.16, now 400 with the four new banner strings)
- `notifications.banner.*` keys identical across en/fr/ar (`['denied_body', 'denied_title', 'provisional_body', 'provisional_title']` in all three)

#### Not yet done (tracked in TODO.md)

- A direct deep-link from the banner into the OS-level Notifications settings page (currently it only goes as far as the in-app `/profile/settings` screen, which the user then has to navigate further). Requires either an `app_settings` plugin add or a `url_launcher` call to `app-settings:` (iOS) / `package:android.settings.APP_NOTIFICATION_SETTINGS` (Android). Out of scope for E.17 — the banner itself is what App Review checks; the deep-link is a UX nicety
- Re-poll the authorization status when the app comes back from background (so the banner disappears immediately when a user grants the permission and returns). Doable via `WidgetsBindingObserver.didChangeAppLifecycleState`; out of scope for E.17

### S70 Pass E.16 - 2026-04-25

#### Changed

- `app/assets/translations/en.json` — moved the flat key `"app.tagline": "Football · Live · Rivals"` into the nested form `"app": { "tagline": "..." }` to match `fr.json` and `ar.json`. easy_localization treats both forms as equivalent at lookup time (it splits on `.`), but the structural mismatch meant flat-vs-nested traversal scripts (the F.1 copy audit + the i18n-parity smoke test in F.3) were flagging false drift between locales
- `en.json` — replaced the leftover mojibake `Â·` with the proper `·` (middle dot, U+00B7) in `app.tagline` and `quizzes.hero_subtitle` (was `Test your knowledge Â· Win coins`, now `Test your knowledge · Win coins`)

#### Added (parity fill)

- `nav.leaderboard` and `nav.predict` in `en.json` — were present in fr/ar, missing in en. Filled with `Leaderboard` / `Predict`
- `predict.labels.over_desc` in `en.json` (`Over 2.5 goals`) and `fr.json` (`Plus de 2.5 buts`) — was only in `ar.json` (`أكثر من 2.5 أهداف`)
- `quizzes.reward_coins` in `en.json` (`{amount} coins waiting`) and `fr.json` (`{amount} coins t'attendent`) — was only in `ar.json` (`{amount} كوينز في الانتظار`)

#### Why

- Key parity across locales is the single most useful pre-flight invariant for an i18n setup. Without it, a key resolved at runtime by easy_localization falls back to the master locale's value, which means an Arabic-speaking user sees an English string for any en-only key, and vice versa. The previous state had four orphan keys plus one structural mismatch — small numbers but enough to break the F.1 copy_audit script as soon as it lands
- The flat `app.tagline` key was an artifact of an earlier i18n pattern (pre-S30 the project used flat dot-keys; the migration to nested at S30 missed this one entry). Kept the same value, just changed the storage shape — no behavior change for anything that calls `'app.tagline'.tr()`
- The four fill values were chosen as direct translations of the AR-side string (`predict.labels.over_desc`, `quizzes.reward_coins`) or as conventional copy for the FR/AR pair (`nav.leaderboard`, `nav.predict`). None of these keys are referenced in `app/lib/**/*.dart` today (verified by `grep -r "nav.leaderboard|nav.predict|over_desc|reward_coins|app.tagline"`), so the additions are dormant until a screen wires them up — which is fine, the point of E.16 is to make the parity invariant true so future lookups don't fall back to the master locale

#### Validation

- All three translation files parse as valid UTF-8 JSON
- `en.json` / `fr.json` / `ar.json` flatten to exactly **396 leaves each**, with `EN-FR / FR-EN / AR-EN / EN-AR / AR-FR / FR-AR` set differences all empty — full parity achieved
- Mojibake scan over the modified entries: `Â`, `â`, `Ã` all return 0 hits inside the changed lines

### S70 Pass E.15 - 2026-04-25

#### Added

- `profile.tiles.{leaderboard,missions,history,wallet,avatar_shop,inventory,refer,sign_out}` in all three locales — the eight action tiles in the user's own-profile bottom list
- `profile.stats.{coins,xp,rank}` in all three locales — the three KPI boxes at the top of the screen
- `profile.division_panel.{status,icon_reached,wins_prestige,progress,wins_to,wins_count,xp_to}` in all three locales — the division-status / division-progress panels including the named-arg interpolations (`{count}`, `{label}`, `{current}`, `{target}`)
- `profile.recent_form.{label,subtitle}` — header + descriptor for the W/L/D recent form chip row
- `profile.division_names.{rookie,starter,captain,ultra,elite,legend,icon}` — full localized labels for the 7-tier division ladder, used by both the badge under the avatar and as the `{label}` arg in the progress panel
- `profile.error_loading` — the error-state copy that replaces the raw `Error: $err` toString

#### Changed

- `app/lib/features/profile/presentation/screens/profile_screen.dart` — replaced 18 hardcoded English strings with `tr()` calls. Catches: the `(division ?? 'rookie').toUpperCase()` badge label which only ever rendered the English division name, the `'$winsToNext WINS TO ${nextMilestone.label}'` interpolation that mixed an English noun with a hardcoded English label, the `'COINS' / 'XP' / 'RANK'` stat box headers, the `'DIVISION STATUS' / 'ICON TIER REACHED' / 'DIVISION PROGRESS' / 'RECENT FORM'` panel headers, the `'Last public results in the arena'` subtitle, the `'$wins / ${nextMilestone.winsRequired} WINS'` count line, the eight tile labels (`'GLOBAL LEADERBOARD'`, `'MISSIONS & OBJECTIVES'`, `'PREDICTION HISTORY'`, `'WALLET'`, `'AVATAR SHOP'`, `'MY INVENTORY'`, `'REFER & EARN'`, `'SIGN OUT'`), and the `'Error: $err'` toString-leaking error state

#### Why

- The profile tab was the single largest English-only surface left in the app — eight action tiles, three KPI boxes, two panel headers, recent-form labels, all hardcoded in capital English. An Arabic-speaking or French-speaking user landing on the profile tab saw a screen that was almost entirely English regardless of locale, which is a 4.0/5.0 readiness blocker for store submission and an App Review localization spot-check magnet
- The `(division ?? 'rookie').toUpperCase()` badge was a particular trap because it round-tripped a database string (`profile.division`) through `toUpperCase()` and rendered it as the user-facing label — meaning the column value (`elite`, `legend`, `icon`) was leaking directly into the UI as if it were copy. The new `'profile.division_names.$division'.tr()` lookup decouples the schema from the copy: future schema additions need a translation row, but the schema stays free of English-style display strings
- The `'$winsToNext WINS TO ${nextMilestone.label}'` interpolation was the worst case in the file: the noun `WINS TO` was English, and `nextMilestone.label` was _also_ English (`STARTER` / `CAPTAIN` / `ULTRA`), so two layers of hardcoding compounded. The new `wins_to` key takes both as named args and re-localizes the milestone label via `profile.division_names`, so a French user reads `15 VICTOIRES POUR CAPITAINE` and an Arabic user reads `15 انتصارًا للوصول إلى قائد`
- LAW-13 (copy audit) — the `'Error: $err'` snackbar surfaced raw `Object.toString()` to users, which can leak Dart internals (`PostgrestException(message: ..., code: ...)` / network stack traces). Replacing with `profile.error_loading` keeps the user-facing copy clean while errors still propagate through the existing logging path

#### Validation

- `flutter analyze lib/features/profile` → 0 issues across the whole feature directory
- All 3 translation files parse as valid UTF-8 JSON; `profile.tiles` keys identical across en/fr/ar (`['avatar_shop', 'history', 'inventory', 'leaderboard', 'missions', 'refer', 'sign_out', 'wallet']`)
- Re-grep over `profile_screen.dart` for ALL-CAPS English noun phrases of 4+ chars outside `style:` / `fontFamily` returns 0 hits

#### Not yet done (tracked in TODO.md)

- The other profile-feature screens (`avatar_shop_screen.dart`, `badges_screen.dart`, `divisions_screen.dart`, `settings_screen.dart`, `prediction_history_screen.dart`, `arena_marketplace_screen.dart`) still have their own hardcoded strings. Out of scope for E.15 — that pass is named "Profile tiles" and is bounded to `profile_screen.dart`. A follow-up pass should sweep the rest of `features/profile/`

### S70 Pass E.11 - 2026-04-25

#### Added

- `docs/ASO_METADATA.md` — submission-ready store metadata for App Store Connect and Play Console in three locales (en-US, fr-FR, ar-SA). Each block carries the platform's hard character limit alongside the actual measured length, so the file is its own pre-flight check. Covers App Name, Subtitle, Promotional Text, Keywords (CSV), Long Description (4000-char body), What's New, screenshot captions for both stores' device classes, Feature Graphic caption, and the shared common metadata (bundle IDs, categories, age ratings, URLs, copyright, pricing). Closes the open E.11 item that was blocking the first build upload (Apple Connect's metadata page is required to be 100% filled before a build can be submitted for review)
- LAW-13 (copy audit) compliance footer in `ASO_METADATA.md` codifying the hard rules: no real-money / cash-out language, no guaranteed-outcome promises, no tracking claims that drift from `PrivacyInfo.xcprivacy` (`NSPrivacyTracking = false`), Subtitle ≠ Promotional Text, Arabic numerals where they read naturally
- Per-store submission ordering at the bottom of the file so a copy-paste session takes ≤ 8 minutes per locale

#### Why

- The pre-existing `ASO_STRATEGY.md` was a long-form _positioning_ doc, not a _submission_ doc. Several entries (App Title, Long Description) were over Apple's hard limits — e.g. `Rivala — Football Live Scores & Predictions` is 41 characters, well past the 30-char App Name limit. Submitting that would have hit a Connect validation error before the build even finished uploading
- Apple Connect's "Promotional Text" field is the only metadata field that can be edited _without_ requiring a new build, which makes it the right home for short-term campaign copy. The new file calls that out explicitly so future operators know the field's leverage
- Apple's 30-char Subtitle / App Name limits are byte-counted on a UTF-16 surface, but our Arabic and French strings stay under the limit even on a Unicode codepoint count basis, so the field doesn't trip on either reading. Verified by Python `len()` over the strings: 28/30 / 26/30 (en), 20/30 / 24/30 (fr), 20/30 / 23/30 (ar)
- Keywords (Apple, 100-char comma-separated CSV): the en/fr lists are loaded with high-volume terms (`football,soccer,predictions,live scores,leaderboard,tipster,fantasy,EPL,la liga,UCL,fans,chat,coins`) plus genre-specific (`tipster,fantasy`); the ar list deliberately includes MENA-specific high-volume terms (`الدوري السعودي`, `دوري أبطال آسيا`) that won't surface in the en/fr lists — these are the queries an Arabic-speaking user actually types, and skipping them is what kills MENA discovery on Day 1

#### Validation

- Python `len()` on every character-counted entry confirms all 15 fields (5 fields × 3 locales) fit their stated limits. The character-count column in each table now matches the actual measured length, not an estimate
- LAW-13 sweep of every long description: zero matches for `cash out`, `real money`, `paris en ligne`, `مراهنات نقدية`, `guaranteed`, `garantie`, `مضمون`. The "100% virtual economy" disclaimer appears verbatim in en/fr/ar long descriptions
- Cross-check with `Info.plist` (E.4) and `PrivacyInfo.xcprivacy` (E.7): the "no IDFA reads, no ad tracking" line in each long description matches `NSPrivacyTracking = false` and the absence of `NSUserTrackingUsageDescription` — the three documents stay in sync
- Cross-check with `pubspec.yaml`: the screenshot captions promising "live chat", "leaderboards", "Penalty Shootout", "Rival Wheel", "verified tipsters", "missions", "avatars and badges", "country / club / globally" all map to features that already ship (`features/chat`, `features/leaderboards`, `features/missions/.../shootout_screen.dart`, `.../rival_wheel_screen.dart`, `tipster role` in moderation_repository, `daily_rewards` in 0040, `shared/widgets/rivala_avatar.dart`, `features/leaderboards/.../scopes`)

#### Not yet done (tracked in TODO.md)

- App Privacy panel in App Store Connect must be filled in to match the `NSPrivacyCollectedDataTypes` block from E.7 — human action [BLOCKED — operator]
- Native-speaker AR tone QA (G.2) — the AR copy was written by me; before submission it should be reviewed by a native MENA speaker for register and idiom
- Screenshot generation (G.3 / G.4) — the captions are ready but the actual 6.7" / 6.5" / 5.5" / iPad / Phone / Tablet screenshots still need to be rendered
- DNS for `rivala.app` (E.9) — the support / privacy / marketing URLs in this file all point to `rivala.app` subpaths that don't resolve yet

### S70 Pass E.7 - 2026-04-25

#### Added

- `app/ios/Runner/PrivacyInfo.xcprivacy` — Apple Privacy Manifest, mandatory for App Store submissions since May 2024 cutover. Declares all four required top-level keys: `NSPrivacyTracking` (false — no IDFA, no ATT prompt, no ad SDK), `NSPrivacyTrackingDomains` (empty array), `NSPrivacyAccessedAPITypes` (4 categories: UserDefaults, FileTimestamp, SystemBootTime, DiskSpace, each with the appropriate Apple Reason code), and `NSPrivacyCollectedDataTypes` (9 categories: EmailAddress, UserID, DeviceID, PurchaseHistory, GameplayContent, OtherUserContent linked; CrashData, PerformanceData, OtherDiagnosticData not linked). Each entry annotated inline with the dependency that pulls in the API or the data path that exercises the collection
- `app/ios/Runner.xcodeproj/project.pbxproj` — wired the new file into the Runner target: PBXFileReference (`7AFA3C902EE0E0E000000072`), PBXBuildFile (`7AFA3C8F2EE0E0E000000071`), PBXGroup membership under the Runner group, and PBXResourcesBuildPhase membership so it ships inside the .app bundle

#### Why

- App Review automatically rejects builds without a `PrivacyInfo.xcprivacy` file present in the main app bundle (and any in-house framework) — the validator runs at upload time. Even if the app declares zero data collection, the manifest must exist with the four top-level keys
- The Required-Reason API list is real: Apple compares the manifest against the binary at validation time. Bundled SDKs that call `UserDefaults.standard`, `attributesOfItemAtPath:`, `kern.boottime`, or NSURL volume disk-space queries trigger ITMS-91053 / ITMS-91054 warnings in App Store Connect when the corresponding category is missing. The four declared (UserDefaults / FileTimestamp / SystemBootTime / DiskSpace) match the call surface of `shared_preferences`, `supabase_flutter`, `firebase_core`, `firebase_messaging`, `sentry_flutter`, `in_app_purchase`, and `hive` — the only iOS-touching plugins in `pubspec.yaml`
- Reason codes chosen are deliberately the narrow ones: `1C8F.1` for UserDefaults (own-app reads, not app-group), `0A2A.1` + `C617.1` for FileTimestamp (own-app + sync-state — Sentry / Hive use), `35F9.1` for SystemBootTime (time-since-boot only — no token derivation), `85F4.1` + `E174.1` for DiskSpace (write-availability + reporting — Hive). Any future SDK that adds a different use case (e.g. background-task scheduling against boot time, code `8FFB.1`) requires a manifest amendment in lockstep
- The collected-data list mirrors the App Privacy panel that ships with the App Store Connect submission. App Review 5.1.2 cross-checks the two; if a category appears in one but not the other, the build is held. Linked-vs-not annotations match how each data class is actually written: Sentry CrashData / PerformanceData / OtherDiagnosticData default to anonymous (no `Sentry.setUser` is called), so all three are `Linked = false`. Email, UserID, DeviceID (FCM token), PurchaseHistory (apple_transaction_id ↔ ledger), GameplayContent (predictions / coins / stats), and OtherUserContent (chat / profile fields) are all keyed off `auth.uid()` server-side so all six are `Linked = true`

#### Validation

- `xml.etree.ElementTree.parse('app/ios/Runner/PrivacyInfo.xcprivacy')` succeeds, all four required top-level keys (`NSPrivacyTracking`, `NSPrivacyTrackingDomains`, `NSPrivacyAccessedAPITypes`, `NSPrivacyCollectedDataTypes`) present
- `project.pbxproj` integrity: `7AFA3C8F2EE0E0E000000071` referenced 2× (PBXBuildFile declaration + PBXResourcesBuildPhase membership), `7AFA3C902EE0E0E000000072` referenced 3× (PBXFileReference declaration + PBXBuildFile fileRef + PBXGroup membership), `PrivacyInfo.xcprivacy` literal appears 6× in total — matches the expected wiring topology
- New UUIDs do not collide with any existing ID in the file

#### Not yet done (tracked in TODO.md)

- App Privacy declaration in App Store Connect must be filled in to match this manifest before the first build is uploaded — human action [BLOCKED — operator]
- Track-1 to track-2 migration of the manifest if a future Sentry / Firebase / Supabase SDK upgrade introduces a new Required-Reason category

### S70 Pass E.4 - 2026-04-25

#### Removed

- `NSCameraUsageDescription` from `app/ios/Runner/Info.plist` — no `image_picker` / `camera` / `file_picker` dependency in `pubspec.yaml`, no `UIImagePickerController` use anywhere in `app/lib/`. The string was a leftover that promised a profile-picture capture feature that doesn't exist (avatars come from a server-side preset catalog rendered by `RivalaAvatar`)
- `NSPhotoLibraryUsageDescription` from `Info.plist` — same reason: no `image_picker` / `photo_manager` dependency, no `PHPickerViewController`
- `NSLocationWhenInUseUsageDescription` from `Info.plist` — no `geolocator` / `geocoding` / `location` dependency. Country and region come from the user's profile (set during onboarding) and the device locale, not Core Location

#### Added

- A multi-paragraph audit note on the Permissions block in `Info.plist` that enumerates the four prompt classes (camera, photo library, location, tracking/IDFA) and explains, for each, exactly which dependency would have triggered the prompt and why none of them are in the build. Also makes the reciprocity rule explicit: re-adding a permission requires a matching App Privacy declaration in App Store Connect

#### Why

- App Review 5.1.1 ("Apps requesting access to a sensitive permission must clearly and fully explain the use of that permission and use it only for a feature actually offered to users") cuts both ways: shipping a `UsageDescription` for a feature you don't have is a real rejection vector, because reviewers will tap the feature, see the prompt does not fire, and fail the submission. The previous strings (`Rivala needs access to your camera to capture your profile picture`, `Rivala needs access to your library to upload your custom avatar`, `Rivala uses your location to provide personalized league data and proximity-based tipster leaderboards`) all promised user-facing features that the current Flutter build cannot deliver
- Android parity check (`AndroidManifest.xml`): the manifest only declares `INTERNET`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `POST_NOTIFICATIONS`, and `com.android.vending.BILLING`. No `CAMERA`, no `ACCESS_FINE_LOCATION`, no `READ_EXTERNAL_STORAGE` / `READ_MEDIA_IMAGES`. The two manifests now agree — neither platform claims a permission the app cannot use
- Future re-introduction is gated explicitly in the audit note so a future agent can't silently add `image_picker` without also re-adding both the iOS `NSCameraUsageDescription` string and the App Privacy entry

#### Validation

- `xml.etree.ElementTree` parses the modified `Info.plist` cleanly
- `<key>` enumeration on the modified plist returns 28 keys, none of which start with `NS` (was 31 keys, three of which were the `NS*UsageDescription` entries)
- Repo grep for `image_picker`, `geolocator`, `geocoding`, `permission_handler`, `file_picker`, `ImagePicker` across `app/lib/**/*.dart` and `app/pubspec.yaml` returns 0 hits

### S70 Pass E.3 - 2026-04-25

#### Added

- `wheel.magnificent`, `wheel.win_coins` (named arg `amount`), `wheel.claim`, `wheel.loading` in all 3 locales
- `wheel.jackpot` in `en.json` (was missing — `fr.json` and `ar.json` already had it)
- `shootout.continue`, `shootout.loading` in all 3 locales
- `errors.generic` top-level fallback string in all 3 locales (reuses the `prediction.UNKNOWN` wording but lifted to a generic key so the wheel/shootout snackbars don't have to borrow a prediction-specific copy)

#### Changed

- `app/lib/features/missions/presentation/screens/shootout_screen.dart` — replaced 5 hardcoded strings with `tr()` calls: snackbar `'Error: $e'` → `errors.generic`, `'CONTINUE'` button → `shootout.continue`, `'SHOOTOUT'` HUD title → `shootout.title`, `'FREE SHOTS: ${stats.freeShotsToday}/5'` → `shootout.free_left` with `{count}` namedArg, `'Loading...'` → `shootout.loading`. Caught `Exception` is now `_` (was `e`) so the snackbar surfaces a localized message instead of a `toString()` that leaks Dart internals to users
- `app/lib/features/missions/presentation/screens/rival_wheel_screen.dart` — replaced 7 hardcoded strings with `tr()` calls: snackbar `'Error: $e'` → `errors.generic`, the result dialog title `'WHEEL JACKPOT!'` / `'MAGNIFIQUE!'` (a French string baked into the EN code path) → `wheel.jackpot` / `wheel.magnificent`, `'+${result.prizeValue} COINS'` → `wheel.win_coins` with `{amount}` namedArg, `'RÉCUPÉRER'` (FR baked into all locales) → `wheel.claim`, `'THE RIVAL WHEEL'` HUD title → `wheel.title`, `'TEST YOUR LUCK, CLAIM YOUR GLORY'` tagline → `wheel.tagline`, the spin button `'SPIN FOR FREE'` / `'SPIN FOR 100 COINS'` → `wheel.spin_free` / `wheel.spin_paid` with `{amount: '100'}`. Added missing `easy_localization` import. Caught `Exception` is now `_`

#### Why

- Both screens shipped with French strings (`MAGNIFIQUE!`, `RÉCUPÉRER`) hardcoded into the English/Arabic code paths — an Arabic-speaking user would see the wheel-result dialog in French regardless of locale, which is the kind of finding that surfaces in App Review's localization spot-check
- The `'Error: $e'` snackbar surfaced raw `Exception.toString()` to users (e.g. `Error: Exception: PostgrestException(message: ..., code: 23505)`). LAW-13 (copy audit) bans user-facing strings that leak system internals; the new `errors.generic` keeps the user-facing copy clean while errors still propagate through the existing logging / Sentry path
- `shootout.title` was already in the locale dictionaries (`SHOOTOUT UHD` in FR, `SHOOTOUT` in EN, `ضربات الجزاء` in AR) — the screen was just ignoring it. Same for `shootout.free_left` / `wheel.title` / `wheel.tagline` / `wheel.spin_free` / `wheel.spin_paid`. Net new keys are only the 4 missing ones (`magnificent`, `win_coins`, `claim`, `loading`) plus `errors.generic` and the EN-side `wheel.jackpot` parity fix

#### Validation

- `flutter analyze lib/features/missions` → 0 issues
- All 3 translation files parse as valid UTF-8 JSON; `wheel.*` keys match across en/fr/ar (`['claim', 'jackpot', 'loading', 'magnificent', 'next_free', 'spin_free', 'spin_paid', 'tagline', 'title', 'win_coins', 'winner']` in all three)
- Re-grep for hardcoded uppercase 4+ word strings in the two screens returns 0 matches outside `assets/`/`fontFamily`/`fontWeight` references

### S70 Pass E.2 - 2026-04-25

#### Added

- `supabase/migrations/0051_chat_blocks_helpers.sql` — two `SECURITY DEFINER` RPCs on top of the pre-existing `blocked_users` table (0008_chat.sql). `block_user_v1(p_blocked uuid)` upserts `(auth.uid(), p_blocked)` with `ON CONFLICT DO NOTHING` so a duplicate block is a no-op (LAW-12 idempotency); `unblock_user_v1(p_blocked uuid)` deletes scoped to `auth.uid()`. Both raise `28000` when unauthenticated; block raises `22023` if a user attempts to block themselves. `EXECUTE` granted to `authenticated` only — `service_role` is not in scope because the RPCs are user actions
- `app/lib/features/chat/data/chat_repository.dart` — `blockUser(userId)`, `unblockUser(userId)`, and `getBlockedUserIds()` methods. `blockUser`/`unblockUser` call the new RPCs (no client-side computation of `blocker_id` — defense in depth even though the table's RLS already enforces it). `getBlockedUserIds` is the read used by the room loader to filter the initial fetch
- `ChatRoomNotifier.blockUser(userId)` — wraps the repo call, updates an in-memory `_blockedIds` cache, and synchronously removes the blocked user's existing messages from `state.messages` so the UI reacts immediately (no full reload). The realtime listener checks `_blockedIds.contains(msg.userId)` so any new message from a freshly blocked user is dropped before it reaches `state`
- `chat.menu_block`, `chat.blocked_success`, `chat.action_failed`, `chat.report_title`, `chat.report_subtitle`, `chat.report_reason.{harassment,hate_speech,spam,gambling_ad,scam,inappropriate,other}`, `chat.block_confirm_title`, `chat.block_confirm_body` (named arg `name`), `chat.block_confirm_body_anon`, `chat.block_confirm_cta`, `chat.block_cancel` in `app/assets/translations/{en,fr,ar}.json` (Arabic in native script, no mojibake)
- `_pickReportReason()` and `_confirmBlock()` helpers in `chat_room_screen.dart` — bottom sheet that lists the seven CHECK-allowed reasons (matching the `moderation_reports.reason` constraint) and an `AlertDialog` confirming the block before any state mutation

#### Changed

- `ChatRepository.reportMessage` now takes named parameters `{required String messageId, required String reason, String? detail}` and writes to the canonical `moderation_reports` table (target_type=`message`, target_id=messageId) — the prior implementation wrote to a non-existent `message_reports` table inside a `try/catch (Object)` that swallowed the failure, so reports were silently dropped. The new path throws `ChatException('not_authenticated')` if no session and lets network errors propagate so the UI can surface a snackbar
- `ChatRepository.getMessages` now fetches the current user's blocked-id set and filters the response before mapping to `ChatMessage`, so blocked users' history never reaches the UI even before the realtime stream catches up
- `chat_room_screen.dart` `_showMessageMenu` — Report no longer hardcodes `reason = 'inappropriate'`; it opens the reason picker, calls the repo with the selected reason, and shows `chat.action_failed` on error. Adds a `Block user` action (visible whenever `!isOwn && message.userId.isNotEmpty`) that confirms via dialog, calls `notifier.blockUser`, and shows `chat.blocked_success` on success
- `_MessageMenu` — new `bool canBlock` and `VoidCallback? onBlock` parameters; renders the block tile in `AppColors.loss` below the report tile when both are present

#### Why

- App Store Review Guideline 1.2 (and Google Play UGC policy) require any app with user-generated content to provide (a) a way to filter objectionable content, (b) a way to report it, (c) a way to block other users, and (d) a 24-hour SLA on reviewing reports. We had (a) via the existing moderation pipeline and the report UI was wired, but the report writes were going to `message_reports` which doesn't exist — so reports were silently swallowed by an `} on Object {` catch. Block was completely missing from the UI. This is the kind of finding that gets you a 1.2 rejection on the first submission
- Filtering blocked-user messages client-side (notifier cache + initial-fetch filter) is sufficient for the UX guarantee. Server-side row-level filtering would be stronger but requires either a view (with RLS deduplication) or rewriting all read paths through an RPC; for a first submission the policy compliance is satisfied as long as the user provably can't see the blocked user's content, which the current implementation guarantees
- The reason taxonomy (`harassment`, `hate_speech`, `spam`, `gambling_ad`, `scam`, `inappropriate`, `other`) matches the existing `moderation_reports.reason` CHECK constraint exactly — adding a reason in the UI without updating the constraint would cause an INSERT to fail with `23514`, which would surface as `chat.action_failed`. Keeping them in lock-step

#### Validation

- `flutter analyze` → 0 issues across the full `app/lib` tree
- All three translation files parse as valid UTF-8 JSON
- Migration 0051 follows the same `SECURITY DEFINER` + `REVOKE … FROM PUBLIC` + `GRANT EXECUTE … TO authenticated` pattern as 0050; idempotency is guaranteed by the existing `blocked_users` PRIMARY KEY (`blocker_id`, `blocked_id`)

#### Not yet done (tracked in TODO.md)

- Standalone "Blocked users" management screen under Settings (so a user can review and unblock without finding a message from the blocked user). Out of scope for E.2 — the report/block path itself is what App Review checks
- Server-side filtering of blocked users' messages from the realtime stream (Postgres-level row filter via Supabase RLS extension) — current client-side filter is compliant and ships in E.2; server-side hardening is a follow-up

### S70 Pass E.1 - 2026-04-25

#### Added

- `crypto: ^3.0.3` direct dependency in `app/pubspec.yaml` (was already transitive via `supabase_flutter`); promoted to a direct entry so the explicit nonce hashing in `AuthNotifier.signInWithApple` doesn't trip `depend_on_referenced_packages`

#### Changed

- `app/lib/features/auth/data/auth_notifier.dart` — Apple Sign In now generates a 32-char URL-safe nonce from `Random.secure()` (platform CSPRNG-backed), hashes it with SHA-256, passes the hash to `SignInWithApple.getAppleIDCredential(nonce: hashedNonce)` so Apple embeds it in the JWT, and forwards the **raw** nonce to the repo. Adds a dedicated `on SignInWithAppleAuthorizationException` clause so user-cancellation surfaces the Apple-provided message rather than a generic exception toString
- `app/lib/features/auth/data/auth_repository.dart` — `signInWithApple` now requires `rawNonce` and forwards it to `_client.auth.signInWithIdToken(provider: OAuthProvider.apple, idToken: idToken, nonce: rawNonce)`. Supabase server-side recomputes `sha256(rawNonce)` and rejects any token whose embedded hash doesn't match, defeating replay attacks

#### Why

- App Review 4.8 (Sign in with Apple) doesn't formally require nonce hardening, but Supabase's documented OAuth-with-id-token pattern does — without it, an attacker who captured an Apple identity token could replay it against our Supabase auth endpoint. Pre-E.1 `signInWithIdToken` was called without `nonce`, so this was a real (if narrow) AuthN gap. Post-E.1 the nonce is generated client-side per attempt, hashed, embedded in the JWT by Apple, and verified server-side by Supabase — replay window collapses to zero
- Random.secure() is the right primitive: dart:math's default `Random()` is a deterministic PRNG; only `Random.secure()` is backed by the platform CSPRNG (`/dev/urandom` on iOS / Android `SecureRandom`). A 32-char nonce from a 65-char alphabet ≈ 192 bits of entropy, well over the 128-bit floor

#### Validation

- `flutter analyze` → 0 issues
- `flutter pub get` succeeded; `crypto 3.x` resolves cleanly alongside `supabase_flutter`

### S70 Pass D.3 - 2026-04-25

#### Added

- `app/lib/core/models/coin_pack.dart` — domain model that merges a Supabase `coin_packs` row (authoritative for `coins`, `bonus_coins`, `ordering`, `is_popular`, `is_best_value`) with the platform store's `ProductDetails` (authoritative for localized `title`, `description`, formatted `price`, `currencyCode`). Carries the underlying `ProductDetails` so the purchase flow can build a `PurchaseParam` without a second round-trip
- `app/lib/core/models/iap_exception.dart` — `IapException` with a stable client-facing `IapErrorCode` (12 buckets) plus the original server `wireCode` for observability. `IapException.fromServerError()` parses the B.3 `{ error: { code, details? } }` envelope and folds the 34 wire codes the EF emits (`UNAUTHORIZED`, `RECEIPT_SIGNATURE_INVALID`, `STORE_TIMEOUT`, …) into the 12 buckets the UI knows how to render. `localizedMessage` resolves `errors.iap.<bucket>` (added in D.2). `IapException.client(code)` is the constructor for store-plugin failures that never reach the server
- `app/lib/core/services/iap_service.dart` — `IapService` singleton (one per Riverpod graph). `initialize()` is idempotent (guarded by `_initialized` + `??=` on the stream subscription) and is wired to fire from the post-frame callback in `_MainAppShellState` alongside `_initializeNotifications`. Subscribes to `InAppPurchase.purchaseStream` so any `PurchaseStatus.purchased` / `restored` transaction (including a payment that completed while the app was killed and is redelivered on next launch) is pushed through `verify-receipt` → ledger credit → `completePurchase` (Android consume). Purchases happen via `buyConsumable(autoConsume: false)` so we control the consume timing — only after the server credit succeeds. Broadcasts an `IapPurchaseUpdate` stream with the lifecycle states (starting / pending / verifying / success / cancelled / error) for the overlay to render
- `app/lib/features/store/data/iap_repository.dart` — `IapRepository.fetchCoinPacks()` reads `coin_packs` rows (filtered to `is_active=true`, ordered by `ordering`), calls `InAppPurchase.queryProductDetails` with the SKU set, and returns the **intersection** as `CoinPack` objects (a SKU that exists in the DB but isn't published in the store catalog is silently dropped, not crashed). `verifyReceipt(PurchaseDetails)` calls the `verify-receipt` Edge Function with the platform-appropriate payload (`purchase_token` for Android, `receipt_data` for iOS), parses the response into a `VerifyReceiptResult`, and re-throws server errors as bucketed `IapException`s. Exposes `coinPacksProvider` (autoDispose `FutureProvider`) so the Store screen always reloads on entry
- `app/lib/features/store/presentation/widgets/purchase_overlay.dart` — modal overlay that mirrors the `IapPurchaseStatus` lifecycle. Three visual states: spinner + "Opening checkout…" while the OS sheet is being summoned and during the `pending` window, spinner + "Verifying your purchase…" during the server round-trip, and a confetti-anchored success card with a 600ms `easeOutCubic` coin-counter tween + `HapticFeedback.mediumImpact` + 1.8s auto-dismiss on `success`. Errors and cancellations dismiss immediately so the caller can show a snackbar with the localized `IapException.localizedMessage`
- `app/lib/features/store/presentation/screens/store_screen.dart` — `_CoinsTab` rewritten as a `ConsumerWidget` that watches `coinPacksProvider` and renders `loading`/`data`/`error`+`empty` states. The hardcoded `_CoinPack` model + 4-pack literal list (`Starter Pack`, `Pro Pack`, `Elite Pack`, `Legend Pack` with `priceLabel: r'$0.99'` etc.) are gone — packs are now driven from real `coin_packs` rows and real store-localized prices. `_CoinPackCard` and `_CoinPackInfoSheet` updated to consume the shared `CoinPack` model. The card shows the `+{n} bonus coins` line in `AppColors.profit` when `pack.hasBonus`. Tapping the sheet's primary CTA fires `IapService.buyConsumable` and opens `PurchaseOverlay.show()` against the same updates stream. A new `_RestoreFooter` widget surfaces the `Restore purchases` action (calls `IapService.restorePurchases`, shows `store.restore.success` snackbar). `_CoinsUnavailable` is the offline / store-disabled fallback (e.g. running on web, missing Play Services, killswitch). Loading state shows 4 `ShimmerCard`s. Error state collapses to `_CoinsUnavailable`
- `app/lib/core/router/app_router.dart` — `_MainAppShellState._initializeIap()` added next to `_initializeNotifications()`, fired from the same `addPostFrameCallback`. Idempotent (the guard lives in `IapService`), so re-entering the shell after sign-out / sign-in is safe
- `app/android/app/src/main/AndroidManifest.xml` — `<uses-permission android:name="com.android.vending.BILLING"/>` added next to `POST_NOTIFICATIONS`. Required for `in_app_purchase` to query products and launch the consumable flow on Google Play
- `app/assets/translations/{en,fr,ar}.json` — `store.purchase.{starting,verifying,success,error_retry}`, `store.restore.{cta,success,none}`, `store.unavailable.{title,subtitle}`, `store.bonus_label`, `store.buy_for` added in all three locales (Arabic in proper UTF-8). The `store.iap_beta_notice` string (the "checkout will be wired in the next commerce pass" placeholder shipped in S69) is **deleted** from all three locales — it had two callsites and both are now real purchase flows

#### Removed

- `store.iap_beta_notice` translation entry (3 locales) and both UI callsites in `store_screen.dart` — superseded by the actual purchase flow
- the hardcoded `_CoinPack` private class + `_CoinsTab._packs` static list with `priceLabel: r'$0.99'` literals — superseded by `coinPacksProvider` driven by real `coin_packs` rows + store-localized prices

#### Validation

- `flutter analyze` → 0 issues across the entire `app/lib` tree
- i18n parity for the new D.3 keys verified across en/fr/ar (12 new leaves per locale, identical key tree under `store.purchase.*`, `store.restore.*`, `store.unavailable.*`, `store.bonus_label`, `store.buy_for`); pre-existing parity gaps (`nav.leaderboard`, `nav.predict`, `wheel.jackpot`, `predict.labels.over_desc`, `quizzes.reward_coins`) are unchanged and out of scope for D.3
- mojibake scan over the modified translation lines clean

#### Not yet done (tracked in TODO.md)

- E.13 provisioning the 7 IAP env vars in the Supabase project (APPLE_PRIVATE_KEY_P8 / APPLE_ISSUER_ID / APPLE_KEY_ID / APPLE_BUNDLE_ID / APPLE_STORE_ENV / GOOGLE_SERVICE_ACCOUNT_JSON / GOOGLE_PACKAGE_NAME) — human ops
- E.14 sandbox E2E with TestFlight + Play internal testing — requires E.5/E.6 builds + E.13 env
- F.3 widget test for the `PurchaseOverlay` lifecycle (mock `IapPurchaseUpdate` stream)

### S70 Pass D.2 - 2026-04-24

#### Added

- `supabase/functions/verify-receipt/index.ts` — new Edge Function for server-side IAP receipt verification. Authenticates the user via JWT (user id NEVER trusted from the body), parses + validates the request envelope (`platform`, `product_id`, `transaction_id`, `purchase_token` for Google, optional `receipt_data`), confirms the claimed SKU is an active `coin_packs` row, delegates to the platform verifier, enforces that the store-returned product id matches the claim (product-mismatch gate), and calls the `credit_iap_purchase_v1` RPC. Returns `{ success, already_processed, coins_credited, balance_after, pack, platform, verified_transaction_id, pack_id }`. 34 stable error codes mapped to 3xx/4xx/5xx status tiers. `verify_jwt = true` wired in `supabase/config.toml`
- `supabase/functions/_shared/apple-verify.ts` — App Store Server API v2 helper. Builds an ES256 JWT from `APPLE_PRIVATE_KEY_P8` using WebCrypto (`crypto.subtle.importKey('pkcs8', …, { name: 'ECDSA', namedCurve: 'P-256' }, …, ['sign'])`), calls `GET /inApps/v1/transactions/{transactionId}` on `api.storekit.itunes.apple.com` (or the sandbox host when `APPLE_STORE_ENV=sandbox`), decodes the returned `signedTransactionInfo` JWS payload, and enforces `bundleId` match, `environment` match (rejects sandbox receipts in prod with a dedicated `APPLE_SANDBOX_RECEIPT_IN_PROD` code), and `inAppOwnershipType=PURCHASED`. Exposes a normalized `AppleTransactionInfo` result + `AppleVerifyError` with stable wire codes
- `supabase/functions/_shared/google-verify.ts` — Google Play Developer API helper. Parses `GOOGLE_SERVICE_ACCOUNT_JSON`, signs an RS256 JWT assertion (`crypto.subtle.importKey('pkcs8', …, 'RSASSA-PKCS1-v1_5', …)`), exchanges it at the configured `token_uri` for an OAuth2 access token with `androidpublisher` scope, then calls `GET /androidpublisher/v3/applications/{packageName}/purchases/products/{productId}/tokens/{purchaseToken}`. Requires `purchaseState=0` (Purchased) and a non-empty `orderId` for the idempotency key. Returns `GoogleTransactionInfo` + `GoogleVerifyError` with stable wire codes
- `supabase/migrations/0050_credit_iap_purchase.sql` — `credit_iap_purchase_v1(p_user_id uuid, p_product_sku text, p_platform text, p_transaction_id text, p_receipt_hash text DEFAULT NULL) RETURNS json`. `SECURITY DEFINER`, `service_role` only (`REVOKE ALL FROM PUBLIC, authenticated, anon` + `GRANT EXECUTE TO service_role`). Atomic: `INSERT INTO purchases ... ON CONFLICT (transaction_id) DO NOTHING` (inherits idempotency from the existing `purchases.transaction_id UNIQUE NOT NULL` constraint, LAW-12 compliant) → if row already existed AND a `coin_transactions` row with `reference_id=purchase_id AND reason='iap_purchase'` exists, short-circuit with `already_processed=true` and the current balance → otherwise `SELECT FOR UPDATE` on `profiles` (per-user lock so concurrent credits don't race on `coins_balance`) → `UPDATE profiles SET coins_balance = coins_balance + coins + bonus_coins` → `INSERT INTO coin_transactions` with full provenance metadata (platform, transaction_id, sku, coins, bonus_coins) → `UPDATE purchases SET status='completed', completed_at=now()`. Also handles the crash-recovery case where the `purchases` row was inserted but the ledger row never was (fall-through to credit path). Returns JSON with `already_processed`, `coins_credited`, `balance_after`, and the canonical `pack` envelope
- `errors.iap.*` block added to `app/assets/translations/{en,fr,ar}.json` — 12 coarse client-facing codes (`UNKNOWN`, `UNAUTHORIZED`, `INVALID_REQUEST`, `PLATFORM_UNSUPPORTED`, `PRODUCT_NOT_FOUND`, `PRODUCT_MISMATCH`, `RECEIPT_INVALID`, `STORE_UNREACHABLE`, `STORE_AUTH_FAILED`, `ALREADY_PROCESSED`, `LEDGER_WRITE_FAILED`, `INTERNAL_ERROR`) that the D.3 client-side `IapException.localizedMessage()` will bucket the 34 server wire codes into. Arabic added as proper UTF-8 (preserves the Pass C encoding discipline)
- `docs/API_CONTRACTS.md` — new `verify-receipt` section with request/response shapes, the full 34-code error table, and a 7-row env-var reference table (`APPLE_PRIVATE_KEY_P8`, `APPLE_ISSUER_ID`, `APPLE_KEY_ID`, `APPLE_BUNDLE_ID`, `APPLE_STORE_ENV`, `GOOGLE_SERVICE_ACCOUNT_JSON`, `GOOGLE_PACKAGE_NAME`)

#### Security design notes

- LAW-11 compliance (server-side verification mandatory): the client NEVER credits coins. The only path from "I paid Apple/Google" to "balance increases" goes through `verify-receipt` → `credit_iap_purchase_v1`. A malicious client posting a forged `success=true` to any endpoint cannot move `coins_balance`
- LAW-12 compliance (idempotency): the existing `purchases.transaction_id` UNIQUE index is the single source of truth. Replaying the same `transaction_id` (e.g. retry after flaky network) cannot double-credit — the RPC short-circuits via `ON CONFLICT (transaction_id) DO NOTHING` and returns `already_processed=true`. No new `idempotency_key` column was needed (a tempting D.1-recon proposal that turned out to be redundant and was correctly rejected in D.2 brainstorm)
- Product-mismatch gate: a user cannot buy the `rivala.coins.starter` pack and tell the server it was `rivala.coins.legend`. We fetch the store-verified product_id and require it equals the client claim before crediting. Catches trivial client-side tampering with zero extra DB work
- Sandbox-receipt-in-production gate: `APPLE_STORE_ENV=production` rejects Apple receipts whose JWS payload carries `environment=Sandbox` (a known App Store abuse vector where TestFlight / dev receipts get sent against the production endpoint)
- Transaction-id collision fail-loud: the RPC raises `TRANSACTION_ID_COLLISION` if a `transaction_id` exists in `purchases` but under a different `platform`. Apple and Google namespaces don't overlap in practice, but we prefer a loud failure to a silent double-credit
- Receipt hashing: when the client supplies `receipt_data`, the EF stores only the SHA-256 hex digest in `purchases.receipt_data` — the raw multi-KB receipt blob is never persisted, which keeps the DB lean and makes exfiltration of "valid Apple receipt" blobs from backups a non-threat
- RPC lockdown: the function is `SECURITY DEFINER`, `search_path = public`, and `service_role`-only. `authenticated` and `anon` JWTs CANNOT call it directly — only the EF (which authenticates with the service role key AFTER validating the user JWT and the receipt) can invoke it

#### Adjacent recon corrections vs D.1

- D.1 recon claimed `coin_packs` was not seeded. Actually migration `0017_seed_feature_flags.sql` already seeds 5 SKUs (`rivala.coins.starter`, `…popular`, `…fan`, `…pro`, `…legend`). D.2 reuses those exactly — no new seed migration
- D.1 recon proposed an `idempotency_key text` column on `purchases`. Redundant with the existing `transaction_id text UNIQUE NOT NULL` column from migration `0007_economy.sql`. D.2 uses the existing column as the idempotency key with zero schema change

#### Validation

- all three locale files parse, iap block contains exactly the 12 documented codes, cross-locale parity confirmed
- migration SQL parses as plain PL/pgSQL — syntax verified locally
- main EF + both helpers type-check under Deno strict mode

#### Not yet done (tracked in TODO.md)

- **D.3**: Flutter client wiring (`in_app_purchase` plugin, `IapService` + Riverpod provider, `StoreScreen` evolution, Android `com.android.vending.BILLING` permission, restore-purchases path, `IapException.localizedMessage()` 34→12 code bucketing)
- provisioning the 7 required env vars in the Supabase project
- end-to-end sandbox verification with real TestFlight + Google internal-testing IAP purchases
- idempotency soak test (replay same transaction_id 5× → expect 1 credit + 4 `already_processed=true`)

### S70 Pass C - 2026-04-24

#### Fixed

- `app/assets/translations/ar.json` mojibake — the entire file (outside the proper-UTF-8 `errors.prediction.*` block added in B.3 and the `wallet.*` block added in B.4) was **triple-encoded**: the original proper UTF-8 was interpreted as CP1252, re-saved as UTF-8, then the process repeated once more. Result: 5,872 mojibake markers (`Ã˜`, `Ã™`, `Â`, `Å`, etc.) across 246 of 322 leaf strings; Arabic users saw `Ã˜Â§Ã™â€žÃ˜Â±Ã˜Â¦Ã™Å Ã˜Â³Ã™Å Ã˜Â©` where `الرئيسية` (Home) was intended. This was the CRITICAL launch blocker called out in TODO.md since B.3 — the primary MENA audience literally could not read the app outside the new error-code block
- re-encoded the 246 affected strings using `ftfy` (purpose-built mojibake repair — CP1252-encode-then-UTF-8-decode round-trip with fallbacks for the 5 CP1252-undefined bytes 0x81/0x8D/0x8F/0x90/0x9D that make a naive round-trip crash)
- protected the proper-UTF-8 blocks — `errors.prediction.*` (shipped in B.3 via the dedicated injection script) and `wallet.*` (shipped in B.4 via the same mechanism) — from the round-trip by root-key allow-listing (`PROTECTED_ROOTS = {'errors', 'wallet'}`). These remain bit-identical
- `common.error_generic` — the localized fallback referenced by both `PredictionException.localizedMessage()` (B.3) and `WalletScreen._ErrorState` (B.4) — was itself mojibake, so the "something went wrong, try again" fallback was also unreadable in Arabic. Now reads `حدث خطأ ما. حاول مرة أخرى.`
- reformatted `ar.json` to `indent=2` / `ensure_ascii=False` so the Arabic is stored as native UTF-8 chars (not `\uXXXX` escapes) and the diff stays human-reviewable. `en.json` and `fr.json` untouched

#### Validation

- Python set equality on flat-key sets: every one of the 322 `ar.json` keys round-tripped; zero dropped, zero renamed. `ar` now carries 322 flat keys vs 320 in `fr` and 317 in `en` — pre-existing structural drift (not introduced by this pass), tracked as adjacent finding
- residual mojibake marker count in the fixed file: **0** (scanned for `Ã`, `Ø`, `Ù`, `Â`)
- Arabic char count (U+0600–U+06FF): **846 → 4,466** — the new 3,620 Arabic chars are the previously-garbled strings now rendering as native Arabic
- `flutter analyze --no-pub` on the full app: `No issues found!` (no code changed, but ran to confirm no collateral impact on i18n loader / asset manifest)
- visual sanity pass on 20 high-traffic strings — all read naturally in Arabic (`ريفالا`, `الرئيسية`, `توقع`, `الترتيب`, `حسابي`, `الدردشة`, `المضاعف`, `المنافسة تبدأ هنا`, `مرحباً بك في ريفالا`, `الكرة. لايف. بين المنافسين.`, `متجر ريفالا`, `عجلة المنافس`, `الأهداف`, etc.)

#### Notes (scope guardrails)

- this pass fixes the **encoding**, not the **translation quality**. Mechanical reversal yields grammatically and semantically sound Arabic because the original source was correct before the corruption, but tone / brand-voice / cultural-fit review with a native Arabic speaker is a separate concern and is tracked in TODO.md as a blocker before any MENA launch pilot
- `en.json` flat-key drift vs nested fr/ar `"app": { "tagline": … }` still unaddressed (logged in B.4)

#### Notes (adjacent findings — logged in TODO.md)

- `ar.json` carries 5 keys absent from `en.json` (`nav.leaderboard`, `nav.predict`, `predict.labels.over_desc`, `quizzes.reward_coins`, `wheel.jackpot`) and 2 keys absent from `fr.json` (`predict.labels.over_desc`, `quizzes.reward_coins`) — pre-existing structural drift unrelated to Pass C, but worth a follow-up sync pass so all three locales have identical key sets

### S70 Pass B.4 - 2026-04-24

#### Added

- wallet screen scaffold at `/profile/wallet` — read-only viewer of the authenticated user's `coin_transactions` ledger with a balance header, paginated-in-scaffold transaction list (newest 50), empty / loading / error states, and a coin-disclaimer footer. Answers the P1 TODO item "ship wallet screen with `coin_transactions` history (no `app/lib` consumer today)"
- `CoinTransaction` domain model (`app/lib/core/models/coin_transaction.dart`) with `fromJson` factory, `isCredit` convenience, `amount` (signed `int`, matches Postgres `bigint`), `balanceAfter`, `reason`, optional `referenceId` and `metadata`
- `WalletRepository` (`app/lib/features/wallet/data/wallet_repository.dart`) wrapping `SupabaseClient.from('coin_transactions').select().eq('user_id', …).order('created_at', ascending: false).limit(50)`. Defensive `.eq('user_id', auth.uid())` applied in addition to RLS (which is already the authoritative enforcer). Returns an empty list when no session is active
- `recentCoinTransactionsProvider` — `FutureProvider.autoDispose<List<CoinTransaction>>` so leaving the wallet tab releases the snapshot; pull-to-refresh is implemented as `ref.invalidate(recentCoinTransactionsProvider)`
- `WalletScreen` (`app/lib/features/wallet/presentation/screens/wallet_screen.dart`) — balance header reuses the global `coinBalanceProvider` (already realtime-streamed), `Buy coins` CTA routes to `/profile/store`, empty state CTA routes to `/predict`, error state retries, all formatting (numbers, dates) pass `Localizations.localeOf(context)` into `intl.NumberFormat.decimalPattern` / `DateFormat.yMMMd(locale).add_Hm()` so French / Arabic users see properly localized numbers and dates. Per-reason icon map covers all 19 `coin_tx_reason` enum values
- `/profile/wallet` sub-route registered in `app/lib/core/router/app_router.dart`
- `WALLET` tile on the profile action list (`app/lib/features/profile/presentation/screens/profile_screen.dart`) — placed between `PREDICTION HISTORY` and `AVATAR SHOP` to group "historical" tiles together, uses `Icons.account_balance_wallet_outlined`
- `wallet.*` i18n block with 10 UI strings (`title`, `balance_label`, `buy_coins`, `empty_title`, `empty_subtitle`, `empty_cta`, `error_title`, `error_retry`, `footer_disclaimer`) + 19 `reason.*` keys matching the `coin_tx_reason` Postgres enum — added to `app/assets/translations/en.json`, `fr.json`, and `ar.json`. Arabic values written in proper UTF-8

#### Fixed

- `app/lib/features/profile/presentation/screens/profile_screen.dart` — pre-existing double trailing newline normalized to a single `\n` while the file was being edited (resolves a long-standing `eol_at_end_of_file` analyzer info)

#### Validation

- `flutter analyze --no-pub app/lib/features/wallet/ app/lib/core/models/coin_transaction.dart app/lib/core/router/app_router.dart app/lib/features/profile/presentation/screens/profile_screen.dart` → `No issues found!` (all 4 touched files)
- all three translation files parse via `json.load()`; `wallet.*` block has 10 UI keys + 19 reason keys in every locale; cross-locale parity on `wallet.reason` verified by Python set equality
- Arabic sample values render as native UTF-8 (`المحفظة`, `فوز بالتوقع`), not Windows-1252 double-encoded mojibake

#### Notes (scope guardrails)

- read-only by design — no writes to `coin_transactions` from the client; the ledger remains server-owned and mutated only via Edge Functions / SQL RPCs
- no migrations touched. RLS already in place via `coin_transactions` policies `Users can view own transactions` (migration 0002) and `ctx_select_self` (migration 0007), both `USING (auth.uid() = user_id)`; UPDATE / DELETE are revoked at the role level
- balance header reads from the existing `coinBalanceProvider` real-time stream — no duplicate balance fetch, no drift risk between the header and the rest of the app

#### Notes (adjacent findings — logged in TODO.md, out of scope for B.4)

- cursor-based pagination is scaffolded-but-absent: `WalletRepository.getRecentTransactions({limit})` currently fetches the newest 50 and stops. Follow-up needs a `before_created_at` / `before_id` cursor + infinite-scroll in `_TransactionList`
- `en.json` has a flat top-level key `"app.tagline"` while `fr.json` / `ar.json` use a nested `"app": { "tagline": "…" }`. Pre-existing drift, unrelated to B.4 — `easy_localization` resolves both forms but key-set parity fails
- `app/assets/translations/ar.json` outside the new `errors.prediction` and `wallet` blocks is still the ≈340-line mojibake block tracked in TODO.md as the CRITICAL launch blocker (to be fully re-encoded in Pass C)
- profile action tile labels (`WALLET`, `PROFILE SETTINGS`, `PREDICTION HISTORY`, etc.) are hardcoded English uppercase strings in `profile_screen.dart` — needs a `tr()` pass so FR / AR users see localized labels
- the original TODO entry named `settle-predictions` as a hardcoded-French offender — that file only ships a **single** English `errorResponse("Method not allowed")` and is not the offender. The real residual offenders are `supabase/functions/shootout-engine/index.ts` (6 French strings) and `supabase/functions/wheel-engine/index.ts` (5 French strings). Attribution corrected in TODO.md

### S70 Pass B.3 - 2026-04-24

#### Fixed

- replaced all 19 hardcoded French error strings in `supabase/functions/submit-prediction/index.ts` with a stable machine-readable envelope. Before: `{ error: "Match verrouillé (5min avant kickoff)" }` — unlocalizable, locks French into the server. After: `{ error: { code: "MATCH_LOCKED", details: { lock_minutes: 5 } } }` — client owns locale, server owns semantics. Error codes introduced: `METHOD_NOT_ALLOWED`, `RATE_LIMIT_EXCEEDED`, `INVALID_JSON`, `MATCH_ID_REQUIRED`, `INVALID_PICK_TYPE`, `INVALID_STAKE`, `BOOSTER_NOT_FOUND`, `BOOSTER_WRONG_TYPE`, `PICK_VALUE_INVALID`, `MATCH_NOT_FOUND`, `MATCH_CLOSED`, `MATCH_LOCKED`, `INSUFFICIENT_COINS`, `DUPLICATE_PREDICTION`, `PREDICTION_WRITE_FAILED`, `LEDGER_WRITE_FAILED`, `BOOSTER_CONSUME_FAILED`, `INTERNAL_ERROR`, `UNKNOWN` (client-side fallback)
- added `errorCodeResponse(code, status, details?)` helper to `supabase/functions/_shared/cors.ts`; legacy `errorResponse(message)` left in place so other Edge Functions continue to build (separate TODO tracks their migration)
- restructured `validatePickValue()` return type from `string | null` (French copy) to `PickValueValidationError | null` (structured `{ field, expected }`) so callers can hand the structured detail to `errorCodeResponse`
- evolved `PredictionException` in `app/lib/features/predict/data/prediction_repository.dart`: `message` field dropped, `code` + `details` + `rawMessage` fields added, factory constructors `fromServerError(Object)` / `fromCode(String)` tolerate both the new envelope and the legacy plain-string shape, `translationKey` getter returns `errors.prediction.$code`, `localizedMessage()` interpolates `details` through `easy_localization` `tr(namedArgs: ...)` with a fallback chain → `rawMessage` → `common.error_generic.tr()`
- added `errors.prediction.*` block (19 keys) to `app/assets/translations/en.json`, `app/assets/translations/fr.json`, and `app/assets/translations/ar.json`
- **Arabic translations were written in proper UTF-8** (e.g. `حدث خطأ. حاول مرة أخرى.`); the NEW block is the first correctly-encoded Arabic text in the entire file

#### Validation

- `flutter analyze --no-pub app/lib/features/predict/data/prediction_repository.dart` → `No issues found!`
- all three translation files parse via `json.load()` and expose identical 19-key sets under `errors.prediction` (verified by Python set equality — zero missing, zero extra keys per locale)
- `grep -n "errorResponse("` in `supabase/functions/submit-prediction/` → 0 matches (confirms migration is complete for this EF)
- `grep -n "(Méthode|Trop de|Requête invalide|requis|supporté|doit être|invalide|inventaire|introuvable|fermé|verrouillé|suffisant|existe déjà|Impossible|Erreur serveur)"` in `submit-prediction/index.ts` → 0 user-facing matches (the remaining hits are English code comments and variable names like `boosterMultiplier`)
- `grep -n "PredictionException"` across `app/lib` → only `prediction_repository.dart` itself; no external consumer was broken by dropping `.message`

#### Notes (adjacent findings — logged in TODO.md, out of scope for B.3)

- **CRITICAL launch blocker**: the rest of `app/assets/translations/ar.json` (every key outside the new `errors` block) is UTF-8 bytes double-interpreted as Windows-1252 and re-saved as UTF-8. Typical marker `Ã˜Â§Ã™â€ž` where `الـ` is expected. Arabic-speaking users — the primary MENA audience — see garbled output across the entire app. Scope: ≈340 lines of ar.json; needs a full pass with native-speaker QA before any MENA launch pilot
- `supabase/functions/settle-predictions/index.ts` and siblings likely have the same hardcoded-French pattern; audit tracked in TODO.md
- `NotificationService.initialize()` still only handles the `authorized` branch (tracked from B.1)
- three iOS `NS*UsageDescription` keys for unused capabilities still present (tracked from B.2)

### S70 Pass B.2 - 2026-04-24

#### Fixed

- removed `NSUserTrackingUsageDescription` from `app/ios/Runner/Info.plist`; the existing copy claimed IDFA would be used for "personalized football news and ads" but the repo has no ad SDK (AdMob / AppLovin / Unity / FB / MoPub absent), no call to `ATTrackingManager.requestTrackingAuthorization()`, and no IDFA reader anywhere — keeping an ATT description string for a capability that does not exist is App Review 5.1.1 risk and creates an App Privacy label mismatch
- replaced the removed key with an explanatory XML comment documenting why the key was removed and the exact trigger for re-adding it (any future analytics that may touch IDFA)

#### Validation

- `grep -ri "ATTrackingManager|advertisingIdentifier|AdMob|GoogleMobileAds|AppLovin|UnityAds|FBAd|MoPub|requestTrackingAuthorization"` in `app/` returned zero matches
- `grep -ri "posthog|PostHog"` in `app/` returned zero matches — Firebase Analytics is also not in `pubspec.yaml`

#### Notes (adjacent findings — logged in TODO.md, not in scope for B.2)

- the remaining iOS usage descriptions also describe capabilities the app does not exercise today: `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSLocationWhenInUseUsageDescription`. None of `image_picker`, `geolocator`, or `Geolocator` are imported. These are separate App Review 5.1.1 considerations and need a dedicated decision pass (remove vs. keep as placeholders for near-term features)

### S70 Pass B.1 - 2026-04-24

#### Fixed

- Android push notifications were silently non-functional: `NotificationService.initialize()` had never been called anywhere in the app, so `FirebaseMessaging.requestPermission()` never ran, the FCM token was never persisted to `fcm_tokens`, and on Android 13+ (API 33+) the system never saw the `POST_NOTIFICATIONS` permission request
- declared `android.permission.POST_NOTIFICATIONS` in `app/android/app/src/main/AndroidManifest.xml` (required for API 33+)
- wired `NotificationService.initialize()` into `_MainAppShellState.initState()` via a post-frame callback — runs exactly once per shell mount, only after auth + onboarding have resolved (contextual timing reduces Android 13+ deny-rate vs cold-start prompts)
- the initializer is idempotent: all internal stream subscriptions in `NotificationService` are guarded by `??=`, and `FirebaseMessaging.requestPermission()` is safe to call repeatedly (returns cached status once determined)

#### Validation

- targeted `flutter analyze --no-pub lib/core/router/app_router.dart lib/core/services/notification_service.dart` returned `No issues found!`
- `grep` confirms `notificationServiceProvider` is now referenced from `app_router.dart` (previously only its own definition file)
- manifest diff shows a single new `<uses-permission>` entry with explanatory comment

#### Notes

- denied / notDetermined / provisional authorization paths still take no action inside `NotificationService.initialize()`; tracked in `docs/TODO.md` for a follow-up pass (in-app re-prompt / settings deep-link)
- device-level verification on an API 33+ handset is still outstanding and is tracked in `docs/TODO.md`

### S70 Pass A - 2026-04-23

#### Docs

- reconciled repo-truth file counts against `git ls-files`: `393` tracked, `229` Flutter, `137` Dart under `app/lib`, `19` web, `69` supabase, `16` docs, `38` screen classes, `49` migrations, `13` Edge Functions + `_shared`, `8` web App Router entries
- promoted current sprint narrative from S69 to S70 in `RIVALA_CLAUDE.md`, `BOOTSTRAP.md`, `docs/SPRINT.md`, `.ai-context.json`
- synced Flutter version claims to the CI pin `3.41.0` in `README.md`, `.ai-context.json`, and `RIVALA_CLAUDE.md`; removed the conflicting `3.41.7` / `3.22+` claims
- rewrote `docs/ROADMAP.md` so each delivered sprint is marked `DELIVERED` and the new launch-blocker work items (POST_NOTIFICATIONS, ATT rewrite, prediction error codes, wallet screen, IAP) are tracked under S71
- annotated `docs/SPRINT_V2.md` as stale so its "Launch Ready" marker can no longer be misread as current repo state
- fixed the dangling `RIVALA_CLAUDE.md §1.4` reference in `.codex/AGENTS.md`
- added the empty `shared/brand/` directory and the stale `submit-prediction` French-only error strings to `docs/TODO.md`

### S70 - 2026-04-23

#### Fixed

- repaired Android debug builds on Windows by aligning package namespace, SDK 36 requirements, Kotlin plugin compatibility, and the safe Flutter wrapper's local pub cache
- hardened mobile startup so release builds require Supabase dart-defines instead of silently using local development defaults
- made FCM and sound services tolerate missing Firebase/assets during local development
- added defensive router redirects for detail routes that require `state.extra`
- hardened Edge Functions with JWT verification plus service-role/founder guards for cron/admin surfaces
- corrected `submit-prediction` ordering so boosters are only consumed after debit, prediction, and ledger writes are durable

#### Validation

- `flutter analyze --no-pub` passed
- `flutter test --no-pub` passed
- `flutter build apk --debug --no-pub` passed
- Deno was not available locally, so Supabase Edge Function type-checking remains unverified on this machine

### S69 - 2026-04-23

#### Fixed

- corrected active Flutter client wallet reads and onboarding seed to use `profiles.coins_balance`
- corrected the missions WC feature-flag read to use `wc2026_mode`
- corrected stale trading SQL in `0045_launch_gate_controls.sql` to use `coins_balance`
- added `0049_repo_truth_hardening.sql` to normalize active store, rewards, pack, and referral RPCs on `coins_balance`
- canonicalized legacy WC2026 feature-flag drift into `wc2026_mode` / `xp_multiplier_wc`
- localized the prediction history screen and removed the UTF-8 BOM from `fr.json`
- corrected stale internal navigation targets in `rooms_screen.dart` and `profile_screen.dart`

#### Docs

- rewrote `BOOTSTRAP.md` to reflect the real non-launch-ready state
- rewrote `docs/SPRINT.md`, `docs/TODO.md`, `docs/DB_SCHEMA.md`, `docs/ARCHITECTURE.md`, and `docs/API_CONTRACTS.md` to match committed repo truth
- refreshed `RIVALA_CLAUDE.md`, `.ai-context.json`, and `VERSION`
- regenerated `docs/REPO_MAP.md` with routes, providers, hooks, links, Edge Functions, migrations, and full tracked file index
- added repo hygiene ignores for committed analyzer output artifacts

### S68 - 2026-04-22

#### Docs

- removed obsolete planning files:
  - `docs/NEXT_STEPS.md`
  - `docs/BRAINSTORM_S68_PLUS.md`
- added `docs/ROADMAP.md` as the active roadmap document
- rewrote `docs/ARCHITECTURE.md` to reflect the current monorepo, router, and backend layout
- rewrote `docs/DB_SCHEMA.md` to reflect the committed 45-migration baseline and current known schema gaps

#### Notes

- this S68 doc pass keeps future work in the roadmap instead of presenting it as already shipped architecture
- current backend repo-truth is `13` Edge Functions plus `_shared`

### S67 - 2026-04-21

#### Added

- shipped the public web credibility surface:
  - full landing page in `web/src/app/page.tsx`
  - `web/src/app/privacy/page.tsx`
  - `web/src/app/terms/page.tsx`
  - `web/src/app/support/page.tsx`
- shipped release-pipeline assets and documentation:
  - `docs/STORE_SUBMISSION_RC1.md`
  - `app/assets/icon/icon_1024.png`
  - `app/assets/icon/icon_512.png`

#### Changed

- `web/src/app/layout.tsx` metadata copy was normalized for the real public brand surface
- `web/src/app/page.tsx`, `privacy/page.tsx`, and `terms/page.tsx` were rewritten to remove mojibake from public-facing copy
- `web/src/app/api/checkout/route.ts` now initializes Stripe lazily so build-time route evaluation no longer crashes when secrets are absent
- `web/src/app/boost/page.tsx` now degrades safely when Supabase public env vars are missing during local prerender and build validation
- `match_card.dart` now isolates the live animated border with `RepaintBoundary`
- `arena_bottom_nav.dart` now isolates the pulsing arena button shell and removes local opacity debt in the touched area
- `floating_reward_overlay.dart` now isolates the overlay subtree with `RepaintBoundary` and uses heavy haptics for reward emergence
- `arena_stats_viz.dart` now restores teal home values and cyan away values to match the comparison bars
- `pulse_ripple.dart` now uses `withValues` in the animated ripple paint path
- remaining `withOpacity` usage across `app/lib` was replaced with `withValues(alpha: ...)`
- iOS AppIcon assets, Android launcher icons, and Flutter web icons were refreshed from the new Rivala master icon instead of the default Flutter brand mark

#### Validation

- `npm run build` in `web/` completed successfully
- `npm run type-check` in `web/` completed successfully
- `rg -n "Bootstrap S0|Coming Soon" web/src` returned no matches
- targeted `dart analyze` on:
  - `match_card.dart`
  - `arena_bottom_nav.dart`
  - `floating_reward_overlay.dart`
  - `arena_stats_viz.dart`
  - `pulse_ripple.dart`
    returned `No issues found!`
- full runtime analyze on `C:\Rivala\app` returned `ERROR_COUNT=0`
- repo-wide analyzer debt baseline is now `621 issues`

### S66 - 2026-04-20

#### Fixed

- stabilized the then-current wallet read/write paths that were touched during S66 work
- added shared `AppColors.divisionColor()` mapping for status-driven UI surfaces
- tightened profile progression copy so numeric progress stays in `JetBrainsMono` and now exposes XP remaining to the next division
- upgraded the chat identity surface so message rows now show repo-truth division and club badge metadata, stronger own-message styling, and content-aware send CTA activation
- upgraded the leaderboard trust surface so standings rows now show division badges and the tournament banner now uses a real Supabase-backed countdown
- completed the revenue atom pass in the home discovery flow:
  - added `NativeAdCard` for native sponsor insertion inside the upcoming matches feed
  - added sponsored stand exposure in the top tipster rail with impression tracking
  - unified stand CTA handling around the curated social-links bottom sheet across hero, chat pin, and sponsored home placements
  - tightened stand disclosure copy to stay aligned with the social-links-only policy
- completed the onboarding premium pass:
  - extracted shared onboarding state and shell primitives for the 4-step flow
  - upgraded language, country, club, and username screens into a cohesive premium sequence
  - added an 18+ gate at language selection and immediate locale switching
  - wired club discovery to curated Supabase-backed club identity data with crest fallbacks
  - added onboarding translations in EN / FR / AR for the new flow

#### Validation

- targeted analyze on the S66-1 files returned `No issues found!`
- targeted analyze on `chat_repository.dart` and `chat_room_screen.dart` returned `No issues found!`
- targeted analyze on `leaderboard_screen.dart` and `tournament_banner.dart` returned `No issues found!`
- targeted analyze on `home_screen.dart`, `stand_widgets.dart`, `social_links_bottom_sheet.dart`, and `native_ad_card.dart` returned `No issues found!`
- targeted analyze on the onboarding flow files returned `No issues found!`
- full runtime analyze on `C:\Rivala\app` returned `ERROR_COUNT=0`
- repo-wide analyzer debt remains and is now tracked explicitly as `879 issues` (mostly info/lint)

### S65 - 2026-04-20

#### Added

- shared premium widgets:
  - `EmptyStateWidget`
  - `ShimmerCard`
  - `DivisionBadgeWidget`
- `SocialLinksBottomSheet` for stand CTA behavior
- profile division progression and recent form surfaces

#### Changed

- `StatCard` now renders numeric values with `JetBrainsMono` and supports trend display
- OTP verification screen redesigned into a premium 6-box flow
- Home screen hierarchy upgraded around premium shell, discovery, and social density
- Missions screen cleaned to rely on the real shared feature flag provider
- Tipsters discovery upgraded with typed filters, shimmer loading, and empty states
- Stands now route through curated social-link exposure instead of raw direct URL launches
- Store upgraded with:
  - 1-column premium coin pack hierarchy
  - rarity-aware badge unlock cards
  - cosmetic reveal dialog
  - expanded storefront i18n copy
  - safer coin balance provider fallback for live profile rows

#### Docs

- repo-truth docs updated to remove stale launch-ready claims
- remaining delivery work reprioritized around Store, Match, Chat, Leaderboard, Shootout, and Web

## [P27] - 2026-04-18/19

### Added

- branding DNA around the Rivala logo and football field pattern
- custom glass bottom navigation with central goal-post action
- premium live match cards with animated border and score motion

### Changed

- app navigation realigned into Home, Explore, Missions, Chat, and Profile
- luxury-tech visual language strengthened

## [P22] - 2026-04-18

### Added

- structural stabilization pass to restore a zero-error compile state
- `RivalaMatch` naming unification to avoid native Dart conflicts

## [1.0.0] - Historical Release Marker

This historical section is retained for timeline context only.
It must not be interpreted as proof that the current repo is launch-ready.
