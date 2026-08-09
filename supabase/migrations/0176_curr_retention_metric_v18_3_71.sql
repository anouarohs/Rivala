-- ════════════════════════════════════════════════════════════════════════
-- 0176 — CURR : la probabilité qu'un actif d'aujourd'hui revienne demain
-- ════════════════════════════════════════════════════════════════════════
-- Rivala mesure des coins, des divisions, des séries — et rien qui dise si
-- les gens reviennent. C'est la seule chose qui décide si le produit vit.
--
-- Duolingo appelle ça le CURR (Current User Retention Rate) et le décrit
-- comme la métrique qui « influence les DAU CINQ FOIS plus que n'importe
-- quelle autre ». Ils la préfèrent au DAU parce que le DAU est un résultat,
-- pas un levier : on ne peut pas « faire du DAU », on peut faire revenir
-- quelqu'un demain.
--
--     CURR(j) = |actifs le jour j ET le jour j+1| / |actifs le jour j|
--
-- ── La source ──────────────────────────────────────────────────────────
-- `analytics_events` (0052) : alimentée par 29 fichiers Dart et 3 fonctions
-- Edge, avec `user_id`, `occurred_at`, et un `event_name` contraint. Elle
-- porte déjà l'index qu'il faut — `idx_events_user_time (user_id,
-- occurred_at DESC)` — donc cette métrique ne coûte aucun index de plus.
--
-- On ne prend PAS `profiles.last_login_at` : cette colonne ne garde que la
-- DERNIÈRE visite, elle n'a pas d'historique. Et pas `daily_claims` non
-- plus : elle ne voit que les joueurs qui réclament leur bonus, donc elle
-- mesurerait la rétention des seuls joueurs déjà fidèles — le biais exact
-- qui fait qu'une métrique de rétention rassure au lieu d'informer.
--
-- ── Le piège, et pourquoi il est traité explicitement ──────────────────
-- Pour connaître CURR(j) il faut que le jour j+1 soit TERMINÉ. Si on inclut
-- hier, son j+1 est aujourd'hui, qui est incomplet : on compte une fraction
-- de journée contre une journée entière, et la courbe plonge sur ses deux
-- derniers points. C'est l'erreur classique des tableaux de rétention — on
-- croit voir un décrochage, on ne voit que le bord de la fenêtre.
--
-- La fonction s'arrête donc à `current_date - 2`, le dernier jour dont le
-- lendemain est révolu. Mieux vaut deux points de moins qu'un faux signal
-- d'alarme récurrent.
--
-- ── Ce que la fonction ne fait PAS ─────────────────────────────────────
-- Elle ne segmente pas (par pays, par plateforme, par ancienneté). C'est
-- volontaire : la première version d'une métrique doit être une SEULE
-- courbe qu'on regarde tous les jours. La segmentation vient quand la
-- courbe a un comportement à expliquer.
--
-- Elle ne définit pas non plus « actif » autrement que « a émis au moins un
-- événement ». C'est le bon défaut : toute définition plus fine (a posé un
-- prono, a ouvert 30 s) est un choix produit qui mérite d'être pris en
-- regardant la courbe simple d'abord.
--
-- LAW-06 : append-only, ajout pur.
-- ════════════════════════════════════════════════════════════════════════

CREATE OR REPLACE FUNCTION get_curr(p_days int DEFAULT 30)
RETURNS TABLE (
  day       date,
  actives   int,
  returned  int,
  curr      numeric
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  WITH active_days AS (
    -- Un utilisateur, un jour : `DISTINCT` écrase les 200 événements d'une
    -- même session. Sans ça on mesurerait le bavardage du client, pas la
    -- présence des gens.
    SELECT DISTINCT
           user_id,
           (occurred_at AT TIME ZONE 'UTC')::date AS d
      FROM analytics_events
     WHERE user_id IS NOT NULL
       -- `date - int` plutôt qu'un `interval` : on reste en arithmétique de
       -- DATES, sans passer par un timestamp intermédiaire dont le fuseau
       -- déplacerait silencieusement la borne d'une heure.
       --
       -- On remonte UN jour plus loin que la fenêtre publiée : le jour le
       -- plus ancien affiché a besoin de son lendemain dans l'ensemble pour
       -- que sa jointure trouve quelque chose.
       AND occurred_at >= ((now() AT TIME ZONE 'UTC')::date
                           - (GREATEST(p_days, 1) + 2))
  )
  SELECT a.d                                            AS day,
         count(*)::int                                  AS actives,
         count(b.user_id)::int                          AS returned,
         round(count(b.user_id)::numeric
               / NULLIF(count(*), 0), 4)                AS curr
    FROM active_days a
    LEFT JOIN active_days b
      ON  b.user_id = a.user_id
      AND b.d       = a.d + 1
   -- Bord de fenêtre : on ne publie que les jours dont le LENDEMAIN est
   -- révolu. Voir l'en-tête — c'est ce qui évite la fausse chute finale,
   -- celle qu'on prend pour un décrochage produit alors que c'est le bord
   -- du tableau.
   WHERE a.d BETWEEN ((now() AT TIME ZONE 'UTC')::date - 1 - GREATEST(p_days, 1))
                 AND ((now() AT TIME ZONE 'UTC')::date - 2)
   GROUP BY a.d
   ORDER BY a.d;
$$;

REVOKE ALL ON FUNCTION get_curr(int) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION get_curr(int) TO service_role;

COMMENT ON FUNCTION get_curr(int) IS
  '0176 - CURR quotidien : part des actifs du jour j qui sont encore actifs '
  'le jour j+1, sur analytics_events. S''arrete a current_date - 2, seul '
  'dernier jour dont le lendemain est revolu — inclure hier ferait plonger '
  'la courbe sur un jour incomplet. Lecture service_role uniquement, comme '
  'le reste de analytics_events (0052).';

-- ── Le chiffre unique, pour un coup d'oeil ───────────────────────────────
-- La série quotidienne sert à voir une tendance ; celle-ci sert à répondre
-- « ça va, ou pas ? ». Moyenne PONDÉRÉE par le nombre d'actifs, pas moyenne
-- des taux : sans ça, un mardi creux à 3 utilisateurs pèserait autant qu'un
-- samedi de derby à 3 000.
CREATE OR REPLACE FUNCTION get_curr_summary(p_days int DEFAULT 30)
RETURNS json
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT json_build_object(
    'window_days',    GREATEST(p_days, 1),
    'days_measured',  count(*),
    'actives_total',  COALESCE(sum(actives), 0),
    'returned_total', COALESCE(sum(returned), 0),
    'curr',           CASE WHEN COALESCE(sum(actives), 0) = 0 THEN NULL
                           ELSE round(sum(returned)::numeric
                                      / sum(actives), 4) END,
    'last_day',       max(day)
  )
  FROM get_curr(p_days);
$$;

REVOKE ALL ON FUNCTION get_curr_summary(int) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION get_curr_summary(int) TO service_role;

COMMENT ON FUNCTION get_curr_summary(int) IS
  '0176 - CURR agrege sur la fenetre, pondere par le nombre d''actifs (et non '
  'moyenne des taux quotidiens, qui donnerait le meme poids a un mardi creux '
  'qu''a un samedi de derby). Rend NULL plutot que 0 quand il n''y a aucune '
  'donnee — une absence de mesure n''est pas une retention nulle.';
