-- ════════════════════════════════════════════════════════════════════════
-- 0132 — Referral anti-farm (v18.3.6) — LAUNCH BLOCKER
-- ════════════════════════════════════════════════════════════════════════
-- Context: 0131 revived the Security Circle network boost (it was silently
-- dead). That makes the multi-account referral farm fully rewarding: a
-- farmer with N burner accounts nets 250c + a permanent +3%/ref mining boost
-- (cap 1.600×) per burner, up to max_referral_rewards=100. The only prior
-- guards were self-referral + one-code-per-referee + a weak "first win"
-- activation gate (a 1.05 favourite wins ~95% of the time).
--
-- This migration gates the REFERRER reward behind an abuse signal, evaluated
-- at reward time (referee's first win). Design is MENA-calibrated — shared
-- IPs (families, cafés, universities, campus wifi) are COMMON and must NOT
-- hard-block:
--   • same physical device (shared device_fingerprint)  → 'fraud'  (hard;
--       two accounts on the exact same install is near-certain self-farm)
--   • velocity (≥ N confirmed referrals / referrer / 24h) → 'review' (soft)
--   • IP cluster (same signup_ip_hash beyond a HIGH cap)  → 'review' (soft;
--       cap defaults to 10 so a family/café passes, a farm of 100 doesn't)
-- Suspicious referrals are NOT paid and NOT confirmed (no completed_at →
-- no network boost); they are parked as 'fraud'/'review' for founder action.
-- The referee KEEPS the +100c they already received at apply-time
-- (frictionless, low value, not worth clawing back).
--
-- Everything is feature-flag tunable post-deploy. The schema already allows
-- status IN ('pending','rewarded','fraud','review') (0011:163).
-- LAW-06 append-only: net-new column/flags/function; CREATE OR REPLACE on the
-- 0049 reward trigger (latest definition, no later override).
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Optional IP fingerprint (nullable; populated by the signup flow
--       later — anti-farm degrades gracefully to device+velocity if null). ──
ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS signup_ip_hash text;

COMMENT ON COLUMN profiles.signup_ip_hash IS
  'v18.3.6 — SHA-256(salt || signup IP), set by the signup Edge Function. '
  'Used only as a SOFT anti-farm signal (high cluster cap). Never the raw IP.';

-- ── 2. Tunable flags ─────────────────────────────────────────────────────
INSERT INTO feature_flags (key, value, description) VALUES
  ('referral_antifarm_enabled',   'true', 'Master switch for referral abuse gating'),
  ('referral_velocity_cap_24h',   '5',    'Max confirmed referrals/referrer/24h before review'),
  ('referral_ip_cluster_cap_24h', '10',   'Max same-IP confirmed referrals/24h before review (MENA: keep high)')
ON CONFLICT (key) DO NOTHING;

-- ── 3. Abuse signal helper ───────────────────────────────────────────────
CREATE OR REPLACE FUNCTION referral_abuse_signal(p_referrer_id uuid, p_referee_id uuid)
RETURNS text
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_enabled     boolean;
  v_vel_cap     int;
  v_ip_cap      int;
  v_recent      int;
  v_same_device boolean;
  v_ref_ip      text;
  v_ree_ip      text;
  v_ip_cluster  int;
BEGIN
  v_enabled := COALESCE(
    (SELECT (value::text)::boolean FROM feature_flags WHERE key = 'referral_antifarm_enabled'),
    true
  );
  IF NOT v_enabled THEN
    RETURN 'ok';
  END IF;

  -- (1) Same physical device → hard fraud signal.
  SELECT EXISTS (
    SELECT 1
    FROM device_installations di1
    JOIN device_installations di2
      ON di1.device_fingerprint = di2.device_fingerprint
    WHERE di1.user_id = p_referrer_id
      AND di2.user_id = p_referee_id
  ) INTO v_same_device;
  IF v_same_device THEN
    RETURN 'same_device';
  END IF;

  -- (2) Velocity: too many confirmed referrals in the trailing 24h.
  v_vel_cap := COALESCE(
    (SELECT (value::text)::int FROM feature_flags WHERE key = 'referral_velocity_cap_24h'),
    5
  );
  SELECT COUNT(*) INTO v_recent
  FROM referrals
  WHERE referrer_id = p_referrer_id
    AND status = 'rewarded'
    AND rewarded_at > now() - interval '24 hours';
  IF v_recent >= v_vel_cap THEN
    RETURN 'velocity';
  END IF;

  -- (3) IP cluster — soft, only when both signup IPs are known. High cap so
  --     legitimate shared connections (family/café/campus) pass.
  v_ip_cap := COALESCE(
    (SELECT (value::text)::int FROM feature_flags WHERE key = 'referral_ip_cluster_cap_24h'),
    10
  );
  SELECT signup_ip_hash INTO v_ref_ip FROM profiles WHERE id = p_referrer_id;
  SELECT signup_ip_hash INTO v_ree_ip FROM profiles WHERE id = p_referee_id;
  IF v_ref_ip IS NOT NULL AND v_ree_ip IS NOT NULL AND v_ref_ip = v_ree_ip THEN
    SELECT COUNT(*) INTO v_ip_cluster
    FROM referrals r
    JOIN profiles p ON p.id = r.referee_id
    WHERE r.referrer_id = p_referrer_id
      AND r.status = 'rewarded'
      AND r.rewarded_at > now() - interval '24 hours'
      AND p.signup_ip_hash = v_ref_ip;
    IF v_ip_cluster >= v_ip_cap THEN
      RETURN 'ip_cluster';
    END IF;
  END IF;

  RETURN 'ok';
END;
$$;

REVOKE EXECUTE ON FUNCTION referral_abuse_signal(uuid, uuid) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION referral_abuse_signal(uuid, uuid) TO service_role;

COMMENT ON FUNCTION referral_abuse_signal(uuid, uuid) IS
  'v18.3.6 — Returns ok | same_device | velocity | ip_cluster. Gates the '
  'referrer reward + network boost. MENA-calibrated (IP is a soft, high-cap '
  'signal). Feature-flag tunable.';

-- ── 4. Reward trigger with the anti-farm gate (CREATE OR REPLACE of 0049) ─
CREATE OR REPLACE FUNCTION trg_reward_referrer_on_first_win()
RETURNS TRIGGER AS $$
DECLARE
  v_referral record;
  v_referee_win_count int;
  v_reward_referrer_coins int := 250;
  v_reward_referrer_xp int := 50;
  v_new_balance bigint;
  v_signal text;
BEGIN
  IF NEW.status != 'won' OR (OLD.status IS NOT NULL AND OLD.status = 'won') THEN
    RETURN NEW;
  END IF;

  SELECT * INTO v_referral
  FROM referrals
  WHERE referee_id = NEW.user_id
    AND status = 'pending';

  IF NOT FOUND THEN
    RETURN NEW;
  END IF;

  SELECT COUNT(*)
  INTO v_referee_win_count
  FROM predictions
  WHERE user_id = NEW.user_id
    AND status = 'won';

  IF v_referee_win_count = 1 THEN
    -- v18.3.6 anti-farm gate. Evaluate BEFORE paying the referrer.
    v_signal := referral_abuse_signal(v_referral.referrer_id, v_referral.referee_id);

    IF v_signal <> 'ok' THEN
      -- Suspicious: do NOT pay, do NOT confirm (completed_at stays NULL →
      -- no network boost). Park for founder review. same_device = hard
      -- 'fraud'; velocity / ip_cluster = soft 'review'. Referee keeps the
      -- +100c granted at apply-time.
      UPDATE referrals
         SET status = CASE WHEN v_signal = 'same_device' THEN 'fraud' ELSE 'review' END,
             rewarded_at = now()
       WHERE id = v_referral.id;
      RETURN NEW;
    END IF;

    UPDATE profiles
    SET coins_balance = coins_balance + v_reward_referrer_coins,
        xp = xp + v_reward_referrer_xp,
        updated_at = now()
    WHERE id = v_referral.referrer_id
    RETURNING coins_balance INTO v_new_balance;

    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (
      v_referral.referrer_id,
      v_reward_referrer_coins,
      v_new_balance,
      'referral_success_bonus',
      v_referral.id
    );

    UPDATE referrals
    SET status = 'rewarded',
        rewarded_at = now()
    WHERE id = v_referral.id;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION trg_reward_referrer_on_first_win() IS
  'v18.3.6 — Rewards referrer on referee first win, GATED by '
  'referral_abuse_signal (same_device→fraud, velocity/ip_cluster→review). '
  'Suspicious referrals are neither paid nor boost-confirmed.';
