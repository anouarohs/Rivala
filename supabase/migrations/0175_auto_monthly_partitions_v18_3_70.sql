-- ════════════════════════════════════════════════════════════════════════
-- 0175 — Les partitions mensuelles se créent toutes seules (v18.3.70)
-- ════════════════════════════════════════════════════════════════════════
-- MESURÉ le 2026-08-09. Sept tables du schéma sont `PARTITION BY RANGE
-- (created_at)`. Six d'entre elles ont pour dernière partition :
--
--     FOR VALUES FROM ('2026-07-01') TO ('2026-08-01')
--
-- Nous sommes le 9 août. Depuis huit jours, toute insertion dans ces six
-- tables lève :
--
--     no partition of relation "..." found for row
--
-- Ce n'est pas une dégradation silencieuse : c'est une ERREUR. Les chemins
-- concernés échouent, maintenant :
--
--   · activity_events      → le fil d'activité de l'Arène (0024 y insère
--                            sur un quiz parfait)
--   · match_events         → les événements de match en direct
--   · profile_views        → les vues de profil
--   · stand_clicks         → \
--   · stand_impressions    →  }  les trois compteurs des stands tipsters,
--   · external_link_clicks → /   c'est-à-dire la mesure du revenu B2B
--
-- `chat_messages` est le seul à couvrir août : `0008_chat.sql` en avait
-- déclaré QUATRE d'emblée là où les autres tables en déclaraient trois. Il
-- n'est donc pas cassé — il mourra le 1er septembre. Le cœur social du
-- produit tient debout aujourd'hui grâce à un mois d'écart dans un fichier
-- écrit il y a longtemps, pas grâce à une règle. C'est précisément le motif à
-- corriger : ce n'est pas d'une partition de plus qu'on a besoin, c'est de ne
-- plus jamais avoir à y penser.
--
-- Aucun mécanisme de création automatique n'existe : ni `pg_partman`, ni
-- fonction maison, ni tâche cron. Les partitions ont été écrites à la main
-- dans les migrations, trois mois d'avance, en mai. L'échéance est arrivée.
--
-- ── Le correctif est STRUCTUREL, le rattrapage vient avec ──────────────
-- Une fonction qui garantit N mois d'avance pour TOUTE table partitionnée
-- par plage sur une colonne temporelle, plus une tâche quotidienne qui
-- l'appelle. Le rattrapage d'août n'est qu'un effet de bord de son premier
-- appel.
--
-- Trois choix de conception, chacun contre une panne précise :
--
--   · La liste des tables est DÉCOUVERTE dans `pg_partitioned_table`, jamais
--     codée en dur. Une huitième table partitionnée créée demain sera
--     couverte sans que personne y pense — or c'est précisément « penser à y
--     penser » qui a échoué ici.
--
--   · Trois mois d'avance, et la tâche tourne TOUS LES JOURS. Mensuel le 1er
--     serait fragile : un échec ce jour-là et on est de nouveau en panne.
--     Quotidien + trois mois de marge, il faudrait ~90 échecs consécutifs
--     pour revenir au point de départ. La fonction ne fait rien quand tout
--     existe déjà, donc l'exécution quotidienne ne coûte rien.
--
--   · Seules les tables partitionnées par plage sur date/timestamp sont
--     traitées. Une table partitionnée par plage sur un entier recevrait
--     sinon des bornes de dates absurdes.
--
-- LAW-06 : append-only. Uniquement des ajouts ; aucune migration éditée,
-- aucune partition existante touchée (`IF NOT EXISTS` partout).
-- ════════════════════════════════════════════════════════════════════════

CREATE OR REPLACE FUNCTION ensure_monthly_partitions(p_months_ahead int DEFAULT 3)
RETURNS int
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  r          record;
  m          int;
  v_start    date;
  v_end      date;
  v_name     text;
  v_created  int := 0;
BEGIN
  FOR r IN
    SELECT c.relname AS parent
      FROM pg_partitioned_table p
      JOIN pg_class     c ON c.oid = p.partrelid
      JOIN pg_namespace n ON n.oid = c.relnamespace
      JOIN pg_attribute a ON a.attrelid = p.partrelid
                         AND a.attnum   = p.partattrs[0]
     WHERE n.nspname = 'public'
       AND p.partstrat = 'r'                    -- RANGE uniquement
       AND a.atttypid::regtype::text IN (        -- ... sur une colonne temporelle
             'date', 'timestamp without time zone', 'timestamp with time zone'
           )
  LOOP
    FOR m IN 0 .. GREATEST(p_months_ahead, 0) LOOP
      v_start := (date_trunc('month', (now() AT TIME ZONE 'UTC'))
                  + make_interval(months => m))::date;
      v_end   := (v_start + interval '1 month')::date;
      v_name  := format('%s_%s', r.parent, to_char(v_start, 'YYYY_MM'));

      -- `IF NOT EXISTS` sur CREATE TABLE ne suffirait pas : la commande
      -- echouerait quand meme si une partition CHEVAUCHANTE existe sous un
      -- autre nom. On teste donc le nom, et on laisse le CREATE porter sa
      -- propre garde.
      IF NOT EXISTS (
        SELECT 1 FROM pg_class pc
          JOIN pg_namespace pn ON pn.oid = pc.relnamespace
         WHERE pn.nspname = 'public' AND pc.relname = v_name
      ) THEN
        EXECUTE format(
          'CREATE TABLE IF NOT EXISTS public.%I '
          'PARTITION OF public.%I FOR VALUES FROM (%L) TO (%L)',
          v_name, r.parent, v_start, v_end
        );
        v_created := v_created + 1;
        RAISE NOTICE 'partition creee: % [% -> %)', v_name, v_start, v_end;
      END IF;
    END LOOP;
  END LOOP;

  RETURN v_created;
END;
$$;

REVOKE ALL ON FUNCTION ensure_monthly_partitions(int)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION ensure_monthly_partitions(int) TO service_role;

COMMENT ON FUNCTION ensure_monthly_partitions(int) IS
  '0175 - garantit N mois de partitions mensuelles d''avance pour TOUTE table '
  'du schema public partitionnee par plage sur une colonne temporelle. La '
  'liste est decouverte dans pg_partitioned_table, jamais codee en dur : une '
  'table partitionnee ajoutee plus tard est couverte sans intervention. '
  'Idempotente, sans effet quand tout existe deja.';

-- ── Rattrapage immédiat ──────────────────────────────────────────────────
-- Premier appel : il crée le mois courant (août, manquant depuis 8 jours sur
-- six tables) et les trois suivants. Les six tables cassées repartent ici.
DO $$
DECLARE
  v_n int;
BEGIN
  v_n := ensure_monthly_partitions(3);
  RAISE NOTICE '0175: % partition(s) creee(s) au rattrapage', v_n;
END $$;

-- ── La tâche quotidienne ─────────────────────────────────────────────────
-- `cron.schedule` NE REMPLACE PAS un job de même nom (noté dans 0088) : on
-- désinscrit d'abord. L'échec est avalé, car un premier déploiement n'a rien
-- à désinscrire.
DO $$
BEGIN
  PERFORM cron.unschedule('ensure-monthly-partitions');
EXCEPTION WHEN OTHERS THEN
  NULL;
END $$;

SELECT cron.schedule(
  'ensure-monthly-partitions',
  '7 3 * * *',                                  -- tous les jours a 03h07 UTC
  $$ SELECT ensure_monthly_partitions(3); $$
);
