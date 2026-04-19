-- Migration 0043: Chat v2 Features (Rich Messages & Social Interaction)

-- 1. Ajout de la colonne metadata pour les messages riches
ALTER TABLE chat_messages ADD COLUMN IF NOT EXISTS metadata jsonb;

-- 2. Mise à jour de la contrainte de type pour supporter le partage
-- On drop l'ancienne contrainte si elle existe (attention au nom automatique ou manuel)
DO $$ 
BEGIN 
    ALTER TABLE chat_messages DROP CONSTRAINT IF EXISTS chat_messages_type_check; 
EXCEPTION 
    WHEN undefined_object THEN null; 
END $$;

ALTER TABLE chat_messages ADD CONSTRAINT chat_message_type_check 
CHECK (type IN ('text', 'reaction', 'system', 'sponsored_pin', 'shared_prediction', 'shared_trade'));

-- 3. Commentaire pour documentation
COMMENT ON COLUMN chat_messages.metadata IS 'Stocke les IDs référencés pour les messages de type shared_prediction ou shared_trade';

-- 4. Feature Flag pour les indicateurs de présence Live
INSERT INTO feature_flags (key, value, description)
VALUES ('chat_typing_indicators_enabled', 'true', 'Active les indicateurs "En train d''écrire" dans le chat')
ON CONFLICT (key) DO UPDATE SET value = 'true';
