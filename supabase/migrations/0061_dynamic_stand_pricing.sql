-- Migration 0061: dynamic stand pricing (season + event surge)
-- Version: 1.0.0
-- Date: 2026-05-09
-- Pass: S73.3 (Tipster economy maximization — dynamic stand pricing)
--
-- Scope:
--   * Adds `feature_flags.stand_pricing_modifiers` jsonb that holds the
--     two read-only knobs: `season_price_multiplier` (default 1.0) and
--     `derby_price_multiplier` (default 1.3). The cron / scheduler can
--     update the season knob ahead of WC2026; admins toggle the derby
--     knob from Retool.
--   * Adds `compute_stand_price_v1(p_slot_id, p_duration)` SECURITY
--     DEFINER function that returns the effective price plus the list
--     of multipliers that contributed (so the UI can show "Surge ×1.3
--     · derby tonight" with provenance).
--   * Adds `v_effective_stand_price` view that joins every active
--     `stand_slots` row with the same multiplier logic, ready for the
--     `/boost` web companion to render in a single SELECT.
--   * Extends `analytics_events` CHECK to **67 events** with
--     `stand.surge_seen` and `stand.price_inspected`.
--
-- LAW-26 server is the truth: the multiplier table lives in
-- `feature_flags.stand_pricing_modifiers` (jsonb so we can ship the
-- exact same row shape from staging→prod via `seed_feature_flags`).
-- The Dart client mirrors the **labels** for UX; it never wins on the
-- numbers.
--
-- LAW-30 third-party data is our liability: the function never reads
-- API-Football directly. Event windows are a Rivala-owned table, so a
-- derby-only surge stays consistent across web and mobile.

BEGIN;

-- ── 1. Modifier defaults seeded into feature_flags ─────────────────────
INSERT INTO feature_flags (key, value, description, is_active)
VALUES (
  'stand_pricing_modifiers',
  jsonb_build_object(
    'season_price_multiplier', 1.0,
    'derby_price_multiplier', 1.3,
    'wc2026_price_multiplier', 1.5
  ),
  'Multipliers applied to stand_slots base prices. Composes additively '
    || 'against base price; final = base * season * (max event window).',
  true
)
ON CONFLICT (key) DO UPDATE
  SET value = EXCLUDED.value,
      description = EXCLUDED.description,
      is_active = true;

-- ── 2. Helper: read a multiplier from the modifier row safely ──────────
CREATE OR REPLACE FUNCTION _stand_pricing_modifier(
  p_key text,
  p_default numeric DEFAULT 1.0
)
RETURNS numeric
LANGUAGE plpgsql
STABLE
SET search_path = public
AS $$
DECLARE
  v_value jsonb;
  v_num numeric;
BEGIN
  SELECT value INTO v_value
    FROM feature_flags
   WHERE key = 'stand_pricing_modifiers'
     AND is_active = true;
  IF v_value IS NULL THEN
    RETURN p_default;
  END IF;
  v_num := (v_value ->> p_key)::numeric;
  IF v_num IS NULL OR v_num <= 0 THEN
    RETURN p_default;
  END IF;
  RETURN v_num;
END;
$$;

-- ── 3. RPC: compute_stand_price_v1 ─────────────────────────────────────
CREATE OR REPLACE FUNCTION compute_stand_price_v1(
  p_slot_id uuid,
  p_duration text DEFAULT '24h'
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_base numeric;
  v_season numeric;
  v_event numeric := 1.0;
  v_effective numeric;
  v_modifiers jsonb := '[]'::jsonb;
  v_active_window jsonb;
BEGIN
  CASE p_duration
    WHEN '24h' THEN
      SELECT price_24h_usd INTO v_base FROM stand_slots WHERE id = p_slot_id;
    WHEN '7d' THEN
      SELECT price_7d_usd INTO v_base FROM stand_slots WHERE id = p_slot_id;
    WHEN '30d' THEN
      SELECT price_30d_usd INTO v_base FROM stand_slots WHERE id = p_slot_id;
    ELSE
      RETURN jsonb_build_object(
        'success', false, 'code', 'INVALID_DURATION'
      );
  END CASE;

  IF v_base IS NULL THEN
    RETURN jsonb_build_object(
      'success', false, 'code', 'SLOT_NOT_FOUND'
    );
  END IF;

  v_season := _stand_pricing_modifier('season_price_multiplier', 1.0);
  IF v_season <> 1.0 THEN
    v_modifiers := v_modifiers || jsonb_build_array(
      jsonb_build_object(
        'source', 'season',
        'multiplier', v_season
      )
    );
  END IF;

  -- Pick the largest active event window's price multiplier.
  SELECT MAX(price_multiplier) INTO v_event
    FROM event_windows
   WHERE is_active = true
     AND now() BETWEEN starts_at AND ends_at
     AND price_multiplier > 1.0;

  IF v_event IS NOT NULL AND v_event > 1.0 THEN
    SELECT jsonb_build_object(
             'source', 'event',
             'multiplier', v_event,
             'code', code,
             'name_en', name_en,
             'name_fr', name_fr,
             'name_ar', name_ar
           )
      INTO v_active_window
      FROM event_windows
     WHERE is_active = true
       AND now() BETWEEN starts_at AND ends_at
       AND price_multiplier = v_event
     ORDER BY ends_at ASC
     LIMIT 1;

    v_modifiers := v_modifiers || jsonb_build_array(v_active_window);
  ELSE
    v_event := 1.0;
  END IF;

  v_effective := round(v_base * v_season * v_event, 2);

  RETURN jsonb_build_object(
    'success', true,
    'slot_id', p_slot_id,
    'duration', p_duration,
    'base_price_usd', v_base,
    'effective_price_usd', v_effective,
    'season_multiplier', v_season,
    'event_multiplier', v_event,
    'surge_active', v_effective > v_base,
    'modifiers', v_modifiers
  );
END;
$$;

GRANT EXECUTE ON FUNCTION compute_stand_price_v1(uuid, text)
  TO authenticated, anon;

-- ── 4. View: v_effective_stand_price ───────────────────────────────────
-- Returns one row per (slot, duration) with base + effective + active
-- modifiers. The `/boost` web companion + future Stand booking screen
-- both lean on this view so the Dart client and the Next.js companion
-- never have to recompute the math.
CREATE OR REPLACE VIEW v_effective_stand_price AS
WITH active_event AS (
  SELECT
    code,
    name_en,
    name_fr,
    name_ar,
    price_multiplier,
    ROW_NUMBER() OVER (ORDER BY price_multiplier DESC, ends_at ASC) AS pick_rank
    FROM event_windows
   WHERE is_active = true
     AND now() BETWEEN starts_at AND ends_at
     AND price_multiplier > 1.0
),
event_pick AS (
  SELECT * FROM active_event WHERE pick_rank = 1
),
season AS (
  SELECT _stand_pricing_modifier('season_price_multiplier', 1.0)
    AS season_multiplier
)
SELECT
  s.id AS slot_id,
  s.code AS slot_code,
  s.zone,
  d.duration,
  d.base_price_usd,
  season.season_multiplier,
  COALESCE(event_pick.price_multiplier, 1.0) AS event_multiplier,
  COALESCE(event_pick.code, NULL) AS event_code,
  COALESCE(event_pick.name_en, NULL) AS event_name_en,
  COALESCE(event_pick.name_fr, NULL) AS event_name_fr,
  COALESCE(event_pick.name_ar, NULL) AS event_name_ar,
  round(
    d.base_price_usd
      * season.season_multiplier
      * COALESCE(event_pick.price_multiplier, 1.0),
    2
  ) AS effective_price_usd,
  round(
    d.base_price_usd
      * season.season_multiplier
      * COALESCE(event_pick.price_multiplier, 1.0),
    2
  ) > d.base_price_usd AS surge_active
  FROM stand_slots s
 CROSS JOIN season
  LEFT JOIN event_pick ON true
 CROSS JOIN LATERAL (
    VALUES
      ('24h', s.price_24h_usd),
      ('7d', s.price_7d_usd),
      ('30d', s.price_30d_usd)
  ) AS d(duration, base_price_usd)
 WHERE s.is_active = true
   AND d.base_price_usd IS NOT NULL;

GRANT SELECT ON v_effective_stand_price TO authenticated, anon;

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
    'stand.surge_seen',
    'stand.price_inspected',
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
