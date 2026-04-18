-- Migration 0026: Seed Engagement (Quizzes + Missions)
-- Provides initial content for the engagement system

-- 1. Quizzes
INSERT INTO quizzes (type, title_fr, title_ar, title_en, payload, reward_perfect_coins, reward_xp, available_from) VALUES
(
  'culture_foot',
  'Les Lions de l''Atlas 🦁',
  'أسود الأطلس 🦁',
  'Atlas Lions 🦁',
  '{
    "questions": [
      {
        "id": 0,
        "text_fr": "Quel est le meilleur classement du Maroc en Coupe du Monde ?",
        "text_ar": "ما هو أفضل ترتيب للمغرب في كأس العالم؟",
        "text_en": "What is Morocco''s best-ever finish in a World Cup?",
        "options": ["Huitièmes", "Quarts", "Demi-finale", "Troisième"],
        "correct": 2
      },
      {
        "id": 1,
        "text_fr": "Qui est le meilleur buteur de l''histoire de la sélection marocaine ?",
        "text_ar": "من هو الهداف التاريخي للمنتخب المغربي؟",
        "text_en": "Who is the top scorer in the history of the Moroccan national team?",
        "options": ["Ahmed Faras", "Marouane Chamakh", "Ayoub El Kaabi", "Salaheddine Bassir"],
        "correct": 0
      },
      {
        "id": 2,
        "text_fr": "En quelle année le Maroc a-t-il remporté sa première CAN ?",
        "text_ar": "في أي سنة فاز المغرب بأول كأس أمم أفريقيا؟",
        "text_en": "In which year did Morocco win its first AFCON?",
        "options": ["1970", "1976", "1986", "2004"],
        "correct": 1
      }
    ]
  }'::jsonb,
  50, 30, now()
),
(
  'culture_foot',
  'Légendes du Real Madrid ⚪',
  'أساطير ريال مدريد ⚪',
  'Real Madrid Legends ⚪',
  '{
    "questions": [
      {
        "id": 0,
        "text_fr": "Combien de LDC le Real Madrid a-t-il remporté ?",
        "text_ar": "كم عدد ألقاب دوري أبطال أوروبا التي فاز بها ريال مدريد؟",
        "text_en": "How many Champions League titles has Real Madrid won?",
        "options": ["10", "13", "14", "15"],
        "correct": 3
      },
      {
        "id": 1,
        "text_fr": "Qui détient le record de buts au Real Madrid ?",
        "text_ar": "من هو صاحب الرقم القياسي للأهداف في ريال مدريد؟",
        "text_en": "Who holds the goal-scoring record at Real Madrid?",
        "options": ["Raúl", "Cristiano Ronaldo", "Benzema", "Di Stéfano"],
        "correct": 1
      }
    ]
  }'::jsonb,
  40, 25, now()
)
ON CONFLICT DO NOTHING;

-- 2. Missions
INSERT INTO missions (code, type, name_fr, name_ar, name_en, description_fr, condition, reward_coins, reward_xp, sort_order) VALUES
(
  'daily_3_picks', 'daily',
  'Expert des Pronos', 'خبير التوقعات', 'Prediction Expert',
  'Place 3 prédictions aujourd''hui',
  '{"action": "predict", "count": 3}',
  30, 20, 1
),
(
  'daily_5_chats', 'daily',
  'Social Fan', 'مشجع اجتماعي', 'Social Fan',
  'Envoie 5 messages dans le chat',
  '{"action": "message", "count": 5}',
  15, 10, 2
),
(
  'daily_1_follow', 'daily',
  'Dénicheur de Talents', 'مكتشف المواهب', 'Talent Scout',
  'Suis un nouveau tipster',
  '{"action": "follow", "count": 1}',
  10, 5, 3
),
(
  'weekly_15_picks', 'weekly',
  'Marathonien', 'ماراثوني', 'Marathoner',
  'Place 15 prédictions cette semaine',
  '{"action": "predict", "count": 15}',
  100, 50, 10
)
ON CONFLICT (code) DO UPDATE SET 
  name_fr = EXCLUDED.name_fr,
  condition = EXCLUDED.condition,
  reward_coins = EXCLUDED.reward_coins,
  reward_xp = EXCLUDED.reward_xp;

-- 3. Link missions to existing badges if needed
UPDATE missions SET reward_badge_id = (SELECT id FROM badges WHERE code = 'quiz_regular') WHERE code = 'weekly_15_picks';
