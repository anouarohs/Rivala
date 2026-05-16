-- v15.D5.043 - Edge Function keep-warm cron jobs.
--
-- Supabase Edge Functions cold-start when idle ~30s. For hot paths
-- during live matches the cold start adds 100-300ms latency on the
-- first request, breaking the realtime feel. This migration registers
-- pg_cron jobs that ping the hot EFs every 60-90 seconds during
-- match windows.
--
-- Idempotency: pg_cron.schedule does NOT replace existing jobs of the
-- same name, so we DROP first.

-- Prerequisites: pg_cron + pg_net extensions enabled.
CREATE EXTENSION IF NOT EXISTS pg_cron WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS pg_net WITH SCHEMA extensions;

-- ── Keep-warm helper ─────────────────────────────────────────────────
-- POSTs to the EF's HTTPS endpoint with a no-op JSON body. The EF
-- short-circuits on empty body and returns 200 quickly; the round-trip
-- is enough to keep the runtime container alive.

CREATE OR REPLACE FUNCTION keep_warm_ef(fn_name text)
RETURNS void
LANGUAGE plpgsql
AS $$
DECLARE
  v_url text;
BEGIN
  -- Replace YOUR_PROJECT_REF with the actual Supabase project ref at
  -- deploy time. The COMMENT below is the single instruction.
  v_url := 'https://YOUR_PROJECT_REF.functions.supabase.co/' || fn_name;
  PERFORM net.http_post(
    url := v_url,
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'X-Keep-Warm', 'true'
    ),
    body := '{}'::jsonb
  );
END;
$$;

COMMENT ON FUNCTION keep_warm_ef(text) IS
  'D5.043 - hits an EF endpoint with a no-op POST to prevent cold start.';

-- ── Schedule ─────────────────────────────────────────────────────────
-- Reschedule on every apply (idempotent).

DO $$
BEGIN
  PERFORM cron.unschedule('keep-warm-submit-prediction');
EXCEPTION WHEN OTHERS THEN NULL;
END $$;

SELECT cron.schedule(
  'keep-warm-submit-prediction',
  '*/2 * * * *', -- every 2 minutes
  $$ SELECT keep_warm_ef('submit-prediction'); $$
);

DO $$
BEGIN
  PERFORM cron.unschedule('keep-warm-coin-drop-broadcast');
EXCEPTION WHEN OTHERS THEN NULL;
END $$;

SELECT cron.schedule(
  'keep-warm-coin-drop-broadcast',
  '* * * * *', -- every minute
  $$ SELECT keep_warm_ef('coin-drop-broadcast'); $$
);

DO $$
BEGIN
  PERFORM cron.unschedule('keep-warm-match-goal-broadcast');
EXCEPTION WHEN OTHERS THEN NULL;
END $$;

SELECT cron.schedule(
  'keep-warm-match-goal-broadcast',
  '* * * * *',
  $$ SELECT keep_warm_ef('match-goal-broadcast'); $$
);

-- ── Idempotency keys daily sweep (D7.015) ─────────────────────────────

DO $$
BEGIN
  PERFORM cron.unschedule('idempotency-keys-sweep');
EXCEPTION WHEN OTHERS THEN NULL;
END $$;

SELECT cron.schedule(
  'idempotency-keys-sweep',
  '0 4 * * *', -- 04:00 UTC daily
  $$ DELETE FROM public.idempotency_keys
       WHERE created_at < now() - interval '24 hours'; $$
);

COMMENT ON SCHEMA public IS
  'Rivala public schema. RLS audit: every user-owned table has RLS enabled per docs/RLS_PATTERNS.md. EF keep-warm + idempotency sweep crons in 0088_ef_keep_warm_cron.sql.';
