# RIVALA v18.1.7 — RLS Perf Index Audit (post-chain)

**Date:** 2026-05-25
**Owner:** Anouar (CTO mode)
**Sprint:** v18.1.7
**Migration:** `supabase/migrations/0119_rls_perf_indexes_v18_1_7.sql`
**Risk class:** Zero — additive CREATE INDEX IF NOT EXISTS only.

---

## TL;DR

Audited every `CREATE POLICY` clause across migrations 0080..0118 (post the
0079 perf audit) and identified **2 real gaps** + **10 already-optimal tables**.

| Status | Table | Column | Fix |
|---|---|---|---|
| 🔴 GAP | `chat_cooldown_bypasses` | `gifted_by` | partial idx (WHERE NOT NULL) |
| 🔴 GAP | `referrals` | `referrer_id` WHERE `completed_at IS NOT NULL` | partial idx |
| ✅ OK | `eula_acceptances` | `user_id` | served by PRIMARY KEY (left-prefix) |
| ✅ OK | `ef_rate_limit_state` | `user_id` | served by composite PK |
| ✅ OK | `chat_rate_limit_state` | `user_id` | served by PRIMARY KEY |
| ✅ OK | `user_export_requests` | `user_id` | idx_user_export_requests_user |
| ✅ OK | `leaderboard_stands` | `ends_at` | idx_leaderboard_stands_active |
| ✅ OK | `partner_stand_contracts` | `status, ends_at` | idx_partner_contracts_status |
| ✅ OK | `user_battle_pass` | `user_id` | idx_user_bp_user |
| ✅ OK | `battle_passes` | `is_active` | tiny catalog, seq scan optimal |
| ✅ OK | `match_pp` | `user_id` | idx_match_pp_user |
| ✅ OK | `mining_blocks` | `user_id` | idx_mining_blocks_user |

**Net:** 2 indexes added. 1024 analyze infos unchanged (no Dart change).

---

## Method

A real audit checks 3 things in order — anything else is cargo cult:

1. **Does an RLS policy reference the column?**
   Grep `CREATE POLICY ... USING / WITH CHECK` across all migrations and
   list every column appearing inside the predicate.

2. **Is that column indexable through ANY existing index?**
   This includes the implicit PRIMARY KEY B-tree, which Postgres CAN
   left-prefix scan. `PRIMARY KEY (user_id, endpoint)` serves a query
   that filters only on `user_id` — no extra index needed.

3. **Is there an actual query hitting the table that benefits?**
   No point indexing a table that's only ever read by background jobs
   running once a day. Cross-check `app/lib/**/repository*` for the
   query pattern that justifies the index.

Steps 1 and 2 alone would have produced a 4-index migration. Step 3
eliminated 2 of those 4 as redundant.

---

## Findings

### 🔴 GAP-1 — `chat_cooldown_bypasses.gifted_by`

**Policy (0094):**
```sql
USING (user_id = auth.uid() OR gifted_by = auth.uid())
```

**Existing indexes:**
- `idx_chat_bypasses_user_active (user_id, expires_at DESC) WHERE refunded = FALSE`
- `idx_chat_bypasses_user_recent (user_id, created_at DESC)`

Both lead with `user_id`. The OR-branch on `gifted_by` is **not
indexable** today. Postgres falls back to a seq scan whenever the RLS
filter must touch the gifted_by branch.

**Live query path:** `chat_cooldown_bypass_repository.dart` lists all
bypasses for the active user — when they were either the buyer OR a
recipient. Cardinality is currently low (~hundreds of gifts) but scales
with premium adoption.

**Fix:**
```sql
CREATE INDEX IF NOT EXISTS idx_chat_bypasses_gifted_by
  ON chat_cooldown_bypasses (gifted_by)
  WHERE gifted_by IS NOT NULL;
```
Partial WHERE keeps the index tiny since `gifted_by` is NULLable.

### 🔴 GAP-2 — `referrals` completed-only

**Live query (v18.1.3 ReferralLeaderboardCard):**
```dart
supabase.from('referrals')
  .select('referrer_id, reward_referrer, profiles!referrals_referrer_id_fkey(...)')
  .not('completed_at', 'is', null)
  .limit(500);
```

**Existing indexes:**
- `idx_ref_referrer (referrer_id, status, created_at DESC)` — cannot
  help because the leaderboard does NOT filter by `referrer_id`; it
  aggregates across all users to find top 5.
- `idx_ref_code (referral_code)` — for code lookup only.
- `idx_referrals_referrer / idx_referrals_referee` (from 0079) — same
  limitation.

Today this leaderboard query seq-scans the whole `referrals` table.

**Fix:**
```sql
CREATE INDEX IF NOT EXISTS idx_referrals_completed_referrer
  ON referrals (referrer_id)
  WHERE completed_at IS NOT NULL;
```

Bonus: the same partial index also serves `myReferralStatsProvider`'s
`WHERE referrer_id = :me AND completed_at IS NOT NULL` count.

---

## Already-Optimal Tables (verified, no action)

For each table I confirmed the leading column of an index (or PRIMARY KEY)
matches the RLS predicate column. PostgreSQL B-tree left-prefix rule
means a composite PK serves the partial-key query.

| Table | RLS predicate | Why already OK |
|---|---|---|
| `eula_acceptances` | `user_id = auth.uid()` | `PRIMARY KEY (user_id)` |
| `ef_rate_limit_state` | `user_id = auth.uid()` | `PRIMARY KEY (user_id, endpoint)` (left-prefix) |
| `chat_rate_limit_state` | `user_id = auth.uid()` | `PRIMARY KEY (user_id)` |
| `user_export_requests` | `auth.uid() = user_id` | `idx_user_export_requests_user (user_id, …)` |
| `leaderboard_stands` | `ends_at > now()` | `idx_leaderboard_stands_active` |
| `partner_stand_contracts` | `status = 'active' AND ends_at > now()` | `idx_partner_contracts_status` |
| `user_battle_pass` | `user_id = auth.uid()` | `idx_user_bp_user` |
| `battle_passes` / `battle_pass_tiers` | `is_active` / `true` | Catalog tables, ~10 rows total, seq scan optimal |
| `match_pp` | `user_id = auth.uid()` | `idx_match_pp_user` |
| `mining_blocks` | `user_id = auth.uid()` | `idx_mining_blocks_user` |

---

## Deferred — v18.1.8 (separate sprint)

Per `0084_rls_audit_pass.sql` header:

> "Call sites that benefit most from `(select auth.uid())` wrapping
>  will be touched in a follow-up sprint per-feature."

That subselect wrap turns a per-row `auth.uid()` call into a single
InitPlan execution Postgres can cache for the query. Per Supabase docs
this yields **100x–1000x** speedup on queries against >10k rows.

Why not shipped here:
- Requires `DROP POLICY ... CREATE POLICY ...` — replacement, not
  additive — which takes an AccessExclusive lock briefly.
- Touches every user-owned table (~40 policies). Deserves its own
  migration with a documented downtime window even if measured in ms.
- Should be paired with a benchmark (pg_stat_statements before/after)
  so we can prove the perf delta in the post-mortem.

Queued as GAP-09 in the master CTO table v2.

---

## Verification post-apply

1. Run Supabase advisor:
   ```
   mcp__supabase__get_advisors(type: "performance")
   ```
   Expect zero "unindexed_foreign_keys" or seq-scan warnings on the
   `chat_cooldown_bypasses.gifted_by` and `referrals.referrer_id` columns.

2. Watch p95 metrics for the next 7 days:
   - `/profile` (referral leaderboard query)
   - `/chat` (gift bypass list)

   Expected: ~0ms change at current volume; measurable drop once
   `referrals` table crosses ~10k completed rows (current: ~few hundred).

3. Re-grep `EXPLAIN ANALYZE` plans on staging to confirm the new
   indexes are picked up. (Bitmap Index Scan instead of Seq Scan.)

---

## Sources cited

- Supabase RLS performance guide:
  https://supabase.com/docs/guides/database/postgres/row-level-security
- PostgreSQL B-tree left-prefix rule:
  https://www.postgresql.org/docs/current/indexes-multicolumn.html
- v18.1.4 skills scrap:
  `docs/RIVALA_v18_MASTER_CTO_TABLE_V2.md` (skills section)
- Prior audit: `supabase/migrations/0079_perf_index_audit.sql`
- Prior RLS pass: `supabase/migrations/0084_rls_audit_pass.sql`
