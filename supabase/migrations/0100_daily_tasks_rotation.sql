-- v17 DE-015 / Phase 1.2 — 5 daily tasks rotation pool (Bee Network style).
--
-- These are intentionally lighter than the existing daily missions (which
-- require 3 picks / 5 messages / etc). The v17 rotation gives the user a
-- fast 5-task "starter pack" that resets at midnight UTC. Completing all
-- 5 grants a bonus.
--
-- Codes (v17_ prefix to avoid collision with legacy daily_*):
--   v17_daily_pick      —  1 prediction        — 30 R-Coins
--   v17_daily_follow    —  1 tipster follow    — 20 R-Coins
--   v17_daily_chat      —  1 chat message      — 20 R-Coins
--   v17_daily_watch_ad  —  1 rewarded ad       — 25 R-Coins
--   v17_daily_share     —  1 share action      — 30 R-Coins
--   v17_daily_all5      —  5/5 completion      — 50 R-Coins (bonus)
--
-- Total daily ceiling = 125 + 50 = 175 R-Coins via this rotation.
-- The 'condition' jsonb action keys reuse the existing track_activity
-- triggers wired in 0025/0029 (predict, follow_tipster, message,
-- share_prediction). The ad_watched action requires a new trigger
-- update (handled in 0101).

INSERT INTO missions (code, type, name_fr, name_ar, name_en, description_fr,
                      description_en, condition, reward_coins, reward_xp,
                      is_active, sort_order)
VALUES
  ('v17_daily_pick', 'daily',
   'Verrouille 1 pick', 'ثبّت توقعاً', 'Lock 1 pick',
   'Place ta première prédiction du jour.',
   'Place your first prediction of the day.',
   '{"action":"predict","count":1}', 30, 5, true, 1001),
  ('v17_daily_follow', 'daily',
   'Suis 1 tipster', 'تابع مستشاراً', 'Follow 1 tipster',
   'Découvre un nouveau tipster et suis-le.',
   'Discover a new tipster and follow them.',
   '{"action":"follow_tipster","count":1}', 20, 5, true, 1002),
  ('v17_daily_chat', 'daily',
   'Envoie 1 message', 'أرسل رسالة', 'Send 1 message',
   'Anime un salon avec un message du jour.',
   'Bring a room to life with a message.',
   '{"action":"message","count":1}', 20, 5, true, 1003),
  ('v17_daily_watch_ad', 'daily',
   'Regarde 1 pub', 'شاهد إعلاناً', 'Watch 1 ad',
   'Soutiens Rivala en regardant 1 publicité.',
   'Support Rivala by watching 1 ad.',
   '{"action":"ad_watched","count":1}', 25, 0, true, 1004),
  ('v17_daily_share', 'daily',
   'Partage 1 fois', 'شارك مرة', 'Share once',
   'Partage un résultat ou ton code de parrainage.',
   'Share a result or your referral code.',
   '{"action":"share","count":1}', 30, 5, true, 1005),
  ('v17_daily_all5', 'daily',
   'Combo 5/5', 'مجموعة كاملة 5/5', '5/5 combo',
   'Termine les 5 tâches du jour pour un bonus.',
   'Complete all 5 daily tasks for a bonus.',
   '{"action":"v17_daily_all5","count":1}', 50, 10, true, 1006)
ON CONFLICT (code) DO UPDATE SET
  reward_coins = EXCLUDED.reward_coins,
  reward_xp = EXCLUDED.reward_xp,
  description_fr = EXCLUDED.description_fr,
  description_en = EXCLUDED.description_en,
  condition = EXCLUDED.condition,
  is_active = EXCLUDED.is_active;

COMMENT ON COLUMN missions.condition IS
  'jsonb {action: <track_activity action key>, count: int}. v17 added action=ad_watched + share + v17_daily_all5.';
