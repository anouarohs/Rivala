-- ════════════════════════════════════════════════════════════════════════
-- 0144 — Ad-game-bonus foundation: the reusable "▶ ad → bonus" server slot
--        (B11 slice 1, v18.3.24)
-- ════════════════════════════════════════════════════════════════════════
-- S94 B11: the 0136 per-loop ad slots (ad_wheel_extra_spin_cap, etc.) were
-- config-only — no game read them, so the "▶ watch a 15s ad → bonus" revenue
-- UX (the founder's engine, alongside B6) was unbuilt.
--
-- This ships the SHARED server primitive every farming loop will call: a
-- per-UTC-day, per-slot counter + an atomic try-consume helper that enforces
-- the slot's daily cap. A game EF calls try_consume_ad_game_bonus(uid, slot,
-- cap) when the client asserts an ad was watched; on success the loop grants
-- its bonus (free wheel spin, extra shots, skip cooldown, …). Same honest
-- scope as B6: client-asserted + hard-capped per day (AdMob SSV = Phase-2).
--
-- Ads gate ONLY the farming loops — never predictions/tipster/leaderboard.
-- The first consumer wired is the Rival Wheel (0144 companion EF change);
-- the other slots reuse this exact helper with their own slot + cap flag.
-- LAW-06 append-only.
-- ════════════════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS ad_game_bonus_claims (
  user_id    uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  claimed_on date NOT NULL DEFAULT (now() AT TIME ZONE 'UTC')::date,
  slot       text NOT NULL,
  count      int  NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, claimed_on, slot)
);

ALTER TABLE ad_game_bonus_claims ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "ad_game_bonus_select_own" ON ad_game_bonus_claims;
CREATE POLICY "ad_game_bonus_select_own" ON ad_game_bonus_claims
  FOR SELECT TO authenticated USING (user_id = (select auth.uid()));

-- Only the SECURITY DEFINER helper writes this table.
REVOKE INSERT, UPDATE, DELETE ON ad_game_bonus_claims FROM authenticated, anon;

COMMENT ON TABLE ad_game_bonus_claims IS
  'v18.3.24 B11 — per-UTC-day, per-slot ad-bonus counter. Cap enforced by '
  'try_consume_ad_game_bonus. Client-readable (own rows) so the UI can show '
  '"N left today".';

-- ── atomic try-consume: increment under cap, return whether granted ──────
CREATE OR REPLACE FUNCTION try_consume_ad_game_bonus(
  p_user_id uuid,
  p_slot    text,
  p_cap     int
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_today date := (now() AT TIME ZONE 'UTC')::date;
  v_count int;
BEGIN
  IF p_user_id IS NULL OR p_slot IS NULL OR COALESCE(p_cap, 0) <= 0 THEN
    RETURN false;
  END IF;

  -- Row-locked upsert-increment (concurrent claims serialize on the PK).
  INSERT INTO ad_game_bonus_claims (user_id, claimed_on, slot, count)
  VALUES (p_user_id, v_today, p_slot, 1)
  ON CONFLICT (user_id, claimed_on, slot)
    DO UPDATE SET count = ad_game_bonus_claims.count + 1, updated_at = now()
  RETURNING count INTO v_count;

  IF v_count > p_cap THEN
    -- Over the daily cap → undo the increment, deny.
    UPDATE ad_game_bonus_claims
       SET count = count - 1
     WHERE user_id = p_user_id AND claimed_on = v_today AND slot = p_slot;
    RETURN false;
  END IF;

  RETURN true;
END;
$$;

REVOKE EXECUTE ON FUNCTION try_consume_ad_game_bonus(uuid, text, int) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION try_consume_ad_game_bonus(uuid, text, int) TO service_role;

COMMENT ON FUNCTION try_consume_ad_game_bonus(uuid, text, int) IS
  'v18.3.24 B11 — atomically consume one ad-bonus for (user, slot) if under the '
  'per-day cap. Returns true if granted. Called by game EFs after a watched ad.';
