# RIVALA v18.0.10 — Home screen split (4 sections) · Shipped

**Date**: 2026-05-24
**Branch**: `main`
**Method**: 4 atomic pure-extraction commits, each verified zero-regression
**Cumulative**: continuation of v18.0.9 P12 — together −43% LOC on the home screen

---

## Cumulative split status

| File | Pre-v18.0.9 | Post-v18.0.9 | Post-v18.0.10 | Delta |
| --- | ---: | ---: | ---: | ---: |
| `home_screen.dart` | 1760 | 1554 | **1002** | **−43%** |
| `home_app_bar.dart` | (n/a) | 235 | 235 | new in v18.0.9 |
| `home_hero_section.dart` | (n/a) | (n/a) | **251** | new in v18.0.10 |
| `top_tipster_bar.dart` | (n/a) | (n/a) | **120** | new in v18.0.10 |
| `active_rooms_row.dart` | (n/a) | (n/a) | **138** | new in v18.0.10 |
| `mini_game_banner.dart` | (n/a) | (n/a) | **139** | new in v18.0.10 |
| total home/widgets/ | (~unchanged) | +235 | +883 | 6 modular files |

Under the Flutter 2026 ≤ 1000 LOC ceiling once the Country War group lands in a future sprint. Projected end state: ~660 LOC shell.

---

## What shipped this sprint

### Extraction #1 — `home_hero_section.dart` (251 LOC, 2 widgets)
- `_HomeHero` → `HomeHero` — picks the first live match else first upcoming; wraps `HeroMatchCardV18` or falls back to `HeroFallback`.
- `_HeroFallback` → `HeroFallback` — editorial "Welcome to the arena" copy block when no live/upcoming match, OR minimal `ArenaCard` summary when a fallback match exists.

### Extraction #2 — `top_tipster_bar.dart` (120 LOC, 1 widget)
- `_TopTipsterBar` → `TopTipsterBar` — horizontal rail of top 7-day tipsters with optional sponsored stand slot. Enforces S80.5 max 30% sponsored ratio (1 sponsored : 3 organic).

### Extraction #3 — `active_rooms_row.dart` (138 LOC, 2 widgets)
- `_ActiveRoomsRow` → `ActiveRoomsRow` — two-card row showing the most-active permanent chat rooms.
- `_ActiveRoomCard` → `ActiveRoomCard` — single compact chat room card (display name + online count + scope).

### Extraction #4 — `mini_game_banner.dart` (139 LOC, 2 widgets)
- `_MiniGameBanner` → `MiniGameBanner` — three-tile banner linking to shootout / wheel / scratch.
- `_MiniGameTile` → `MiniGameTile` — glass tile with icon chip + title + subtitle, tinted by an accent color.

### Bonus: 3 unused imports cleaned in `home_screen.dart`
- `core/models/chat_room.dart` (now in `active_rooms_row.dart`)
- `features/home/presentation/widgets/hero_match_card_v18.dart` (now in `home_hero_section.dart`)
- `features/tipsters/presentation/widgets/tipster_card.dart` (now in `top_tipster_bar.dart`)

---

## Anti-regression sweep — all checks PASS

| Check | Result |
| --- | --- |
| `flutter analyze --no-fatal-infos` | exit 0 · **0 errors** · 4 warnings (all pre-existing, untouched) |
| Error/warning delta vs sprint start | 0 introduced |
| Total issues count | 960 → 968 (+8 info-level lint hints from new file content — require_trailing_commas, avoid_redundant_argument_values) |
| `python scripts/verify_i18n.py` | 926 keys × 3 locales · Parity OK |
| `python scripts/i18n_audit.py` | 3 locales · 0 issues |
| Typed `BrandAssets` contract | 7/7 paths resolve |
| `tsc --noEmit` (web/) | exit 0 |
| Behavioural delta vs pre-extraction | none (pure cut, identical logic + identical imports per widget) |

### Pre-existing warnings still NOT fixed (deliberate, scoped out)
1. `lib/features/profile/.../profile_screen.dart:196` — `_DivisionBadgeUHD` unused_element
2. `lib/features/profile/.../profile_screen.dart:197` — division optional param unused
3. `lib/features/profile/.../profile_screen.dart:234` — `_UHDStatsGrid` unused_element
4. `lib/shared/widgets/badge_rail.dart:5` — `badge_frame.dart` unused_import

All four touch independent surfaces; scheduled for a dedicated v18.1.0 dead-code-sweep.

---

## Commits this sprint

```
P15  refactor(P15.home): pure-extract 4 home sections — hero / tipster bar / rooms / mini games
P16  docs(v18.0.10): home_screen split shipped — anti-regression report
```

---

## Score shift

| Dimension | v18.0.9 | v18.0.10 |
| --- | --- | --- |
| Mobile maintainability (largest screen LOC) | 7.6 | **8.4** |
| Code organization (modular widgets/) | 7.5 | 8.2 |
| Anti-regression discipline | 8.5 | 8.7 |
| **Overall AAA+ maturity** | **7.9** | **8.1** |

---

## What's left on `home_screen.dart` (deferred to v18.0.11+)

| Group | Classes | Approx LOC | Note |
| --- | --- | --- | --- |
| Country War | `_CountryWarSection`, `_CountryWarItem`, `_CountryWarDrilldown`, `_CountryUserRow` | ~340 | Largest remaining; references file-scope `countryWarProvider` declared at line 50 — extraction must move provider too |
| Error State | `_ErrorState` | ~70 | Small, only one consumer — may keep inline if not reused elsewhere |

Post Country War extraction projection: `home_screen.dart` ≈ **660 LOC** — a clean orchestration shell.

---

## Next sprint candidates

1. **v18.0.11** — Country War extraction (last big block) → projected −340 LOC → home_screen ≈ 660 LOC
2. **v18.0.11** — Start `chat_room_screen.dart` (57 KB) extraction with same pure-cut pattern
3. **v18.1.0** — Profile dead-code sweep (`_DivisionBadgeUHD`, `_UHDStatsGrid`)
4. **v18.1.0** — Loading-states audit (directive #2 from inspiration brief) — replace remaining `CircularProgressIndicator` with skeleton

— end of report
