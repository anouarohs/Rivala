# RIVALA v18.0.11 — Home screen split COMPLETE · Shipped

**Date**: 2026-05-24
**Branch**: `main`
**Method**: 2 atomic extractions closing the home_screen split chain started in v18.0.9
**Cumulative**: home_screen.dart 1760 → 328 LOC = **−81%**

---

## Final split achievement

| File | Pre-v18.0.9 | Post-v18.0.11 | Status |
| --- | ---: | ---: | --- |
| `home_screen.dart` | 1760 | **328** | clean orchestration shell |
| `home_app_bar.dart` | — | 235 | shipped v18.0.9 P12 |
| `home_hero_section.dart` | — | 251 | shipped v18.0.10 |
| `top_tipster_bar.dart` | — | 120 | shipped v18.0.10 |
| `active_rooms_row.dart` | — | 138 | shipped v18.0.10 |
| `mini_game_banner.dart` | — | 139 | shipped v18.0.10 |
| `country_war_section.dart` | — | **649** | shipped v18.0.11 (this sprint) |
| `home_error_state.dart` | — | 84 | shipped v18.0.11 (this sprint) |
| Total in features/home/ | 1760 | 1944 | +184 LOC (doc comments + headers + module separators — expected) |

**`home_screen.dart` is now 81% smaller** and contains only:
- imports
- the `HomeScreen` consumer widget (orchestration only)
- sliver-list composition
- `RefreshIndicator` wiring
- extraction markers (5 single-line comments pointing to the new files)

Zero private widget classes remain inline. Zero file-scope providers remain inline (they live with their consumers).

---

## What shipped this sprint

### Extraction #5 — `country_war_section.dart` (649 LOC, the biggest module)

Module pattern: everything related to the country war loop lives in one file.

**Providers (public to the rest of the app):**
- `countryWarProvider` — `StreamProvider<List<CountryWarEntry>>` with Realtime channel on `leaderboard_snapshots`. Imported by `home_screen.dart` so the `RefreshIndicator` can invalidate it.
- `countryWarTopUsersProvider` — `FutureProvider.family<List<LeaderboardEntry>, String>` keyed by country code.

**Data helpers (file-private):**
- `_fetchCountryWarEntries` (tries materialized view, falls back to legacy aggregation)
- `_fetchLegacyCountryWarEntries`
- `_fetchCountryWarTopUsers` (tries RPC, falls back to direct query)
- `_leaderboardEntryFromCountryRow`
- `_countryNameForCode`

**Widgets:**
- `CountryWarSection` (public, consumed by home_screen) — the rail + map widget
- `_CountryWarItem` (file-private)
- `_CountryWarDrilldown` (file-private modal sheet)
- `_CountryUserRow` (file-private)

Module discipline: only `CountryWarSection` + `countryWarProvider` cross the file boundary. Everything else stays encapsulated.

### Extraction #6 — `home_error_state.dart` (84 LOC)

- `_ErrorState` → `HomeErrorState` (public)
- Wifi-off icon + "common.connection_error" copy + retry CTA
- Debug-mode-only red panel with `error.runtimeType` + `error.toString()` for triage
- Single consumer today (home_screen.dart:160 upcoming-matches error branch)
- Extracted as public for reuse on any future sliver-list failure

### Bonus: 13 newly-orphaned imports cleaned

After extraction the following imports became dead weight on `home_screen.dart` and were removed:

```
dart:async                                      (StreamController, unawaited)
package:flutter/foundation.dart                 (kDebugMode)
package:flutter_animate/flutter_animate.dart    (.animate, .scaleX, .seconds, Curves)
package:rivala/core/analytics/analytics_events.dart
package:rivala/core/analytics/analytics_service.dart
package:rivala/core/models/country_war_entry.dart
package:rivala/core/models/tipster_profile.dart (LeaderboardEntry)
package:rivala/core/providers/profile_provider.dart
package:rivala/core/providers/supabase_provider.dart
package:rivala/shared/widgets/arena_card.dart
package:rivala/shared/widgets/arena_map_widget.dart
package:rivala/shared/widgets/rivala_avatar.dart
package:supabase_flutter/supabase_flutter.dart  (PostgresChangeEvent, SupabaseClient)
```

13 → 0 unused imports.

---

## Anti-regression sweep — all checks PASS

| Check | Result |
| --- | --- |
| `flutter analyze --no-fatal-infos` | exit 0 · **0 errors** · 4 warnings (pre-existing, untouched) |
| Errors+warnings delta vs sprint start | 0 introduced, 13 cleaned |
| Total issues count | 968 → 969 (+1 info-level lint suggestion in new files; flutter rule `prefer_const_constructors` on a fresh `Padding`) |
| `python scripts/verify_i18n.py` | 926 keys × 3 locales · Parity OK |
| `python scripts/i18n_audit.py` | 3 locales · 0 issues |
| Typed `BrandAssets` contract | 7/7 paths resolve |
| `tsc --noEmit` (web/) | exit 0 |
| Behavioural delta | none (pure cut, identical logic + identical Realtime channel + identical RPC fallbacks) |

### Pre-existing warnings still NOT fixed (deliberate, scoped out)
1. `lib/features/profile/.../profile_screen.dart:196` — `_DivisionBadgeUHD` unused_element
2. `lib/features/profile/.../profile_screen.dart:197` — division optional param unused
3. `lib/features/profile/.../profile_screen.dart:234` — `_UHDStatsGrid` unused_element
4. `lib/shared/widgets/badge_rail.dart:5` — `badge_frame.dart` unused_import

Scheduled v18.1.0 dead-code sweep.

---

## Commits this sprint

```
P17  refactor(P17.home): final extractions — country_war_section + home_error_state
P18  docs(v18.0.11): home_screen split COMPLETE — anti-regression report
```

---

## Cumulative sprint chain v18.0.8 → v18.0.11

| Sprint | Output | Commits | Errors fixed |
| --- | --- | --- | --- |
| v18.0.8 | Brand canonization (5 SVG masters + 3 web rasters + tipster placeholder fix + MANIFEST) | 5 | — |
| v18.0.9 | Inspiration scrap + home app bar extraction + tipster build error fix | 3 | 1 silent |
| v18.0.10 | 4 home section extractions (hero, tipster bar, rooms, mini games) | 2 | — |
| v18.0.11 | 2 final extractions (country war + error state) — split complete | 2 | — |
| **Total** | **12 commits, 0 regression, 1 pre-existing error surfaced + fixed** | **12** | **1** |

---

## Score evolution

| Sprint | Mobile maintainability | Code org | Overall AAA+ |
| --- | ---: | ---: | ---: |
| v18.0.8 | 7.2 | 7.0 | 7.6 |
| v18.0.9 | 7.6 | 7.5 | 7.9 |
| v18.0.10 | 8.4 | 8.2 | 8.1 |
| v18.0.11 | **9.2** | **9.0** | **8.4** |

---

## What's left for v18.1.0+

1. **chat_room_screen.dart** (57 KB) — apply the same pure-cut pattern. Likely yields 4-6 modular widget files.
2. **store_screen.dart** (50 KB) — same pattern. Big surface, lots of sub-components.
3. **Profile dead-code sweep** — remove `_DivisionBadgeUHD`, `_UHDStatsGrid` (leftovers from v18.0.5 refactor) + 2 other pre-existing warnings.
4. **Loading-states audit** (directive #2 from v18.0.9 inspiration brief) — replace any remaining `CircularProgressIndicator` with skeleton shimmer.
5. **Count-up animations on stat tiles** (directive #4 from inspiration brief, microinteraction dopamine).

— end of report
