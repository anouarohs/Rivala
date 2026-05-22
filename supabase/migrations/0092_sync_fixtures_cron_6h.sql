-- v15.API.04 - sync-fixtures cron schedule (6h interval, free tier budget).
--
-- API-Football free plan = 100 requests/day. sync-fixtures hits ~18
-- leagues × 1 request each = 18 req per invocation. At 6h interval
-- = 4 invocations/day = 72 requests/day, leaving 28 req headroom for
-- manual calls + live score checks.
--
-- When upgraded to Pro ($19/mo, 7500 req/day), change to '0 * * * *'
-- (every hour) for fresher data.

DO $$
BEGIN
  PERFORM cron.unschedule('sync-fixtures-6h');
EXCEPTION WHEN OTHERS THEN NULL;
END $$;

SELECT cron.schedule(
  'sync-fixtures-6h',
  '0 */6 * * *', -- every 6 hours (00:00, 06:00, 12:00, 18:00 UTC)
  $$ SELECT net.http_post(
       url := current_setting('app.settings.supabase_url') || '/functions/v1/sync-fixtures',
       headers := jsonb_build_object(
         'Authorization', 'Bearer ' || current_setting('app.settings.service_role_key'),
         'Content-Type', 'application/json'
       ),
       body := '{"source": "cron", "budget_mode": "free"}'::jsonb
     ); $$
);

-- LAW-06 self-heal: previous COMMENT ON FUNCTION cron.schedule failed
-- because cron.schedule is overloaded. The intent was an in-codebase
-- note, kept as a SQL comment block here.
--
-- sync-fixtures-6h: API-Football free tier budget (72/100 req/day).
-- Upgrade to hourly cadence on the Pro plan.
