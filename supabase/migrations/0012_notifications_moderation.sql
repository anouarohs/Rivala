-- Migration 0012: Notifications, moderation, telemetry, system

-- FCM tokens (push notifications)
CREATE TABLE IF NOT EXISTS fcm_tokens (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  token text NOT NULL,
  platform text NOT NULL CHECK (platform IN ('android','ios','web')),
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  last_used_at timestamptz DEFAULT now(),
  UNIQUE(user_id, token)
);

CREATE INDEX IF NOT EXISTS idx_fcm_user ON fcm_tokens(user_id) WHERE is_active = true;

ALTER TABLE fcm_tokens ENABLE ROW LEVEL SECURITY;
CREATE POLICY "fcm_select_self" ON fcm_tokens FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "fcm_insert_self" ON fcm_tokens FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "fcm_update_self" ON fcm_tokens FOR UPDATE USING (auth.uid() = user_id);

-- Notifications
CREATE TABLE IF NOT EXISTS notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  type text NOT NULL,              -- 'pick_settled','badge_unlocked','div_up','follow','chat_mention', etc.
  title_fr text,
  title_ar text,
  title_en text,
  body_fr text,
  body_ar text,
  body_en text,
  data jsonb,                      -- deep link data
  is_read boolean DEFAULT false,
  sent_at timestamptz,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_notif_user ON notifications(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_notif_unread ON notifications(user_id) WHERE is_read = false;

ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
CREATE POLICY "notif_select_self" ON notifications FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "notif_update_self" ON notifications FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Moderation reports
CREATE TABLE IF NOT EXISTS moderation_reports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  reporter_id uuid NOT NULL REFERENCES profiles,
  target_type text NOT NULL CHECK (target_type IN ('message','user','stand','tipster_profile')),
  target_id uuid NOT NULL,
  reason text NOT NULL CHECK (reason IN ('spam','harassment','gambling_ad','hate_speech','scam','inappropriate','other')),
  detail text CHECK (length(detail) <= 300),
  status text DEFAULT 'pending' CHECK (status IN ('pending','reviewed','dismissed','actioned')),
  reviewed_by uuid REFERENCES profiles,
  reviewed_at timestamptz,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_reports_pending ON moderation_reports(status, created_at)
  WHERE status = 'pending';
CREATE INDEX IF NOT EXISTS idx_reports_target ON moderation_reports(target_type, target_id);

ALTER TABLE moderation_reports ENABLE ROW LEVEL SECURITY;
CREATE POLICY "reports_insert_self" ON moderation_reports FOR INSERT
  WITH CHECK (auth.uid() = reporter_id);
CREATE POLICY "reports_select_self" ON moderation_reports FOR SELECT
  USING (auth.uid() = reporter_id);

-- User flags (internal risk markers)
CREATE TABLE IF NOT EXISTS user_flags (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  flag_type text NOT NULL,
  severity flag_severity NOT NULL,
  reason text,
  metadata jsonb,
  created_at timestamptz DEFAULT now(),
  resolved_at timestamptz
);

CREATE INDEX IF NOT EXISTS idx_flags_user ON user_flags(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_flags_unresolved ON user_flags(severity, created_at)
  WHERE resolved_at IS NULL;

ALTER TABLE user_flags ENABLE ROW LEVEL SECURITY;
-- Only service_role / admin reads these

-- Risk signals (automated fraud detection)
CREATE TABLE IF NOT EXISTS risk_signals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  signal_type text NOT NULL CHECK (signal_type IN (
    'multi_account','vpn','rapid_farming','suspicious_referral',
    'device_collision','market_concentration'
  )),
  confidence numeric(3,2) CHECK (confidence BETWEEN 0 AND 1),
  metadata jsonb,
  is_actioned boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_risk_user ON risk_signals(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_risk_unactioned ON risk_signals(signal_type, created_at)
  WHERE is_actioned = false;

ALTER TABLE risk_signals ENABLE ROW LEVEL SECURITY;
-- Only service_role reads/writes

-- Admin actions (immutable audit log)
CREATE TABLE IF NOT EXISTS admin_actions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_user_id uuid NOT NULL REFERENCES profiles,
  action_type text NOT NULL,
  target_type text NOT NULL,
  target_id uuid,
  reason text NOT NULL,
  metadata jsonb,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE admin_actions ENABLE ROW LEVEL SECURITY;
REVOKE UPDATE, DELETE ON admin_actions FROM authenticated;
REVOKE UPDATE, DELETE ON admin_actions FROM anon;
-- Only founders/admins can read
CREATE POLICY "admin_actions_select_admin" ON admin_actions FOR SELECT
  USING (
    (SELECT role FROM profiles WHERE id = auth.uid()) = 'founder'
  );

-- Telemetry: profile views (partitioned)
CREATE TABLE IF NOT EXISTS profile_views (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  viewer_id uuid REFERENCES profiles,
  viewed_user_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  source text,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE IF NOT EXISTS profile_views_2026_05 PARTITION OF profile_views
  FOR VALUES FROM ('2026-05-01') TO ('2026-06-01');
CREATE TABLE IF NOT EXISTS profile_views_2026_06 PARTITION OF profile_views
  FOR VALUES FROM ('2026-06-01') TO ('2026-07-01');
CREATE TABLE IF NOT EXISTS profile_views_2026_07 PARTITION OF profile_views
  FOR VALUES FROM ('2026-07-01') TO ('2026-08-01');

ALTER TABLE profile_views ENABLE ROW LEVEL SECURITY;
CREATE POLICY "pv_select_self" ON profile_views FOR SELECT
  USING (auth.uid() = viewed_user_id);

-- Telemetry: external link clicks (partitioned)
CREATE TABLE IF NOT EXISTS external_link_clicks (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  tipster_user_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  viewer_id uuid REFERENCES profiles,
  link_type text NOT NULL CHECK (link_type IN ('telegram','whatsapp','snap','website')),
  source text,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE IF NOT EXISTS external_link_clicks_2026_05 PARTITION OF external_link_clicks
  FOR VALUES FROM ('2026-05-01') TO ('2026-06-01');
CREATE TABLE IF NOT EXISTS external_link_clicks_2026_06 PARTITION OF external_link_clicks
  FOR VALUES FROM ('2026-06-01') TO ('2026-07-01');
CREATE TABLE IF NOT EXISTS external_link_clicks_2026_07 PARTITION OF external_link_clicks
  FOR VALUES FROM ('2026-07-01') TO ('2026-08-01');

ALTER TABLE external_link_clicks ENABLE ROW LEVEL SECURITY;
CREATE POLICY "elc_select_self" ON external_link_clicks FOR SELECT
  USING (auth.uid() = tipster_user_id);

-- Activity events (feed — partitioned)
CREATE TABLE IF NOT EXISTS activity_events (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  type text NOT NULL,              -- 'division_up','streak_milestone','quiz_perfect','room_hot','tipster_new_pick','country_climb'
  user_id uuid REFERENCES profiles ON DELETE CASCADE,
  metadata jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE IF NOT EXISTS activity_events_2026_05 PARTITION OF activity_events
  FOR VALUES FROM ('2026-05-01') TO ('2026-06-01');
CREATE TABLE IF NOT EXISTS activity_events_2026_06 PARTITION OF activity_events
  FOR VALUES FROM ('2026-06-01') TO ('2026-07-01');
CREATE TABLE IF NOT EXISTS activity_events_2026_07 PARTITION OF activity_events
  FOR VALUES FROM ('2026-07-01') TO ('2026-08-01');

ALTER TABLE activity_events ENABLE ROW LEVEL SECURITY;
CREATE POLICY "ae_select_public" ON activity_events FOR SELECT USING (true);

-- Event windows (WC phases, derby nights, etc.)
CREATE TABLE IF NOT EXISTS event_windows (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text UNIQUE NOT NULL,       -- 'wc2026_group_stage', 'derby_casa_rabat_20260601'
  name_fr text NOT NULL,
  name_ar text,
  name_en text,
  starts_at timestamptz NOT NULL,
  ends_at timestamptz NOT NULL,
  price_multiplier numeric(3,2) DEFAULT 1.0,
  is_active boolean DEFAULT true,
  metadata jsonb,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE event_windows ENABLE ROW LEVEL SECURITY;
CREATE POLICY "ew_select_public" ON event_windows FOR SELECT USING (is_active = true);

-- System tables
CREATE TABLE IF NOT EXISTS feature_flags (
  key text PRIMARY KEY,
  value jsonb NOT NULL,
  description text,
  is_active boolean DEFAULT true,
  updated_at timestamptz DEFAULT now(),
  updated_by uuid REFERENCES profiles
);

ALTER TABLE feature_flags ENABLE ROW LEVEL SECURITY;
CREATE POLICY "ff_select_public" ON feature_flags FOR SELECT USING (is_active = true);

-- System metrics (KPI tracking)
CREATE TABLE IF NOT EXISTS system_metrics (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  metric_key text NOT NULL,
  metric_value numeric,
  metadata jsonb,
  recorded_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_sm_key_time ON system_metrics(metric_key, recorded_at DESC);

ALTER TABLE system_metrics ENABLE ROW LEVEL SECURITY;
-- Only service_role writes/reads

-- Ranking formulas (versioned)
CREATE TABLE IF NOT EXISTS ranking_formulas (
  version text PRIMARY KEY,
  formula jsonb NOT NULL,
  effective_from timestamptz NOT NULL,
  effective_until timestamptz,
  notes text
);

ALTER TABLE ranking_formulas ENABLE ROW LEVEL SECURITY;
CREATE POLICY "rf_select_public" ON ranking_formulas FOR SELECT USING (true);
