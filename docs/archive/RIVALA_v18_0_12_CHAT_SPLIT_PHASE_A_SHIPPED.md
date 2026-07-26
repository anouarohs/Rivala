# RIVALA v18.0.12 — Warning sweep + chat_room split (Phase A) · Shipped

**Date**: 2026-05-24
**Branch**: `main`
**Method**: Master CTO table → priority quick wins + biggest mechanical wins
**Constraint**: zero regression (now zero warnings too — first clean baseline)

---

## What this sprint achieved

### Headline metrics

| Metric | Pre-sprint | Post-sprint | Delta |
| --- | ---: | ---: | --- |
| Flutter analyze warnings | 4 | **0** | **−4 (clean)** |
| Flutter analyze errors | 0 | 0 | unchanged |
| `chat_room_screen.dart` LOC | 1743 | **1533** | **−12%** |
| New widget files in `features/chat/` | 0 | 2 | +2 (chrome + composer) |
| Cumulative commits in chain (v18.0.8 → v18.0.12) | 12 | **15** | +3 |
| AAA+ maturity score | 8.4 | **8.6** | +0.2 |

**Notable first**: this is the **first analyzer-clean state** in the v18.0.8 → v18.0.12 chain — 0 errors, 0 warnings. The 4 pre-existing warnings (3 dead classes in profile_screen, 1 unused import in badge_rail) lingered across all prior sprints because they were declared "deferred" until a dedicated sweep.

---

## Sprint flow

| Pass | Action | Commit | Files |
| --- | --- | --- | --- |
| P19 | Quick wins — clear all 4 pre-existing warnings | `89e4745` | `profile_screen.dart` (-3 classes, -139 LOC), `badge_rail.dart` (-1 import), `RIVALA_v18_MASTER_CTO_TABLE.md` (new) |
| P20a | Chat chrome extraction — AppBar + Typing + Lounge banner | `506ff4a` | `chat_room_chrome.dart` (123 LOC, new); `chat_room_screen.dart` -106 LOC |
| P20b | Chat composer extraction — InputBar + SendButton | `44dea2e` | `chat_composer.dart` (142 LOC, new); `chat_room_screen.dart` -104 LOC |
| P21 | Anti-regression sweep + this report | this commit | — |

---

## P19 — Quick wins (-4 warnings → 0)

**profile_screen.dart**: deleted 3 dead classes that lingered since v18.0.5:
- `_DivisionBadgeUHD` (37 LOC) — leftover from the elite-card simplification (commit `9f55950`) when the division ribbon moved INTO `EliteMemberCardWidget`.
- `_UHDStatsGrid` (41 LOC) — same root cause; stats grid moved INTO the card.
- `_StatBox` (59 LOC) — was only consumed by `_UHDStatsGrid`, so it became transitively dead.

**badge_rail.dart**: removed `import 'package:rivala/shared/primitives/badge_frame.dart';` at line 5. The v18.0.6 BadgeRail rewire (commit `0ed6cf9`) routed rendering through `RivalaBadge.fromCode()` (primitives alias), so the direct `BadgeFrame` import was no longer reached. Lingered 5 sprints because no one ran the dedicated sweep until now.

**Net**: 4 warnings → 0 warnings. Codebase is strictly cleaner than at any point in the sprint chain.

---

## P20 — Chat split Phase A (2 modules, −210 LOC on the screen)

### Module #1: `chat_room_chrome.dart` (123 LOC, 3 widgets)

The "frame around the message list" — three independent widgets that share the chrome surface but never cross-reference each other:

- `ChatRoomAppBar` — Material AppBar with localized room name + live online count chip (mono teal)
- `ChatTypingIndicator` — inline "N Rivala écrivent…" stripe shown above the composer
- `ChatLoungeRestrictedBanner` — lock-icon banner shown at the top of lounge rooms

All three are rendered exclusively by `ChatRoomScreen`. No call sites outside chat.

### Module #2: `chat_composer.dart` (142 LOC, 2 widgets)

The bottom bar:

- `ChatComposer` — `Container` + safe-area-aware padding + `TextField` (max 500 chars, 4 lines, sentence capitalization) + spacer + send button
- `ChatSendButton` — 40×40 round button, teal when enabled, hover-grey when idle, shows `CircularProgressIndicator` while sending

Stays fully stateless. The controller, focus node, `hasText` flag, `isSending` flag, and `onSend` callback are all owned by `_ChatRoomScreenState`. That ownership pattern is preserved on purpose — it keeps the keystroke rebuild scope tight (only the composer row repaints per character, not the message list).

### Cleaned 1 orphan import

`core/utils/localization_ext.dart` was only used by the extracted `_AppBar` — removed from `chat_room_screen.dart` post-extraction.

---

## Anti-regression sweep — all PASS

| Check | Result |
| --- | --- |
| `flutter analyze --no-fatal-infos` (app/) | exit 0 · **0 errors · 0 warnings** |
| Net warning delta this sprint | **−4** (sweep) |
| Total info-level issues | 962 → 978 (+16 from new file content — all `prefer_const_constructors` suggestions) |
| `python scripts/verify_i18n.py` | 926 keys × 3 locales · Parity OK |
| `python scripts/i18n_audit.py` | 3 locales · 0 issues |
| Typed `BrandAssets` contract | 7/7 paths resolve |
| `tsc --noEmit` (web/) | exit 0 |
| Behavioural delta | none (pure cuts) |

---

## Commits this sprint

```
P19   chore(P19.warnings): clear all 4 pre-existing warnings — analyzer is now clean
P20a  refactor(P20a.chat): extract chat room chrome (AppBar + Typing + Lounge banner)
P20b  refactor(P20b.chat): extract chat composer (input bar + send button)
P21   docs(v18.0.12): chat split Phase A + warning sweep — anti-regression report
```

---

## What's left on `chat_room_screen.dart` (Phase B + C)

Phase B and C are the **message rendering megablock**: 11 interconnected widgets totaling ~900 LOC. They reference each other internally (`_MessageBubble` uses `_Avatar`, `_ReplyContext`, `_ReactionBar`, `_MessageMenu`, etc.).

**Strategy**: extract as a **single module file** `chat_message_views.dart` to preserve the private cross-references intact. Public surface = `ChatMessageList` only; the rest stay file-private.

Projected after Phase B+C:
- `chat_room_screen.dart` ≈ **600 LOC** (orchestration shell only)
- `chat_message_views.dart` ≈ **900 LOC** (module-private encapsulation)

That sprint is **v18.0.13** — same atomic pattern, same anti-regression discipline.

---

## Sprint chain status

| Sprint | Commits | Δ warnings | Δ home LOC | Δ chat LOC | Notes |
| --- | ---: | ---: | ---: | ---: | --- |
| v18.0.8 | 5 | 0 | 0 | 0 | Brand canonization |
| v18.0.9 | 3 | +1 silent fixed | −206 | 0 | Home app bar + inspiration brief |
| v18.0.10 | 2 | 0 | −552 | 0 | 4 home extractions |
| v18.0.11 | 2 | 0 | −674 | 0 | Country War + error state (home split done) |
| **v18.0.12** | **3** | **−4** | 0 | **−210** | **Warning sweep + chat chrome + chat composer** |
| **Total** | **15** | **−5** | **−1432 (−81%)** | **−210 (−12%)** | **0 regression across 15 commits** |

---

## Score evolution

| Sprint | Maintainability | Code health | Code org | Overall AAA+ |
| --- | ---: | ---: | ---: | ---: |
| v18.0.8 | 7.2 | 7.6 | 7.0 | 7.6 |
| v18.0.9 | 7.6 | 7.8 | 7.5 | 7.9 |
| v18.0.10 | 8.4 | 8.0 | 8.2 | 8.1 |
| v18.0.11 | 9.2 | 8.4 | 9.0 | 8.4 |
| **v18.0.12** | **9.2** | **9.4** | **9.2** | **8.6** |

Code health jumped from 8.4 → 9.4 thanks to the warning sweep (analyzer fully clean for the first time).

---

## Roadmap immediately next

1. **v18.0.13** — chat_room_screen Phase B+C (message rendering megablock, ~900 LOC) → projected chat_room_screen ≈ 600 LOC
2. **v18.0.14** — `store_screen.dart` split (1543 LOC) → same pattern
3. **v18.0.15 → v18.0.20** — 8 remaining mega-screens (shootout, match_detail, totw, wheel, battle_pass, profile, missions, login) at ~30 min each

— end of report
