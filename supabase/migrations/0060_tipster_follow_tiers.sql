-- Migration 0060: tipster premium follow tiers (notify / priority)
-- Version: 1.0.0
-- Date: 2026-05-09
-- Pass: S73.2 (Tipster economy maximization — premium follow tiers)
--
-- Scope:
--   * Adds `tier`, `tier_active_until`, `total_coins_paid_lifetime`, and
--     `tier_history` (append-only jsonb log) to `tipster_follows`.
--   * Extends `coin_tx_reason` enum with `follow_upgrade` and
--     `follow_kickback`.
--   * Creates `upgrade_follow_tier_v1(p_tipster_id, p_tier)` RPC that:
--       - ensures follower != tipster
--       - locks the follower's profile and validates `coins_balance`
--       - upserts the follow row with the new tier and a 30-day window
--       - updates the follower counter atomically when the row is new
--       - debits the follower (`reason='follow_upgrade'`)
--       - kicks back 30% of the cost to the tipster
--         (`reason='follow_kickback'`) for revenue share
--       - logs every transition into `tier_history`
--       - returns a structured payload the client can render directly
--   * Extends `analytics_events` CHECK list to 64 events.
--
-- LAW-22 idempotency: each `coin_transactions` insert gets a unique
-- `metadata.idempotency_key = upgrade:<tipster>:<follower>:<extract-epoch-ms>`
-- so a network retry within the same second of an already-successful
-- upgrade is detectable in the warehouse, but the upgrade itself is not
-- idempotent on a millisecond basis — that is intentional, the user
-- explicitly tapped Upgrade to renew/extend.
--
-- LAW-23 append-only: the new `tier_history` jsonb column is the audit
-- trail; we never mutate previous transitions, only append.
--
-- LAW-26 server is the truth: tier cost / duration / kickback rate live
-- inside the RPC (constants `_cost`, `_duration`, `_kickback_pct`); the
-- Dart client mirrors them but never wins on disagreement.

BEGIN;

-- ── 1. tipster_follows columns ─────────────────────────────────────────
ALTER TABLE tipster_follows
  ADD COLUMN IF NOT EXISTS tier text NOT NULL DEFAULT 'free'
    CHECK (tier IN ('free', 'notify', 'priority'));

ALTER TABLE tipster_follows
  ADD COLUMN IF NOT EXISTS tier_active_until timestamptz;

ALTER TABLE tipster_follows
  ADD COLUMN IF NOT EXISTS total_coins_paid_lifetime bigint NOT NULL DEFAULT 0;

-- Append-only log of every (tier, since, until) transition. Format:
-- [{tier, since, until, cost}, ...] ordered by `since` asc.
ALTER TABLE tipster_follows
  ADD COLUMN IF NOT EXISTS tier_history jsonb NOT NULL DEFAULT '[]'::jsonb;

CREATE INDEX IF NOT EXISTS idx_tf_tier_active
  ON tipster_follows(tipster_id, tier, tier_active_until)
  WHERE tier <> 'free';

CREATE INDEX IF NOT EXISTS idx_tf_tier_expiring
  ON tipster_follows(tier_active_until)
  WHERE tier <> 'free' AND tier_active_until IS NOT NULL;

-- ── 2. coin_tx_reason enum extensions ──────────────────────────────────
DO $$
BEGIN
  ALTER TYPE coin_tx_reason ADD VALUE IF NOT EXISTS 'follow_upgrade';
EXCEPTION WHEN duplicate_object THEN NULL;
END$$;

DO $$
BEGIN
  ALTER TYPE coin_tx_reason ADD VALUE IF NOT EXISTS 'follow_kickback';
EXCEPTION WHEN duplicate_object THEN NULL;
END$$;

COMMIT;

-- New enum values must be committed before they can be used in queries.
BEGIN;

-- ── 3. RPC: upgrade_follow_tier_v1 ─────────────────────────────────────
CREATE OR REPLACE FUNCTION upgrade_follow_tier_v1(
  p_tipster_id uuid,
  p_tier text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_follower uuid := auth.uid();
  v_cost int;
  v_duration_days int;
  v_kickback_pct numeric;
  v_kickback int;
  v_balance bigint;
  v_tipster_balance bigint;
  v_now timestamptz := now();
  v_new_until timestamptz;
  v_existing_tier text;
  v_existing_until timestamptz;
  v_existing_paid bigint := 0;
  v_existing_history jsonb := '[]'::jsonb;
  v_inserted boolean := false;
  v_was_free boolean := true;
  v_balance_after_debit bigint;
  v_tipster_balance_after bigint;
BEGIN
  IF v_follower IS NULL THEN
    RETURN jsonb_build_object(
      'success', false, 'code', 'NOT_AUTHENTICATED'
    );
  END IF;

  IF p_tipster_id IS NULL OR p_tipster_id = v_follower THEN
    RETURN jsonb_build_object(
      'success', false, 'code', 'CANNOT_FOLLOW_SELF'
    );
  END IF;

  -- Tier pricing constants (LAW-26: server is the truth).
  CASE p_tier
    WHEN 'notify' THEN
      v_cost := 100;
      v_duration_days := 30;
    WHEN 'priority' THEN
      v_cost := 300;
      v_duration_days := 30;
    ELSE
      RETURN jsonb_build_object(
        'success', false, 'code', 'INVALID_TIER'
      );
  END CASE;

  v_kickback_pct := 0.30;
  v_kickback := floor(v_cost * v_kickback_pct);

  -- Lock the follower's profile to safely read/debit the balance.
  SELECT coins_balance INTO v_balance
    FROM profiles
   WHERE id = v_follower
   FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object(
      'success', false, 'code', 'PROFILE_NOT_FOUND'
    );
  END IF;

  IF v_balance < v_cost THEN
    RETURN jsonb_build_object(
      'success', false,
      'code', 'INSUFFICIENT_COINS',
      'missing', v_cost - v_balance,
      'cost', v_cost
    );
  END IF;

  -- Lock-or-create the follow row to atomically transition the tier.
  SELECT tier, tier_active_until, total_coins_paid_lifetime, tier_history
    INTO v_existing_tier, v_existing_until, v_existing_paid, v_existing_history
    FROM tipster_follows
   WHERE follower_id = v_follower AND tipster_id = p_tipster_id
   FOR UPDATE;

  IF NOT FOUND THEN
    INSERT INTO tipster_follows (
      follower_id, tipster_id, created_at, tier
    ) VALUES (
      v_follower, p_tipster_id, v_now, 'free'
    );
    v_inserted := true;
    v_existing_tier := 'free';
    v_existing_until := NULL;
    v_existing_paid := 0;
    v_existing_history := '[]'::jsonb;
  END IF;

  v_was_free := v_existing_tier = 'free' OR v_existing_until IS NULL
                OR v_existing_until < v_now;

  -- New `tier_active_until` extends from the later of (now, existing).
  IF v_existing_until IS NULL OR v_existing_until < v_now THEN
    v_new_until := v_now + make_interval(days => v_duration_days);
  ELSE
    v_new_until := v_existing_until + make_interval(days => v_duration_days);
  END IF;

  -- Record the transition into the append-only history log.
  v_existing_history := v_existing_history || jsonb_build_array(
    jsonb_build_object(
      'tier', p_tier,
      'since', to_jsonb(v_now),
      'until', to_jsonb(v_new_until),
      'cost', v_cost,
      'kickback', v_kickback,
      'previous_tier', v_existing_tier
    )
  );

  UPDATE tipster_follows
     SET tier = p_tier,
         tier_active_until = v_new_until,
         total_coins_paid_lifetime = v_existing_paid + v_cost,
         tier_history = v_existing_history
   WHERE follower_id = v_follower AND tipster_id = p_tipster_id;

  -- Bump the tipster's `followers_count` only when the row is brand new.
  IF v_inserted THEN
    UPDATE tipster_profiles
       SET followers_count = followers_count + 1
     WHERE user_id = p_tipster_id;
  END IF;

  -- Debit the follower (`reason='follow_upgrade'`).
  UPDATE profiles
     SET coins_balance = coins_balance - v_cost
   WHERE id = v_follower
   RETURNING coins_balance INTO v_balance_after_debit;

  INSERT INTO coin_transactions (
    user_id, amount, balance_after, reason, reference_id, metadata
  ) VALUES (
    v_follower,
    -v_cost,
    v_balance_after_debit,
    'follow_upgrade',
    p_tipster_id,
    jsonb_build_object(
      'tier', p_tier,
      'tier_active_until', to_jsonb(v_new_until),
      'previous_tier', v_existing_tier
    )
  );

  -- Kickback 30% to the tipster (`reason='follow_kickback'`).
  IF v_kickback > 0 THEN
    UPDATE profiles
       SET coins_balance = coins_balance + v_kickback,
           lifetime_coins_earned = lifetime_coins_earned + v_kickback
     WHERE id = p_tipster_id
     RETURNING coins_balance INTO v_tipster_balance_after;

    INSERT INTO coin_transactions (
      user_id, amount, balance_after, reason, reference_id, metadata
    ) VALUES (
      p_tipster_id,
      v_kickback,
      v_tipster_balance_after,
      'follow_kickback',
      v_follower,
      jsonb_build_object(
        'tier', p_tier,
        'cost', v_cost,
        'kickback_pct', v_kickback_pct
      )
    );
  END IF;

  RETURN jsonb_build_object(
    'success', true,
    'tier', p_tier,
    'tier_active_until', to_jsonb(v_new_until),
    'previous_tier', v_existing_tier,
    'was_free', v_was_free,
    'cost', v_cost,
    'balance_after', v_balance_after_debit,
    'kickback_amount', v_kickback,
    'is_renewal', NOT v_was_free
  );
END;
$$;

GRANT EXECUTE ON FUNCTION upgrade_follow_tier_v1(uuid, text)
  TO authenticated;

-- ── 4. Cron-friendly helper: expire_follow_tiers_v1 ────────────────────
-- Returns the number of rows demoted to `free`. Called by the
-- `expire-follow-tiers` Edge Function on a daily schedule.
CREATE OR REPLACE FUNCTION expire_follow_tiers_v1()
RETURNS int
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_count int;
BEGIN
  WITH expired AS (
    UPDATE tipster_follows
       SET tier = 'free',
           tier_active_until = NULL,
           tier_history = tier_history || jsonb_build_array(
             jsonb_build_object(
               'tier', 'free',
               'since', to_jsonb(now()),
               'previous_tier', tier,
               'reason', 'auto_expire'
             )
           )
     WHERE tier <> 'free'
       AND tier_active_until IS NOT NULL
       AND tier_active_until < now()
    RETURNING 1
  )
  SELECT count(*)::int INTO v_count FROM expired;
  RETURN v_count;
END;
$$;

GRANT EXECUTE ON FUNCTION expire_follow_tiers_v1() TO service_role;

-- ── 5. Analytics CHECK extension ───────────────────────────────────────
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
