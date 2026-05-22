-- Migration 0113: pg_cron schedule for reactivation-push-cron EF
--
-- Runs every 30 minutes. The EF queries last_login_at windows
-- (H+18 and D+3) and dispatches localized push.
--
-- LAW-22 idempotency: notifications.type = `reactivation_<variant>_<date>`
-- prevents double-sends within the same day.
--
-- Replace YOUR_PROJECT_REF at deploy time (BLOCKED-HUMAIN-14 for prod URL).

CREATE OR REPLACE FUNCTION call_reactivation_push_cron()
RETURNS void
LANGUAGE plpgsql
AS $$
DECLARE
  v_url text;
BEGIN
  v_url := 'https://YOUR_PROJECT_REF.functions.supabase.co/reactivation-push-cron';
  PERFORM net.http_post(
    url := v_url,
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'X-Cron-Source', 'reactivation-push-cron'
    ),
    body := '{}'::jsonb
  );
END;
$$;

COMMENT ON FUNCTION call_reactivation_push_cron() IS
  'v17 P0-6 - Cron-only HTTP wrapper for reactivation-push-cron EF.';

DO $$
BEGIN
  PERFORM cron.unschedule('reactivation-push-30min');
EXCEPTION WHEN OTHERS THEN NULL;
END $$;

SELECT cron.schedule(
  'reactivation-push-30min',
  '*/30 * * * *',
  $$ SELECT call_reactivation_push_cron(); $$
);
