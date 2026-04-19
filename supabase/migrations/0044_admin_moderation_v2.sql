-- Migration 0044: Admin Ops & Moderation v2

-- 1. Extension des profils pour la modération
ALTER TABLE profiles 
ADD COLUMN IF NOT EXISTS is_muted boolean DEFAULT false,
ADD COLUMN IF NOT EXISTS muted_until timestamptz;

-- 2. Fonction helper pour vérifier les droits d'administration
CREATE OR REPLACE FUNCTION is_rivala_admin(user_id uuid)
RETURNS boolean AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM profiles 
    WHERE id = user_id 
    AND role IN ('founder', 'sponsor')
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 3. Moteur de décision de modération
CREATE OR REPLACE FUNCTION process_moderation_action(
  p_target_type text,      -- 'message', 'user'
  p_target_id uuid,
  p_action_type text,      -- 'delete', 'mute', 'ban'
  p_reason text,
  p_duration_hours int DEFAULT 24
)
RETURNS jsonb AS $$
DECLARE
  v_admin_id uuid := auth.uid();
  v_target_user_id uuid;
BEGIN
  -- Sécurité : Seuls les admins peuvent exécuter
  IF NOT is_rivala_admin(v_admin_id) THEN
    RAISE EXCEPTION 'Access denied: Admin rights required';
  END IF;

  -- Log de l'action
  INSERT INTO admin_actions (admin_user_id, action_type, target_type, target_id, reason, metadata)
  VALUES (v_admin_id, p_action_type, p_target_type, p_target_id, p_reason, jsonb_build_object('duration', p_duration_hours));

  -- Exécution de l'action
  IF p_target_type = 'message' AND p_action_type = 'delete' THEN
    -- Soft delete du message
    UPDATE chat_messages SET is_deleted = true WHERE id = p_target_id;
    
    -- Optionnel : Marquer le signalement comme traité si p_target_id est lié à un report
    UPDATE moderation_reports SET status = 'actioned', reviewed_by = v_admin_id, reviewed_at = now()
    WHERE target_id = p_target_id AND status = 'pending';

  ELSIF p_target_type = 'user' THEN
    IF p_action_type = 'mute' THEN
      UPDATE profiles 
      SET is_muted = true, muted_until = now() + (p_duration_hours || ' hours')::interval
      WHERE id = p_target_id;
      
      INSERT INTO mute_history (user_id, muted_by, reason, duration_hours)
      VALUES (p_target_id, 'admin', p_reason, p_duration_hours);

    ELSIF p_action_type = 'ban' THEN
      UPDATE profiles SET is_banned = true WHERE id = p_target_id;
    END IF;

    -- Clôture des signalements liés à cet utilisateur
    UPDATE moderation_reports SET status = 'actioned', reviewed_by = v_admin_id, reviewed_at = now()
    WHERE target_id = p_target_id AND status = 'pending';
  END IF;

  RETURN jsonb_build_object('success', true, 'action', p_action_type);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 4. RLS - Autoriser les admins à voir les signalements
DROP POLICY IF EXISTS "admins_select_reports" ON moderation_reports;
CREATE POLICY "admins_select_reports" ON moderation_reports 
FOR SELECT USING (is_rivala_admin(auth.uid()));

-- 5. Mise à jour de la politique de chat pour respecter le Mute
DROP POLICY IF EXISTS "msg_insert_self_rate_limited" ON chat_messages;
CREATE POLICY "msg_insert_self_rate_limited" ON chat_messages FOR INSERT
  WITH CHECK (
    auth.uid() = user_id
    AND NOT EXISTS (
      SELECT 1 FROM profiles 
      WHERE id = auth.uid() 
      AND (is_banned OR is_shadow_banned OR (is_muted AND (muted_until IS NULL OR muted_until > now())))
    )
    AND (
      SELECT count(*) FROM chat_messages
      WHERE user_id = auth.uid() AND created_at > now() - interval '10 seconds'
    ) < 5
  );
