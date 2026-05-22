-- v15.D3.013 - First-day mission queue (5 missions).
--
-- Seeds the `missions` table with 5 onboarding missions that unlock
-- sequentially on the user's first day. These are the "aha moment"
-- missions that get the user to their first reward within 60 seconds
-- (D3.012) and build the habit loop foundation (D3.001 Hook Model).
--
-- Missions are server-driven: the client fetches them via
-- get_missions_with_progress_v2 RPC. The `is_onboarding` flag lets
-- the client filter them into a dedicated "First Day" section on the
-- missions screen.
--
-- Rewards are in R-Coins (virtual, non-redeemable per D4.011).
--
-- LAW-06 self-heal: original draft hallucinated `title_key`,
-- `description_key`, `target_count`, `ordering` columns. Real schema
-- (0011_leaderboards_badges.sql) uses `name_fr/name_en/name_ar`,
-- `description_fr`, `condition` (jsonb), `sort_order`. This migration
-- writes the i18n KEYS into name_* / description_fr — the Flutter app
-- already resolves them via easy_localization.

-- Add is_onboarding flag if not present.
ALTER TABLE missions
  ADD COLUMN IF NOT EXISTS is_onboarding boolean NOT NULL DEFAULT false;

-- Seed 5 first-day missions. ON CONFLICT (code) DO NOTHING so re-running
-- the migration is safe.
INSERT INTO missions (
  id, code, type,
  name_fr, name_en, name_ar,
  description_fr,
  condition,
  reward_coins,
  is_onboarding, is_active, sort_order
)
VALUES
  (gen_random_uuid(), 'onboarding_first_pick', 'one_shot',
   'missions.onboarding.first_pick.title',
   'missions.onboarding.first_pick.title',
   'missions.onboarding.first_pick.title',
   'missions.onboarding.first_pick.desc',
   '{"action":"predict","count":1}'::jsonb,
   50, true, true, 1),
  (gen_random_uuid(), 'onboarding_first_follow', 'one_shot',
   'missions.onboarding.first_follow.title',
   'missions.onboarding.first_follow.title',
   'missions.onboarding.first_follow.title',
   'missions.onboarding.first_follow.desc',
   '{"action":"follow","count":1}'::jsonb,
   30, true, true, 2),
  (gen_random_uuid(), 'onboarding_first_chat', 'one_shot',
   'missions.onboarding.first_chat.title',
   'missions.onboarding.first_chat.title',
   'missions.onboarding.first_chat.title',
   'missions.onboarding.first_chat.desc',
   '{"action":"message","count":1}'::jsonb,
   30, true, true, 3),
  (gen_random_uuid(), 'onboarding_first_wheel', 'one_shot',
   'missions.onboarding.first_wheel.title',
   'missions.onboarding.first_wheel.title',
   'missions.onboarding.first_wheel.title',
   'missions.onboarding.first_wheel.desc',
   '{"action":"wheel_spin","count":1}'::jsonb,
   20, true, true, 4),
  (gen_random_uuid(), 'onboarding_share_code', 'one_shot',
   'missions.onboarding.share_code.title',
   'missions.onboarding.share_code.title',
   'missions.onboarding.share_code.title',
   'missions.onboarding.share_code.desc',
   '{"action":"share_code","count":1}'::jsonb,
   100, true, true, 5)
ON CONFLICT (code) DO NOTHING;

-- Total first-day reward budget: 50 + 30 + 30 + 20 + 100 = 230 R-Coins.
-- This is the "aha moment" budget that gets the user invested before
-- they hit any paywall or cooldown.

COMMENT ON COLUMN missions.is_onboarding IS
  'D3.013 - true for first-day missions shown in the onboarding section.';
