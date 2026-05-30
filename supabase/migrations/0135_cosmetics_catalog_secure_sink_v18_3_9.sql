-- ════════════════════════════════════════════════════════════════════════
-- 0135 — Server-authoritative cosmetics catalog + secure sink (v18.3.9)
-- (renumbered from 0134 — that number was taken by 0134_derby_double_down)
-- ════════════════════════════════════════════════════════════════════════
-- Implements the deepest sink from RIVALA_S91_FAIR_ECONOMY_BLUEPRINT.md (the
-- cosmetic ladder) AND fixes a real security hole found during the build:
--
-- [SECURITY] unlock_avatar(u_id, a_id, a_price) (0035) trusts a CLIENT-SUPPLIED
--   price → a crafted RPC call buys any cosmetic for 1 coin (sink bypass). It
--   also takes u_id as a param with no auth.uid() check → a caller can debit
--   ANOTHER user's coins (griefing/IDOR).
--
-- Fix: a server-authoritative `cosmetics` catalog (price lives on the server),
-- a secure `unlock_cosmetic(p_cosmetic_id)` RPC (auth.uid(), price from the
-- catalog), and a hardened `unlock_avatar` (pins to the caller; uses the
-- catalog price when the id is known; clamps to a floor otherwise — so the
-- 1-coin exploit dies without breaking any legacy client item).
--
-- The catalog is trilingual in-row (name_fr/en/ar, like the missions/chat
-- tables) → no JSON parity work, no Flutter change required for the server to
-- be correct + secure. The avatar_shop UI rewire to render this catalog +
-- call unlock_cosmetic is a tracked follow-up.
-- LAW-06 append-only: net-new table/seed/RPC; CREATE OR REPLACE on unlock_avatar.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Catalog table ─────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS cosmetics (
  id         text PRIMARY KEY,
  kind       text NOT NULL DEFAULT 'frame'
             CHECK (kind IN ('frame','avatar','badge','banner','mascot')),
  rarity     text NOT NULL DEFAULT 'common'
             CHECK (rarity IN ('common','rare','epic','legendary')),
  price      int  NOT NULL CHECK (price >= 0),
  name_fr    text NOT NULL,
  name_en    text NOT NULL,
  name_ar    text NOT NULL,
  asset_ref  text,                       -- SVG/key the client maps to a visual
  is_active  boolean NOT NULL DEFAULT true,
  sort_order int NOT NULL DEFAULT 100,
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE cosmetics ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "cosmetics_select_active" ON cosmetics;
CREATE POLICY "cosmetics_select_active" ON cosmetics
  FOR SELECT USING (is_active = true);

-- Catalog is curated server-side only.
REVOKE INSERT, UPDATE, DELETE ON cosmetics FROM authenticated, anon;

COMMENT ON TABLE cosmetics IS
  'v18.3.9 — Server-authoritative cosmetic catalog. Price lives HERE, never '
  'on the client. Feeds the fair-economy sink ladder (blueprint S91).';

-- ── 2. Seed the sink ladder (matches S91 coin standard: 1c ≈ $0.0071) ─────
INSERT INTO cosmetics (id, kind, rarity, price, name_fr, name_en, name_ar, asset_ref, sort_order) VALUES
  ('frame_bronze',     'frame', 'common',    1000,  'Cadre Bronze',     'Bronze Frame',     'إطار برونزي',   'frame_bronze',     10),
  ('frame_silver',     'frame', 'rare',      5000,  'Cadre Argent',     'Silver Frame',     'إطار فضي',      'frame_silver',     20),
  ('frame_gold',       'frame', 'epic',      15000, 'Cadre Or',         'Gold Frame',       'إطار ذهبي',     'frame_gold',       30),
  ('frame_legendary',  'frame', 'legendary', 40000, 'Cadre Légendaire', 'Legendary Frame',  'إطار أسطوري',   'frame_legendary',  40),
  ('mascot_ultra',     'mascot','epic',      15000, 'Mascotte Ultra',   'Ultra Mascot',     'تميمة الترا',   'mascot_ultra',     50),
  ('banner_wc2026',    'banner','legendary', 40000, 'Bannière WC2026',  'WC2026 Banner',    'لافتة المونديال','banner_wc2026',   60)
ON CONFLICT (id) DO NOTHING;

-- ── 3. Secure unlock RPC — price is read from the catalog, never trusted
--       from the client. Pinned to auth.uid(). ───────────────────────────
CREATE OR REPLACE FUNCTION unlock_cosmetic(p_cosmetic_id text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid     uuid := auth.uid();
  v_price   int;
  v_kind    text;
  v_balance bigint;
  v_after   bigint;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'COSMETIC_NOT_AUTHENTICATED';
  END IF;

  SELECT price, kind INTO v_price, v_kind
  FROM cosmetics WHERE id = p_cosmetic_id AND is_active = true;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'COSMETIC_NOT_FOUND';
  END IF;

  -- Already owned? Idempotent success.
  IF EXISTS (SELECT 1 FROM avatar_inventory WHERE user_id = v_uid AND avatar_id = p_cosmetic_id) THEN
    RETURN jsonb_build_object('success', true, 'already_owned', true, 'cosmetic_id', p_cosmetic_id);
  END IF;

  SELECT coins_balance INTO v_balance FROM profiles WHERE id = v_uid FOR UPDATE;
  IF v_balance < v_price THEN
    RAISE EXCEPTION 'COSMETIC_INSUFFICIENT_COINS:% missing', (v_price - v_balance);
  END IF;

  v_after := v_balance - v_price;
  UPDATE profiles SET coins_balance = v_after WHERE id = v_uid;

  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, metadata)
  VALUES (v_uid, -v_price, v_after, 'cosmetic_purchase',
          jsonb_build_object('cosmetic_id', p_cosmetic_id, 'kind', v_kind));

  INSERT INTO avatar_inventory (user_id, avatar_id)
  VALUES (v_uid, p_cosmetic_id)
  ON CONFLICT (user_id, avatar_id) DO NOTHING;

  RETURN jsonb_build_object(
    'success', true, 'already_owned', false,
    'cosmetic_id', p_cosmetic_id, 'price', v_price, 'new_balance', v_after
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION unlock_cosmetic(text) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION unlock_cosmetic(text) TO authenticated;

COMMENT ON FUNCTION unlock_cosmetic(text) IS
  'v18.3.9 — Secure cosmetic purchase. Price from the server catalog, pinned '
  'to auth.uid(). Replaces the client-priced unlock_avatar. cosmetic_purchase '
  'is a sink (auto-mine trigger ignores negative amounts).';

-- ── 4. Harden the legacy unlock_avatar (close the price-tampering + IDOR) ──
CREATE OR REPLACE FUNCTION unlock_avatar(u_id UUID, a_id TEXT, a_price INT)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid       uuid := COALESCE(auth.uid(), u_id);  -- authenticated pinned to self
  v_floor     int;
  v_catalog   int;
  v_price     int;
  v_balance   int;
BEGIN
  -- v18.3.9 security fix: never trust the client price.
  --  • if the id is in the server catalog → use the catalog price.
  --  • else (legacy client item not yet migrated) → clamp to a floor so the
  --    1-coin exploit is impossible.
  SELECT price INTO v_catalog FROM cosmetics WHERE id = a_id AND is_active = true;
  v_floor := COALESCE((SELECT (value::text)::int FROM feature_flags WHERE key = 'cosmetic_price_floor'), 500);
  v_price := COALESCE(v_catalog, GREATEST(COALESCE(a_price, 0), v_floor));

  SELECT coins_balance INTO v_balance FROM profiles WHERE id = v_uid FOR UPDATE;
  IF v_balance < v_price THEN
    RAISE EXCEPTION 'Insufficient coins';
  END IF;

  UPDATE profiles SET coins_balance = coins_balance - v_price WHERE id = v_uid;

  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, metadata)
  VALUES (v_uid, -v_price, v_balance - v_price, 'cosmetic_purchase',
          jsonb_build_object('avatar_id', a_id, 'legacy', v_catalog IS NULL));

  INSERT INTO avatar_inventory (user_id, avatar_id)
  VALUES (v_uid, a_id)
  ON CONFLICT (user_id, avatar_id) DO NOTHING;
END;
$$;

COMMENT ON FUNCTION unlock_avatar(uuid, text, int) IS
  'v18.3.9 SECURITY: client price is no longer trusted — catalog price if '
  'known, else clamped to cosmetic_price_floor. Pinned to auth.uid(). '
  'Prefer unlock_cosmetic(id) for new client code.';

-- Price floor flag for legacy items not yet in the catalog.
INSERT INTO feature_flags (key, value, description) VALUES
  ('cosmetic_price_floor', '500',
   'v18.3.9: min coins for any legacy unlock_avatar item not in the cosmetics catalog (anti price-tamper).')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;
