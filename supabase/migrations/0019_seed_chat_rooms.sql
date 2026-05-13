-- Migration 0019: Seed permanent chat rooms (Couche A)
-- These rooms are never archived. Created once, always active.
-- Scopes are stable string keys used by client to look up rooms.

-- Unique index on scope (must exist before ON CONFLICT clause below)
CREATE UNIQUE INDEX IF NOT EXISTS idx_chat_rooms_scope_unique ON chat_rooms (scope);

INSERT INTO chat_rooms (type, scope, name_fr, name_ar, name_en, is_active, is_archived, max_members)
VALUES

-- ─── Généraux (langue) ─────────────────────────────────────────────────────
('general', 'general_fr',  'Général FR',   'عام FR',   'General FR',  true, false, 100000),
('general', 'general_ar',  'Général AR',   'عام AR',   'General AR',  true, false, 100000),
('general', 'general_en',  'Général EN',   'عام EN',   'General EN',  true, false, 100000),

-- ─── Pays ──────────────────────────────────────────────────────────────────
('country', 'country_MA',  'Maroc 🇲🇦',     'المغرب 🇲🇦',  'Morocco 🇲🇦', true, false, 100000),
('country', 'country_DZ',  'Algérie 🇩🇿',   'الجزائر 🇩🇿', 'Algeria 🇩🇿', true, false, 100000),
('country', 'country_TN',  'Tunisie 🇹🇳',   'تونس 🇹🇳',    'Tunisia 🇹🇳', true, false, 100000),
('country', 'country_FR',  'France 🇫🇷',    'فرنسا 🇫🇷',   'France 🇫🇷',  true, false, 100000),
('country', 'country_EG',  'Égypte 🇪🇬',    'مصر 🇪🇬',     'Egypt 🇪🇬',   true, false, 100000),
('country', 'country_SA',  'Arabie Saoudite 🇸🇦', 'السعودية 🇸🇦', 'Saudi Arabia 🇸🇦', true, false, 100000),
('country', 'country_CI',  'Côte d''Ivoire 🇨🇮', 'ساحل العاج 🇨🇮', 'Ivory Coast 🇨🇮', true, false, 100000),
('country', 'country_SN',  'Sénégal 🇸🇳',   'السنغال 🇸🇳',  'Senegal 🇸🇳', true, false, 100000),
('country', 'country_CM',  'Cameroun 🇨🇲',  'الكاميرون 🇨🇲', 'Cameroon 🇨🇲', true, false, 100000),

-- ─── Régions ───────────────────────────────────────────────────────────────
('regional', 'regional_maghreb', 'Maghreb',  'المغرب العربي', 'Maghreb',  true, false, 100000),
('regional', 'regional_afrique', 'Afrique',  'أفريقيا',       'Africa',   true, false, 100000),
('regional', 'regional_europe',  'Europe',   'أوروبا',        'Europe',   true, false, 100000),

-- ─── Ligues ────────────────────────────────────────────────────────────────
('league', 'league_botola',              'Botola Pro',          'البطولة الاحترافية', 'Botola Pro',             true, false, 100000),
('league', 'league_ligue1',              'Ligue 1',             'الدوري الفرنسي',     'Ligue 1',                true, false, 100000),
('league', 'league_premier_league',      'Premier League',      'الدوري الإنجليزي',   'Premier League',         true, false, 100000),
('league', 'league_la_liga',             'La Liga',             'الليغا',              'La Liga',                true, false, 100000),
('league', 'league_serie_a',             'Serie A',             'الدوري الإيطالي',    'Serie A',                true, false, 100000),
('league', 'league_bundesliga',          'Bundesliga',          'البوندسليغا',         'Bundesliga',             true, false, 100000),
('league', 'league_champions_league',    'Champions League',    'دوري أبطال أوروبا',  'Champions League',       true, false, 100000),
('league', 'league_europa',              'Europa League',       'الدوري الأوروبي',    'Europa League',          true, false, 100000),
('league', 'league_caf_champions_league','CAF Champions League','دوري أبطال أفريقيا', 'CAF Champions League',   true, false, 100000),
('league', 'league_wc2026',              'Mondial 2026',        'كأس العالم 2026',    'World Cup 2026',         true, false, 100000),

-- ─── Transverses ───────────────────────────────────────────────────────────
('transverse', 'pronos_du_jour',  'Pronos du Jour',   'توقعات اليوم', 'Today''s Picks', true, false, 100000),
('transverse', 'lounge_tipsters', 'Lounge Tipsters',  'لاونج التيبسترز', 'Tipsters Lounge', true, false, 50000)

ON CONFLICT (scope) DO NOTHING;

-- ─── REPLICA IDENTITY FULL for Realtime (section 10.6) ───────────────────
ALTER TABLE chat_messages REPLICA IDENTITY FULL;
ALTER TABLE chat_reactions REPLICA IDENTITY FULL;
