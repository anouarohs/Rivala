-- ════════════════════════════════════════════════════════════════════════
-- 0153 — S104 P0 : le trou permissive-OR des politiques chat (v18.3.47)
-- ════════════════════════════════════════════════════════════════════════
-- Trouvé par l'audit QA social (refute-first). Racine : Postgres combine
-- les politiques PERMISSIVES en OR. `lounge_write_verified_only` (0008)
-- retourne TRUE pour toute room non-lounge (`scope != 'lounge_tipsters'`)
-- → elle annulait TOUT `msg_insert_self_rate_limited` (0140) : self-
-- ownership, ban, shadow-ban, burst cap. Et dans le lounge, l'inverse :
-- la politique 0140 OR-passait les non-vérifiés → gate verified-only
-- annulé. En plus :
--   * le check mute (0044:86) avait été perdu au DROP+CREATE de 0120 ;
--   * le shadow-ban n'avait AUCUN filtre en lecture (0120:89) — messages
--     visibles de tous = shadow-ban no-op.
--
-- Fix (LAW-06 append-only, DROP+CREATE supersede) : UNE politique INSERT
-- canonique qui AND tout ; SELECT qui cache les auteurs shadow-bannés
-- aux AUTRES (l'auteur voit toujours ses messages — c'est le principe
-- du shadow-ban).

-- ── 1. INSERT canonique ──────────────────────────────────────────────
DROP POLICY IF EXISTS "lounge_write_verified_only" ON chat_messages;
DROP POLICY IF EXISTS "msg_insert_self_rate_limited" ON chat_messages;

CREATE POLICY "msg_insert_canonical" ON chat_messages FOR INSERT
  WITH CHECK (
    -- self-ownership (l'impersonation via requête forgée redevient bloquée)
    (select auth.uid()) = user_id
    -- ban / shadow-ban / mute (sémantique 0044:86 restaurée)
    AND NOT EXISTS (
      SELECT 1 FROM profiles
      WHERE id = auth.uid()
        AND (is_banned
             OR is_shadow_banned
             OR (is_muted AND (muted_until IS NULL OR muted_until > now())))
    )
    -- lounge : écriture réservée aux rôles vérifiés (0008, désormais ANDé)
    AND (
      (SELECT scope FROM chat_rooms WHERE id = room_id) != 'lounge_tipsters'
      OR (SELECT role FROM profiles WHERE id = auth.uid())
           IN ('verified_tipster', 'sponsor', 'founder')
    )
    -- burst cap bypass-aware (0140, inchangé)
    AND (
      SELECT count(*) FROM chat_messages
      WHERE user_id = auth.uid()
        AND created_at > now() - interval '10 seconds'
    ) < CASE
          WHEN EXISTS (
            SELECT 1 FROM chat_rate_limit_state s
            WHERE s.user_id = auth.uid() AND s.bypass_until > now()
          )
          THEN 16
          ELSE 5
        END
  );

COMMENT ON POLICY "msg_insert_canonical" ON chat_messages IS
  'v18.3.47 — 0140+0008+0044 fusionnées en une seule politique ANDée. '
  'Deux politiques permissives FOR INSERT se combinent en OR : chacune '
  'annulait l''autre (audit S104 C02-C08). Une seule politique, ou rien.';

-- ── 2. SELECT : le shadow-ban devient réel ──────────────────────────
DROP POLICY IF EXISTS "msg_select_public" ON chat_messages;

CREATE POLICY "msg_select_public" ON chat_messages FOR SELECT
  USING (
    (NOT is_deleted OR (select auth.uid()) = user_id)
    AND (
      (select auth.uid()) = user_id
      OR NOT EXISTS (
        SELECT 1 FROM profiles p
        WHERE p.id = chat_messages.user_id AND p.is_shadow_banned
      )
    )
  );

-- Index partiel : le semi-join shadow-ban du chemin de lecture chaud ne
-- coûte quasi rien (l'ensemble shadow-banné est minuscule).
CREATE INDEX IF NOT EXISTS idx_profiles_shadow_banned
  ON profiles (id) WHERE is_shadow_banned;

COMMENT ON POLICY "msg_select_public" ON chat_messages IS
  'v18.3.47 — les messages d''auteurs shadow-bannés sont invisibles pour '
  'les autres, l''auteur continue de voir les siens (principe du '
  'shadow-ban, inexistant avant — audit S104 C04).';
