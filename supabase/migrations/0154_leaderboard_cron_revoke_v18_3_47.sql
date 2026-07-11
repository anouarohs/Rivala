-- ════════════════════════════════════════════════════════════════════════
-- 0154 — S104 P1 : le classement se calcule tout seul, et plus par DoS
-- ════════════════════════════════════════════════════════════════════════
-- Audit QA social C24/C25 : refresh_leaderboard_snapshots (0141) n'était
-- appelée par AUCUN cron/EF (le board « sacré » pouvait être vide au
-- launch) ET restait GRANT authenticated (héritage 0022) — n'importe quel
-- user pouvait forcer un recalcul coûteux en boucle (DoS).
-- pg_cron activé depuis 0088 ; pattern identique à 0142.

-- 1. Plus de recalcul client-déclenchable.
REVOKE EXECUTE ON FUNCTION refresh_leaderboard_snapshots(text)
  FROM authenticated, anon;

-- 2. Rafraîchissements planifiés (échelonnés hors pics ; le weekly avant
--    assign-leaderboard-stands qui LIT les snapshots).
SELECT cron.schedule(
  'leaderboard_refresh_weekly',
  '7 3 * * *',
  $$SELECT refresh_leaderboard_snapshots('weekly');$$
);

SELECT cron.schedule(
  'leaderboard_refresh_monthly',
  '17 3 * * *',
  $$SELECT refresh_leaderboard_snapshots('monthly');$$
);

SELECT cron.schedule(
  'leaderboard_refresh_global',
  '27 3 * * *',
  $$SELECT refresh_leaderboard_snapshots('global');$$
);

COMMENT ON FUNCTION refresh_leaderboard_snapshots(text) IS
  'v18.3.47 — service-role/cron only (REVOKE authenticated : DoS client). '
  'Recalcul quotidien 03:07/03:17/03:27 UTC via pg_cron (audit S104 C24-C25).';
