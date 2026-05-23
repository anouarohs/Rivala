-- =============================================================================
-- 0116_clubs_brand_colors.sql — v18.0.2 club brand colors (top 30 + national WC26)
-- =============================================================================
-- Adds brand_primary + brand_secondary hex columns to `clubs` so the Flutter
-- HeroMatchCard, MatchTile, and TeamCrest can render real club identity instead
-- of hash-derived teal/cyan/gold/purple palette (Real Madrid was teal, Brazil
-- was random — visible cross-platform inconsistency vs SofaScore baseline).
--
-- Seeds 30+ entities covering the 32-team WC2026 NT pool plus the major
-- European club competitors that surface in Champions League / Premier League /
-- Liga / Serie A live ticker. NULL on unknown clubs preserves the legacy hash
-- fallback in Dart, so this is purely additive.
--
-- LAW-06 compliant: append-only. Re-run safe (ON CONFLICT pattern via UPDATE
-- with WHERE clauses + idempotent ALTER TABLE ... ADD COLUMN IF NOT EXISTS).
-- =============================================================================

ALTER TABLE clubs ADD COLUMN IF NOT EXISTS brand_primary text;
ALTER TABLE clubs ADD COLUMN IF NOT EXISTS brand_secondary text;

ALTER TABLE clubs
  ADD CONSTRAINT IF NOT EXISTS clubs_brand_primary_hex_check
  CHECK (brand_primary IS NULL OR brand_primary ~ '^#[0-9A-Fa-f]{6}$');
ALTER TABLE clubs
  ADD CONSTRAINT IF NOT EXISTS clubs_brand_secondary_hex_check
  CHECK (brand_secondary IS NULL OR brand_secondary ~ '^#[0-9A-Fa-f]{6}$');

-- ─── Helper: case-insensitive multi-name UPDATE ─────────────────────────────
-- The clubs table has duplicates with different locale spellings (e.g. Algeria/Algérie,
-- Belgium/Belgique). We update by ILIKE on a list of known names so all variants
-- end up branded.

-- ──────────── EUROPEAN CLUBS (top 15) ──────────────────────────────────────
UPDATE clubs SET brand_primary = '#FEBE10', brand_secondary = '#FFFFFF' WHERE name ILIKE 'Real Madrid';
UPDATE clubs SET brand_primary = '#A50044', brand_secondary = '#004D98' WHERE name ILIKE 'Barcelona' OR name ILIKE 'FC Barcelona';
UPDATE clubs SET brand_primary = '#CB3524', brand_secondary = '#FFFFFF' WHERE name ILIKE 'Atlético Madrid' OR name ILIKE 'Atletico Madrid';
UPDATE clubs SET brand_primary = '#DC052D', brand_secondary = '#0066B2' WHERE name ILIKE 'Bayern Munich' OR name ILIKE 'FC Bayern';
UPDATE clubs SET brand_primary = '#FDE100', brand_secondary = '#000000' WHERE name ILIKE 'Borussia Dortmund' OR name ILIKE 'BVB';
UPDATE clubs SET brand_primary = '#004170', brand_secondary = '#DA291C' WHERE name ILIKE 'Paris Saint-Germain' OR name ILIKE 'PSG';
UPDATE clubs SET brand_primary = '#C8102E', brand_secondary = '#F6EB61' WHERE name ILIKE 'Liverpool' OR name ILIKE 'Liverpool FC';
UPDATE clubs SET brand_primary = '#6CABDD', brand_secondary = '#FFFFFF' WHERE name ILIKE 'Manchester City' OR name ILIKE 'Man City';
UPDATE clubs SET brand_primary = '#DA291C', brand_secondary = '#FFE500' WHERE name ILIKE 'Manchester United' OR name ILIKE 'Man United' OR name ILIKE 'Man Utd';
UPDATE clubs SET brand_primary = '#EF0107', brand_secondary = '#063672' WHERE name ILIKE 'Arsenal' OR name ILIKE 'Arsenal FC';
UPDATE clubs SET brand_primary = '#034694', brand_secondary = '#FFFFFF' WHERE name ILIKE 'Chelsea' OR name ILIKE 'Chelsea FC';
UPDATE clubs SET brand_primary = '#0068A8', brand_secondary = '#000000' WHERE name ILIKE 'Inter' OR name ILIKE 'Internazionale' OR name ILIKE 'Inter Milan';
UPDATE clubs SET brand_primary = '#FB090B', brand_secondary = '#000000' WHERE name ILIKE 'AC Milan' OR name ILIKE 'Milan';
UPDATE clubs SET brand_primary = '#000000', brand_secondary = '#FFFFFF' WHERE name ILIKE 'Juventus' OR name ILIKE 'Juventus FC';
UPDATE clubs SET brand_primary = '#0C4EA2', brand_secondary = '#FFFFFF' WHERE name ILIKE 'Napoli' OR name ILIKE 'SSC Napoli';

-- ──────────── NATIONAL TEAMS WC2026 (32 + 16 hosts pool) ───────────────────
-- South America
UPDATE clubs SET brand_primary = '#FEDF00', brand_secondary = '#009C3B' WHERE is_national_team = true AND (name ILIKE 'Brazil' OR name ILIKE 'Brésil' OR name ILIKE 'Bresil');
UPDATE clubs SET brand_primary = '#75AADB', brand_secondary = '#FFFFFF' WHERE is_national_team = true AND (name ILIKE 'Argentina' OR name ILIKE 'Argentine');
UPDATE clubs SET brand_primary = '#FCD116', brand_secondary = '#003893' WHERE is_national_team = true AND (name ILIKE 'Colombia' OR name ILIKE 'Colombie');
UPDATE clubs SET brand_primary = '#CE1126', brand_secondary = '#FFFFFF' WHERE is_national_team = true AND (name ILIKE 'Uruguay');
UPDATE clubs SET brand_primary = '#D52B1E', brand_secondary = '#FFFFFF' WHERE is_national_team = true AND (name ILIKE 'Chile' OR name ILIKE 'Chili');
UPDATE clubs SET brand_primary = '#FFCD11', brand_secondary = '#0033A0' WHERE is_national_team = true AND (name ILIKE 'Ecuador' OR name ILIKE 'Equateur');

-- Europe
UPDATE clubs SET brand_primary = '#0055A4', brand_secondary = '#EF4135' WHERE is_national_team = true AND (name ILIKE 'France');
UPDATE clubs SET brand_primary = '#000000', brand_secondary = '#DD0000' WHERE is_national_team = true AND (name ILIKE 'Germany' OR name ILIKE 'Allemagne');
UPDATE clubs SET brand_primary = '#AA151B', brand_secondary = '#F1BF00' WHERE is_national_team = true AND (name ILIKE 'Spain' OR name ILIKE 'Espagne');
UPDATE clubs SET brand_primary = '#FAE042', brand_secondary = '#ED2939' WHERE is_national_team = true AND (name ILIKE 'Belgium' OR name ILIKE 'Belgique');
UPDATE clubs SET brand_primary = '#FFFFFF', brand_secondary = '#CE1124' WHERE is_national_team = true AND (name ILIKE 'England' OR name ILIKE 'Angleterre');
UPDATE clubs SET brand_primary = '#006600', brand_secondary = '#FF0000' WHERE is_national_team = true AND (name ILIKE 'Portugal');
UPDATE clubs SET brand_primary = '#FF6600', brand_secondary = '#FFFFFF' WHERE is_national_team = true AND (name ILIKE 'Netherlands' OR name ILIKE 'Pays-Bas' OR name ILIKE 'Pays Bas');
UPDATE clubs SET brand_primary = '#FF0000', brand_secondary = '#FFFFFF' WHERE is_national_team = true AND (name ILIKE 'Croatia' OR name ILIKE 'Croatie');
UPDATE clubs SET brand_primary = '#0000A0', brand_secondary = '#FFFFFF' WHERE is_national_team = true AND (name ILIKE 'Italy' OR name ILIKE 'Italie');
UPDATE clubs SET brand_primary = '#DC143C', brand_secondary = '#FFFFFF' WHERE is_national_team = true AND (name ILIKE 'Switzerland' OR name ILIKE 'Suisse');

-- Africa (heavy WC2026 representation)
UPDATE clubs SET brand_primary = '#C1272D', brand_secondary = '#006233' WHERE is_national_team = true AND (name ILIKE 'Morocco' OR name ILIKE 'Maroc');
UPDATE clubs SET brand_primary = '#006233', brand_secondary = '#FFFFFF' WHERE is_national_team = true AND (name ILIKE 'Algeria' OR name ILIKE 'Algérie' OR name ILIKE 'Algerie');
UPDATE clubs SET brand_primary = '#E70013', brand_secondary = '#FFFFFF' WHERE is_national_team = true AND (name ILIKE 'Tunisia' OR name ILIKE 'Tunisie');
UPDATE clubs SET brand_primary = '#FF8200', brand_secondary = '#009E60' WHERE is_national_team = true AND (name ILIKE 'Ivory Coast' OR name ILIKE 'Côte d''Ivoire' OR name ILIKE 'Cote d''Ivoire');
UPDATE clubs SET brand_primary = '#007A5E', brand_secondary = '#CE1126' WHERE is_national_team = true AND (name ILIKE 'Cameroon' OR name ILIKE 'Cameroun');
UPDATE clubs SET brand_primary = '#00853F', brand_secondary = '#FDEF42' WHERE is_national_team = true AND (name ILIKE 'Senegal' OR name ILIKE 'Sénégal');
UPDATE clubs SET brand_primary = '#003F87', brand_secondary = '#CE1126' WHERE is_national_team = true AND (name ILIKE 'Egypt' OR name ILIKE 'Égypte' OR name ILIKE 'Egypte');
UPDATE clubs SET brand_primary = '#078930', brand_secondary = '#FCDD09' WHERE is_national_team = true AND (name ILIKE 'Nigeria');
UPDATE clubs SET brand_primary = '#CE1126', brand_secondary = '#006B3F' WHERE is_national_team = true AND (name ILIKE 'Ghana');

-- Asia
UPDATE clubs SET brand_primary = '#0072CE', brand_secondary = '#FFFFFF' WHERE is_national_team = true AND (name ILIKE 'Japan' OR name ILIKE 'Japon');
UPDATE clubs SET brand_primary = '#CD2E3A', brand_secondary = '#0047A0' WHERE is_national_team = true AND (name ILIKE 'South Korea' OR name ILIKE 'Corée du Sud' OR name ILIKE 'Coree du Sud');
UPDATE clubs SET brand_primary = '#006C35', brand_secondary = '#FFFFFF' WHERE is_national_team = true AND (name ILIKE 'Saudi Arabia' OR name ILIKE 'Arabie Saoudite');
UPDATE clubs SET brand_primary = '#003893', brand_secondary = '#FFFFFF' WHERE is_national_team = true AND (name ILIKE 'Australia' OR name ILIKE 'Australie');
UPDATE clubs SET brand_primary = '#239F40', brand_secondary = '#FFC72C' WHERE is_national_team = true AND (name ILIKE 'Iran');

-- North America (WC2026 hosts)
UPDATE clubs SET brand_primary = '#3C3B6E', brand_secondary = '#B22234' WHERE is_national_team = true AND (name ILIKE 'USA' OR name ILIKE 'United States' OR name ILIKE 'États-Unis' OR name ILIKE 'Etats-Unis');
UPDATE clubs SET brand_primary = '#006847', brand_secondary = '#CE1126' WHERE is_national_team = true AND (name ILIKE 'Mexico' OR name ILIKE 'Mexique');
UPDATE clubs SET brand_primary = '#FF0000', brand_secondary = '#FFFFFF' WHERE is_national_team = true AND (name ILIKE 'Canada');

COMMENT ON COLUMN clubs.brand_primary IS
  'v18 - Hex #RRGGBB primary club brand color. NULL → fallback to hash-based palette in Flutter.';
COMMENT ON COLUMN clubs.brand_secondary IS
  'v18 - Hex #RRGGBB secondary brand color. NULL → primary doubles as both.';

-- =============================================================================
-- Coverage check (informational)
-- =============================================================================
DO $$
DECLARE
  v_total int;
  v_branded int;
BEGIN
  SELECT COUNT(*) INTO v_total FROM clubs;
  SELECT COUNT(*) INTO v_branded FROM clubs WHERE brand_primary IS NOT NULL;
  RAISE NOTICE 'clubs branded: % / % (% percent)', v_branded, v_total, ROUND(100.0 * v_branded / GREATEST(v_total, 1));
END $$;
