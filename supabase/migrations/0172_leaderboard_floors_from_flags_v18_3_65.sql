-- ════════════════════════════════════════════════════════════════════════
-- 0172 — Le plancher d'éligibilité du classement devient opérable
-- ════════════════════════════════════════════════════════════════════════
-- `0017` sème trois flags depuis le premier jour :
--
--   leaderboard_min_picks_weekly   =  5
--   leaderboard_min_picks_monthly  = 20
--   leaderboard_min_picks_season   = 50
--
-- Personne ne les lit. Le plancher réellement appliqué est un littéral dans
-- `refresh_leaderboard_snapshots` (0141:47-56) :
--
--   weekly  →  5   ✅ le flag dit vrai
--   monthly → 10   ❌ le flag annonce 20, soit le DOUBLE
--   global  → 20   ❌ le flag s'appelle « season » et annonce 50
--
-- Le troisième est le plus trompeur : il n'existe pas de scope `season`. Les
-- trois scopes sont `weekly` / `monthly` / `global` (0154:19-31, les trois
-- crons). Un opérateur qui cherche à ouvrir le classement all-time modifie
-- une clé qui ne correspond à aucun scope, et n'obtient rien.
--
-- ## Pourquoi brancher plutôt que désactiver
--
-- `0170` a désactivé six flags parce qu'une source vivante MEILLEURE existait
-- ailleurs (le catalogue `cosmetics`). Ici c'est l'inverse : la source
-- vivante est un littéral en dur, et la doctrine dit que ces valeurs vivent
-- dans `feature_flags`. Le plancher d'éligibilité est un réglage de produit —
-- trop haut, le classement est vide au lancement ; trop bas, dix picks
-- chanceux dominent. Le retoucher ne doit pas demander une release.
--
-- ## Zéro changement de comportement — c'est la condition, pas un bonus
--
-- On sème LA VÉRITÉ ACTUELLE, pas la valeur affichée par les vieux flags.
-- `monthly` passe donc de 20 (jamais appliqué) à 10 (appliqué depuis 0141),
-- et le nouveau `leaderboard_min_picks_global` vaut 20. Le repli de chaque
-- COALESCE est le littéral d'origine : si la table de flags disparaît, le
-- classement se comporte exactement comme aujourd'hui.
--
-- C'est le motif de `0158` (récompenses de parrainage) : « la vérité = ce que
-- le serveur fait aujourd'hui », semée en flags, corps repris verbatim, seule
-- la source du nombre change.
--
-- ## Le sens de la panne
--
-- Contrairement à la roue (`wheel-engine`, où un repli plus généreux
-- transformait une panne en robinet), un plancher n'émet pas de coins : il
-- décide qui est CLASSÉ. Une valeur absente retombe sur le littéral, jamais
-- sur 0 — un plancher à 0 mettrait au classement quiconque a réglé un seul
-- pick, ce qui est précisément l'abus que le plancher existe pour empêcher.
-- D'où `GREATEST(..., 1)` : même un flag mis à 0 par erreur garde un pick
-- réglé comme minimum absolu.
--
-- LAW-06 : aucun fichier existant modifié. Un seul `CREATE OR REPLACE` sur
-- 0141 (définition vivante, aucun override ultérieur — 0154 ne fait que
-- REVOKE + crons). Corps repris VERBATIM ; seules les lignes du plancher
-- changent.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Semis : les valeurs VIVANTES, pas celles qu'annonçaient les flags ─
INSERT INTO feature_flags (key, value, description) VALUES
  ('leaderboard_min_picks_global', '20',
   'Picks REGLES minimum pour apparaitre au classement all-time (scope '
   '`global`). Remplace `leaderboard_min_picks_season`, qui nommait un scope '
   'inexistant. Valeur = le littéral applique depuis 0141.')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- `monthly` annonçait 20 ; le serveur applique 10 depuis 0141. On aligne le
-- flag sur le serveur — l'inverse (appliquer 20) EXCLURAIT du classement les
-- joueurs à 10-19 picks réglés, une régression silencieuse le jour du
-- branchement.
UPDATE feature_flags SET
  value       = '10',
  description = 'Picks REGLES minimum pour le classement mensuel. Corrige '
                '0172 : ce flag annoncait 20 alors que le serveur applique '
                '10 depuis 0141. La valeur alignee est celle du serveur, '
                'pour que le branchement ne change le classement de '
                'personne.',
  is_active   = true,
  updated_at  = now()
WHERE key = 'leaderboard_min_picks_monthly';

UPDATE feature_flags SET
  description = 'Picks REGLES minimum pour le classement hebdomadaire. Lu '
                'par refresh_leaderboard_snapshots depuis 0172.',
  is_active   = true,
  updated_at  = now()
WHERE key = 'leaderboard_min_picks_weekly';

-- ── 2. `season` : un scope qui n'existe pas ──────────────────────────────
UPDATE feature_flags SET
  is_active   = false,
  description = 'DEPRECIE 0172 — il n''existe aucun scope `season`. Les '
                'trois scopes du classement sont weekly / monthly / global '
                '(0154). Ce flag annoncait 50 pour un scope inexistant. '
                'Remplace par `leaderboard_min_picks_global` (20).',
  updated_at  = now()
WHERE key = 'leaderboard_min_picks_season';

-- ── 3. Le plancher lit les flags ─────────────────────────────────────────
CREATE OR REPLACE FUNCTION refresh_leaderboard_snapshots(p_scope text DEFAULT 'weekly')
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_start timestamptz;
  v_end   timestamptz := now();
  v_floor int;
BEGIN
  -- Period window (settled_at based) + eligibility floor per scope.
  -- v18.3.65 (0172): the floor now comes from feature_flags. The COALESCE
  -- fallback is the literal 0141 applied, so a missing flag row keeps the
  -- exact behaviour that shipped. GREATEST(..., 1) guards the one value a
  -- floor must never take: 0 would rank anyone with a single settled pick.
  --
  -- Two deliberate details:
  --   * `COALESCE(is_active, true)` — the column is `boolean DEFAULT true`
  --     and NOT NULL is absent (0012:219). A bare `AND is_active` would treat
  --     a NULL row as deactivated and drop to the fallback silently.
  --   * honouring is_active at all diverges from the house readers (0132,
  --     0135, 0158 ignore it). The divergence is on purpose and in the safe
  --     direction: 0170/0171 made deactivation MEAN something, so a floor
  --     that was switched off must fall back to the shipped literal rather
  --     than keep applying.
  IF p_scope = 'weekly' THEN
    v_start := date_trunc('week', now());
    v_floor := GREATEST(COALESCE(
      (SELECT (value::text)::int FROM feature_flags
        WHERE key = 'leaderboard_min_picks_weekly'
          AND COALESCE(is_active, true)), 5), 1);
  ELSIF p_scope = 'monthly' THEN
    v_start := date_trunc('month', now());
    v_floor := GREATEST(COALESCE(
      (SELECT (value::text)::int FROM feature_flags
        WHERE key = 'leaderboard_min_picks_monthly'
          AND COALESCE(is_active, true)), 10), 1);
  ELSE  -- 'global' / all-time
    v_start := '1970-01-01'::timestamptz;
    v_floor := GREATEST(COALESCE(
      (SELECT (value::text)::int FROM feature_flags
        WHERE key = 'leaderboard_min_picks_global'
          AND COALESCE(is_active, true)), 20), 1);
  END IF;

  -- Clean snapshot: replace the whole scope (players category) so the read
  -- path never sees stale or duplicate rows.
  DELETE FROM leaderboard_snapshots WHERE scope = p_scope AND category = 'players';

  INSERT INTO leaderboard_snapshots
    (scope, period_start, period_end, user_id, rank, points, picks_count, win_rate, category)
  WITH settled_picks AS (
    SELECT
      p.user_id, p.match_id, p.pick_type, p.pick_value, p.status,
      (p.potential_return::numeric / NULLIF(p.stake_coins, 0)) AS odds
    FROM predictions p
    WHERE p.status IN ('won', 'lost')
      AND p.settled_at >= v_start
      AND p.settled_at <= v_end
  ),
  -- Herd = the modal pick_value per (match, pick_type). Bounded to the matches
  -- that actually appear in the period for efficiency.
  consensus AS (
    SELECT match_id, pick_type, modal_value
    FROM (
      SELECT match_id, pick_type, pick_value AS modal_value,
             ROW_NUMBER() OVER (
               PARTITION BY match_id, pick_type ORDER BY count(*) DESC
             ) AS rn
      FROM predictions
      WHERE match_id IN (SELECT match_id FROM settled_picks)
      GROUP BY match_id, pick_type, pick_value
    ) ranked
    WHERE rn = 1
  ),
  scored AS (
    SELECT
      sp.user_id,
      sp.status,
      CASE
        WHEN sp.status = 'won' THEN
          round(
            10 * LEAST(COALESCE(sp.odds, 1.0), 5.0)
               * CASE
                   WHEN c.modal_value IS NOT NULL AND sp.pick_value = c.modal_value
                   THEN 0.7 ELSE 1.0
                 END
          )::int
        ELSE -2
      END AS pick_points
    FROM settled_picks sp
    LEFT JOIN consensus c
      ON c.match_id = sp.match_id AND c.pick_type = sp.pick_type
  ),
  agg AS (
    SELECT
      user_id,
      count(*)                                   AS settled_count,
      count(*) FILTER (WHERE status = 'won')     AS wins,
      GREATEST(COALESCE(SUM(pick_points), 0), 0) AS points
    FROM scored
    GROUP BY user_id
    HAVING count(*) >= v_floor
  )
  SELECT
    p_scope,
    v_start,
    v_end,
    a.user_id,
    ROW_NUMBER() OVER (ORDER BY a.points DESC, a.wins DESC, a.user_id),
    a.points,
    a.settled_count,
    round(100.0 * a.wins / NULLIF(a.settled_count, 0), 2),
    'players'
  FROM agg a
  JOIN profiles pr ON pr.id = a.user_id
  WHERE NOT pr.is_banned AND NOT COALESCE(pr.is_deleted, false)
  ORDER BY a.points DESC, a.wins DESC, a.user_id
  LIMIT 500;
END;
$$;

COMMENT ON FUNCTION refresh_leaderboard_snapshots(text) IS
  'v18.3.65 — skill leaderboard: odds-weighted points with anti-herding '
  '(x0.7 on herd picks) + loss penalty, real win_rate, true period scoping '
  'via settled_at. Eligibility floor now read from feature_flags '
  '(leaderboard_min_picks_weekly / _monthly / _global), fallbacks 5/10/20 = '
  'the 0141 literals, so a missing flag changes nothing.';
