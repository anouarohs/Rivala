-- Migration 0017: Seed feature flags + coin packs + ranking formula v1.0.0

-- Feature flags (runtime toggles)
INSERT INTO feature_flags (key, value, description) VALUES
('maintenance_mode', 'false', 'Enable to show maintenance screen in app'),
('season_price_multiplier', '1.0', 'Stand price multiplier (1.3 during WC2026)'),
('mission_reward_multiplier', '1.0', 'Coin reward multiplier for missions'),
('coin_economy_paused', 'false', 'Pause all coin transactions (emergency)'),
('chat_rate_limit_msgs_per_10s', '5', 'Max messages per 10 seconds per user'),
('chat_flood_threshold_msgs_per_min', '500', 'Above this: switch to "Top Messages" mode'),
('leaderboard_min_picks_weekly', '5', 'Min picks to appear on weekly leaderboard'),
('leaderboard_min_picks_monthly', '20', 'Min picks for monthly leaderboard'),
('leaderboard_min_picks_season', '50', 'Min picks for season leaderboard'),
('tipster_verified_min_days', '21', 'Min account age for Verified Tipster (launch mode)'),
('tipster_verified_min_picks', '50', 'Min settled picks for Verified Tipster'),
('tipster_verified_min_winrate', '53', 'Min win rate % for Verified Tipster'),
('tipster_verified_min_followers', '100', 'Min followers for Verified Tipster'),
('tipster_verified_min_trust', '60', 'Min trust score for Verified Tipster'),
('max_referral_rewards', '100', 'Max referral rewards per user'),
('signup_bonus_coins', '500', 'Coins gifted at registration'),
('banned_keywords', '["bet","betting","wager","gamble","jackpot","sure thing","guaranteed odds"]', 'Keywords banned in chat and creative content'),
('api_football_daily_quota', '7500', 'Max API-Football requests per day'),
('sync_live_interval_seconds', '20', 'Live score polling interval'),
('sync_fixtures_interval_hours', '1', 'Fixture sync interval'),
('og_founders_badge_limit', '1000', 'First N active users to get Founder badge'),
('og_100_badge_limit', '100', 'First N signups to get OG100 badge'),
('picks_per_day_limit', '30', 'Max picks per user per day'),
('iap_rate_limit_minutes', '3', 'Min minutes between IAP purchases')
ON CONFLICT (key) DO NOTHING;

-- Coin packs (IAP catalog)
INSERT INTO coin_packs (sku, coins, bonus_coins, price_usd, sort_order) VALUES
('rivala.coins.starter', 100, 0, 0.99, 10),
('rivala.coins.popular', 500, 50, 4.99, 20),
('rivala.coins.fan', 1200, 200, 9.99, 30),
('rivala.coins.pro', 3000, 700, 19.99, 40),
('rivala.coins.legend', 8000, 2500, 49.99, 50)
ON CONFLICT (sku) DO NOTHING;

-- Ranking formula v1.0.0
INSERT INTO ranking_formulas (version, formula, effective_from, notes)
VALUES (
  'v1.0.0',
  '{
    "base_points": {
      "pred_1x2_won": 10,
      "pred_exact_score_won": 30,
      "pred_scorer_won": 20,
      "pred_ou25_won": 8,
      "pred_btts_won": 8,
      "virtual_pick_won": "floor(stake * (odds - 1))"
    },
    "modifiers": {
      "difficulty_multiplier": "1 + difficulty_score",
      "lead_time_bonus": "if lead_time_hours >= 48 then 1.2 else 1.0",
      "win_streak_bonus_every_5_wins": 50,
      "featured_match_multiplier": 1.5
    },
    "penalties": {
      "min_picks_eligibility": {"weekly": 5, "monthly": 20, "season": 50, "tipster": 15},
      "risk_flag_exclusion": true,
      "market_concentration_penalty": 0.7
    }
  }',
  now(),
  'Initial launch formula — adjust weights after 1000+ users'
) ON CONFLICT (version) DO NOTHING;

-- Seed missions catalog
INSERT INTO missions (code, type, name_fr, name_ar, name_en, condition, reward_coins, reward_xp, sort_order) VALUES
-- Daily missions pool
('daily_predict_3', 'daily', 'Fais 3 prédictions', 'توقّع 3 نتائج', 'Make 3 predictions', '{"action":"predict","count":3}', 15, 10, 10),
('daily_predict_win_1', 'daily', 'Gagne 1 prédiction', 'فوز بتوقع واحد', 'Win 1 prediction', '{"action":"predict_win","count":1}', 25, 20, 20),
('daily_quiz', 'daily', 'Complète le quiz du jour', 'أكمل اختبار اليوم', 'Complete daily quiz', '{"action":"quiz_complete","count":1}', 20, 15, 30),
('daily_chat_active_3min', 'daily', 'Active 3min dans un salon live', 'نشط 3 دقائق في غرفة مباشرة', 'Active 3min in live room', '{"action":"chat_active_seconds","count":180}', 15, 10, 40),
('daily_react_5', 'daily', 'Réagis à 5 messages', 'تفاعل مع 5 رسائل', 'React to 5 messages', '{"action":"react","count":5}', 10, 5, 50),
('daily_follow_1_tipster', 'daily', 'Suis 1 nouveau tipster', 'تابع مستشاراً جديداً', 'Follow 1 new tipster', '{"action":"follow_tipster","count":1}', 15, 10, 60),
('daily_view_tipsters_3', 'daily', 'Consulte 3 profils tipsters', 'شاهد 3 ملفات مستشارين', 'View 3 tipster profiles', '{"action":"view_tipster","count":3}', 10, 5, 70),
('daily_join_match_room', 'daily', 'Rejoins 1 room match live', 'انضم إلى غرفة مباراة', 'Join 1 live match room', '{"action":"join_match_room","count":1}', 15, 10, 80),
-- Weekly missions
('weekly_predict_15', 'weekly', '15 prédictions cette semaine', '15 توقعاً هذا الأسبوع', '15 predictions this week', '{"action":"predict","count":15}', 80, 50, 100),
('weekly_predict_win_5', 'weekly', '5 prédictions gagnées', '5 توقعات فائزة', '5 winning predictions', '{"action":"predict_win","count":5}', 150, 100, 110),
('weekly_streak_7', 'weekly', 'Maintenir streak 7 jours', 'الحفاظ على سلسلة 7 أيام', 'Keep 7-day streak', '{"action":"streak","days":7}', 200, 150, 120),
('weekly_refer_1', 'weekly', 'Invite 1 ami qui s''active', 'ادعُ صديقاً يصبح نشطاً', 'Refer 1 active friend', '{"action":"referral_activated","count":1}', 100, 50, 130),
('weekly_quiz_5', 'weekly', 'Complète 5 quiz dans la semaine', 'أكمل 5 اختبارات هذا الأسبوع', 'Complete 5 quizzes', '{"action":"quiz_complete","count":5}', 120, 80, 140),
('weekly_chat_5_rooms', 'weekly', 'Participe à 5 salons différents', 'شارك في 5 غرف مختلفة', 'Participate in 5 different rooms', '{"action":"chat_rooms","count":5}', 80, 50, 150)
ON CONFLICT (code) DO NOTHING;

-- Seed permanent chat rooms
INSERT INTO chat_rooms (type, scope, name_fr, name_ar, name_en, is_active) VALUES
('permanent', 'general_fr', 'Général FR', 'عام (فرنسي)', 'General FR', true),
('permanent', 'general_ar', 'Général AR', 'عام عربي', 'General AR', true),
('permanent', 'general_en', 'Général EN', 'عام (إنجليزي)', 'General EN', true),
('permanent', 'country_MA', '🇲🇦 Maroc', '🇲🇦 المغرب', '🇲🇦 Morocco', true),
('permanent', 'country_DZ', '🇩🇿 Algérie', '🇩🇿 الجزائر', '🇩🇿 Algeria', true),
('permanent', 'country_TN', '🇹🇳 Tunisie', '🇹🇳 تونس', '🇹🇳 Tunisia', true),
('permanent', 'country_FR', '🇫🇷 France', '🇫🇷 فرنسا', '🇫🇷 France', true),
('permanent', 'country_EG', '🇪🇬 Égypte', '🇪🇬 مصر', '🇪🇬 Egypt', true),
('permanent', 'country_SA', '🇸🇦 Arabie Saoudite', '🇸🇦 السعودية', '🇸🇦 Saudi Arabia', true),
('permanent', 'country_CI', '🇨🇮 Côte d''Ivoire', '🇨🇮 كوت ديفوار', '🇨🇮 Ivory Coast', true),
('permanent', 'country_SN', '🇸🇳 Sénégal', '🇸🇳 السنغال', '🇸🇳 Senegal', true),
('permanent', 'country_CM', '🇨🇲 Cameroun', '🇨🇲 الكاميرون', '🇨🇲 Cameroon', true),
('permanent', 'region_maghreb', '🌍 Maghreb', '🌍 المغرب العربي', '🌍 Maghreb', true),
('permanent', 'region_afrique', '🌍 Afrique', '🌍 أفريقيا', '🌍 Africa', true),
('permanent', 'region_europe', '🌍 Europe', '🌍 أوروبا', '🌍 Europe', true),
('permanent', 'league_botola', '⚽ Botola Pro', '⚽ البطولة المحترفة', '⚽ Botola Pro', true),
('permanent', 'league_ligue1', '⚽ Ligue 1', '⚽ الدوري الفرنسي', '⚽ Ligue 1', true),
('permanent', 'league_premier_league', '⚽ Premier League', '⚽ الدوري الإنجليزي', '⚽ Premier League', true),
('permanent', 'league_la_liga', '⚽ La Liga', '⚽ الدوري الإسباني', '⚽ La Liga', true),
('permanent', 'league_champions_league', '⚽ Champions League', '⚽ دوري الأبطال', '⚽ Champions League', true),
('permanent', 'league_wc2026', '🏆 WC2026', '🏆 كأس العالم 2026', '🏆 WC2026', true),
('permanent', 'pronos_du_jour', '🎯 Pronos du Jour', '🎯 توقعات اليوم', '🎯 Today''s Picks', true),
('permanent', 'lounge_tipsters', '🔮 Lounge Tipsters', '🔮 صالة المستشارين', '🔮 Tipsters Lounge', true)
ON CONFLICT DO NOTHING;
