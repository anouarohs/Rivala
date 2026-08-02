-- 0168 — Les trois enveloppes de cron cessent d'appeler un hôte qui n'existe pas.
--
-- ## Ce qui était cassé
--
-- Trois fonctions construisaient leur URL à partir d'un GABARIT jamais
-- rempli :
--
--     v_url := 'https://YOUR_PROJECT_REF.functions.supabase.co/' || fn_name;
--
-- avec, en commentaire, « Replace YOUR_PROJECT_REF at deploy time ». Cette
-- instruction n'a jamais été exécutée — et elle est INEXÉCUTABLE : les
-- migrations sont append-only (LAW-06), donc remplacer la chaîne dans un
-- fichier déjà livré n'est pas une option. Une consigne qu'on ne peut pas
-- suivre n'est pas une consigne, c'est une dette déguisée.
--
-- Second défaut, indépendant du premier et tout aussi bloquant : aucune des
-- trois n'envoyait d'en-tête `Authorization`. Or les cinq fonctions Edge
-- visées ont `verify_jwt = true` (déclaré pour `coin-drop-broadcast` et
-- `match-goal-broadcast`, par défaut pour `assign-leaderboard-stands` et
-- `reactivation-push-cron`). Même avec la bonne URL, elles répondaient 401.
--
-- Autrement dit : `keep_warm_ef` ne gardait rien au chaud, les stands de
-- classement n'étaient jamais assignés le lundi, et le cron de réactivation
-- n'a jamais envoyé un seul push. Le tout en silence — `net.http_post` est
-- asynchrone et ne remonte pas l'échec à l'appelant.
--
-- ## Le patron existait déjà
--
-- `0092_sync_fixtures_cron_6h.sql:21-23` fait exactement ce qu'il faut :
--
--     url := current_setting('app.settings.supabase_url') || '/functions/v1/…'
--     headers := … 'Bearer ' || current_setting('app.settings.service_role_key')
--
-- Le détail qui pique : `0105` et `0113` sont POSTÉRIEURES à `0092`. Le bon
-- patron était disponible et deux migrations l'ont ignoré. C'est pour ça
-- que `audit_migrations.py` apprend le motif dans le même lot — un patron
-- qui n'est pas outillé se re-perd.
--
-- ## Pourquoi un helper plutôt que trois copies
--
-- `app_edge_base_url()` centralise la lecture ET l'échec. `current_setting`
-- sans second argument lève « unrecognized configuration parameter », un
-- message qui n'aide personne à 4 h du matin ; avec `true` il rend NULL et
-- l'on repart poster dans le vide. Ici on lève une erreur qui DIT quoi
-- faire. Un cron qui échoue bruyamment se répare ; un cron qui poste dans
-- le vide se découvre des mois plus tard.

-- ── Le socle : la base d'URL, lue une fois, vérifiée ─────────────────────

CREATE OR REPLACE FUNCTION app_edge_base_url()
RETURNS text
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
  v_base text;
BEGIN
  v_base := current_setting('app.settings.supabase_url', true);
  IF v_base IS NULL OR btrim(v_base) = '' THEN
    RAISE EXCEPTION
      'app.settings.supabase_url is not set — les crons ne peuvent pas '
      'joindre les Edge Functions. Poser: ALTER DATABASE postgres SET '
      '"app.settings.supabase_url" = ''https://<project-ref>.supabase.co'';';
  END IF;
  RETURN rtrim(v_base, '/') || '/functions/v1/';
END;
$$;

COMMENT ON FUNCTION app_edge_base_url() IS
  '0168 - base URL des Edge Functions, lue depuis app.settings.supabase_url. '
  'Leve une erreur explicite si le reglage manque, au lieu de laisser les '
  'crons poster vers un hote inexistant.';

CREATE OR REPLACE FUNCTION app_edge_auth_headers(p_source text)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
  v_key text;
BEGIN
  v_key := current_setting('app.settings.service_role_key', true);
  IF v_key IS NULL OR btrim(v_key) = '' THEN
    RAISE EXCEPTION
      'app.settings.service_role_key is not set — les Edge Functions ciblees '
      'ont verify_jwt = true et repondront 401.';
  END IF;
  RETURN jsonb_build_object(
    'Content-Type', 'application/json',
    'Authorization', 'Bearer ' || v_key,
    'X-Cron-Source', p_source
  );
END;
$$;

COMMENT ON FUNCTION app_edge_auth_headers(text) IS
  '0168 - en-tetes d''appel des Edge Functions depuis pg_cron, Authorization '
  'comprise. Les 3 enveloppes de cron ne l''envoyaient pas alors que toutes '
  'leurs cibles ont verify_jwt = true.';

-- ── 0088 : keep-warm ─────────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION keep_warm_ef(fn_name text)
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
  PERFORM net.http_post(
    url := app_edge_base_url() || fn_name,
    headers := app_edge_auth_headers('keep-warm') || jsonb_build_object(
      'X-Keep-Warm', 'true'
    ),
    body := '{}'::jsonb
  );
END;
$$;

COMMENT ON FUNCTION keep_warm_ef(text) IS
  'D5.043 - hits an EF endpoint with a no-op POST to prevent cold start. '
  '0168: URL reelle + Authorization (l''hote etait un gabarit, et les cibles '
  'ont verify_jwt = true).';

-- ── 0105 : assignation hebdomadaire des stands de classement ─────────────

CREATE OR REPLACE FUNCTION call_assign_leaderboard_stands()
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
  PERFORM net.http_post(
    url := app_edge_base_url() || 'assign-leaderboard-stands',
    headers := app_edge_auth_headers('assign-leaderboard-stands'),
    body := '{}'::jsonb
  );
END;
$$;

COMMENT ON FUNCTION call_assign_leaderboard_stands() IS
  'v17 - Cron-only HTTP wrapper for the assign-leaderboard-stands EF. '
  '0168: URL reelle + Authorization.';

-- ── 0113 : cron de réactivation (push) ───────────────────────────────────

CREATE OR REPLACE FUNCTION call_reactivation_push_cron()
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
  PERFORM net.http_post(
    url := app_edge_base_url() || 'reactivation-push-cron',
    headers := app_edge_auth_headers('reactivation-push-cron'),
    body := '{}'::jsonb
  );
END;
$$;

COMMENT ON FUNCTION call_reactivation_push_cron() IS
  'v17 P0-6 - Cron-only HTTP wrapper for reactivation-push-cron EF. '
  '0168: URL reelle + Authorization — ce cron n''avait jamais pu envoyer un '
  'seul push.';
