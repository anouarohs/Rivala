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

-- Add is_onboarding flag if not present.
ALTER TABLE missions
  ADD COLUMN IF NOT EXISTS is_onboarding boolean NOT NULL DEFAULT false;

-- Seed 5 first-day missions. ON CONFLICT DO NOTHING so re-running
-- the migration is safe.
INSERT INTO missions (id, code, title_key, description_key, reward_coins, target_count, is_onboarding, is_active, ordering)
VALUES
  (gen_random_uuid(), 'onboarding_first_pick',
   'missions.onboarding.first_pick.title',
   'missions.onboarding.first_pick.desc',
   50, 1, true, true, 1),
  (gen_random_uuid(), 'onboarding_first_follow',
   'missions.onboarding.first_follow.title',
   'missions.onboarding.first_follow.desc',
   30, 1, true, true, 2),
  (gen_random_uuid(), 'onboarding_first_chat',
   'missions.onboarding.first_chat.title',
   'missions.onboarding.first_chat.desc',
   30, 1, true, true, 3),
  (gen_random_uuid(), 'onboarding_first_wheel',
   'missions.onboarding.first_wheel.title',
   'missions.onboarding.first_wheel.desc',
   20, 1, true, true, 4),
  (gen_random_uuid(), 'onboarding_share_code',
   'missions.onboarding.share_code.title',
   'missions.onboarding.share_code.desc',
   100, 1, true, true, 5)
ON CONFLICT DO NOTHING;

-- Total first-day reward budget: 50 + 30 + 30 + 20 + 100 = 230 R-Coins.
-- This is the "aha moment" budget that gets the user invested before
-- they hit any paywall or cooldown.

COMMENT ON COLUMN missions.is_onboarding IS
  'D3.013 - true for first-day missions shown in the onboarding section.';
