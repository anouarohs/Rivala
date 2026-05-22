-- v17 — 3-Stand System: kind discriminator + leaderboard + partner tables.
--
-- Anouar directive (2026-05-23): three distinct stand categories with
-- distinct economics:
--   1. leaderboard — auto-rotated free reward (weekly cycle, cron-driven)
--   2. purchased   — existing tipster bookings via R-Coins / IAP (0010)
--   3. partner     — B2B negotiated contracts with external brands
--
-- All three share stand_slots zones + stand_impressions + stand_clicks
-- telemetry (LAW-26 — single source of truth on the server). Discriminator
-- is the new stand_slots.kind column. Read path is the v_active_stands
-- view (unions the 3 booking sources).
--
-- See docs/RIVALA_v17_3STAND_ARCHITECTURE.md for the full design doc.

-- ── 1. Add kind discriminator to stand_slots ────────────────────────
ALTER TABLE stand_slots
  ADD COLUMN IF NOT EXISTS kind text NOT NULL DEFAULT 'purchased'
    CHECK (kind IN ('purchased', 'leaderboard', 'partner'));

COMMENT ON COLUMN stand_slots.kind IS
  'v17 - Discriminator: purchased (tipster R-Coin/IAP) | leaderboard (weekly auto-reward) | partner (B2B contract).';

CREATE INDEX IF NOT EXISTS idx_stand_slots_kind
  ON stand_slots (kind, is_active)
  WHERE is_active = true;

-- ── 2. leaderboard_stands — auto-rotated weekly winners ─────────────
-- Populated by the assign-leaderboard-stands cron EF every Monday 00:01 UTC.
-- Replaces NO existing table; coexists with stand_bookings.
CREATE TABLE IF NOT EXISTS leaderboard_stands (
  id                   uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slot_id              uuid NOT NULL REFERENCES stand_slots ON DELETE CASCADE,
  user_id              uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  rank_position        int NOT NULL,
  selection_criterion  text NOT NULL,                  -- 'global_top1' | 'country_top3:MA' | 'streak_top1' | etc.
  week_start           date NOT NULL,                  -- Monday of the active week
  starts_at            timestamptz NOT NULL,
  ends_at              timestamptz NOT NULL,
  metadata             jsonb,                          -- {streak_days, accuracy, picks_count, ...}
  created_at           timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT leaderboard_stands_no_overlap UNIQUE(slot_id, week_start)
);

CREATE INDEX IF NOT EXISTS idx_leaderboard_stands_active
  ON leaderboard_stands (slot_id, starts_at, ends_at);

-- LAW-06 self-heal: original predicate `WHERE ends_at > now()` is
-- invalid for a partial index because now() is STABLE not IMMUTABLE.
-- The full index is fine; queries that filter on `ends_at > now()`
-- still benefit from the BTree on ends_at.

CREATE INDEX IF NOT EXISTS idx_leaderboard_stands_user
  ON leaderboard_stands (user_id, week_start DESC);

ALTER TABLE leaderboard_stands ENABLE ROW LEVEL SECURITY;

-- Anyone authenticated can read active leaderboard stands (public surface).
CREATE POLICY "leaderboard_stands_select_active" ON leaderboard_stands
  FOR SELECT
  TO authenticated
  USING (ends_at > now());

-- Only service_role inserts/updates (cron-driven). No client mutation.

COMMENT ON TABLE leaderboard_stands IS
  'v17 - Weekly auto-rotated featured users from leaderboard winners. Cron-driven, no payment.';
COMMENT ON COLUMN leaderboard_stands.selection_criterion IS
  'How the winner was picked. Examples: global_top1, country_top3:MA, tipster_otw, streak_top1, climber_top1, underdog_top1.';

-- ── 3. partner_stand_contracts — B2B negotiated placements ──────────
-- Manually entered by ops (Retool / Supabase Studio). The schema captures
-- contract metadata for accounting + compliance audit. The actual creative
-- (logo URL, destination URL, copy) lives here so client renders without
-- any extra round-trip.
CREATE TABLE IF NOT EXISTS partner_stand_contracts (
  id                       uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slot_id                  uuid NOT NULL REFERENCES stand_slots ON DELETE CASCADE,
  partner_name             text NOT NULL,
  partner_logo_url         text,
  partner_destination_url  text,                                          -- where the click goes (https://)
  partner_caption          text,                                          -- "Présenté par Adidas"
  contract_amount_usd      numeric(12,2) NOT NULL CHECK (contract_amount_usd >= 0),
  contract_currency        text NOT NULL DEFAULT 'USD',
  starts_at                timestamptz NOT NULL,
  ends_at                  timestamptz NOT NULL,
  status                   text NOT NULL DEFAULT 'draft'
    CHECK (status IN ('draft', 'pending_approval', 'active', 'paused', 'expired', 'cancelled')),
  insertion_order_url      text,                                          -- signed PDF in private storage
  contact_email            text,
  notes                    text,
  approved_by              uuid REFERENCES profiles,
  approved_at              timestamptz,
  created_at               timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT partner_dates_valid CHECK (ends_at > starts_at),
  CONSTRAINT partner_destination_https CHECK (
    partner_destination_url IS NULL OR partner_destination_url LIKE 'https://%'
  )
);

CREATE INDEX IF NOT EXISTS idx_partner_contracts_active
  ON partner_stand_contracts (slot_id, starts_at, ends_at)
  WHERE status = 'active';

CREATE INDEX IF NOT EXISTS idx_partner_contracts_status
  ON partner_stand_contracts (status, ends_at);

ALTER TABLE partner_stand_contracts ENABLE ROW LEVEL SECURITY;

-- Active partner placements are public (rendered in client).
CREATE POLICY "partner_contracts_select_active" ON partner_stand_contracts
  FOR SELECT
  TO authenticated
  USING (status = 'active' AND ends_at > now());

-- All other operations require service_role (ops via Supabase Studio).

COMMENT ON TABLE partner_stand_contracts IS
  'v17 - B2B advertising contracts for partner stands. Ops-managed, never client-mutated.';
COMMENT ON COLUMN partner_stand_contracts.partner_destination_url IS
  'External URL opened via SafariViewController. Must start with https:// (Apple 5.1.1 + 4.0).';

-- ── 4. v_active_stands view ─ unifies the 3 booking sources ─────────
-- Single read path used by Flutter StandRepository.getActiveStandsForZone(zone).
-- Returns one row per active stand regardless of kind.
CREATE OR REPLACE VIEW v_active_stands AS
SELECT
  s.id                                                       AS slot_id,
  s.code                                                     AS slot_code,
  s.zone                                                     AS slot_zone,
  s.kind                                                     AS slot_kind,
  COALESCE(b.tipster_user_id, l.user_id)                     AS user_id,
  pc.partner_name,
  pc.partner_logo_url,
  pc.partner_destination_url,
  pc.partner_caption,
  l.selection_criterion,
  l.rank_position,
  l.metadata                                                 AS leaderboard_metadata,
  COALESCE(b.starts_at, l.starts_at, pc.starts_at)           AS starts_at,
  COALESCE(b.ends_at,   l.ends_at,   pc.ends_at)             AS ends_at,
  CASE
    WHEN s.kind = 'purchased'   THEN b.id
    WHEN s.kind = 'leaderboard' THEN l.id
    WHEN s.kind = 'partner'     THEN pc.id
  END                                                        AS booking_ref_id
FROM stand_slots s
LEFT JOIN stand_bookings b
       ON b.slot_id = s.id
      AND b.status = 'active'
      AND b.starts_at <= now()
      AND b.ends_at   >  now()
      AND s.kind = 'purchased'
LEFT JOIN leaderboard_stands l
       ON l.slot_id = s.id
      AND l.starts_at <= now()
      AND l.ends_at   >  now()
      AND s.kind = 'leaderboard'
LEFT JOIN partner_stand_contracts pc
       ON pc.slot_id = s.id
      AND pc.status = 'active'
      AND pc.starts_at <= now()
      AND pc.ends_at   >  now()
      AND s.kind = 'partner'
WHERE s.is_active = true
  AND (b.id IS NOT NULL OR l.id IS NOT NULL OR pc.id IS NOT NULL);

COMMENT ON VIEW v_active_stands IS
  'v17 - Unified active stand view across purchased | leaderboard | partner kinds. Read-only public view.';

GRANT SELECT ON v_active_stands TO authenticated;
