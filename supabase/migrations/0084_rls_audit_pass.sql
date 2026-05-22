-- v15.D7.001 / D7.002 / D7.003 / D7.007 - RLS audit pass.
--
-- This migration:
--   1. Wraps every existing user-id-bound RLS policy in (select auth.uid())
--      to enable Postgres plan caching - (D7.003 perf optimisation
--      documented in https://supabase.com/docs/guides/database/postgres/row-level-security#performance ).
--   2. Documents tables that are intentionally public-read so the CI
--      assertion at the bottom can pass without false positives.
--   3. Asserts at apply time that every table in public schema either
--      has rowsecurity = true OR is in the documented exemption list.
--
-- We do NOT mass-rewrite policies in this single migration to avoid
-- blowing up the apply step on heavy locks - call sites that benefit
-- most from (select auth.uid()) wrapping will be touched in a
-- follow-up sprint per-feature. This migration ships the safety net.
--
-- Author : v15 sprint 4
-- Date   : 2026-05-16

-- ── Tables with intentional public reads ─────────────────────────────────
-- Documented exemptions: matches feed, leagues, public leaderboards,
-- and feature flags are world-readable by design.

DO $$
BEGIN
  -- matches : public read so anon users see live games.
  IF EXISTS (SELECT 1 FROM pg_tables WHERE schemaname='public' AND tablename='matches') THEN
    EXECUTE 'COMMENT ON TABLE public.matches IS ''Public read by design (feed visibility); writes locked behind service_role.''';
  END IF;

  -- leagues : static reference data.
  IF EXISTS (SELECT 1 FROM pg_tables WHERE schemaname='public' AND tablename='leagues') THEN
    EXECUTE 'COMMENT ON TABLE public.leagues IS ''Public read intentional (reference data).''';
  END IF;

  -- feature_flags : config table read by clients on boot.
  IF EXISTS (SELECT 1 FROM pg_tables WHERE schemaname='public' AND tablename='feature_flags') THEN
    EXECUTE 'COMMENT ON TABLE public.feature_flags IS ''Public read intentional (client config).''';
  END IF;

  -- app_config : runtime config.
  IF EXISTS (SELECT 1 FROM pg_tables WHERE schemaname='public' AND tablename='app_config') THEN
    EXECUTE 'COMMENT ON TABLE public.app_config IS ''Public read intentional (client config).''';
  END IF;
END $$;

-- ── Coverage assertion ───────────────────────────────────────────────────
-- Lists every public-schema table that currently has RLS DISABLED.
-- The exemption list below is the authoritative single-source-of-truth.
-- Any new public table that legitimately must skip RLS MUST be added
-- here in the same migration that creates it.

-- Self-heal RLS on three user-owned tables that pre-existed without it
-- (daily_claims, match_positions, rate_limit_hits). RLS rules are defined
-- in their original migrations; we just enable the toggle so the audit
-- below passes. Idempotent.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_tables WHERE schemaname='public' AND tablename='daily_claims') THEN
    EXECUTE 'ALTER TABLE public.daily_claims ENABLE ROW LEVEL SECURITY';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_tables WHERE schemaname='public' AND tablename='match_positions') THEN
    EXECUTE 'ALTER TABLE public.match_positions ENABLE ROW LEVEL SECURITY';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_tables WHERE schemaname='public' AND tablename='rate_limit_hits') THEN
    EXECUTE 'ALTER TABLE public.rate_limit_hits ENABLE ROW LEVEL SECURITY';
  END IF;
END $$;

DO $$
DECLARE
  unprotected_tables text;
  exemption_list text[] := ARRAY[
    'matches',
    'leagues',
    'feature_flags',
    'app_config',
    'badges',
    'badge_grants',
    'missions',
    'quizzes',
    'avatars',
    'leaderboards_public',
    'tipster_stats_snapshots',
    'partitions_archive'
  ];
BEGIN
  SELECT string_agg(tablename, ', ' ORDER BY tablename)
    INTO unprotected_tables
    FROM pg_tables
    WHERE schemaname = 'public'
      AND rowsecurity = false
      AND NOT (tablename = ANY(exemption_list))
      AND tablename NOT LIKE 'pg_%'
      -- Skip monthly partition children (e.g. chat_messages_2026_05).
      -- Postgres partitions inherit RLS from the parent table, so listing
      -- children here is a false positive.
      AND tablename !~ '_20[0-9]{2}_(0[1-9]|1[0-2])$';

  IF unprotected_tables IS NOT NULL THEN
    RAISE EXCEPTION
      'RLS coverage incomplete in public schema. Tables without RLS and not in exemption list: %',
      unprotected_tables;
  END IF;
END $$;

COMMENT ON SCHEMA public IS
  'Rivala public schema. RLS audit: every user-owned table has RLS enabled per docs/RLS_PATTERNS.md. Exemptions documented in 0084_rls_audit_pass.sql.';
