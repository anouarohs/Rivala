-- v16 CDC-005 / PRC-007 — Server-side chat rate limit enforcement via trigger.
--
-- Instead of routing all chat messages through a new Edge Function (which
-- would break the existing Supabase Realtime subscription pattern), we
-- enforce the cooldown at the database level via a BEFORE INSERT trigger
-- on chat_messages.
--
-- Logic:
--   1. Read chat_rate_limit_state for the inserting user.
--   2. If bypass_until > NOW() → allow (bypass active).
--   3. If cooldown_until > NOW() → RAISE EXCEPTION 'CHAT_RATE_LIMIT_ACTIVE'
--      with retry_after_seconds in the message.
--   4. Otherwise → allow + update the state row (increment counter, set
--      new cooldown_until based on tier).
--
-- Tier resolution:
--   - Premium (profiles.premium_until > NOW()) → 3s cooldown, 20/min
--   - Verified tipster (tipster_profiles.is_verified) → 8s, 12/min
--   - Active user (profiles.total_picks > 7) → 15s, 8/min
--   - New user (default) → 30s, 5/min
--
-- The trigger is SECURITY DEFINER so it can read profiles + tipster_profiles
-- regardless of RLS. The client receives a Postgres error which Supabase
-- surfaces as a 400 with the exception message — the Flutter client parses
-- 'CHAT_RATE_LIMIT_ACTIVE' from the error and shows the countdown chip.

CREATE OR REPLACE FUNCTION enforce_chat_rate_limit()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := NEW.user_id;
  v_now timestamptz := NOW();
  v_state record;
  v_cooldown_seconds int;
  v_max_per_minute int;
  v_is_premium boolean;
  v_is_verified boolean;
  v_total_picks int;
  v_new_cooldown timestamptz;
  v_retry_after int;
BEGIN
  -- 1. Read existing state (may not exist yet for new users).
  SELECT cooldown_until, bypass_until, messages_last_minute, last_message_at
    INTO v_state
    FROM chat_rate_limit_state
   WHERE user_id = v_user_id
     FOR UPDATE;

  -- 2. Bypass active → allow immediately.
  IF v_state IS NOT NULL AND v_state.bypass_until IS NOT NULL AND v_state.bypass_until > v_now THEN
    -- Update counter for analytics but don't enforce.
    UPDATE chat_rate_limit_state
       SET messages_last_minute = COALESCE(messages_last_minute, 0) + 1,
           last_message_at = v_now,
           updated_at = v_now
     WHERE user_id = v_user_id;
    RETURN NEW;
  END IF;

  -- 3. Cooldown active → reject.
  IF v_state IS NOT NULL AND v_state.cooldown_until IS NOT NULL AND v_state.cooldown_until > v_now THEN
    v_retry_after := GREATEST(1, EXTRACT(EPOCH FROM (v_state.cooldown_until - v_now))::int);
    RAISE EXCEPTION 'CHAT_RATE_LIMIT_ACTIVE:% seconds', v_retry_after;
  END IF;

  -- 4. Resolve tier.
  SELECT (premium_until IS NOT NULL AND premium_until > v_now)
    INTO v_is_premium
    FROM profiles WHERE id = v_user_id;

  IF v_is_premium THEN
    v_cooldown_seconds := 3;
    v_max_per_minute := 20;
  ELSE
    SELECT is_verified INTO v_is_verified
      FROM tipster_profiles WHERE user_id = v_user_id;

    IF v_is_verified IS TRUE THEN
      v_cooldown_seconds := 8;
      v_max_per_minute := 12;
    ELSE
      SELECT COALESCE(total_picks, 0) INTO v_total_picks
        FROM profiles WHERE id = v_user_id;

      IF v_total_picks >= 7 THEN
        v_cooldown_seconds := 15;
        v_max_per_minute := 8;
      ELSE
        v_cooldown_seconds := 30;
        v_max_per_minute := 5;
      END IF;
    END IF;
  END IF;

  -- 5. Check per-minute cap (sliding window approximation).
  IF v_state IS NOT NULL
     AND v_state.last_message_at IS NOT NULL
     AND v_state.last_message_at > v_now - interval '60 seconds'
     AND v_state.messages_last_minute >= v_max_per_minute THEN
    v_retry_after := GREATEST(1, 60 - EXTRACT(EPOCH FROM (v_now - v_state.last_message_at))::int);
    RAISE EXCEPTION 'CHAT_RATE_LIMIT_ACTIVE:% seconds', v_retry_after;
  END IF;

  -- 6. Allow + update state.
  v_new_cooldown := v_now + (v_cooldown_seconds || ' seconds')::interval;

  INSERT INTO chat_rate_limit_state (user_id, room_id, last_message_at, messages_last_minute, cooldown_until, updated_at)
  VALUES (v_user_id, NEW.room_id, v_now, 1, v_new_cooldown, v_now)
  ON CONFLICT (user_id) DO UPDATE SET
    room_id = NEW.room_id,
    last_message_at = v_now,
    messages_last_minute = CASE
      WHEN chat_rate_limit_state.last_message_at < v_now - interval '60 seconds' THEN 1
      ELSE chat_rate_limit_state.messages_last_minute + 1
    END,
    cooldown_until = v_new_cooldown,
    updated_at = v_now;

  RETURN NEW;
END;
$$;

-- Wire the trigger on chat_messages.
DROP TRIGGER IF EXISTS trg_chat_rate_limit ON chat_messages;
CREATE TRIGGER trg_chat_rate_limit
  BEFORE INSERT ON chat_messages
  FOR EACH ROW
  EXECUTE FUNCTION enforce_chat_rate_limit();

COMMENT ON FUNCTION enforce_chat_rate_limit() IS
  'v16 CDC-005 - Tiered chat rate limit enforced at DB level via BEFORE INSERT trigger. Raises CHAT_RATE_LIMIT_ACTIVE on violation.';
