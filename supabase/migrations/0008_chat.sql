-- Migration 0008: Chat system
-- chat_rooms, chat_messages (partitioned), chat_reactions, mute_history, blocked_users

-- Chat rooms
CREATE TABLE IF NOT EXISTS chat_rooms (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  type room_type NOT NULL,
  scope text,          -- 'general_fr', 'country_MA', 'league_botola', 'match:<uuid>', etc.
  name_fr text,
  name_ar text,
  name_en text,
  match_id uuid REFERENCES matches ON DELETE SET NULL,
  is_active boolean DEFAULT true,
  is_archived boolean DEFAULT false,
  archived_at timestamptz,
  member_count int DEFAULT 0,       -- approximate, updated by trigger
  max_members int DEFAULT 100000,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_rooms_type ON chat_rooms(type, is_active);
CREATE INDEX IF NOT EXISTS idx_rooms_scope ON chat_rooms(scope) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_rooms_match ON chat_rooms(match_id) WHERE match_id IS NOT NULL;

ALTER TABLE chat_rooms ENABLE ROW LEVEL SECURITY;
CREATE POLICY "rooms_select_public" ON chat_rooms FOR SELECT USING (is_active = true);

-- Chat messages (partitioned by month)
CREATE TABLE IF NOT EXISTS chat_messages (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  room_id uuid NOT NULL REFERENCES chat_rooms,
  user_id uuid NOT NULL REFERENCES profiles,
  content text NOT NULL CHECK (length(content) <= 500),
  type text DEFAULT 'text' CHECK (type IN ('text','reaction','system','sponsored_pin')),
  reply_to_id uuid,
  is_flagged boolean DEFAULT false,
  is_deleted boolean DEFAULT false,
  moderation_result jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE IF NOT EXISTS chat_messages_2026_05 PARTITION OF chat_messages
  FOR VALUES FROM ('2026-05-01') TO ('2026-06-01');
CREATE TABLE IF NOT EXISTS chat_messages_2026_06 PARTITION OF chat_messages
  FOR VALUES FROM ('2026-06-01') TO ('2026-07-01');
CREATE TABLE IF NOT EXISTS chat_messages_2026_07 PARTITION OF chat_messages
  FOR VALUES FROM ('2026-07-01') TO ('2026-08-01');
CREATE TABLE IF NOT EXISTS chat_messages_2026_08 PARTITION OF chat_messages
  FOR VALUES FROM ('2026-08-01') TO ('2026-09-01');

CREATE INDEX IF NOT EXISTS idx_chat_msg_room_created ON chat_messages(room_id, created_at DESC);

ALTER TABLE chat_messages ENABLE ROW LEVEL SECURITY;

-- Rate limit: max 5 messages per 10 seconds per user
CREATE POLICY "msg_insert_self_rate_limited" ON chat_messages FOR INSERT
  WITH CHECK (
    auth.uid() = user_id
    AND NOT EXISTS (
      SELECT 1 FROM profiles WHERE id = auth.uid() AND (is_banned OR is_shadow_banned)
    )
    AND (
      SELECT count(*) FROM chat_messages
      WHERE user_id = auth.uid() AND created_at > now() - interval '10 seconds'
    ) < 5
  );

-- Lounge tipsters: write restricted to verified roles
CREATE POLICY "lounge_write_verified_only" ON chat_messages FOR INSERT
  WITH CHECK (
    (SELECT scope FROM chat_rooms WHERE id = room_id) != 'lounge_tipsters'
    OR (
      SELECT role FROM profiles WHERE id = auth.uid()
    ) IN ('verified_tipster','sponsor','founder')
  );

-- Read all non-deleted messages
CREATE POLICY "msg_select_public" ON chat_messages FOR SELECT
  USING (NOT is_deleted OR auth.uid() = user_id);

-- Soft delete self within 2 minutes
CREATE POLICY "msg_delete_self_2min" ON chat_messages FOR UPDATE
  USING (
    auth.uid() = user_id
    AND created_at > now() - interval '2 minutes'
  )
  WITH CHECK (is_deleted = true);

-- Chat reactions (7 fixed types)
CREATE TABLE IF NOT EXISTS chat_reactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  message_id uuid NOT NULL,
  message_created_at timestamptz NOT NULL,   -- needed for partition FK
  room_id uuid NOT NULL REFERENCES chat_rooms,
  user_id uuid NOT NULL REFERENCES profiles,
  reaction text NOT NULL CHECK (reaction IN ('but','rouge','masterclass','scam','hold','wtf','respect')),
  created_at timestamptz DEFAULT now(),
  UNIQUE(message_id, user_id, reaction),
  FOREIGN KEY (message_id, message_created_at) REFERENCES chat_messages(id, created_at)
);

CREATE INDEX IF NOT EXISTS idx_reactions_msg ON chat_reactions(message_id);
CREATE INDEX IF NOT EXISTS idx_reactions_room ON chat_reactions(room_id, created_at DESC);

ALTER TABLE chat_reactions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "reactions_select_public" ON chat_reactions FOR SELECT USING (true);
CREATE POLICY "reactions_insert_self" ON chat_reactions FOR INSERT
  WITH CHECK (auth.uid() = user_id);
CREATE POLICY "reactions_delete_self" ON chat_reactions FOR DELETE
  USING (auth.uid() = user_id);

-- Mute history
CREATE TABLE IF NOT EXISTS mute_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles,
  muted_by text NOT NULL CHECK (muted_by IN ('system','admin')),
  reason text,
  muted_at timestamptz DEFAULT now(),
  unmuted_at timestamptz,
  duration_hours int
);

CREATE INDEX IF NOT EXISTS idx_mute_user ON mute_history(user_id, muted_at DESC);

ALTER TABLE mute_history ENABLE ROW LEVEL SECURITY;
CREATE POLICY "mute_select_self" ON mute_history FOR SELECT
  USING (auth.uid() = user_id);

-- Blocked users
CREATE TABLE IF NOT EXISTS blocked_users (
  blocker_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  blocked_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  created_at timestamptz DEFAULT now(),
  PRIMARY KEY (blocker_id, blocked_id)
);

ALTER TABLE blocked_users ENABLE ROW LEVEL SECURITY;
CREATE POLICY "blocked_select_self" ON blocked_users FOR SELECT
  USING (auth.uid() = blocker_id);
CREATE POLICY "blocked_insert_self" ON blocked_users FOR INSERT
  WITH CHECK (auth.uid() = blocker_id AND blocker_id != blocked_id);
CREATE POLICY "blocked_delete_self" ON blocked_users FOR DELETE
  USING (auth.uid() = blocker_id);
