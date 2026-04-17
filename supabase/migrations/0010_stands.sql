-- Migration 0010: Stands marketplace (paid visibility)

-- Stand slots (catalog from blueprint section 12.2)
CREATE TABLE IF NOT EXISTS stand_slots (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text UNIQUE NOT NULL,
  zone text NOT NULL,               -- 'homepage_hero', 'chat_room_pin_fr', etc.
  description_fr text,
  max_simultaneous int DEFAULT 1,
  price_24h_usd numeric(8,2),
  price_7d_usd numeric(8,2),
  price_30d_usd numeric(8,2),
  is_active boolean DEFAULT true,
  sort_order int DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE stand_slots ENABLE ROW LEVEL SECURITY;
CREATE POLICY "slots_select_public" ON stand_slots FOR SELECT USING (is_active = true);

-- Stand bookings
CREATE TABLE IF NOT EXISTS stand_bookings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slot_id uuid NOT NULL REFERENCES stand_slots,
  tipster_user_id uuid NOT NULL REFERENCES profiles,
  starts_at timestamptz NOT NULL,
  ends_at timestamptz NOT NULL,
  status stand_status DEFAULT 'pending',
  payment_ref text,                 -- stripe session_id or iap transaction_id
  creative jsonb NOT NULL,          -- {title, headline, cta_text, cta_url, bg_color, avatar_ring}
  impressions_count int DEFAULT 0,
  clicks_count int DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  CHECK (ends_at > starts_at)
);

CREATE INDEX IF NOT EXISTS idx_stand_active ON stand_bookings(slot_id, status, starts_at, ends_at)
  WHERE status = 'active';
CREATE INDEX IF NOT EXISTS idx_stand_tipster ON stand_bookings(tipster_user_id, created_at DESC);

ALTER TABLE stand_bookings ENABLE ROW LEVEL SECURITY;
CREATE POLICY "stand_select_active" ON stand_bookings FOR SELECT
  USING (status = 'active' OR auth.uid() = tipster_user_id);
CREATE POLICY "stand_insert_self" ON stand_bookings FOR INSERT
  WITH CHECK (auth.uid() = tipster_user_id);

-- Stand impressions (partitioned telemetry)
CREATE TABLE IF NOT EXISTS stand_impressions (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  booking_id uuid NOT NULL REFERENCES stand_bookings,
  slot_id uuid NOT NULL REFERENCES stand_slots,
  viewer_user_id uuid REFERENCES profiles,
  source text,                      -- 'chat_match:<id>', 'homepage_hero', etc.
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE IF NOT EXISTS stand_impressions_2026_05 PARTITION OF stand_impressions
  FOR VALUES FROM ('2026-05-01') TO ('2026-06-01');
CREATE TABLE IF NOT EXISTS stand_impressions_2026_06 PARTITION OF stand_impressions
  FOR VALUES FROM ('2026-06-01') TO ('2026-07-01');
CREATE TABLE IF NOT EXISTS stand_impressions_2026_07 PARTITION OF stand_impressions
  FOR VALUES FROM ('2026-07-01') TO ('2026-08-01');

ALTER TABLE stand_impressions ENABLE ROW LEVEL SECURITY;
-- Only service_role writes; tipster reads their own booking
CREATE POLICY "impressions_select_self" ON stand_impressions FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM stand_bookings WHERE id = booking_id AND tipster_user_id = auth.uid()
    )
  );

-- Stand clicks (partitioned telemetry)
CREATE TABLE IF NOT EXISTS stand_clicks (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  booking_id uuid NOT NULL REFERENCES stand_bookings,
  slot_id uuid NOT NULL REFERENCES stand_slots,
  viewer_user_id uuid REFERENCES profiles,
  destination_type text CHECK (destination_type IN ('profile','external_telegram','external_whatsapp','external_snap','external_website')),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE IF NOT EXISTS stand_clicks_2026_05 PARTITION OF stand_clicks
  FOR VALUES FROM ('2026-05-01') TO ('2026-06-01');
CREATE TABLE IF NOT EXISTS stand_clicks_2026_06 PARTITION OF stand_clicks
  FOR VALUES FROM ('2026-06-01') TO ('2026-07-01');
CREATE TABLE IF NOT EXISTS stand_clicks_2026_07 PARTITION OF stand_clicks
  FOR VALUES FROM ('2026-07-01') TO ('2026-08-01');

ALTER TABLE stand_clicks ENABLE ROW LEVEL SECURITY;
CREATE POLICY "clicks_select_self" ON stand_clicks FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM stand_bookings WHERE id = booking_id AND tipster_user_id = auth.uid()
    )
  );
