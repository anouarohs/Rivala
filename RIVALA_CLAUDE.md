# RIVALA_CLAUDE.md

Repo-truth operating guide for Rivala.

Last updated: 2026-05-09
Status owner: Claude Opus 4.7 (CTO autonomous mode)

If this file disagrees with committed code or migrations, the codebase wins
and this file must be updated in the same work cycle.

---

## 1. Current truth (verified 2026-05-09)

### 1.1 Repository and runtime

- Source repo: `C:\Users\Anouar Ohsain\Rivala`
- **Junction path (mandatory for `flutter test`)**: `C:\RivalaNoSpace`
- Flutter SDK pinned: `C:\RivalaNoSpace\flutter`
- Reason: a `package:objective_c` native-asset hook regression on Windows
  cannot resolve paths containing spaces. Use `C:\RivalaNoSpace\app` for
  every `flutter test` invocation. `flutter analyze` works from either path.

### 1.2 Repo snapshot

- Last pushed commit: `01f2f49` feat(S73.3) dynamic stand pricing
- Tracked files: ~472
- Migrations: **61** (0001 → 0061_dynamic_stand_pricing.sql)
- Edge Functions: **18** hors `_shared`
- Dart files in `app/lib`: **170+**
- Widget classes: **100+**
- Tests: **107/107 passing** via the junction
- i18n parity: **494 / 494 / 494** (en / fr / ar)
- `flutter analyze`: **0 issues**
- `python scripts/copy_audit.py`: clean
- `python scripts/copy_audit.py --asometa`: clean
- Analytics taxonomy: **67 events** typed (Dart constants + server CHECK)

### 1.3 Sprint state

- ✅ S65–S70 (D.2/D.3/E.*/F.*/G.1) — landed
- ✅ S72 Dopamine Layer (S72.0 → S72.7) — 6 migrations 0053-0058, 4 EFs
- 🟡 S73 Tipster Economy — **3 of 7 passes done**
  - ✅ S73.0 audit (commit 7473dee)
  - ✅ S73.1 XP track + leveling (commit b859786, migration 0059)
  - ✅ S73.2 Premium follow tiers + 30% kickback (commit aa1f3bb, migration
    0060, EF expire-follow-tiers)
  - ✅ S73.3 Dynamic stand pricing (commit 01f2f49, migration 0061, view
    v_effective_stand_price)
  - ▶ **Next: S73.4 Sponsored pick amplification**
  - ⏳ S73.5 Profile pin slots
  - ⏳ S73.6 Tipster of the Week
  - ⏳ S73.7 Closing
- ⏳ S74 Match Detail Polish (6 passes)
- ⏳ S75 Notification Choreography (4 passes)
- ⏳ S76 Onboarding Magic (5 passes)
- ⏳ S77 Performance + Crash Safety (6 passes)
- ⏳ S78 Pre-launch QA + Store Gate (7 passes)

### 1.4 Calendar cap

- Soft launch: **1 June 2026**
- Hard launch: **10 June 2026** (kickoff WC2026)

---

## 2. Non-negotiable repo truths

- Wallet column: `profiles.coins_balance`
- Recent form column: `profiles.recent_form`
- Current branch target for CI: `main`
- Public web pages: `/`, `/boost`, `/privacy`, `/terms`, `/support`
- Current profile history route: `/profile/picks`
- Bundle ID iOS: `app.rivala`
- Application ID Android: `app.rivala`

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
# 1
cd app && flutter analyze
# 2 — MUST run from junction on Windows
cd C:/RivalaNoSpace/app && C:/RivalaNoSpace/flutter/bin/flutter.bat test
# 3
python scripts/copy_audit.py
# 4
python scripts/copy_audit.py --asometa
```

All four must return zero issues. If one fails, revert the offending diff,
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
  - Ψ-04 / Ψ-08 / Ψ-19 / Ψ-21 / Ψ-23 etc. as relevant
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
   (DROP CONSTRAINT + ADD CONSTRAINT with the full list)
3. Bump the count assertion in `app/test/analytics_events_test.dart`
4. Add the domain to the allowed-set test if a new domain appears

### 6.2 Append-only ledger pattern
- Always `INSERT … RETURNING balance_after` after `UPDATE profiles SET
  coins_balance = coins_balance + …`
- Revoke `UPDATE, DELETE` from `authenticated, anon` on the ledger table
- Use `UNIQUE (user_id, reason, reference_id)` for idempotency
- Keep `metadata jsonb` for warehouse replay

### 6.3 SECURITY DEFINER RPC checklist
```sql
CREATE OR REPLACE FUNCTION rpc_v1(...)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
BEGIN
  IF v_user IS NULL THEN RETURN ...; END IF;
  -- self-only or ownership check
  -- lock profile row before debit
  SELECT coins_balance INTO ... FROM profiles WHERE id = v_user FOR UPDATE;
  -- check balance
  -- mutate
  -- return structured payload
END;
$$;

GRANT EXECUTE ON FUNCTION rpc_v1(...) TO authenticated;
```

### 6.4 Two-block migration when adding enum values
`ALTER TYPE … ADD VALUE` cannot be used in the same transaction as later
queries that reference the new value. Split into two blocks:

```sql
BEGIN;
DO $$ BEGIN ALTER TYPE coin_tx_reason ADD VALUE IF NOT EXISTS 'foo'; ...
COMMIT;

BEGIN;
-- now safe to INSERT with reason='foo'
COMMIT;
```

### 6.5 RTL-safe widget checklist (LAW-27)
- `EdgeInsetsDirectional.only(start:, end:)` — never `left:` or `right:`
- `AlignmentDirectional.centerStart` — never `Alignment.centerLeft`
- `Transform.flip(flipX: Directionality.of(context) == TextDirection.rtl)`
  for arrow icons
- Latin numerics inside RTL: wrap the digit-bearing `Text` in
  `Directionality(textDirection: ui.TextDirection.ltr, child: ...)`
- Verify visually with `flutter run` and locale set to AR before commit

### 6.6 Riverpod family with multi-arg key
Use a record type:
```dart
final standEffectivePriceProvider = FutureProvider.family
    .autoDispose<StandPricing?, ({String slotId, String duration})>(...)
```

### 6.7 Fire-and-forget analytics
```dart
void track(String event, {Map<String, dynamic>? props}) {
  unawaited(_insert(event, props));
}
```
Errors swallowed and logged to debug; analytics must never break a flow.

### 6.8 EOL normalization (Windows lint trap)
`flutter analyze` warns on missing trailing newline. Quick fix:
```powershell
python -c "
p='path/to/file.dart'
with open(p,'rb') as f: data=f.read()
data=data.rstrip(b'\r\n')+b'\n'
with open(p,'wb') as f: f.write(data)"
```

### 6.9 i18n key parity (LAW-13 + parity test)
Every new key must land in `en.json` AND `fr.json` AND `ar.json` in the same
commit. Run `python scripts/copy_audit.py` → must report identical counts
for all three locales.

### 6.10 Fallback contract for third-party data (LAW-30)
- Logos / images: `cached_network_image` with 7-day TTL on disk and an
  `errorWidget` fallback (default football crest)
- Names / odds: snapshot in our own table at the time of write
  (`predictions.odds_snapshot`)
- API timeout / 5xx: serve cache + alert Sentry, never show "API error"
  to the user

---

## 7. Sources of truth (priority order)

1. Committed code and migrations
2. This file (`RIVALA_CLAUDE.md`)
3. `docs/CHANGELOG.md` (Section 21 reports)
4. `docs/REPO_MAP.md` (refresh quarterly)
5. `docs/TIPSTER_ECONOMY_AUDIT.md`, `docs/DESIGN_V10_AUDIT.md`
6. `docs/SPRINT.md`, `docs/TODO.md`
7. The master directive v5 (RIVALA_S72_FINALE) — kept open during every
   pass, never paraphrased
8. Older reports and archived runtime notes

---

## 8. Human blockers tracking

Blockers gating store submission (28 May target):

| ID | Item | Critical |
|---|---|---|
| ✅ A | Apple Developer enrollment | done |
| ❌ C | **Supabase Pro EU + staging** | blocks 0053-0061 + 7 EFs |
| ❌ H | **App Store Connect IAP × 5** | blocks IAP iOS |
| ❌ I | **Google Play Billing IAP × 5** | blocks IAP Android |
| ❌ J | **FCM project + serverKey prod** | blocks push prod |
| ❌ K | Sentry DSN prod | blocks crash S77 |
| ❌ M | Screenshots Figma | blocks store listings |
| ❌ N | Privacy Policy + ToS hosted | blocks App Privacy panel |
| ❌ O | Apple Tax + Bank | blocks IAP revenue |
| ❌ P | Designer SVG logo final | blocks G.1 final |
| 🟡 B | Google Play Console | blocks Play submission |
| 🟡 D | API-Football Pro key | blocks fixtures prod |
| 🟡 E | Domains rivala.app/.co/.ma/.fr | blocks privacy/OG/deep |
| 🟡 F | Social handles @rivalaapp | marketing |
| 🟡 G | Stripe live keys | blocks stand bookings web |
| 🟡 L | Native AR speaker QA | tone calibration |
| 🟡 Q | 50-persona QA execution | gate S78 |

Every commit body that touches an affected feature must include a `HUMAN
ACTIONS pending` block listing the relevant blockers.

---

## 9. Calendar

- 2026-05-08 — directive v5 received
- 2026-05-09 — S73 in progress (3 of 7 passes done)
- 2026-05-28 — store submission deadline
- 2026-06-01 — soft launch
- 2026-06-10 — hard launch (WC2026 kickoff)
