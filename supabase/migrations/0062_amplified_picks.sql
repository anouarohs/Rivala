-- Migration 0062: sponsored pick amplification
-- Version: 1.0.0
-- Date: 2026-05-09
-- Pass: S73.4 (Tipster economy maximization — sponsored pick amplification)
--
-- Scope:
--   * Adds `amplified_picks` table that records every paid amplification of a
--     public prediction by its owning tipster. Three durations (1h / 6h /
--     24h), three coin tiers (200 / 800 / 2500). The active window is a
--     GENERATED column so a SELECT can be filtered without computing in
--     plpgsql.
--   * Extends `coin_tx_reason` enum with `pick_amplification`.
--   * Adds `amplify_pick_v1(p_prediction_id, p_duration_hours)` SECURITY
--     DEFINER RPC that enforces ownership, public flag, pre-kickoff lock,
--     debits the cost, inserts the amplification row, and returns a
--     structured payload the client can render directly.
--   * Adds `get_active_amplified_picks_v1(p_country_code, p_limit)` for the
--     Home Featured Picks rail (joins predictions + matches + tipster
--     profile in one round-trip; respects country target via
--     `profiles.country_code` of the tipster).
--   * Adds `v_active_amplified_picks` view for the `/boost` web companion.
--   * Extends `analytics_events` CHECK to **71 events** with four new
--     `pick.*` events.
--
-- LAW-22 idempotency: every amplification is a fresh row. A second tap on
-- the Amplify button while the previous window is active extends the
-- existing window (the RPC sums durations) rather than creating a parallel
-- row. The tier-history audit trail is preserved in `tier_log` jsonb.
--
-- LAW-23 append-only: `amplified_picks` UPDATE is allowed only by
-- `service_role` (Edge Function or admin) for cancellation / refund
-- corrections. authenticated and anon never touch this table directly.
--
-- LAW-26 server is the truth: tier costs / durations live inside the RPC
-- body. The Dart client mirrors them but a discrepancy is resolved by
-- re-reading the success payload before debiting the optimistic balance.

BEGIN;

-- ── 1. coin_tx_reason enum extension ──────────────────────────────────
DO $$
BEGIN
  ALTER TYPE coin_tx_reason ADD VALUE IF NOT EXISTS 'pick_amplification';
EXCEPTION WHEN duplicate_object THEN NULL;
END$$;

COMMIT;

-- New enum values must be committed before subsequent statements use them.
BEGIN;

-- ── 2. amplified_picks table ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS amplified_picks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  prediction_id uuid NOT NULL,
  prediction_created_at timestamptz NOT NULL,
  tipster_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  duration_hours int NOT NULL CHECK (duration_hours IN (1, 6, 24)),
  coin_cost int NOT NULL CHECK (coin_cost > 0),
  started_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL,
  is_active boolean GENERATED ALWAYS AS (
    expires_at > now()
  ) STORED,
  push_eligible boolean NOT NULL DEFAULT false,
  push_sent_at timestamptz,
  impressions_count int NOT NULL DEFAULT 0,
  taps_count int NOT NULL DEFAULT 0,
  tier_log jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (prediction_id, prediction_created_at)
    REFERENCES predictions(id, created_at)
    ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_amp_active_country
  ON amplified_picks(tipster_id, expires_at)
  WHERE is_active;

CREATE INDEX IF NOT EXISTS idx_amp_tipster_recent
  ON amplified_picks(tipster_id, started_at DESC);

CREATE INDEX IF NOT EXISTS idx_amp_prediction
  ON amplified_picks(prediction_id, expires_at DESC);

ALTER TABLE amplified_picks ENABLE ROW LEVEL SECURITY;

CREATE POLICY "amp_select_public" ON amplified_picks
  FOR SELECT USING (true);

REVOKE INSERT, UPDATE, DELETE ON amplified_picks FROM authenticated, anon;

-- ── 3. amplify_pick_v1 RPC ─────────────────────────────────────────────
CREATE OR REPLACE FUNCTION amplify_pick_v1(
  p_prediction_id uuid,
  p_duration_hours int
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_cost int;
  v_owner uuid;
  v_status text;
  v_is_public boolean;
  v_kickoff timestamptz;
  v_pred_created timestamptz;
  v_role text;
  v_balance bigint;
  v_now timestamptz := now();
  v_existing_until timestamptz;
  v_existing_log jsonb := '[]'::jsonb;
  v_new_until timestamptz;
  v_balance_after bigint;
  v_amplification_id uuid;
  v_extends boolean := false;
BEGIN
  IF v_user IS NULL THEN
    RETURN jsonb_build_object(
      'success', false, 'code', 'NOT_AUTHENTICATED'
    );
  END IF;

  -- Tier pricing constants (LAW-26: server is the truth).
  CASE p_duration_hours
    WHEN 1 THEN v_cost := 200;
    WHEN 6 THEN v_cost := 800;
    WHEN 24 THEN v_cost := 2500;
    ELSE
      RETURN jsonb_build_object(
        'success', false, 'code', 'INVALID_DURATION'
      );
  END CASE;

  -- Validate prediction ownership + status + lock window.
  SELECT
    p.user_id,
    p.status::text,
    p.is_public,
    p.created_at,
    m.kickoff_at
    INTO v_owner, v_status, v_is_public, v_pred_created, v_kickoff
    FROM predictions p
    JOIN matches m ON m.id = p.match_id
   WHERE p.id = p_prediction_id;

  IF NOT FOUND THEN
    RETURN jsonb_build_object(
      'success', false, 'code', 'PREDICTION_NOT_FOUND'
    );
  END IF;

  IF v_owner <> v_user THEN
    RETURN jsonb_build_object(
      'success', false, 'code', 'NOT_OWNER'
    );
  END IF;

  IF NOT v_is_public THEN
    RETURN jsonb_build_object(
      'success', false, 'code', 'NOT_PUBLIC'
    );
  END IF;

  IF v_status <> 'pending' THEN
    RETURN jsonb_build_object(
      'success', false, 'code', 'PREDICTION_NOT_PENDING'
    );
  END IF;

  -- Mirror of the per-pick lock: an amplification past the kickoff window
  -- delivers no value (the pick is locked anyway).
  IF v_kickoff <= v_now + interval '5 minutes' THEN
    RETURN jsonb_build_object(
      'success', false,
      'code', 'TOO_LATE',
      'kickoff_at', to_jsonb(v_kickoff)
    );
  END IF;

  -- Tipster role gate: only verified or active tipsters can amplify.
  SELECT role::text INTO v_role
    FROM profiles
   WHERE id = v_user;

  IF v_role NOT IN ('tipster', 'verified_tipster', 'sponsor', 'founder') THEN
    RETURN jsonb_build_object(
      'success', false, 'code', 'NOT_A_TIPSTER'
    );
  END IF;

  -- Lock the follower's profile (here the tipster's own profile) for debit.
  SELECT coins_balance INTO v_balance
    FROM profiles
   WHERE id = v_user
   FOR UPDATE;

  IF v_balance < v_cost THEN
    RETURN jsonb_build_object(
      'success', false,
      'code', 'INSUFFICIENT_COINS',
      'missing', v_cost - v_balance,
      'cost', v_cost
    );
  END IF;

  -- Look up the existing active amplification for this prediction. If one
  -- exists, we extend its window rather than open a parallel row (Q161:
  -- "Sponsored pick amplification durée"). The tier_log records the
  -- transition.
  SELECT id, expires_at, tier_log
    INTO v_amplification_id, v_existing_until, v_existing_log
    FROM amplified_picks
   WHERE prediction_id = p_prediction_id
     AND is_active
   ORDER BY expires_at DESC
   LIMIT 1
   FOR UPDATE;

  IF FOUND THEN
    v_extends := true;
    v_new_until := v_existing_until + make_interval(hours => p_duration_hours);
    v_existing_log := coalesce(v_existing_log, '[]'::jsonb) || jsonb_build_array(
      jsonb_build_object(
        'kind', 'extend',
        'duration_hours', p_duration_hours,
        'cost', v_cost,
        'at', to_jsonb(v_now),
        'previous_until', to_jsonb(v_existing_until),
        'new_until', to_jsonb(v_new_until)
      )
    );

    UPDATE amplified_picks
       SET expires_at = v_new_until,
           tier_log = v_existing_log,
           push_eligible = (push_eligible OR p_duration_hours >= 6),
           coin_cost = coin_cost + v_cost
     WHERE id = v_amplification_id;
  ELSE
    v_new_until := v_now + make_interval(hours => p_duration_hours);
    v_existing_log := jsonb_build_array(
      jsonb_build_object(
        'kind', 'create',
        'duration_hours', p_duration_hours,
        'cost', v_cost,
        'at', to_jsonb(v_now),
        'until', to_jsonb(v_new_until)
      )
    );

    INSERT INTO amplified_picks (
      prediction_id, prediction_created_at, tipster_id,
      duration_hours, coin_cost, started_at, expires_at,
      push_eligible, tier_log
    ) VALUES (
      p_prediction_id, v_pred_created, v_user,
      p_duration_hours, v_cost, v_now, v_new_until,
      p_duration_hours >= 6, v_existing_log
    )
    RETURNING id INTO v_amplification_id;
  END IF;

  -- Debit the tipster.
  UPDATE profiles
     SET coins_balance = coins_balance - v_cost,
         lifetime_coins_burned = lifetime_coins_burned + v_cost
   WHERE id = v_user
   RETURNING coins_balance INTO v_balance_after;

  INSERT INTO coin_transactions (
    user_id, amount, balance_after, reason, reference_id, metadata
  ) VALUES (
    v_user,
    -v_cost,
    v_balance_after,
    'pick_amplification',
    p_prediction_id,
    jsonb_build_object(
      'amplification_id', v_amplification_id,
      'duration_hours', p_duration_hours,
      'extends', v_extends,
      'new_until', to_jsonb(v_new_until)
    )
  );

  RETURN jsonb_build_object(
    'success', true,
    'amplification_id', v_amplification_id,
    'duration_hours', p_duration_hours,
    'cost', v_cost,
    'started_at', to_jsonb(v_now),
    'expires_at', to_jsonb(v_new_until),
    'balance_after', v_balance_after,
    'extends', v_extends,
    'push_eligible', p_duration_hours >= 6
  );
END;
$$;

GRANT EXECUTE ON FUNCTION amplify_pick_v1(uuid, int) TO authenticated;

-- ── 4. get_active_amplified_picks_v1 (Home Featured rail) ──────────────
-- Returns up to N active amplified picks that:
--   * target the viewer's country (tipster.country_code = p_country_code)
--     OR are unrestricted (NULL country),
--   * are still pending (predictions.status='pending'),
--   * have not been past their match kickoff yet.
CREATE OR REPLACE FUNCTION get_active_amplified_picks_v1(
  p_country_code text DEFAULT NULL,
  p_limit int DEFAULT 8
)
RETURNS TABLE (
  amplification_id uuid,
  prediction_id uuid,
  tipster_id uuid,
  tipster_username text,
  tipster_display_name text,
  tipster_avatar_url text,
  tipster_country_code text,
  tipster_xp bigint,
  tipster_level int,
  match_id uuid,
  match_kickoff_at timestamptz,
  match_home_team_name text,
  match_away_team_name text,
  pick_type text,
  pick_value jsonb,
  stake_coins bigint,
  potential_return bigint,
  duration_hours int,
  expires_at timestamptz,
  push_eligible boolean
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    a.id AS amplification_id,
    p.id AS prediction_id,
    a.tipster_id,
    pr.username AS tipster_username,
    pr.display_name AS tipster_display_name,
    pr.avatar_url AS tipster_avatar_url,
    pr.country_code AS tipster_country_code,
    coalesce(tp.tipster_xp, 0)::bigint AS tipster_xp,
    coalesce(tp.tipster_level, 1) AS tipster_level,
    m.id AS match_id,
    m.kickoff_at AS match_kickoff_at,
    m.home_team_name AS match_home_team_name,
    m.away_team_name AS match_away_team_name,
    p.pick_type,
    p.pick_value,
    p.stake_coins,
    p.potential_return,
    a.duration_hours,
    a.expires_at,
    a.push_eligible
    FROM amplified_picks a
    JOIN predictions p ON p.id = a.prediction_id
    JOIN matches m ON m.id = p.match_id
    JOIN profiles pr ON pr.id = a.tipster_id
    LEFT JOIN tipster_profiles tp ON tp.user_id = a.tipster_id
   WHERE a.is_active
     AND p.status = 'pending'
     AND m.kickoff_at > now()
     AND (
       p_country_code IS NULL
       OR pr.country_code IS NULL
       OR pr.country_code = p_country_code
     )
   ORDER BY a.expires_at ASC
   LIMIT GREATEST(1, LEAST(p_limit, 50));
$$;

GRANT EXECUTE ON FUNCTION get_active_amplified_picks_v1(text, int)
  TO authenticated, anon;

-- ── 5. v_active_amplified_picks (web companion) ────────────────────────
CREATE OR REPLACE VIEW v_active_amplified_picks AS
SELECT
  a.id AS amplification_id,
  a.prediction_id,
  a.tipster_id,
  pr.username AS tipster_username,
  pr.country_code AS tipster_country_code,
  m.kickoff_at AS match_kickoff_at,
  m.home_team_name AS match_home_team_name,
  m.away_team_name AS match_away_team_name,
  a.duration_hours,
  a.expires_at,
  a.impressions_count,
  a.taps_count
  FROM amplified_picks a
  JOIN predictions p ON p.id = a.prediction_id
  JOIN matches m ON m.id = p.match_id
  JOIN profiles pr ON pr.id = a.tipster_id
 WHERE a.is_active
   AND p.status = 'pending'
   AND m.kickoff_at > now();

GRANT SELECT ON v_active_amplified_picks TO authenticated, anon;

-- ── 6. Telemetry: track impressions / taps ─────────────────────────────
CREATE OR REPLACE FUNCTION track_amplified_pick_impression(
  p_amplification_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  UPDATE amplified_picks
     SET impressions_count = impressions_count + 1
   WHERE id = p_amplification_id
     AND is_active;
END;
$$;

CREATE OR REPLACE FUNCTION track_amplified_pick_tap(
  p_amplification_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  UPDATE amplified_picks
     SET taps_count = taps_count + 1
   WHERE id = p_amplification_id
     AND is_active;
END;
$$;

GRANT EXECUTE ON FUNCTION track_amplified_pick_impression(uuid)
  TO authenticated, anon;
GRANT EXECUTE ON FUNCTION track_amplified_pick_tap(uuid)
  TO authenticated, anon;

-- ── 7. Analytics CHECK extension (→ 71 events) ─────────────────────────
ALTER TABLE analytics_events
  DROP CONSTRAINT IF EXISTS analytics_events_event_name_check;

ALTER TABLE analytics_events
  ADD CONSTRAINT analytics_events_event_name_check CHECK (event_name IN (
    'auth.signup_started',
    'auth.otp_sent',
    'auth.otp_verified',
    'auth.signin_apple',
    'auth.signin_google',
    'auth.signout',
    'onboarding.language_selected',
    'onboarding.country_selected',
    'onboarding.club_selected',
    'onboarding.username_set',
    'onboarding.completed',
    'prediction.sheet_opened',
    'prediction.locked',
    'prediction.shared',
    'prediction.settled',
    'chat.room_opened',
    'chat.message_sent',
    'chat.message_reported',
    'chat.user_blocked',
    'chat.user_unblocked',
    'chat.pin.sheet_opened',
    'chat.pin.tier_selected',
    'chat.pin.purchased',
    'chat.pin.purchase_failed',
    'chat.pin.early_unpin',
    'chat.pin.notify_subscribed',
    'chat.pinned_message_tapped',
    'match.goal.received',
    'match.goal.overlay_dismissed',
    'match.goal.notif_tapped',
    'boost.reaction_awarded',
    'boost.position',
    'boost.coin_drop_announced',
    'boost.coin_drop_claimed',
    'boost.coin_drop_full',
    'streak.multiplier_badge_tapped',
    'leaderboard.country_war_opened',
    'leaderboard.country_drilldown_opened',
    'tipster.xp_awarded',
    'tipster.level_up',
    'tipster.level_badge_tapped',
    'tipster.follow_tiers_opened',
    'tipster.follow_upgraded',
    'tipster.follow_renewed',
    'tipster.follow_expired',
    'tipster.follow_kickback_received',
    'stand.surge_seen',
    'stand.price_inspected',
    'pick.amplification_sheet_opened',
    'pick.amplified',
    'pick.amplification_failed',
    'pick.amplification_tapped',
    'mission.shootout_kicked',
    'mission.wheel_spun',
    'mission.streak_continued',
    'mission.daily_claimed',
    'mission.quiz_answered',
    'iap.checkout_opened',
    'iap.purchase_succeeded',
    'iap.purchase_failed',
    'iap.purchase_cancelled',
    'iap.restore_attempted',
    'iap.restore_succeeded',
    'notif.permission_prompted',
    'notif.permission_denied',
    'notif.permission_granted',
    'notif.permission_provisional',
    'notif.tapped',
    'app.session_started',
    'app.foregrounded',
    'app.backgrounded'
  ));

COMMIT;
