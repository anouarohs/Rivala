# RIVALA_CLAUDE.md

Repo-truth operating guide for Rivala.

Last updated: 2026-05-13
Status owner: Claude Opus 4.6 (CTO autonomous mode)

If this file disagrees with committed code or migrations, the codebase wins
and this file must be updated in the same work cycle.

---

## 1. Current truth (verified 2026-05-13)

### 1.1 Repository and runtime

- Source repo: `C:\Users\Anouar Ohsain\Rivala`
- **Junction path (mandatory for `flutter test`)**: `C:\RivalaNoSpace`
- Flutter SDK pinned: `C:\RivalaNoSpace\flutter` (3.41.0)
- Reason: a `package:objective_c` native-asset hook regression on Windows
  cannot resolve paths containing spaces. Use `C:\RivalaNoSpace\app` for
  every `flutter test` invocation. `flutter analyze` works from either path.

### 1.2 Repo snapshot

- Last pushed commit: `c942ad3` (assets: placeholder PNGs)
- Tracked files: ~500
- Migrations: **70** (0001 → 0070_s74_env_fixes.sql)
- Edge Functions: **20** (19 + `_shared`)
- Dart files in `app/lib`: **191**
- Widget classes: **115+**
- Tests: **172/172 passing** via the junction
- i18n parity: **615 / 615 / 615** (en / fr / ar)
- `flutter analyze`: **0 errors** (19 info trailing commas)
- Analytics taxonomy: **84 events** typed (Dart constants + server CHECK)
- Dev seed: `supabase/seed.sql` (3 matches, stats, events, missions)

### 1.3 Sprint state

- ✅ S65–S70 — landed
- ✅ S71 Conversion + store readiness — landed
- ✅ S72 Dopamine Layer (S72.0 → S72.7) — landed
- ✅ S73 Tipster Economy (S73.0 → S73.7) — landed
- ✅ S74 Match Detail Polish (S74.1 → S74.7) — landed
  - S74.7: env stabilization + match feed contract + dev auth bypass
- ▶ **Next: S75 Notification Choreography** (4 passes)
- ⏳ S76 Onboarding Magic (5 passes)
- ⏳ S77 Performance + Crash Safety (6 passes)
- ⏳ S78 Pre-launch QA + Store Gate (7 passes)
- ⏳ S79 Marketing & SEO

### 1.4 Calendar cap

- Soft launch: **1 June 2026**
- Hard launch: **10 June 2026** (kickoff WC2026)

---

## 2. Non-negotiable repo truths

- Wallet column: `profiles.coins` (NOT coins_balance)
- Streak column: `profiles.streak_days` (NOT streak_count)
- Role enum: `user_role` values: `member`, `moderator`, `admin`, `founder`
- Division enum: `division_tier` values: `rookie`, `starter`, `captain`, `ultra`, `elite`, `legend`, `icon`
- Current branch target: `main`
- Public web pages: `/`, `/boost`, `/privacy`, `/terms`, `/support`
- Current profile history route: `/profile/picks`
- Bundle ID iOS: `app.rivala`
- Application ID Android: `app.rivala`
- Supabase local URL: `http://127.0.0.1:54321`
- Supabase local anon key: standard demo JWT (hardcoded in main.dart)
- Dev bypass: `dev@rivala.local` / `devpass123456` (creates real auth session)

---

## 3. Operating laws (LAW-01 to LAW-33, applied to every pass)

LAW-01 one-scope-one-commit · LAW-12 idempotency UNIQUE · LAW-13 copy audit
(no gambling) · LAW-22 idempotency keys · LAW-23 append-only ledger ·
LAW-26 prototype never wins over runtime · LAW-27 RTL first-class ·
LAW-28 every button works or hidden · LAW-29 null safety UI ·
LAW-30 third-party data cached + fallback · LAW-31 animations don't block
input · LAW-32 4 quality gates obligatoires · LAW-33 every feature ≥1
analytics event

---

## 4. Quality gates (LAW-32, run in order before every commit)

```sh
# 1 — analyze (0 errors required, info acceptable)
cd C:/RivalaNoSpace/app && C:/RivalaNoSpace/flutter/bin/flutter.bat analyze --no-pub
# 2 — tests (MUST run from junction on Windows)
cd C:/RivalaNoSpace/app && C:/RivalaNoSpace/flutter/bin/flutter.bat test
# 3 — copy audit (if scripts exist)
python scripts/copy_audit.py
# 4 — asometa (if scripts exist)
python scripts/copy_audit.py --asometa
```

All must return zero issues. If one fails, revert the offending diff,
fix, re-commit. Never commit-and-fix-later.

---

## 5. Closing report contract (Section 21)

Every commit body ends with this block. Never skip it.

```
#### Section 21 closing report

- Scope: <one sentence>
- Files: <count + tally>
- Quality gates: analyze 0, test N/N, copy_audit clean, asometa clean
- Veto check:
  - LAW-XX: explicit assertions
- Deferred: <each deferred item with reason and target sprint>
- HUMAN ACTIONS pending: [HUMAN-X] block list when relevant
```

---

## 6. Reusable patterns

### 6.1 Migration extension of analytics CHECK

Every pass that adds an analytics event must:

1. Add the const in `app/lib/core/analytics/analytics_events.dart`
2. Add the matching string in the migration's `analytics_events_event_name_check`
3. Bump the count assertion in `app/test/analytics_events_test.dart`

### 6.2 Append-only ledger pattern

- Always `INSERT … RETURNING balance_after` after `UPDATE profiles SET coins = coins + …`
- Revoke `UPDATE, DELETE` from `authenticated, anon` on the ledger table
- Use `UNIQUE (user_id, reason, reference_id)` for idempotency

### 6.3 SECURITY DEFINER RPC checklist

```sql
CREATE OR REPLACE FUNCTION rpc_v1(...)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $
DECLARE v_user uuid := auth.uid();
BEGIN
  IF v_user IS NULL THEN RETURN ...; END IF;
  SELECT coins INTO ... FROM profiles WHERE id = v_user FOR UPDATE;
  -- mutate + return
END; $;
GRANT EXECUTE ON FUNCTION rpc_v1(...) TO authenticated;
```

### 6.4 Two-block migration for enum values

`ALTER TYPE … ADD VALUE` cannot run in same transaction as queries using it.

### 6.5 RTL-safe widget checklist (LAW-27)

- `EdgeInsetsDirectional` — never `left:` or `right:`
- `AlignmentDirectional` — never `Alignment.centerLeft`
- Latin numerics in RTL: wrap in `Directionality(textDirection: ltr)`

### 6.6 Riverpod family with multi-arg key

Use a record type: `Provider.family<T, ({String a, int b})>`

### 6.7 Fire-and-forget analytics

```dart
void track(String event, {Map<String, dynamic>? props}) {
  unawaited(_insert(event, props));
}
```

### 6.8 i18n key parity

Every new key must land in `en.json` AND `fr.json` AND `ar.json` in same commit.

### 6.9 Match query contract

**NEVER** use `leagues!api_league_id(name, logo)` embed on matches.
League names are denormalized: `league_name_fr`, `league_name_en`, `league_name_ar`, `league_logo`.
**NEVER** select `minute` from matches (it doesn't exist — lives on `match_events`).
Use `_matchColumns` constant in `matches_repository.dart`.

### 6.10 Dev local testing

```sh
cd C:\RivalaNoSpace
supabase db reset          # applies migrations + seed.sql
cd app
flutter run -d chrome      # click "DEV: BYPASS LOGIN" on login screen
```

---

## 7. Sources of truth (priority order)

1. Committed code and migrations
2. This file (`RIVALA_CLAUDE.md`)
3. `docs/CHANGELOG.md` (Section 21 reports)
4. `docs/ROADMAP.md`
5. `docs/TODO.md`
6. `docs/AUDIT_S74_7_STABILIZATION.md`
7. `BOOTSTRAP.md`

---

## 8. Human blockers tracking

| ID  | Item                           | Status     | Critical                                   |
| --- | ------------------------------ | ---------- | ------------------------------------------ |
| A   | Apple Developer enrollment     | 🟡 pending | blocks S78                                 |
| B   | Google Play Console enrollment | 🟡 pending | blocks S78                                 |
| C   | Supabase Pro EU + staging      | ❌         | blocks prod deploy                         |
| D   | API-Football Pro key           | 🟡         | blocks fixtures prod                       |
| E   | Domains rivala.app             | 🟡         | blocks deep links                          |
| H   | App Store Connect IAP × 5      | ❌         | blocks IAP iOS                             |
| I   | Google Play Billing IAP × 5    | ❌         | blocks IAP Android                         |
| J   | FCM project + serverKey prod   | ❌         | blocks push prod (S75 needs this for prod) |
| K   | Sentry DSN prod                | ❌         | blocks crash monitoring (S77)              |
| L   | Native AR speaker QA           | 🟡         | tone calibration                           |
| M   | Screenshots Figma              | ❌         | blocks store listings                      |
| N   | Privacy Policy + ToS hosted    | ❌         | blocks App Privacy                         |
| O   | Apple Tax + Bank               | ❌         | blocks IAP revenue                         |
| Q   | 50-persona QA execution        | ⏳         | gate S78                                   |

---

## 9. Calendar

- 2026-05-09 — S74 closed
- 2026-05-13 — S74.7 stabilization landed, S75 starting
- 2026-05-14 — S75 target completion
- 2026-05-15 → 17 — S76 Onboarding
- 2026-05-18 → 20 — S77 Perf
- 2026-05-21 → 22 — S78 QA + Store
- 2026-05-23 → 27 — S79 Marketing
- 2026-06-01 — Soft launch
- 2026-06-10 — Hard launch (WC2026 kickoff)
