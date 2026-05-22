-- v17 — Cron schedule for assign-leaderboard-stands EF.
--
-- Runs every Monday at 00:01 UTC. Computes the previous week's winners
-- and INSERTs them into leaderboard_stands so the home / chat /
-- leaderboard surfaces feature them for the new 7-day window.
--
-- Idempotency: the EF itself uses ON CONFLICT (slot_id, week_start)
-- DO NOTHING so manual re-runs and cron retries are safe.
--
-- Prerequisite: pg_cron + pg_net extensions (already enabled in 0088).

CREATE OR REPLACE FUNCTION call_assign_leaderboard_stands()
RETURNS void
LANGUAGE plpgsql
AS $$
DECLARE
  v_url text;
BEGIN
  -- Replace YOUR_PROJECT_REF with the actual Supabase project ref at
  -- deploy time (same convention as 0088 keep_warm_ef).
  v_url := 'https://YOUR_PROJECT_REF.functions.supabase.co/assign-leaderboard-stands';
  PERFORM net.http_post(
    url := v_url,
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'X-Cron-Source', 'assign-leaderboard-stands'
    ),
    body := '{}'::jsonb
  );
END;
$$;

COMMENT ON FUNCTION call_assign_leaderboard_stands() IS
  'v17 - Cron-only HTTP wrapper for the assign-leaderboard-stands EF.';

DO $$
BEGIN
  PERFORM cron.unschedule('assign-leaderboard-stands-weekly');
EXCEPTION WHEN OTHERS THEN NULL;
END $$;

SELECT cron.schedule(
  'assign-leaderboard-stands-weekly',
  '1 0 * * 1', -- Monday 00:01 UTC
  $$ SELECT call_assign_leaderboard_stands(); $$
);

COMMENT ON EXTENSION pg_cron IS
  'pg_cron schedule for v17 leaderboard rotation: Monday 00:01 UTC weekly.';
