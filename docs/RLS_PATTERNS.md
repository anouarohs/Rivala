# Rivala — RLS Patterns Reference

Generated 2026-05-16 — D7.001 / D7.002 / D7.003 / D7.007 / D7.010.

Every public-schema table in the Rivala database **must** have RLS
enabled unless explicitly listed in the exemption block of
`supabase/migrations/0084_rls_audit_pass.sql`. This document catalogs
the canonical patterns we use, in order of precedence.

The CI assertion at the bottom of migration `0084` fails if a new
table ships without RLS and without being added to the exemption list.

## Pattern 1 — Owner-only

The dominant pattern. Used for any table that stores per-user state
(picks, streaks, missions, IAP receipts, etc.).

```sql
ALTER TABLE my_table ENABLE ROW LEVEL SECURITY;

CREATE POLICY "mt_select_self" ON my_table
  FOR SELECT USING ((select auth.uid()) = user_id);

CREATE POLICY "mt_insert_self" ON my_table
  FOR INSERT WITH CHECK ((select auth.uid()) = user_id);

CREATE POLICY "mt_update_self" ON my_table
  FOR UPDATE USING ((select auth.uid()) = user_id)
  WITH CHECK ((select auth.uid()) = user_id);

-- Append-only? Then revoke DELETE.
REVOKE DELETE ON my_table FROM authenticated, anon;
```

**Why `(select auth.uid())` and not `auth.uid()` directly?** Postgres
caches a function call inside a `SELECT` subquery once per query; the
bare call is re-evaluated per-row on large scans. Performance gap is
~30% on hot queries with thousands of rows. See
https://supabase.com/docs/guides/database/postgres/row-level-security#performance

## Pattern 2 — Public read, authenticated write

Used by `chat_messages`, `predictions` (when `is_public = true`),
`tipster_profiles`, etc.

```sql
CREATE POLICY "mt_select_public" ON my_table
  FOR SELECT USING (is_public = true OR (select auth.uid()) = user_id);

CREATE POLICY "mt_insert_self" ON my_table
  FOR INSERT WITH CHECK ((select auth.uid()) = user_id);
```

## Pattern 3 — Service role only

Used for ledger / audit tables (`audit_logs`, `coin_transactions`,
`coin_drops`). Do not grant any policy to `anon` or `authenticated` —
service_role bypasses RLS by default.

```sql
ALTER TABLE my_table ENABLE ROW LEVEL SECURITY;
-- No policies. Service role writes via Edge Functions.
REVOKE ALL ON my_table FROM authenticated, anon;
```

## Pattern 4 — Admin role check

Used by moderation tooling. Wrap the role check in a SECURITY DEFINER
function so the policy stays clean.

```sql
CREATE OR REPLACE FUNCTION is_admin()
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM profiles
    WHERE id = (select auth.uid())
      AND role IN ('founder', 'admin')
  );
$$;

CREATE POLICY "mt_admin_full_access" ON my_table
  FOR ALL USING (is_admin())
  WITH CHECK (is_admin());
```

## Pattern 5 — Team / group membership

Use a SECURITY DEFINER membership function to avoid policy joins
that explode plan time.

```sql
CREATE OR REPLACE FUNCTION is_room_member(room_id_in uuid)
RETURNS boolean
LANGUAGE sql SECURITY DEFINER STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM chat_room_members
    WHERE room_id = room_id_in
      AND user_id = (select auth.uid())
  );
$$;

CREATE POLICY "msg_select_member" ON chat_messages
  FOR SELECT USING (is_room_member(room_id));
```

## Anti-patterns

- ❌ `auth.uid() = user_id` (no select wrapping) — costs ~30% on hot rows.
- ❌ Joining on `profiles` inside a policy WHERE clause — slow at scale.
- ❌ Using `auth.role()` inside policies for fine-grained checks — opaque,
  prefer a `profiles.role` column with a SECURITY DEFINER helper.
- ❌ Granting ALL policies on user-owned tables — use scoped per-action.
- ❌ Forgetting `WITH CHECK` on UPDATE policies — lets users mutate
  their `user_id` to someone else's id.

## Migration etiquette

1. Every new table gets `ALTER TABLE ... ENABLE ROW LEVEL SECURITY;`
   in the same migration as `CREATE TABLE`. Never two migrations.
2. Test the policy at apply time with a `DO $$ ... $$` block that
   inserts a row and asserts the expected RLS behavior, OR ship a
   companion test in `supabase/tests/<migration>.sql`.
3. Index every column referenced by a `USING` clause. Pair with
   migration `0079_perf_index_audit.sql`.
4. Document the access matrix in a top-of-file comment:
   `-- READ: owner only. INSERT: owner only. UPDATE: --. DELETE: --.`

## Verification checklist (run before launch)

- `SELECT tablename FROM pg_tables WHERE schemaname='public' AND rowsecurity=false;`
  → must equal exemption list in migration 0084.
- `SELECT polrelid::regclass, polname, pg_get_expr(polqual, polrelid)
FROM pg_policy WHERE pg_get_expr(polqual, polrelid) LIKE '%auth.uid()%'
AND pg_get_expr(polqual, polrelid) NOT LIKE '%(select auth.uid())%';`
  → catches policies that are missing the `(select ...)` wrapping.
- Run `EXPLAIN ANALYZE` on the top 5 hot queries from
  `pg_stat_statements` and verify plans use index scans, not seq scans
  triggered by RLS evaluation.
