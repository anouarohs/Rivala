-- Migration 0003: Complete enums (all missing enums from the blueprint)
-- These enums may already exist from 0001; use IF NOT EXISTS pattern.

DO $$ BEGIN
  CREATE TYPE room_type AS ENUM ('permanent','match','event','dm','general','country','regional','transverse','league');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE pick_type_enum AS ENUM ('1x2','exact_score','first_scorer','over_under_25','btts','corners','cards');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE coin_tx_reason AS ENUM (
    'signup_bonus','daily_login','prediction_win','pick_stake','pick_refund','quiz_reward',
    'mission_reward','referral_reward','iap_purchase','stand_purchase','badge_purchase',
    'booster_purchase','pin_purchase','cosmetic_purchase','admin_adjust','iap_refund','streak_bonus'
  );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE xp_tx_reason AS ENUM (
    'prediction_correct','streak_milestone','mission_complete','quiz_perfect',
    'badge_unlock','daily_login','season_top','admin_adjust'
  );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE purchase_status AS ENUM ('pending','completed','refunded','failed','disputed');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE stand_status AS ENUM ('pending','waitlisted','active','ended','refunded','cancelled');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE flag_severity AS ENUM ('low','medium','high','critical');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
