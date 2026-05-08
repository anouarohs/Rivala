-- Migration 0054: Match goal choreography + presence + analytics events

BEGIN;

CREATE TABLE IF NOT EXISTS match_room_presence (
  match_id uuid NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  is_active boolean NOT NULL DEFAULT true,
  last_seen_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (match_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_match_room_presence_active
  ON match_room_presence(match_id, last_seen_at DESC)
  WHERE is_active = true;

ALTER TABLE match_room_presence ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "match_presence_select_self" ON match_room_presence;
CREATE POLICY "match_presence_select_self" ON match_room_presence
  FOR SELECT USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "match_presence_insert_self" ON match_room_presence;
CREATE POLICY "match_presence_insert_self" ON match_room_presence
  FOR INSERT WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "match_presence_update_self" ON match_room_presence;
CREATE POLICY "match_presence_update_self" ON match_room_presence
  FOR UPDATE USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE OR REPLACE FUNCTION touch_match_room_presence_v1(
  p_match_id uuid,
  p_is_active boolean DEFAULT true
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'UNAUTHORIZED' USING ERRCODE = 'P0001';
  END IF;

  INSERT INTO match_room_presence (
    match_id,
    user_id,
    is_active,
    last_seen_at
  ) VALUES (
    p_match_id,
    v_user_id,
    p_is_active,
    now()
  )
  ON CONFLICT (match_id, user_id)
  DO UPDATE SET
    is_active = excluded.is_active,
    last_seen_at = now();
END;
$$;

REVOKE ALL ON FUNCTION touch_match_room_presence_v1(uuid, boolean)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION touch_match_room_presence_v1(uuid, boolean)
  TO authenticated;

CREATE TABLE IF NOT EXISTS match_goal_broadcasts (
  event_id uuid PRIMARY KEY,
  match_id uuid NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
  recipient_count int NOT NULL DEFAULT 0 CHECK (recipient_count >= 0),
  push_sent_count int NOT NULL DEFAULT 0 CHECK (push_sent_count >= 0),
  broadcasted_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_match_goal_broadcasts_match
  ON match_goal_broadcasts(match_id, broadcasted_at DESC);

ALTER TABLE match_goal_broadcasts ENABLE ROW LEVEL SECURITY;
REVOKE INSERT, UPDATE, DELETE ON match_goal_broadcasts
  FROM anon, authenticated;

CREATE OR REPLACE FUNCTION notify_match_goal_v1()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.type = 'goal' THEN
    PERFORM pg_notify(
      'match_goal_events',
      jsonb_build_object(
        'event_id', NEW.id,
        'match_id', NEW.match_id,
        'minute', NEW.minute,
        'team_id', NEW.team_id,
        'player_name', NEW.player_name,
        'created_at', NEW.created_at
      )::text
    );
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_match_events_goal_notify ON match_events;
CREATE TRIGGER trg_match_events_goal_notify
  AFTER INSERT ON match_events
  FOR EACH ROW
  WHEN (NEW.type = 'goal')
  EXECUTE FUNCTION notify_match_goal_v1();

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
