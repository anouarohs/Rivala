-- ════════════════════════════════════════════════════════════════════════
-- 0157 — S114 (D11) : la boutique d'avatars entre dans le catalogue serveur
-- ════════════════════════════════════════════════════════════════════════
-- DEUX défauts fermés d'un coup :
--
-- 1. AFFICHÉ ≠ DÉBITÉ (D11). Le client (avatar_repository.dart:60-145)
--    affiche `referee` GRATUIT (0) et `starter_pack` à 250, mais aucun de
--    ces ids n'existait dans `cosmetics` : `unlock_avatar` (0135:146-148)
--    tombait donc sur `GREATEST(prix_client, cosmetic_price_floor=500)` et
--    débitait 500. Le joueur lisait « gratuit », le ledger disait -500.
--    → On seede les 10 ids hérités avec les prix que le client AFFICHE :
--      le catalogue serveur devient la vérité, l'affichage colle déjà, et
--      chaque prix est retunable par UPDATE sans release.
--
-- 2. EXPLOIT open_pack (trouvé en écrivant ce correctif, absent de l'audit).
--    `open_pack(u_id, pack_id, p_cost)` (0049:179) débitait `p_cost` TEL
--    QUEL — aucun plancher, aucun catalogue. Un client modifié appelait
--    `open_pack(uid, 'mythic_chest', 0)` et gagnait un avatar
--    epic/legendary pour ZÉRO coin. Réécrit : le prix vient du catalogue ;
--    id inconnu → GREATEST(p_cost, floor), même filet que unlock_avatar.
--    Signature INCHANGÉE (le client déployé continue d'appeler avec
--    p_cost ; il est simplement ignoré quand le catalogue connaît l'id).
--
-- Raretés : le CHECK de `cosmetics` n'accepte que
-- common/rare/epic/legendary — les raretés d'affichage du client
-- (iconic/mythic/classic/elite/legend) restent côté client, on mappe ici
-- sur l'échelle serveur (métadonnée, aucun impact visuel).
--
-- LAW-06 append-only : net-new seed + extension d'un CHECK + un
-- CREATE OR REPLACE. 0049 et 0135 restent intacts.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Le CHECK `kind` apprend 'pack' ────────────────────────────────────
ALTER TABLE cosmetics DROP CONSTRAINT IF EXISTS cosmetics_kind_check;
ALTER TABLE cosmetics ADD CONSTRAINT cosmetics_kind_check
  CHECK (kind IN ('frame','avatar','badge','banner','mascot','pack'));

-- ── 2. Seed : les 10 ids hérités, aux prix affichés par le client ────────
INSERT INTO cosmetics (id, kind, rarity, price, name_fr, name_en, name_ar, asset_ref, sort_order) VALUES
  ('referee',      'avatar', 'common',    0,     'L''Arbitre',       'The Referee',   'الحكم',           'referee',      70),
  ('ultra_fan',    'avatar', 'rare',      500,   'Ultra Fan',        'Ultra Fan',     'المشجع الترا',    'ultra_fan',    71),
  ('gentleman_uk', 'avatar', 'rare',      1000,  'Gentleman UK',     'UK Gentleman',  'الجنتلمان',       'gentleman_uk', 72),
  ('coq_fr',       'avatar', 'epic',      1500,  'Coq FR',           'FR Rooster',    'الديك الفرنسي',   'coq_fr',       73),
  ('lion_atlas',   'avatar', 'epic',      2000,  'Lion de l''Atlas', 'Atlas Lion',    'أسد الأطلس',      'lion_atlas',   74),
  ('wall_keeper',  'avatar', 'legendary', 5000,  'Wall Keeper',      'Wall Keeper',   'الحارس السد',     'wall_keeper',  75),
  ('arena_oracle', 'avatar', 'legendary', 10000, 'L''Oracle d''Or',  'Golden Oracle', 'أوراكل الذهب',    'arena_oracle', 76),
  ('starter_pack', 'pack',   'common',    250,   'Starter Pack',     'Starter Pack',  'حزمة البداية',    'starter_pack', 80),
  ('elite_pack',   'pack',   'rare',      750,   'Elite Pack',       'Elite Pack',    'حزمة النخبة',     'elite_pack',   81),
  ('mythic_chest', 'pack',   'epic',      2500,  'Coffre Mythique',  'Mythic Chest',  'الصندوق الأسطوري','mythic_chest', 82)
ON CONFLICT (id) DO NOTHING;

-- ── 3. open_pack : le prix descend du catalogue, jamais du client ────────
CREATE OR REPLACE FUNCTION open_pack(u_id uuid, pack_id text, p_cost int)
RETURNS json AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_user_coins bigint;
  v_new_balance bigint;
  v_avatar_pool text[];
  v_won_avatar text;
  v_catalog int;
  v_floor int;
  v_price int;
BEGIN
  IF v_user_id IS NULL OR v_user_id <> u_id THEN
    RAISE EXCEPTION 'Unauthorized pack opening';
  END IF;

  -- S114 (D11) — même doctrine que unlock_avatar (0135) : catalogue
  -- d'abord ; id inconnu → clamp au plancher pour tuer l'exploit 0-coin.
  SELECT price INTO v_catalog FROM cosmetics WHERE id = pack_id AND is_active = true;
  v_floor := COALESCE((SELECT (value::text)::int FROM feature_flags WHERE key = 'cosmetic_price_floor'), 500);
  v_price := COALESCE(v_catalog, GREATEST(COALESCE(p_cost, 0), v_floor));

  SELECT coins_balance INTO v_user_coins
  FROM profiles
  WHERE id = v_user_id
  FOR UPDATE;

  IF v_user_coins < v_price THEN
    RETURN json_build_object('success', false, 'message', 'Fonds insuffisants');
  END IF;

  IF pack_id = 'mythic_chest' THEN
    v_avatar_pool := ARRAY['lion_atlas', 'coq_fr', 'wall_keeper', 'arena_oracle'];
  ELSE
    v_avatar_pool := ARRAY['referee', 'ultra_fan', 'lion_atlas', 'gentleman_uk', 'coq_fr'];
  END IF;

  v_won_avatar := v_avatar_pool[floor(random() * array_length(v_avatar_pool, 1)) + 1];

  UPDATE profiles
  SET coins_balance = coins_balance - v_price,
      updated_at = now()
  WHERE id = v_user_id
  RETURNING coins_balance INTO v_new_balance;

  INSERT INTO avatar_inventory (user_id, avatar_id)
  VALUES (v_user_id, v_won_avatar)
  ON CONFLICT (user_id, avatar_id) DO NOTHING;

  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, metadata)
  VALUES (
    v_user_id,
    -v_price,
    v_new_balance,
    'booster_open',
    json_build_object('pack_id', pack_id, 'reward', v_won_avatar,
                      'catalog', v_catalog IS NOT NULL)
  );

  RETURN json_build_object('success', true, 'avatar_id', v_won_avatar, 'new_balance', v_new_balance);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

COMMENT ON FUNCTION open_pack(uuid, text, int) IS
  'S114 D11 — price is read from the cosmetics catalog (p_cost is kept for '
  'client compatibility but ignored for cataloged ids; unknown ids clamp to '
  'cosmetic_price_floor). Closes the 0-coin mythic_chest exploit of the '
  '0049 version, which debited the client-supplied p_cost as-is.';
