-- ════════════════════════════════════════════════════════════════════════
-- 0179 — `anon` pouvait régler ses propres pronostics (v18.3.75)
-- ════════════════════════════════════════════════════════════════════════
-- Audit RLS du 2026-08-09, vérifié ligne par ligne avant d'écrire. C'est la
-- faille la plus grave trouvée à ce jour dans ce dépôt.
--
-- ── P0 : `settle_prediction_v3` est exécutable par PUBLIC ──────────────
-- Le mécanisme, en trois temps :
--
--   1. `0032:26` et `0033:258` révoquaient correctement la fonction.
--   2. `0059_tipster_xp_track.sql:174` fait
--      `DROP FUNCTION IF EXISTS settle_prediction_v3(uuid,text,int,int,int)`.
--      Un DROP efface TOUS les privilèges. Le `CREATE` qui suit repart du
--      défaut PostgreSQL : `EXECUTE TO PUBLIC`.
--   3. `0059:355` ne redonne qu'à `service_role`. Aucune migration
--      postérieure ne re-révoque — vérifié sur 0060 → 0178.
--
-- État final : **PUBLIC détient EXECUTE**. Or la clé `anon` est embarquée
-- dans l'APK, par construction. N'importe qui peut donc appeler, sans compte :
--
--     POST /rest/v1/rpc/settle_prediction_v3
--     { "p_prediction_id": "<un prono pending>", "p_status": "won",
--       "p_stake_coins": 10, "p_payout_coins": 2147483647, ... }
--
-- La fonction crédite `coins_balance` et insère dans `coin_transactions`, ce
-- qui déclenche l'auto-minage : des blocs hachés adossés à des coins forgés
-- entrent dans `mining_blocks`. Ce n'est pas seulement une fuite d'économie,
-- c'est la corruption du registre censé fonder un futur airdrop — et un
-- registre corrompu ne se répare pas après coup.
--
-- ── Le défaut SYSTÉMIQUE derrière ─────────────────────────────────────
-- PostgreSQL accorde `EXECUTE TO PUBLIC` sur toute fonction nouvellement
-- créée. Le dépôt n'a ni `ALTER DEFAULT PRIVILEGES` ni `REVOKE ... ON ALL
-- FUNCTIONS IN SCHEMA public` (vérifié : zéro occurrence sur 178 migrations).
-- Donc toute fonction sans `REVOKE ... FROM PUBLIC` explicite reste ouverte.
--
-- Et un second piège s'y ajoute : `anon` et `authenticated` HÉRITENT de
-- `PUBLIC`. Révoquer `FROM anon, authenticated` sans `FROM PUBLIC` ne retire
-- donc RIEN. Trois migrations sont dans ce cas et croyaient avoir fermé :
--
--   · `0087:108-109`  credit_premium_iap_v1     FROM anon, authenticated
--   · `0154:11-12`    refresh_leaderboard_...   FROM authenticated, anon
--                     — et son propre commentaire affirme « plus de recalcul
--                       client-déclenchable »
--   · `0155:141`      recompute_trust_scores    FROM authenticated, anon
--
-- Le dépôt CONNAÎT pourtant le bon patron : `0050:178` révoque bien
-- `FROM PUBLIC, authenticated, anon`, et `0156:99-101` documente noir sur
-- blanc que « `authenticated` hérite de PUBLIC » — mais pour les TABLES. La
-- leçon n'avait pas traversé jusqu'aux fonctions.
--
-- ── Ce que ce lot ferme ────────────────────────────────────────────────
-- Uniquement des privilèges d'exécution. Aucune politique RLS n'est
-- réécrite, aucun verrou de colonne n'est posé : ces deux chantiers sont
-- réels (l'audit les documente) mais ils peuvent CASSER des écrans, et on ne
-- mélange pas un colmatage d'urgence avec un changement qui demande à être
-- éprouvé écran par écran.
--
-- ── Ce que ce lot NE ferme PAS, et pourquoi c'est dit ─────────────────
-- `track_activity(uuid,text,int)` (0025:20) et `track_share_activity(uuid)`
-- (0030:62) sont aussi ouvertes à PUBLIC, sans aucun contrôle `auth.uid()`,
-- et permettent de forcer la progression d'une mission. Elles ne sont PAS
-- révoquées ici : plusieurs déclencheurs les appellent (0025:63, 0099, 0100,
-- 0101), et si ces déclencheurs ne sont pas eux-mêmes SECURITY DEFINER, leur
-- appel s'exécute avec les droits de l'utilisateur courant — une révocation
-- casserait alors la progression des missions, en silence.
--
-- La vérification à faire avant de les fermer, sur une branche :
--     SELECT p.proname, p.prosecdef FROM pg_proc p
--      WHERE p.proname IN ('track_activity','track_share_activity')
--         OR p.oid IN (SELECT tgfoid FROM pg_trigger WHERE NOT tgisinternal);
-- Fermer à l'aveugle échangerait un trou d'économie contre une panne de
-- fonctionnalité. Les deux sont mauvais ; on choisit celui qu'on mesure.
--
-- LAW-06 : append-only. Uniquement des GRANT/REVOKE ; aucun corps de
-- fonction modifié, aucune migration éditée.
-- ════════════════════════════════════════════════════════════════════════

-- ── P0 — le règlement des pronostics ─────────────────────────────────────
-- `service_role` uniquement : le seul appelant légitime est la fonction Edge
-- `settle-predictions`, que 0178 vient d'ordonnancer.
REVOKE ALL ON FUNCTION
  settle_prediction_v3(uuid, text, int, int, int)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION
  settle_prediction_v3(uuid, text, int, int, int)
  TO service_role;

-- ── P0 — l'octroi de premium par IAP ─────────────────────────────────────
-- Le revoke de 0087 était un no-op. Sans ce correctif, on s'octroie premium
-- et coins avec un `transaction_id` inventé, sans payer.
REVOKE ALL ON FUNCTION
  credit_premium_iap_v1(uuid, text, text, text)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION
  credit_premium_iap_v1(uuid, text, text, text)
  TO service_role;

-- ── P1 — activation premium contre coins ─────────────────────────────────
-- Jamais grantée, jamais révoquée, donc PUBLIC. Prend un `p_user_id` client
-- et écrit `coins_balance` EN DIRECT — hors `debit_coins`, donc hors du
-- coupe-circuit de 0167. Elle brûle 5 000 coins du compte de son choix.
--
-- Vérifié : AUCUN appelant dans `app/lib` ni dans `supabase/functions`. On la
-- ferme intégralement, y compris à `service_role` — patron de 0148, qui
-- révoque plutôt que de DROP pour garder l'historique lisible.
REVOKE ALL ON FUNCTION
  activate_premium_coins_v1(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

-- ── P1 — les fonctions qui n'appartiennent qu'aux crons ──────────────────
-- Recalculs lourds et opérations de saison. Ouvertes à PUBLIC, elles offrent
-- un déni de service à un octet près, et pour TOTW une prise sur le palmarès.
REVOKE ALL ON FUNCTION refresh_leaderboard_snapshots(text)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION refresh_leaderboard_snapshots(text) TO service_role;

REVOKE ALL ON FUNCTION recompute_trust_scores()
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION recompute_trust_scores() TO service_role;

REVOKE ALL ON FUNCTION nominate_totw_weekly_v1()
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION nominate_totw_weekly_v1() TO service_role;

REVOKE ALL ON FUNCTION close_totw_voting_v1()
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION close_totw_voting_v1() TO service_role;

REVOKE ALL ON FUNCTION expire_follow_tiers_v1()
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION expire_follow_tiers_v1() TO service_role;

REVOKE ALL ON FUNCTION compute_underdog_of_the_day_v1()
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION compute_underdog_of_the_day_v1() TO service_role;

-- ── Même classe que le P0, en lecture ───────────────────────────────────
-- `get_missions_with_progress_v2` a subi le même sort : droppée en `0161:38`
-- (pour exposer les trois locales), recréée, jamais re-révoquée. Elle est
-- donc ouverte à `anon`.
--
-- La gravité est moindre — c'est une LECTURE, pas un crédit — mais on ferme
-- la porte anonyme. Le client reste `authenticated`, donc il continue de
-- fonctionner.
--
-- CE QUI RESTE OUVERT ET QUE JE NE CORRIGE PAS ICI : la fonction prend un
-- `p_user_id` en paramètre sans le comparer à `auth.uid()`. Un utilisateur
-- connecté peut donc lire la progression de missions d'un autre. Le remède
-- est une garde dans le CORPS de la fonction, pas un GRANT — et changer un
-- corps demande de vérifier d'abord que le client ne passe jamais que son
-- propre identifiant. Un GRANT ne répare pas une IDOR : il déplace juste qui
-- peut l'exploiter.
REVOKE ALL ON FUNCTION get_missions_with_progress_v2(uuid, text)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION get_missions_with_progress_v2(uuid, text)
  TO authenticated, service_role;

COMMENT ON FUNCTION settle_prediction_v3(uuid, text, int, int, int) IS
  'v18.3.75 - service_role UNIQUEMENT. Un DROP FUNCTION en 0059 avait efface '
  'les revokes de 0032/0033 et le CREATE suivant etait reparti du defaut '
  'PostgreSQL EXECUTE TO PUBLIC : la cle anon, embarquee dans l''APK, '
  'permettait de regler n''importe quel pronostic en won avec un gain '
  'arbitraire, et de faire entrer des coins forges dans mining_blocks. '
  'REGLE : apres tout DROP FUNCTION, re-REVOKE explicitement FROM PUBLIC.';
