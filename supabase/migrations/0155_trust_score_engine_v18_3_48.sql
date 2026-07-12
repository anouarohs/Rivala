-- ════════════════════════════════════════════════════════════════════════
-- 0155 — S104 B16 : le moteur de trust_score (l'économie verified renaît)
-- ════════════════════════════════════════════════════════════════════════
-- Audit S104 C16 : promote_eligible_tipsters (0142) exige trust_score >= 60
-- mais la colonne est figée à DEFAULT 50 et n'était JAMAIS calculée → zéro
-- promotion, jamais. Toute l'économie verified (badge/lounge/amplification)
-- était morte. Ce moteur calcule enfin trust_score, quotidiennement, à
-- partir du MÉRITE réel.
--
-- Propriété anti-gaming (le cœur) : le skill = ROI ajusté à la cote
--   edge(pick) = gagné ? (cote - 1) : -1
-- Un favori spammé à 1.10 gagné = +0.10 ; un contrarian à 3.0 gagné = +2.0 ;
-- toute perte = -1. Spammer des favoris donne un ROI ~0 (la cote price déjà
-- le favori) → AUCUN gain de trust. Le volume et l'ancienneté AMPLIFIENT un
-- edge réel (confidence) mais ne peuvent JAMAIS en fabriquer un. Les
-- signalements actionnés pénalisent MULTIPLICATIVEMENT (un tipster signalé
-- plafonne ~50, il ne peut plus être vérifié). Shrinkage bayésien : peu de
-- picks → score tiré vers la moyenne (pas de 100% sur 3 picks, m=50 conseillé
-- par la recherche = médiane des échantillons, arXiv/IMDb/Metaculus/OLBG).
--
-- SÉCURITÉ : n'écrit QUE profiles.trust_score — jamais coins_balance, aucun
-- mint, aucun backfill de solde. Réversible (retirer l'entrée cron).
-- LAW-06 append-only. Poids TOUS dans feature_flags = tunables sans code.

-- ── 1. Poids par défaut (server-authoritative, ajustables à chaud) ────
-- Défauts validés par recherche (OLBG yield, Metaculus proper-scoring,
-- IMDb Bayes m≈médiane des échantillons, arXiv 2604.08251 sur le piège du
-- win-rate). Voir docs/RIVALA_S104_TRUST_SCORE.md.
INSERT INTO feature_flags (key, value) VALUES
  ('trust_base',        '50'),    -- point de départ neutre
  ('trust_span',        '45'),    -- amplitude max du skill (→ [5..95])
  ('trust_roi_target',  '0.12'),  -- ROI/pick qui sature le skill à 1.0
  ('trust_bayes_m',     '50'),    -- pseudo-picks du shrinkage (médiane conseillée)
  ('trust_vol_sat',     '200'),   -- nb de picks où le volume sature
  ('trust_tenure_days', '90'),    -- jours d'ancienneté où le facteur sature
  ('trust_conf_floor',  '0.40'),  -- part du skill créditée sans confidence
  ('trust_report_cap',  '0.5'),   -- 3 signalements actionnés → score ×0.5 (plafond ~50)
  ('trust_report_sat',  '3')      -- nb de signalements actionnés = pénalité max
ON CONFLICT (key) DO NOTHING;

-- ── 2. Le moteur ─────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION recompute_trust_scores()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_base        numeric;
  v_span        numeric;
  v_roi_target  numeric;
  v_bayes_m     numeric;
  v_vol_sat     numeric;
  v_tenure_days numeric;
  v_conf_floor  numeric;
  v_report_cap  numeric;
  v_report_sat  numeric;
  v_updated     int := 0;
BEGIN
  v_base        := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key = 'trust_base'), 50);
  v_span        := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key = 'trust_span'), 45);
  v_roi_target  := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key = 'trust_roi_target'), 0.12);
  v_bayes_m     := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key = 'trust_bayes_m'), 30);
  v_vol_sat     := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key = 'trust_vol_sat'), 200);
  v_tenure_days := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key = 'trust_tenure_days'), 90);
  v_conf_floor  := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key = 'trust_conf_floor'), 0.40);
  v_report_cap  := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key = 'trust_report_cap'), 0.5);
  v_report_sat  := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key = 'trust_report_sat'), 3);

  WITH pick_edge AS (
    -- Un pick réglé AVEC cote : edge P&L en unités de mise.
    SELECT
      p.user_id,
      count(*)                                        AS settled,
      avg(CASE WHEN p.status = 'won'
               THEN p.odds_snapshot - 1
               ELSE -1 END)                           AS roi
    FROM predictions p
    WHERE p.status IN ('won', 'lost')
      AND p.odds_snapshot IS NOT NULL
      AND p.odds_snapshot > 1
    GROUP BY p.user_id
  ),
  reports AS (
    SELECT
      COALESCE(tp.user_id, mr.target_id) AS user_id,
      count(*)                           AS actioned
    FROM moderation_reports mr
    LEFT JOIN tipster_profiles tp ON tp.id = mr.target_id
                                  AND mr.target_type = 'tipster_profile'
    WHERE mr.status = 'actioned'
      AND mr.target_type IN ('user', 'tipster_profile')
    GROUP BY COALESCE(tp.user_id, mr.target_id)
  ),
  computed AS (
    SELECT
      pr.id AS user_id,
      -- shrinkage bayésien du ROI vers 0 (peu de picks → prudence)
      (COALESCE(pe.settled, 0) / (COALESCE(pe.settled, 0) + v_bayes_m))
        * COALESCE(pe.roi, 0)                         AS bayes_roi,
      COALESCE(pe.settled, 0)                         AS settled,
      -- confidence ∈ [0,1] : volume ET ancienneté requis
      least(ln(1 + COALESCE(pe.settled, 0)) / ln(1 + v_vol_sat), 1.0)
        * least(
            EXTRACT(EPOCH FROM (now() - pr.created_at)) / 86400.0
            / v_tenure_days, 1.0)                     AS confidence,
      least(COALESCE(rp.actioned, 0) / v_report_sat, 1.0) AS report_frac
    FROM profiles pr
    JOIN tipster_profiles tpp ON tpp.user_id = pr.id  -- tipsters uniquement
    LEFT JOIN pick_edge pe ON pe.user_id = pr.id
    LEFT JOIN reports   rp ON rp.user_id = pr.id
  ),
  scored AS (
    SELECT
      user_id,
      greatest(0, least(100,
        (
          v_base
          -- skill borné [-1,1] × amplitude × (plancher + confidence)
          + greatest(-1, least(1, bayes_roi / v_roi_target))
              * v_span
              * (v_conf_floor + (1 - v_conf_floor) * confidence)
        )
        -- pénalité signalements MULTIPLICATIVE : plafonne le score
        -- (un tipster pleinement signalé ne peut pas dépasser ~base×0.5).
        * (1 - report_frac * v_report_cap)
      )) AS trust
    FROM computed
  )
  UPDATE profiles p
     SET trust_score = round(s.trust, 2)
    FROM scored s
   WHERE p.id = s.user_id
     AND p.trust_score IS DISTINCT FROM round(s.trust, 2);

  GET DIAGNOSTICS v_updated = ROW_COUNT;
  RETURN jsonb_build_object('updated', v_updated, 'at', now());
END;
$$;

REVOKE EXECUTE ON FUNCTION recompute_trust_scores() FROM authenticated, anon;

COMMENT ON FUNCTION recompute_trust_scores() IS
  'v18.3.48 — calcule profiles.trust_score depuis le mérite (ROI ajusté '
  'cote + shrinkage bayésien + confidence volume×ancienneté − signalements). '
  'Le skill est la SEULE voie ; volume/ancienneté amplifient un edge réel, '
  'jamais en fabriquent. N''écrit que trust_score. Poids dans feature_flags '
  '(audit S104 C16).';

-- ── 3. Cron quotidien, 10 min AVANT la promotion (0142 @ 03:23) ──────
SELECT cron.schedule(
  'recompute_trust_daily',
  '13 3 * * *',
  $$SELECT recompute_trust_scores();$$
);
