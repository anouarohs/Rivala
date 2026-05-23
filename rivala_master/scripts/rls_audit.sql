-- RIVALA — RLS Audit Script (PASSE P07 helper)
-- Run against the Supabase database to identify tables without RLS enabled
-- 
-- Usage: psql -h db.xxx.supabase.co -U postgres -d postgres -f scripts/rls_audit.sql
-- Or in Supabase SQL Editor (cloud / local).

\echo '=== 1. Tables in public schema WITHOUT RLS enabled ==='
\echo 'Each of these must either have RLS enabled or be a justified public view.'
\echo ''

SELECT
    t.schemaname,
    t.tablename,
    c.relrowsecurity AS rls_enabled,
    CASE WHEN c.relrowsecurity THEN '✅' ELSE '❌ FIX' END AS status
FROM pg_tables t
JOIN pg_class c ON c.relname = t.tablename
JOIN pg_namespace n ON n.oid = c.relnamespace AND n.nspname = t.schemaname
WHERE t.schemaname = 'public'
  AND c.relkind = 'r'
ORDER BY c.relrowsecurity ASC, t.tablename;

\echo ''
\echo '=== 2. Tables with RLS enabled but ZERO policies ==='
\echo 'These tables block ALL access by default (potentially intended, verify).'
\echo ''

SELECT
    n.nspname AS schema,
    c.relname AS table,
    COUNT(p.polname) AS policy_count
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
LEFT JOIN pg_policy p ON p.polrelid = c.oid
WHERE c.relrowsecurity = true
  AND c.relkind = 'r'
  AND n.nspname = 'public'
GROUP BY n.nspname, c.relname
HAVING COUNT(p.polname) = 0
ORDER BY c.relname;

\echo ''
\echo '=== 3. Policy summary per table ==='
\echo ''

SELECT
    n.nspname AS schema,
    c.relname AS table,
    p.polname AS policy,
    CASE p.polcmd
        WHEN 'r' THEN 'SELECT'
        WHEN 'a' THEN 'INSERT'
        WHEN 'w' THEN 'UPDATE'
        WHEN 'd' THEN 'DELETE'
        WHEN '*' THEN 'ALL'
    END AS command,
    array_to_string(p.polroles::regrole[], ',') AS roles,
    pg_get_expr(p.polqual, p.polrelid) AS using_expr,
    pg_get_expr(p.polwithcheck, p.polrelid) AS with_check_expr
FROM pg_policy p
JOIN pg_class c ON c.oid = p.polrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public'
ORDER BY c.relname, p.polname;

\echo ''
\echo '=== 4. Functions with SECURITY DEFINER (high-privilege paths) ==='
\echo 'Each must validate auth.uid() or equivalent inside the function body.'
\echo ''

SELECT
    n.nspname AS schema,
    p.proname AS function,
    pg_get_function_arguments(p.oid) AS args,
    CASE WHEN p.prosecdef THEN 'DEFINER ⚠' ELSE 'INVOKER' END AS security
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'public'
  AND p.prosecdef = true
ORDER BY p.proname;

\echo ''
\echo '=== 5. Indexes summary (look for missing indexes on FK columns) ==='
\echo ''

SELECT
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

\echo ''
\echo '=== 6. Verify expected indexes from migration 0115 ==='
\echo ''

SELECT
    'chat_messages(user_id)' AS expected_index,
    EXISTS(SELECT 1 FROM pg_indexes WHERE schemaname='public' AND tablename='chat_messages' AND indexdef LIKE '%user_id%') AS present
UNION ALL
SELECT
    'chat_reactions(user_id)',
    EXISTS(SELECT 1 FROM pg_indexes WHERE schemaname='public' AND tablename='chat_reactions' AND indexdef LIKE '%user_id%')
UNION ALL
SELECT
    'feature_flags(key)',
    EXISTS(SELECT 1 FROM pg_indexes WHERE schemaname='public' AND tablename='feature_flags' AND indexdef LIKE '%key%');

\echo ''
\echo '=== 7. Anonymous role exposure check ==='
\echo 'Tables that are readable by anon role (should be very few).'
\echo ''

SELECT DISTINCT
    c.relname AS table_or_view,
    p.polname,
    pg_get_expr(p.polqual, p.polrelid) AS using_expr
FROM pg_policy p
JOIN pg_class c ON c.oid = p.polrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public'
  AND 'anon'::regrole = ANY(p.polroles::regrole[])
ORDER BY c.relname;

\echo ''
\echo '=== Audit complete. Document findings in docs/RLS_POLICIES_AUDIT.md ==='
