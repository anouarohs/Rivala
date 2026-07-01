-- ════════════════════════════════════════════════════════════════════════
-- 0142 — Verified-tipster promotion engine: the on-ramp (B7, v18.3.22)
-- ════════════════════════════════════════════════════════════════════════
-- S94 B7: the whole verified economy — verified badge, tipsters lounge,
-- pick amplification, credibility on stand sales — had NO ON-RAMP. is_verified
-- was only ever false; nothing evaluated the 0017 thresholds. So no user could
-- ever become a Verified Tipster and the entire verified surface was dead.
--
-- This ships the meritocratic engine: promote_eligible_tipsters() evaluates the
-- seeded thresholds (server-authoritative in feature_flags) and flips
-- is_verified + role='verified_tipster' for everyone who qualifies, with a
-- trilingual congrats notification. Verification is EARNED BY SKILL (win_rate +
-- volume + trust + tenure + followers) — consistent with the skill-core
-- doctrine (rank/credibility unbuyable).
--
-- Thresholds (0017, overridable live):
--   tipster_verified_min_days      21   — account age
--   tipster_verified_min_picks     50   — settled picks (computed fresh here,
--                                          not from the possibly-stale snapshot)
--   tipster_verified_min_winrate   53   — lifetime win %
--   tipster_verified_min_followers 100
--   tipster_verified_min_trust     60   — profiles.trust_score
--
-- Runs daily via pg_cron. No auto-DEMOTION (verified is earned; revocation is a
-- separate moderated policy — out of scope). Staff roles (founder/sponsor) are
-- never overwritten.
-- LAW-06 append-only. pg_cron already enabled in 0088.
-- ════════════════════════════════════════════════════════════════════════

CREATE OR REPLACE FUNCTION promote_eligible_tipsters()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_min_days      int;
  v_min_picks     int;
  v_min_winrate   numeric;
  v_min_followers int;
  v_min_trust     numeric;
  v_promoted      int := 0;
BEGIN
  v_min_days      := COALESCE((SELECT (value::text)::int     FROM feature_flags WHERE key = 'tipster_verified_min_days'), 21);
  v_min_picks     := COALESCE((SELECT (value::text)::int     FROM feature_flags WHERE key = 'tipster_verified_min_picks'), 50);
  v_min_winrate   := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key = 'tipster_verified_min_winrate'), 53);
  v_min_followers := COALESCE((SELECT (value::text)::int     FROM feature_flags WHERE key = 'tipster_verified_min_followers'), 100);
  v_min_trust     := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key = 'tipster_verified_min_trust'), 60);

  WITH pick_stats AS (
    SELECT user_id,
           count(*) FILTER (WHERE status IN ('won','lost')) AS settled,
           count(*) FILTER (WHERE status = 'won')           AS wins
    FROM predictions
    GROUP BY user_id
  ),
  eligible AS (
    SELECT tp.user_id
    FROM tipster_profiles tp
    JOIN profiles p ON p.id = tp.user_id
    LEFT JOIN pick_stats ps ON ps.user_id = tp.user_id
    WHERE tp.is_active
      AND NOT tp.is_verified
      AND NOT p.is_banned
      AND NOT COALESCE(p.is_deleted, false)
      AND p.created_at <= now() - (v_min_days || ' days')::interval
      AND COALESCE(ps.settled, 0) >= v_min_picks
      AND (COALESCE(ps.wins, 0) * 100.0 / NULLIF(ps.settled, 0)) >= v_min_winrate
      AND COALESCE(tp.followers_count, 0) >= v_min_followers
      AND COALESCE(p.trust_score, 0) >= v_min_trust
  ),
  promoted AS (
    UPDATE tipster_profiles tp
       SET is_verified = true, verified_at = now()
      FROM eligible e
     WHERE tp.user_id = e.user_id
    RETURNING tp.user_id
  ),
  role_bump AS (
    UPDATE profiles p
       SET role = 'verified_tipster'
      FROM promoted pr
     WHERE p.id = pr.user_id
       AND p.role NOT IN ('founder', 'sponsor')  -- never overwrite staff
    RETURNING p.id
  )
  INSERT INTO notifications
    (user_id, type, title_fr, title_en, title_ar, body_fr, body_en, body_ar, data)
  SELECT
    pr.user_id, 'tipster_verified',
    'Tipster Vérifié', 'Verified Tipster', 'خبير موثّق',
    'Félicitations — ton skill est certifié. Badge vérifié, lounge et amplification débloqués.',
    'Congrats — your skill is certified. Verified badge, lounge and amplification unlocked.',
    'تهانينا — تم توثيق مهارتك. الشارة الموثقة والصالة والتضخيم مفتوحة الآن.',
    jsonb_build_object('source', 'promotion_engine')
  FROM promoted pr;

  GET DIAGNOSTICS v_promoted = ROW_COUNT;

  RETURN jsonb_build_object('success', true, 'promoted', v_promoted);
END;
$$;

REVOKE EXECUTE ON FUNCTION promote_eligible_tipsters() FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION promote_eligible_tipsters() TO service_role;

COMMENT ON FUNCTION promote_eligible_tipsters() IS
  'v18.3.22 B7 — evaluates the 0017 verified thresholds (fresh pick stats + '
  'trust + followers + tenure) and promotes qualifying tipsters (is_verified + '
  'role) with a trilingual notification. No auto-demotion. Runs daily via cron.';

-- ── Idempotent daily schedule (03:23 UTC, off-peak) ──────────────────────
DO $$
BEGIN
  PERFORM cron.unschedule(jobid) FROM cron.job WHERE jobname = 'promote_tipsters_daily';
EXCEPTION WHEN OTHERS THEN
  RAISE NOTICE 'promote_tipsters_daily: nothing to unschedule (%).', SQLERRM;
END $$;

SELECT cron.schedule(
  'promote_tipsters_daily',
  '23 3 * * *',
  $$SELECT promote_eligible_tipsters();$$
);
