-- ════════════════════════════════════════════════════════════════════════
-- 0178 — Quatre fonctions Edge n'avaient d'ordonnanceur que dans un
--        commentaire (v18.3.73)
-- ════════════════════════════════════════════════════════════════════════
-- MESURÉ le 2026-08-09 sur les 177 migrations. Quatorze tâches `pg_cron`
-- sont déclarées. AUCUNE ne règle les pronostics.
--
-- ── Le plus grave : le cœur skill ne boucle jamais ─────────────────────
-- Vérifié dans les trois directions avant de conclure :
--
--   1. Aucun `cron.schedule` ne vise `settle-predictions`.
--   2. Le SEUL déclencheur sur `matches` est `update_matches_updated_at`
--      (0001:115) — un horodatage, rien qui règle.
--   3. `sync-live-scores` DÉTECTE la fin du match (`new_status ===
--      "finished"`, index.ts:164) mais n'enchaîne pas.
--
-- Et `settle_prediction_v3`, la fonction de règlement en vigueur, n'a qu'un
-- seul appelant dans tout le dépôt : `settle-predictions/index.ts:108`.
--
-- Donc : un match se termine, et rien ne le règle. Les pronostics restent
-- `pending` indéfiniment. Pas de gains versés, pas d'XP, pas de mouvement au
-- classement, pas de signal de trust score. Le pilier « prédiction + tipster
-- + classement » — celui que la doctrine appelle sacré — ne termine jamais
-- sa boucle.
--
-- L'ironie est mesurable : un cron garde `submit-prediction` AU CHAUD toutes
-- les 2 minutes (0088), pour qu'un joueur puisse poser un prono sans latence.
-- Rien ne le règle ensuite.
--
-- ── Les trois autres orphelines ────────────────────────────────────────
-- Chacune DOCUMENTE son planning en tête de fichier. Aucune ne l'a jamais eu.
--
--   · `expire-follow-tiers`  → « 0 0 * * * » (index.ts:9-10)
--     `expire_follow_tiers_v1()` (0060) n'est jamais appelée : les abonnements
--     tipster payants ne retombent JAMAIS en `free`. Une fuite de revenu à
--     l'envers — on continue de servir ce qui n'est plus payé.
--
--   · `totw-cron` → deux modes, via `?mode=` (index.ts:5-21)
--       « 0 23 * * 0 » → nominate   ·   « 0 0 * * 4 » → close
--     Sans eux : ni nomination, ni clôture, ni badge de Tipster de la
--     semaine — et la page web `/totw/[year]/[week]` sert un 404.
--
--   · `archive-match-room` → aucun planning documenté. NON ordonnancée ici :
--     je ne devine pas une fréquence. À trancher séparément, en sachant ce
--     qu'archiver veut dire pour un salon.
--
-- ── Le plafond de débit, dit plutôt que découvert ──────────────────────
-- `settle-predictions` balaye avec `.limit(100)` (index.ts:62). Un passage
-- règle donc au plus 100 pronostics. À `*/5`, cela fait 28 800 par jour —
-- large au lancement, mais ce n'est PAS infini. Le jour où un derby produit
-- plus de 100 pronostics à régler en 5 minutes, l'arriéré s'accumule
-- silencieusement. C'est un seuil à surveiller, pas un défaut à corriger
-- maintenant : augmenter la limite sans mesurer le coût d'un passage serait
-- échanger une panne connue contre une panne inconnue.
--
-- ── Deux collisions de minute, dont une que j'ai causée ────────────────
-- `ensure-monthly-partitions` (0175, la mienne) et `leaderboard_refresh_weekly`
-- (0154) tournent toutes deux à 03:07. Ce n'est pas fatal — pg_cron les
-- exécute en parallèle — mais deux tâches lourdes au même instant sur une
-- petite instance, c'est un pic évitable. La mienne se décale à 03:41.
--
-- LAW-06 : append-only. Ajouts purs et re-planification par
-- `unschedule` + `schedule` ; aucune migration éditée.
-- ════════════════════════════════════════════════════════════════════════

-- ── Enveloppe générique ──────────────────────────────────────────────────
-- Le dépôt a jusqu'ici écrit une enveloppe PAR fonction
-- (`call_assign_leaderboard_stands`, `call_reactivation_push_cron`…). À
-- quatre tâches d'un coup, la répétition coûterait plus qu'elle ne clarifie.
-- Celle-ci réutilise les helpers de `0168` — donc elle hérite du même
-- comportement : si `app.settings.supabase_url` ou `…service_role_key`
-- manquent, elle LÈVE au lieu d'appeler un hôte factice en silence.
CREATE OR REPLACE FUNCTION call_edge_cron(p_path text, p_source text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
BEGIN
  PERFORM net.http_post(
    url     := app_edge_base_url() || p_path,
    headers := app_edge_auth_headers(p_source),
    body    := '{}'::jsonb
  );
END;
$$;

REVOKE ALL ON FUNCTION call_edge_cron(text, text) FROM PUBLIC, anon, authenticated;

COMMENT ON FUNCTION call_edge_cron(text, text) IS
  '0178 - enveloppe generique d''appel d''une Edge Function depuis pg_cron. '
  'Reutilise app_edge_base_url() et app_edge_auth_headers() de 0168, donc '
  'leve bruyamment si les reglages app.settings.* ne sont pas poses.';

-- ── 1. Le règlement des pronostics ───────────────────────────────────────
DO $$ BEGIN PERFORM cron.unschedule('settle-predictions-5min');
EXCEPTION WHEN OTHERS THEN NULL; END $$;

SELECT cron.schedule(
  'settle-predictions-5min',
  '*/5 * * * *',
  $$ SELECT call_edge_cron('settle-predictions', 'cron-settle'); $$
);

-- ── 2. L'expiration des paliers d'abonnement tipster ─────────────────────
DO $$ BEGIN PERFORM cron.unschedule('expire-follow-tiers-daily');
EXCEPTION WHEN OTHERS THEN NULL; END $$;

SELECT cron.schedule(
  'expire-follow-tiers-daily',
  '0 0 * * *',
  $$ SELECT call_edge_cron('expire-follow-tiers', 'cron-follow-tiers'); $$
);

-- ── 3. Tipster de la semaine : nomination, puis clôture ──────────────────
-- Les deux expressions et les deux modes viennent de l'en-tête de
-- `totw-cron/index.ts` (l.8-21) — on ordonnance ce que la fonction dit
-- attendre, on ne l'invente pas.
DO $$ BEGIN PERFORM cron.unschedule('totw-nominate-weekly');
EXCEPTION WHEN OTHERS THEN NULL; END $$;

SELECT cron.schedule(
  'totw-nominate-weekly',
  '0 23 * * 0',
  $$ SELECT call_edge_cron('totw-cron?mode=nominate', 'cron-totw'); $$
);

DO $$ BEGIN PERFORM cron.unschedule('totw-close-weekly');
EXCEPTION WHEN OTHERS THEN NULL; END $$;

SELECT cron.schedule(
  'totw-close-weekly',
  '0 0 * * 4',
  $$ SELECT call_edge_cron('totw-cron?mode=close', 'cron-totw'); $$
);

-- ── 4. Décalage de ma propre tâche, pour libérer 03:07 ───────────────────
DO $$ BEGIN PERFORM cron.unschedule('ensure-monthly-partitions');
EXCEPTION WHEN OTHERS THEN NULL; END $$;

SELECT cron.schedule(
  'ensure-monthly-partitions',
  '41 3 * * *',
  $$ SELECT ensure_monthly_partitions(3); $$
);
