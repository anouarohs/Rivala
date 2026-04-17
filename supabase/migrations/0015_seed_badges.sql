-- Migration 0015: Seed badges catalog (section 8.4)

INSERT INTO badges (code, name_fr, name_ar, name_en, description_fr, rarity, is_seasonal) VALUES
-- Common badges
('signup_og', 'OG100', 'OG100', 'OG100', 'Parmi les 100 premiers inscrits sur Rivala', 'common', false),
('founder', 'Fondateur', 'مؤسس', 'Founder', 'Parmi les 1000 premiers actifs 7 jours', 'common', false),
('season_zero', 'Saison Zéro', 'الموسم صفر', 'Season Zero', 'Actif avant le launch public', 'common', false),
('wc2026_pioneer', 'Pionnier WC2026', 'رائد كأس العالم 2026', 'WC2026 Pioneer', 'Inscrit pendant la Coupe du Monde 2026', 'common', true),
('streak_7', 'Flamme 7J', 'شعلة 7 أيام', '7 Day Streak', '7 jours de connexion consécutifs', 'common', false),
('first_prediction', 'Premier Pick', 'أول توقع', 'First Pick', 'Ta première prédiction sur Rivala', 'common', false),
('first_win', 'Premier Win', 'أول فوز', 'First Win', 'Ta première prédiction gagnée', 'common', false),
('first_quiz', 'Quiz Débutant', 'أول اختبار', 'Quiz Starter', 'Ton premier quiz complété', 'common', false),
-- Rare badges
('streak_30', 'Flamme 30J', 'شعلة 30 يوماً', '30 Day Streak', '30 jours de connexion consécutifs', 'rare', false),
('exact_score_master', 'Maître du Score', 'سيد النتيجة', 'Score Master', '10 scores exacts corrects', 'rare', false),
('derby_night', 'Nuit de Derby', 'ليلة الديربي', 'Derby Night', 'Dernier pick correct sur un derby majeur', 'rare', false),
('recruiter_5', 'Recruteur x5', 'مجنّد x5', 'Recruiter x5', '5 parrainages réussis', 'rare', false),
('quiz_brain', 'Cerveau Quiz', 'عقل الاختبار', 'Quiz Brain', '7 quiz parfaits d''affilée', 'rare', false),
-- Epic badges
('streak_100', 'Flamme 100J', 'شعلة 100 يوم', '100 Day Streak', '100 jours de connexion consécutifs', 'epic', false),
('top_country_week', 'Top Pays Semaine', 'الأول في البلد أسبوعياً', 'Country Top Week', '#1 classement pays sur 7 jours', 'epic', false),
('top_league_week', 'Top Ligue Semaine', 'الأول في الدوري أسبوعياً', 'League Top Week', '#1 classement ligue sur 7 jours', 'epic', false),
('recruiter_25', 'Recruteur x25', 'مجنّد x25', 'Recruiter x25', '25 parrainages réussis', 'epic', false),
('tipster_verified', 'Tipster Vérifié', 'مستشار موثق', 'Verified Tipster', 'Badge de vérification tipster obtenu', 'epic', false),
-- Legendary badges
('streak_365', 'Légende 365', 'أسطورة 365', '365 Day Legend', '365 jours de connexion — une année entière !', 'legendary', false),
('top_country_month', 'Roi du Mois', 'ملك الشهر', 'Country King', '#1 classement pays sur 30 jours', 'legendary', false),
('top_country_season', 'Légende du Pays', 'أسطورة البلد', 'Country Legend', '#1 classement pays sur une saison entière', 'legendary', false),
('icon_reached', 'Division Icon', 'رتبة الأيقونة', 'Icon Division', 'Division Icon atteinte — le sommet absolu', 'legendary', false),
('founder_plus', 'Fondateur Elite', 'المؤسس النخبة', 'Elite Founder', 'Fondateur + plus de 1000 followers', 'legendary', false),
-- Seasonal WC2026
('wc2026_participant', 'Participant WC2026', 'مشارك في كأس العالم 2026', 'WC2026 Participant', 'Actif pendant la Coupe du Monde 2026', 'seasonal', true),
('wc2026_morocco_win', 'Victoire Maroc WC', 'انتصار المغرب كأس العالم', 'Morocco WC Win', 'A prédit correctement une victoire du Maroc', 'seasonal', true),
('wc2026_finalist', 'Finaliste Prédit', 'توقّع الفينال', 'Finalist Caller', 'A prédit correctement le finaliste', 'seasonal', true),
-- Seasonal divisions
('div_starter', 'Starter Atteint', 'وصل إلى Starter', 'Starter Reached', 'Tu es monté en division Starter !', 'common', false),
('div_captain', 'Captain Atteint', 'وصل إلى Captain', 'Captain Reached', 'Tu es monté en division Captain !', 'rare', false),
('div_ultra', 'Ultra Atteint', 'وصل إلى Ultra', 'Ultra Reached', 'Tu es monté en division Ultra !', 'epic', false),
('div_elite', 'Elite Atteint', 'وصل إلى Elite', 'Elite Reached', 'Tu es monté en division Elite !', 'epic', false),
('quiz_regular', 'Quiz Régulier', 'منتظم في الاختبارات', 'Quiz Regular', '30 quiz quotidiens complétés', 'rare', false)
ON CONFLICT (code) DO NOTHING;
