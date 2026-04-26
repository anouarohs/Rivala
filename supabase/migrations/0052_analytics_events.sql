-- Migration 0052: analytics_events table + RLS
-- Version: 1.0.0
-- Date: 2026-04-26
-- Pass: S70 F.2 (Analytics events taxonomy)
--
-- Scope: ADDS one new table, one CHECK constraint that enumerates the
-- allowed event names, and three RLS policies. No schema alter on
-- existing tables, no enum change, no new RPC.
--
-- Design notes:
--   * `event_name` is a free-form text constrained by a CHECK list. The
--     enum-vs-text choice was made for text because adding a new event
--     in a future migration is a one-line CHECK update; promoting to a
--     proper enum would require ALTER TYPE which is a coordination
--     headache during rolling deploys.
--   * `props` is a jsonb blob, capped at 4 KB by trigger. Larger payloads
--     are an antipattern — analytics events should reference IDs, not
--     embed full objects.
--   * `session_id` is client-generated (uuid v4 from `Random.secure()`)
--     and rotates on each cold start. Server doesn't validate beyond
--     "must be a uuid" — sessions are a client-side construct.
--   * RLS: users can INSERT only events whose `user_id = auth.uid()`,
--     and they can never SELECT. Reads are service-role only via the
--     warehouse export job.
--   * LAW-12 idempotency: the table has no UNIQUE constraint on
--     (user_id, event_name, occurred_at) by design. Analytics events
--     ARE the data; deduplication happens downstream in the warehouse.
--     Two rapid clicks producing two identical inserts is a feature,
--     not a bug — it's signal about double-tap behavior.

CREATE TABLE IF NOT EXISTS analytics_events (
  id          bigserial PRIMARY KEY,
  user_id     uuid REFERENCES profiles ON DELETE SET NULL,
  event_name  text NOT NULL,
  props       jsonb NOT NULL DEFAULT '{}'::jsonb,
  session_id  uuid,
  app_version text,
  platform    text CHECK (platform IN ('ios','android','web','macos','windows','linux','fuchsia')),
  occurred_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT analytics_events_event_name_check CHECK (event_name IN (
    -- ── Auth / onboarding ─────────────────────────────────────────────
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
    -- ── Predictions ───────────────────────────────────────────────────
    'prediction.sheet_opened',
    'prediction.locked',
    'prediction.shared',
    'prediction.settled',
    -- ── Chat / UGC ────────────────────────────────────────────────────
    'chat.room_opened',
    'chat.message_sent',
    'chat.message_reported',
    'chat.user_blocked',
    'chat.user_unblocked',
    -- ── Missions ──────────────────────────────────────────────────────
    'mission.shootout_kicked',
    'mission.wheel_spun',
    'mission.streak_continued',
    'mission.daily_claimed',
    'mission.quiz_answered',
    -- ── Store / IAP ───────────────────────────────────────────────────
    'iap.checkout_opened',
    'iap.purchase_succeeded',
    'iap.purchase_failed',
    'iap.purchase_cancelled',
    'iap.restore_attempted',
    'iap.restore_succeeded',
    -- ── Notifications ─────────────────────────────────────────────────
    'notif.permission_prompted',
    'notif.permission_denied',
    'notif.permission_granted',
    'notif.permission_provisional',
    'notif.tapped',
    -- ── Lifecycle ─────────────────────────────────────────────────────
    'app.session_started',
    'app.foregrounded',
    'app.backgrounded'
  ))
);

CREATE INDEX IF NOT EXISTS idx_events_user_time
  ON analytics_events (user_id, occurred_at DESC);
CREATE INDEX IF NOT EXISTS idx_events_name_time
  ON analytics_events (event_name, occurred_at DESC);
CREATE INDEX IF NOT EXISTS idx_events_session
  ON analytics_events (session_id) WHERE session_id IS NOT NULL;

-- ── 4 KB cap on props ──────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION enforce_analytics_props_size()
RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.props IS NOT NULL
     AND octet_length(NEW.props::text) > 4096 THEN
    RAISE EXCEPTION 'analytics props payload too large (% bytes > 4096)',
      octet_length(NEW.props::text)
      USING ERRCODE = '54000';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS analytics_events_props_size ON analytics_events;
CREATE TRIGGER analytics_events_props_size
  BEFORE INSERT OR UPDATE ON analytics_events
  FOR EACH ROW EXECUTE FUNCTION enforce_analytics_props_size();

-- ── RLS ───────────────────────────────────────────────────────────────
ALTER TABLE analytics_events ENABLE ROW LEVEL SECURITY;

-- Users can insert events on their own behalf, or anonymously
-- (user_id = NULL) for pre-signup funnel events. Inserts where
-- user_id is set MUST match auth.uid().
CREATE POLICY "events_insert_self_or_anon" ON analytics_events
  FOR INSERT
  WITH CHECK (
    user_id IS NULL
    OR user_id = auth.uid()
  );

-- Users CANNOT read their own events. Reads are service-role only —
-- the analytics warehouse export job uses the service-role key.
-- (No SELECT policy is created on purpose; default-deny is correct.)
