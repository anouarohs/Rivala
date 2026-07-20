-- ════════════════════════════════════════════════════════════════════════
-- 0159 — S116 (D12) : le cap de tirs gratuits mord enfin
-- ════════════════════════════════════════════════════════════════════════
-- LE BUG. `shootout_stats.free_shots_today` est un compteur RESTANT : il
-- part de 5 (0036:6, remis à 5 chaque jour par 0036:53) et décrémente.
-- L'Edge Function calcule `Math.min(stats.free_shots_today, freeCapPerDay)`
-- (shootout-engine:72) en croyant borner le quota — mais comparer un
-- RESTANT à un CAP ne borne rien :
--     min(5,3)=3 > 0 → gratuit    min(4,3)=3 > 0 → gratuit
--     min(3,3)=3 > 0 → gratuit    min(2,3)=2 > 0 → gratuit
--     min(1,3)=1 > 0 → gratuit    min(0,3)=0     → enfin payant
-- Le flag `shootout_free_cap_per_day` = 3 (0073:16) était donc INOPÉRANT :
-- 5 tirs gratuits étaient réellement distribués, et le client affichait 5.
--
-- LE CORRECTIF, À LA RACINE. Plutôt que de faire de l'arithmétique dans
-- l'Edge Function (`utilisés = 5 - restants`, qui rehardcoderait le 5), la
-- réinitialisation quotidienne lit désormais le FLAG. Le compteur part donc
-- du cap, et le `min(restant, cap)` de l'EF devient correct par
-- construction — aucun déploiement d'Edge Function n'est nécessaire.
--
-- DÉCISION FOUNDER (S116, docs/RIVALA_S116_DECISIONS.md) : on honore le
-- flag plutôt que d'aligner le flag sur 5. Trois raisons : (1) aucun joueur
-- n'existe encore, donc ce « nerf » ne retire rien à personne — et c'est
-- précisément pourquoi il faut trancher maintenant plutôt qu'après le
-- lancement ; (2) 3 est la valeur VOULUE (0073 est la migration de
-- rééquilibrage ; le 5 est l'ancienne valeur de 0036 survivante du bug) ;
-- (3) l'émission est déjà au-dessus de la cible (sim S102).
--
-- RÉVERSIBLE SANS RELEASE : si le founder veut finalement 5, c'est
-- `UPDATE feature_flags SET value='5' WHERE key='shootout_free_cap_per_day'`.
--
-- LAW-06 append-only : CREATE OR REPLACE d'une fonction + un DEFAULT de
-- colonne. 0036 reste intacte.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Le DEFAULT de colonne suit le cap voulu (nouveaux joueurs) ────────
-- Le DEFAULT ne peut pas lire une table ; on pose la valeur de calibration
-- courante. La fonction ci-dessous, elle, lit le flag à chaque reset et
-- reste donc la source de vérité si le founder retune.
ALTER TABLE shootout_stats ALTER COLUMN free_shots_today SET DEFAULT 3;

-- ── 2. Le reset quotidien lit le flag ────────────────────────────────────
CREATE OR REPLACE FUNCTION check_and_reset_shootout_stats(u_id UUID)
RETURNS shootout_stats AS $$
DECLARE
    stats shootout_stats;
    v_cap int;
BEGIN
    INSERT INTO shootout_stats (user_id) VALUES (u_id)
    ON CONFLICT (user_id) DO NOTHING;

    SELECT * INTO stats FROM shootout_stats WHERE user_id = u_id;

    -- S116 D12 — server-authoritative : le quota du jour EST le flag.
    SELECT (value::text)::int INTO v_cap
      FROM feature_flags WHERE key = 'shootout_free_cap_per_day';
    v_cap := GREATEST(COALESCE(v_cap, 3), 0);

    -- Reset if last_shot_at was more than 24h ago OR different day (UTC)
    IF stats.last_shot_at < current_date THEN
        UPDATE shootout_stats
        SET free_shots_today = v_cap,
            last_shot_at = now()
        WHERE user_id = u_id
        RETURNING * INTO stats;

    -- Un compteur hérité peut dépasser le cap (rangées créées avant cette
    -- migration, ou cap abaissé en cours de journée) : on le ramène, sinon
    -- le quota d'hier survivrait à la nouvelle calibration.
    ELSIF stats.free_shots_today > v_cap THEN
        UPDATE shootout_stats
        SET free_shots_today = v_cap
        WHERE user_id = u_id
        RETURNING * INTO stats;
    END IF;

    RETURN stats;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

COMMENT ON FUNCTION check_and_reset_shootout_stats(uuid) IS
  'S116 D12 — the daily free-shot quota is read from '
  'feature_flags.shootout_free_cap_per_day (fallback 3). Previously reset to '
  'a hard-coded 5 while the Edge Function compared that REMAINING counter to '
  'the cap via min(), so the cap never bit and 5 free shots were handed out. '
  'Retunable with a single UPDATE, no release.';
