-- Migration 0031: Localization Support
-- Expansion of core tables to support multi-language data (FR, AR, EN)

-- 1. Matches table expansion
ALTER TABLE matches 
ADD COLUMN IF NOT EXISTS home_team_name_ar text,
ADD COLUMN IF NOT EXISTS home_team_name_fr text,
ADD COLUMN IF NOT EXISTS home_team_name_en text,
ADD COLUMN IF NOT EXISTS away_team_name_ar text,
ADD COLUMN IF NOT EXISTS away_team_name_fr text,
ADD COLUMN IF NOT EXISTS away_team_name_en text,
ADD COLUMN IF NOT EXISTS league_name_ar text,
ADD COLUMN IF NOT EXISTS league_name_fr text,
ADD COLUMN IF NOT EXISTS league_name_en text;

-- Backfill: use existing names as French and English defaults
UPDATE matches SET 
  home_team_name_fr = home_team_name,
  home_team_name_en = home_team_name,
  away_team_name_fr = away_team_name,
  away_team_name_en = away_team_name;

-- 2. Leagues table expansion
ALTER TABLE leagues
ADD COLUMN IF NOT EXISTS name_ar text,
ADD COLUMN IF NOT EXISTS name_fr text,
ADD COLUMN IF NOT EXISTS name_en text;

UPDATE leagues SET 
  name_fr = name,
  name_en = name;

-- 3. Quizzes table expansion (assuming quizzes exists from earlier migrations)
DO $$ 
BEGIN
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'quizzes') THEN
        ALTER TABLE quizzes
        ADD COLUMN IF NOT EXISTS title_ar text,
        ADD COLUMN IF NOT EXISTS title_fr text,
        ADD COLUMN IF NOT EXISTS title_en text;
    END IF;
END $$;

-- 4. Missions table expansion (assuming missions exists from earlier migrations)
DO $$ 
BEGIN
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'missions') THEN
        ALTER TABLE missions
        ADD COLUMN IF NOT EXISTS title_ar text,
        ADD COLUMN IF NOT EXISTS title_fr text,
        ADD COLUMN IF NOT EXISTS title_en text,
        ADD COLUMN IF NOT EXISTS description_ar text,
        ADD COLUMN IF NOT EXISTS description_fr text,
        ADD COLUMN IF NOT EXISTS description_en text;
    END IF;
END $$;

-- 5. Chat Rooms table expansion
DO $$ 
BEGIN
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'chat_rooms') THEN
        ALTER TABLE chat_rooms
        ADD COLUMN IF NOT EXISTS name_ar text,
        ADD COLUMN IF NOT EXISTS name_fr text,
        ADD COLUMN IF NOT EXISTS name_en text;
    END IF;
END $$;

-- 6. Update match constraints/metadata if needed
-- (Optional: add a function to get localized name directly in SQL if preferred)
