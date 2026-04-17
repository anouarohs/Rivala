# TODO List — Current State 2026-04-17

## ✅ DONE

### S0 — Bootstrap ✅
- [x] Monorepo structure, Next.js, Flutter skeleton, Supabase init

### P1 — Data Layer + Auth ✅
- [x] 43 tables (0003–0017), RLS on all, append-only enforced
- [x] 5 Edge Functions (cors, auth, api-football, sync-fixtures, sync-live-scores)
- [x] Flutter auth (OTP + Google), 4 onboarding screens

### P2 — Home + Live Feed ✅
- [x] Bottom nav (IndexedStack, 5 tabs)
- [x] Home screen, match cards, live section, blinking badge
- [x] Match detail with Realtime subscription

### P3 — Predictions + Coin Economy ✅
- [x] `debit_coins_for_prediction` PL/pgSQL RPC (SELECT FOR UPDATE)
- [x] `submit-prediction` Edge Function (lock check, atomic debit, UNIQUE guard)
- [x] Prediction sheet (4 types, stake 10-1000, booster ×1/×2/×3)
- [x] Coin balance Realtime stream in _CoinBadge
- [x] Disclaimer: coins are virtual, no cash-out

### P4 — Chat System ✅
- [x] Migration 0019: 27 permanent rooms seeded
- [x] ChatRoom + ChatMessage models
- [x] ChatRepository + ChatRoomNotifier (realtime, presence, reactions, optimistic delete)
- [x] RoomsScreen (grouped by category)
- [x] ChatRoomScreen (virtualized, reply, reactions bar, long-press menu, soft delete 2min, input 500 chars)
- [x] `moderate-message` Edge Function (Mistral + banned_keywords from DB + auto-mute + shadow ban)
- [x] `create-match-room` + `archive-match-room` Edge Functions

---

## ⏳ P5 — Tipsters + Leaderboard (NEXT)

### High Priority 🔴
- [ ] TipsterCard widget (avatar, win rate, tier badge, follow button)
- [ ] TipstersScreen (tabbed: Vérifiés / Top 7j / Top 30j / Tendances)
- [ ] LeaderboardScreen (weekly/monthly/all-time, division tiers, cursor pagination)
- [ ] Tipster follow/unfollow (tipster_follows, follower count)

### Medium Priority 🟡
- [ ] ProfileScreen (own predictions history, badges showcase, stats)
- [ ] Public tipster profile tab

---

## ⏳ P6 — Notifications + Push (future)

- [ ] FCM token registration (device_installations)
- [ ] Push for: prediction result, goal alert, tipster new pick
- [ ] Notification center screen

## ⏳ P7 — Badges + Missions (future)

- [ ] Badge award trigger (first pick, first win, etc.)
- [ ] Mission progress screen
- [ ] XP transaction history

## ⏳ P8 — IAP + Coin Packs (future)

- [ ] RevenueCat integration
- [ ] Coin pack purchase flow
- [ ] IAP receipt validation Edge Function

## ⏳ P9 — Stand / Sponsorship (future)

- [ ] Stand booking flow
- [ ] Sponsored pin display in chat
- [ ] Impression / click tracking

## ⏳ P10 — Admin Dashboard (future)

- [ ] Moderation queue
- [ ] User ban / shadow ban UI
- [ ] Signal performance dashboard

## Technical Debt

- `_repo._client` access in `ChatRoomNotifier.dispose()` — expose a `removeChannel` method on repo instead of accessing private field
- `_OnlinePill` shows chevron only (full presence not wired in list to avoid 30+ channels — acceptable for MVP)

## Bugs

None known.
