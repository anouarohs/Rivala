-- Migration 0021: RPCs for Stands Telemetry and Fetching
-- Optimized for P6 Stands Marketplace

-- 1. Helper to fetch active stands for a specific zone
-- Returns limited random active stands for the zone
CREATE OR REPLACE FUNCTION get_active_stands(p_zone text)
RETURNS SETOF jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  RETURN QUERY
  SELECT 
    jsonb_build_object(
      'id', b.id,
      'slot_code', s.code,
      'zone', s.zone,
      'tipster_id', b.tipster_user_id,
      'tipster_name', p.display_name,
      'tipster_avatar', p.avatar_url,
      'creative', b.creative,
      'starts_at', b.starts_at,
      'ends_at', b.ends_at
    )
  FROM stand_bookings b
  JOIN stand_slots s ON b.slot_id = s.id
  JOIN profiles p ON b.tipster_user_id = p.id
  WHERE s.zone = p_zone
    AND b.status = 'active'
    AND now() BETWEEN b.starts_at AND b.ends_at
  ORDER BY random()
  LIMIT (SELECT max_simultaneous FROM stand_slots WHERE zone = p_zone LIMIT 1);
END;
$$;

-- 2. Atomic RPC to track impression
CREATE OR REPLACE FUNCTION track_stand_impression(p_booking_id uuid, p_source text DEFAULT NULL)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_slot_id uuid;
BEGIN
  -- 1. Increment counter on booking
  UPDATE stand_bookings 
  SET impressions_count = impressions_count + 1
  WHERE id = p_booking_id
  RETURNING slot_id INTO v_slot_id;

  -- 2. Insert into partitioned telemetry
  IF FOUND THEN
    INSERT INTO stand_impressions (booking_id, slot_id, viewer_user_id, source)
    VALUES (p_booking_id, v_slot_id, auth.uid(), p_source);
  END IF;
END;
$$;

-- 3. Atomic RPC to track click
CREATE OR REPLACE FUNCTION track_stand_click(p_booking_id uuid, p_destination_type text DEFAULT 'profile')
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_slot_id uuid;
BEGIN
  -- 1. Increment counter on booking
  UPDATE stand_bookings 
  SET clicks_count = clicks_count + 1
  WHERE id = p_booking_id
  RETURNING slot_id INTO v_slot_id;

  -- 2. Insert into partitioned telemetry
  IF FOUND THEN
    INSERT INTO stand_clicks (booking_id, slot_id, viewer_user_id, destination_type)
    VALUES (p_booking_id, v_slot_id, auth.uid(), p_destination_type);
  END IF;
END;
$$;

-- Grant permissions (RLS still applies on tables, but RPCs are SECURITY DEFINER)
GRANT EXECUTE ON FUNCTION get_active_stands(text) TO authenticated;
GRANT EXECUTE ON FUNCTION track_stand_impression(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION track_stand_click(uuid, text) TO authenticated;
