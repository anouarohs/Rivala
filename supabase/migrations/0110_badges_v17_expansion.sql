-- Migration 0110: v17 Badges expansion — 8 categories, stackable, X-style verification
--
-- Solo founder mode: replace heavy avatar skins with badge rail (Twitter/X verification model).
-- Categories: rank, monetary, nation_club, tipster_stand, streak, performance, social, event.
-- Each badge has a stack priority; user picks up to 6 to showcase on profile/chat/stand.

-- ── 0110.1  Schema extension ────────────────────────────────────────────────
ALTER TABLE badges
  ADD COLUMN IF NOT EXISTS category text,
  ADD COLUMN IF NOT EXISTS display_priority int DEFAULT 100,
  ADD COLUMN IF NOT EXISTS icon_emoji text,
  ADD COLUMN IF NOT EXISTS color_hex text;

COMMENT ON COLUMN badges.category IS
  'Taxonomy bucket: rank, monetary, nation_club, tipster_stand, streak, performance, social, event';
COMMENT ON COLUMN badges.display_priority IS
  'Lower = shown first in rail. legendary=10, epic=30, rare=50, common=70, seasonal=20';
COMMENT ON COLUMN badges.icon_emoji IS
  'Fallback emoji when no SVG/Rive asset is shipped (solo-founder mode).';

-- Backfill priority for existing badges based on rarity.
UPDATE badges SET display_priority = CASE
  WHEN rarity = 'legendary' THEN 10
  WHEN rarity = 'seasonal'  THEN 20
  WHEN rarity = 'epic'      THEN 30
  WHEN rarity = 'rare'      THEN 50
  ELSE 70
END
WHERE display_priority IS NULL OR display_priority = 100;

-- Backfill category on existing seeded badges (best-effort heuristic on code prefix).
UPDATE badges SET category = CASE
  WHEN code LIKE 'div_%'        THEN 'rank'
  WHEN code LIKE 'streak_%'     THEN 'streak'
  WHEN code LIKE 'wc2026_%'     THEN 'event'
  WHEN code LIKE 'recruiter_%'  THEN 'social'
  WHEN code LIKE 'top_%'        THEN 'performance'
  WHEN code LIKE 'first_%'      THEN 'performance'
  WHEN code LIKE 'quiz_%'       THEN 'performance'
  WHEN code IN ('signup_og','founder','founder_plus','season_zero') THEN 'event'
  WHEN code IN ('exact_score_master','derby_night') THEN 'performance'
  WHEN code = 'tipster_verified' THEN 'tipster_stand'
  ELSE 'event'
END
WHERE category IS NULL;

-- ── 0110.2  Seed v17 badges (8 categories, append only) ─────────────────────
INSERT INTO badges (code, name_fr, name_ar, name_en, description_fr, rarity, category, display_priority, icon_emoji, is_active) VALUES
-- Monetary status (Premium / Ad-free / Battle Pass holder)
('premium_holder',     'Premium',          'بريميوم',         'Premium',         'Abonné Rivala Premium actif', 'rare', 'monetary', 25, '⭐', true),
('adfree_holder',      'Sans Ads',         'بدون إعلانات',    'Ad-Free',         'Abonnement Sans Ads actif', 'rare', 'monetary', 35, '🛡️', true),
('battle_pass_holder', 'Pass WC2026',      'باس مونديال 2026', 'WC2026 Pass',     'Détenteur du Battle Pass premium WC2026', 'epic', 'monetary', 22, '🏆', true),
('founding_supporter', 'Premier Supporter','الداعم الأول',     'Founding Supporter','Achat avant le 1er juillet 2026', 'epic', 'monetary', 18, '💎', true),

-- Nation / Club allegiance (auto-granted from profile country/club fav)
('nation_morocco',     'Maroc',            'المغرب',          'Morocco',         'Drapeau Maroc — fierté nationale', 'common', 'nation_club', 60, '🇲🇦', true),
('nation_algeria',     'Algérie',          'الجزائر',         'Algeria',         'Drapeau Algérie', 'common', 'nation_club', 60, '🇩🇿', true),
('nation_tunisia',     'Tunisie',          'تونس',            'Tunisia',         'Drapeau Tunisie', 'common', 'nation_club', 60, '🇹🇳', true),
('nation_france',      'France',           'فرنسا',           'France',          'Drapeau France', 'common', 'nation_club', 60, '🇫🇷', true),

-- Tipster & Stand
('stand_owner',        'Propriétaire de Stand','صاحب كشك',    'Stand Owner',     'Possède au moins un stand actif', 'rare', 'tipster_stand', 40, '🏟️', true),
('stand_legend',       'Légende du Stand', 'أسطورة الكشك',    'Stand Legend',    '12 mois cumulés de stand actif', 'legendary', 'tipster_stand', 12, '👑', true),
('partner_badge',      'Partenaire Officiel','شريك رسمي',     'Official Partner','Compte partenaire vérifié Rivala', 'legendary', 'tipster_stand', 11, '🤝', true),

-- Performance picks (stack-friendly)
('hot_streak_5',       'Série de 5',       'سلسلة 5',         '5 in a Row',      '5 picks gagnés consécutifs', 'rare', 'performance', 45, '🔥', true),
('hot_streak_10',      'Série de 10',      'سلسلة 10',        '10 in a Row',     '10 picks gagnés consécutifs', 'epic', 'performance', 28, '🔥', true),
('roi_75',             'ROI 75%+',         'عائد 75%+',       'ROI 75%+',        'Tipster public ROI ≥ 75% sur 30j', 'legendary', 'performance', 14, '📈', true),
('marquee_winner',     'Grand Soir',       'الليلة الكبرى',   'Marquee Winner',  'Pick parfait sur un match marquee', 'epic', 'event', 32, '🌟', true),

-- Social / viral
('viral_share_10',     'Influenceur',      'مؤثر',            'Influencer',      '10 partages générés depuis ton profil', 'rare', 'social', 48, '📣', true),
('referrer_century',   'Recruteur x100',   'مجنّد x100',       'Recruiter x100',  '100 parrainages réussis — légende du growth', 'legendary', 'social', 13, '🎯', true)

ON CONFLICT (code) DO UPDATE SET
  category = EXCLUDED.category,
  display_priority = EXCLUDED.display_priority,
  icon_emoji = EXCLUDED.icon_emoji;

-- ── 0110.3  Showcase rules (max 6, ordered by display_priority) ─────────────
-- Add a partial index to enforce max 6 showcased per user via app logic,
-- but provide a fast-path lookup for the rail widget.
CREATE INDEX IF NOT EXISTS idx_ub_user_showcase_priority
  ON user_badges(user_id, is_showcased)
  WHERE is_showcased = true;

-- ── 0110.4  RPC: grant_badge(code) — idempotent ─────────────────────────────
CREATE OR REPLACE FUNCTION grant_badge(p_user_id uuid, p_code text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_badge_id uuid;
  v_already boolean;
BEGIN
  IF p_user_id IS NULL OR p_code IS NULL THEN
    RETURN jsonb_build_object('granted', false, 'reason', 'missing_args');
  END IF;

  SELECT id INTO v_badge_id FROM badges WHERE code = p_code AND is_active = true;
  IF v_badge_id IS NULL THEN
    RETURN jsonb_build_object('granted', false, 'reason', 'unknown_badge');
  END IF;

  SELECT EXISTS (
    SELECT 1 FROM user_badges WHERE user_id = p_user_id AND badge_id = v_badge_id
  ) INTO v_already;

  IF v_already THEN
    RETURN jsonb_build_object('granted', false, 'reason', 'already_owned', 'badge_id', v_badge_id);
  END IF;

  INSERT INTO user_badges (user_id, badge_id) VALUES (p_user_id, v_badge_id);

  RETURN jsonb_build_object('granted', true, 'badge_id', v_badge_id, 'code', p_code);
END $$;

REVOKE ALL ON FUNCTION grant_badge(uuid, text) FROM public;
GRANT EXECUTE ON FUNCTION grant_badge(uuid, text) TO authenticated, service_role;

-- ── 0110.5  RPC: set_showcased_badges (max 6) ───────────────────────────────
CREATE OR REPLACE FUNCTION set_showcased_badges(p_badge_ids uuid[])
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_kept int;
BEGIN
  IF v_uid IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'reason', 'not_authenticated');
  END IF;

  IF coalesce(array_length(p_badge_ids, 1), 0) > 6 THEN
    RETURN jsonb_build_object('ok', false, 'reason', 'too_many', 'max', 6);
  END IF;

  -- Reset all to non-showcased, then re-showcase requested IDs that the user owns.
  UPDATE user_badges SET is_showcased = false WHERE user_id = v_uid AND is_showcased = true;

  IF coalesce(array_length(p_badge_ids, 1), 0) > 0 THEN
    UPDATE user_badges
    SET is_showcased = true
    WHERE user_id = v_uid AND badge_id = ANY(p_badge_ids);
    GET DIAGNOSTICS v_kept = ROW_COUNT;
  ELSE
    v_kept := 0;
  END IF;

  RETURN jsonb_build_object('ok', true, 'showcased', v_kept);
END $$;

REVOKE ALL ON FUNCTION set_showcased_badges(uuid[]) FROM public;
GRANT EXECUTE ON FUNCTION set_showcased_badges(uuid[]) TO authenticated;

-- ── 0110.6  View: user_badge_rail — top-N showcased, ordered ────────────────
CREATE OR REPLACE VIEW v_user_badge_rail AS
SELECT
  ub.user_id,
  b.id as badge_id,
  b.code,
  b.name_fr, b.name_en, b.name_ar,
  b.rarity,
  b.category,
  b.icon_emoji,
  b.color_hex,
  b.display_priority,
  ub.earned_at,
  ub.is_showcased
FROM user_badges ub
JOIN badges b ON b.id = ub.badge_id
WHERE b.is_active = true
ORDER BY ub.is_showcased DESC, b.display_priority ASC, ub.earned_at DESC;

GRANT SELECT ON v_user_badge_rail TO authenticated, anon;

COMMENT ON VIEW v_user_badge_rail IS
  'v17.BADGE-RAIL: ordered badge rail per user. Filter by user_id + LIMIT 6 for the rail widget.';
