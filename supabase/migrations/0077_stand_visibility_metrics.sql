-- S80.1: Stand slot visibility metrics RPC
-- Returns 30-day rolling impressions, clicks, CTR for a given slot.
-- Used by the StandVisibilityCard widget to show tipsters what they're buying.

CREATE OR REPLACE FUNCTION get_stand_slot_visibility_v1(
  p_slot_id text
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER STABLE
AS $$
DECLARE
  v_impressions bigint;
  v_clicks bigint;
  v_ctr numeric(5,2);
  v_bookings int;
BEGIN
  -- Count impressions in last 30 days for this slot
  SELECT COALESCE(COUNT(*), 0) INTO v_impressions
  FROM stand_impressions
  WHERE slot_id = p_slot_id
    AND created_at > now() - interval '30 days';

  -- Count clicks in last 30 days for this slot
  SELECT COALESCE(COUNT(*), 0) INTO v_clicks
  FROM stand_clicks
  WHERE slot_id = p_slot_id
    AND created_at > now() - interval '30 days';

  -- Count active bookings in last 30 days
  SELECT COALESCE(COUNT(*), 0) INTO v_bookings
  FROM stand_bookings
  WHERE slot_id = p_slot_id
    AND status = 'active'
    AND starts_at > now() - interval '30 days';

  -- Need at least 1 booking with data to show metrics
  IF v_bookings = 0 AND v_impressions = 0 THEN
    RETURN jsonb_build_object('has_data', false);
  END IF;

  -- CTR = clicks / impressions * 100
  IF v_impressions > 0 THEN
    v_ctr := (v_clicks::numeric / v_impressions::numeric) * 100;
  ELSE
    v_ctr := 0;
  END IF;

  RETURN jsonb_build_object(
    'has_data', true,
    'impressions_30d', v_impressions,
    'clicks_30d', v_clicks,
    'ctr_percent', v_ctr,
    'active_bookings_30d', v_bookings
  );
END;
$$;
