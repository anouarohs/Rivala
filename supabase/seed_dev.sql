-- ════════════════════════════════════════════════════════════════════════
-- seed_dev.sql — local-only seed of fake users + predictions + tipsters
-- ════════════════════════════════════════════════════════════════════════
-- Run with:
--   docker cp supabase/seed_dev.sql supabase_db_rivala-dev:/tmp/sd.sql
--   docker exec supabase_db_rivala-dev psql -U postgres -d postgres -f /tmp/sd.sql
--
-- Why: the local DB ships with 1 profile + 0 predictions + 0 tipsters
-- so every screen that depends on community data renders empty. This
-- seed gives the home / explore / leaderboard / profile / tipsters
-- views realistic content for screenshots + manual QA.
--
-- Safety:
--   • Idempotent (ON CONFLICT DO NOTHING) so re-running is safe.
--   • Inserts use deterministic uuids derived from a base namespace
--     so we can find them later.
--   • NEVER apply this to production. Production uses real OTP signups.
-- ════════════════════════════════════════════════════════════════════════

DO $seed_dev$
DECLARE
  v_users        uuid[] := ARRAY[
    '11111111-2222-4333-8444-aaaaaaaaaaaa'::uuid,
    '11111111-2222-4333-8444-bbbbbbbbbbbb'::uuid,
    '11111111-2222-4333-8444-cccccccccccc'::uuid,
    '11111111-2222-4333-8444-dddddddddddd'::uuid,
    '11111111-2222-4333-8444-eeeeeeeeeeee'::uuid,
    '11111111-2222-4333-8444-ffffffffffff'::uuid,
    '11111111-2222-4333-8444-aaaabbbbcccc'::uuid,
    '11111111-2222-4333-8444-aaaabbbbdddd'::uuid,
    '11111111-2222-4333-8444-aaaabbbbeeee'::uuid,
    '11111111-2222-4333-8444-aaaabbbbffff'::uuid
  ];
  v_usernames    text[] := ARRAY[
    'mehdi_ma','karim_dz','tarek_tn','fatima_eg','adil_ma',
    'lina_fr','omar_sa','souhail_ma','rim_tn','anas_ma'
  ];
  v_displays     text[] := ARRAY[
    'Mehdi Tipster','Karim DZ','Tarek Tunis','Fatima Pro','Adil Atlas',
    'Lina Pari','Omar Riyadh','Souhail Tanger','Rim Sahel','Anas Casa'
  ];
  v_countries    text[] := ARRAY[
    'MA','DZ','TN','EG','MA','FR','SA','MA','TN','MA'
  ];
  v_divisions    text[] := ARRAY[
    'captain','elite','starter','captain','captain',
    'starter','elite','rookie','starter','captain'
  ];
  v_xp           bigint[] := ARRAY[
    2400, 4100, 1200, 3850, 2050,
    480, 5200, 90, 1100, 2640
  ];
  v_streak_days  int[]   := ARRAY[
    18, 32, 5, 22, 12, 2, 41, 1, 7, 14
  ];
  v_recent_form  text[]  := ARRAY[
    'WWDLW','WWWWL','LDDWW','WWLWW','DWLWW',
    'LWLLD','WWWWW','D','WLWDW','WWWLD'
  ];
  v_uid          uuid;
  v_match_id     uuid;
  v_match_kick   timestamptz;
  v_pick_status  text;
  v_pick_value   text;
  v_stake        int;
  v_potential    int;
  v_outcomes     text[] := ARRAY['1','X','2'];
  i              int;
  j              int;
BEGIN
  -- ── 1. Create 10 fake auth.users + profiles ─────────────────────
  FOR i IN 1..array_length(v_users, 1) LOOP
    v_uid := v_users[i];

    INSERT INTO auth.users(id, email, raw_user_meta_data, created_at, updated_at,
                           instance_id, aud, role)
    VALUES (
      v_uid,
      v_usernames[i] || '@rivala.local',
      '{}'::jsonb,
      now() - (i * interval '3 days'),
      now() - (i * interval '3 days'),
      '00000000-0000-0000-0000-000000000000',
      'authenticated',
      'authenticated'
    )
    ON CONFLICT (id) DO NOTHING;

    INSERT INTO profiles(
      id, username, display_name, country_code, language_pref,
      division, xp, coins_balance, lifetime_coins_earned, streak_days,
      last_login_at, trust_score, recent_form,
      created_at, updated_at
    )
    VALUES (
      v_uid,
      v_usernames[i],
      v_displays[i],
      v_countries[i],
      CASE WHEN v_countries[i] IN ('MA','DZ','TN','EG','SA') THEN 'fr' ELSE 'en' END,
      v_divisions[i]::division_tier,
      v_xp[i],
      500 + (v_xp[i] / 10),
      500 + v_xp[i],
      v_streak_days[i],
      now() - interval '3 hours',
      55.0 + (i * 3.5),
      v_recent_form[i],
      now() - (i * interval '5 days'),
      now()
    )
    ON CONFLICT (id) DO UPDATE SET
      display_name  = EXCLUDED.display_name,
      division      = EXCLUDED.division,
      xp            = EXCLUDED.xp,
      coins_balance = EXCLUDED.coins_balance,
      streak_days   = EXCLUDED.streak_days,
      recent_form   = EXCLUDED.recent_form;
  END LOOP;

  -- ── 2. Mark 6 of them as verified tipsters ──────────────────────
  FOR i IN 1..6 LOOP
    v_uid := v_users[i];
    INSERT INTO tipster_profiles(
      user_id, pitch, is_verified, verified_at,
      win_rate_7d, win_rate_30d, win_rate_lifetime,
      roi_7d, roi_30d, roi_lifetime,
      total_picks, picks_won, picks_lost, picks_void,
      current_streak, best_streak,
      followers_count, trust_score_snapshot,
      response_rate, is_active, activated_at,
      tipster_xp
    )
    VALUES (
      v_uid,
      'Daily picks - WC2026 specialist - 5+ years experience',
      true, now() - interval '14 days',
      55 + (i * 4),  60 + (i * 3),  64 + (i * 2),
      ((i * 8))::numeric, ((i * 12))::numeric, ((i * 9))::numeric,
      80 + (i * 30), 50 + (i * 22), 25 + (i * 6), 5,
      i + 2, i + 6,
      120 + (i * 80), 65.0 + (i * 4.5),
      0.85, true, now() - interval '14 days',
      450 + (i * 280)
    )
    ON CONFLICT (user_id) DO UPDATE SET
      is_verified  = EXCLUDED.is_verified,
      win_rate_30d = EXCLUDED.win_rate_30d,
      total_picks  = EXCLUDED.total_picks,
      followers_count = EXCLUDED.followers_count;
  END LOOP;

  -- ── 3. Chat messages skipped: chat_messages is partitioned by month
  --      and seeding requires the active partition. The home / chat
  --      screens read from the parent table fine, so we focus the seed
  --      on the visual surfaces (predictions + tipsters + leaderboard).

  -- ── 4. Create 50 predictions across the existing matches ────────
  --      (mix of pending / won / lost / void)
  FOR i IN 1..array_length(v_users, 1) LOOP
    v_uid := v_users[i];
    FOR j IN 1..5 LOOP
      -- pick a deterministic match by hash
      SELECT id, kickoff_at INTO v_match_id, v_match_kick
        FROM matches
       ORDER BY (id::text || v_uid::text)
       LIMIT 1
      OFFSET ((i + j) % GREATEST(1, (SELECT count(*) FROM matches)));

      IF v_match_id IS NULL THEN CONTINUE; END IF;

      v_pick_value := v_outcomes[1 + ((i * 7 + j * 3) % 3)];
      v_stake := 50 + (j * 25);
      v_potential := v_stake * 2;

      -- Settled if kickoff is in the past, else pending
      IF v_match_kick < now() THEN
        v_pick_status := CASE
          WHEN ((i + j) % 7 = 0) THEN 'void'
          WHEN ((i + j) % 3 = 0) THEN 'lost'
          ELSE 'won'
        END;
      ELSE
        v_pick_status := 'pending';
      END IF;

      INSERT INTO predictions(
        user_id, match_id, pick_type, pick_value, stake_coins,
        potential_return, status, settled_at, created_at, is_public,
        difficulty_score, booster_multiplier, locked_at, updated_at
      )
      VALUES (
        v_uid, v_match_id, 'match_result', jsonb_build_object('outcome', v_pick_value), v_stake,
        v_potential,
        v_pick_status::prediction_status,
        CASE WHEN v_pick_status <> 'pending' THEN v_match_kick + interval '2 hours' ELSE NULL END,
        v_match_kick - interval '6 hours',
        true,
        0.45 + ((j::numeric) * 0.07),
        1.0,
        v_match_kick - interval '6 hours',
        now()
      )
      ON CONFLICT DO NOTHING;
    END LOOP;
  END LOOP;

  -- ── 5. Bump the local dev user (the only existing real profile) ─
  --      so Profile screen shows non-empty stats
  UPDATE profiles
     SET xp            = 850,
         coins_balance = GREATEST(coins_balance, 2500),
         streak_days   = GREATEST(streak_days, 4),
         division      = 'starter'::division_tier,
         recent_form   = 'WLWWD'
   WHERE id IN (
     SELECT id FROM profiles
      WHERE id NOT IN (SELECT unnest(v_users))
      ORDER BY created_at LIMIT 1
   );

  RAISE NOTICE 'seed_dev complete: % users, predictions seeded.',
    array_length(v_users, 1);
END
$seed_dev$;

-- Quick verify
SELECT 'profiles', COUNT(*) FROM profiles
UNION ALL SELECT 'tipster_profiles', COUNT(*) FROM tipster_profiles
UNION ALL SELECT 'predictions', COUNT(*) FROM predictions;


-- ════════════════════════════════════════════════════════════════════════
-- Bonus: leaderboard snapshot for the current week so /leaderboard renders
-- ════════════════════════════════════════════════════════════════════════
DO $seed_lb$
DECLARE
  v_week_start timestamptz := date_trunc('week', now());
  v_week_end   timestamptz := v_week_start + interval '7 days';
  v_rank       int := 1;
  v_user       record;
BEGIN
  -- Drop & re-insert this week's global snapshot (idempotent)
  DELETE FROM leaderboard_snapshots
   WHERE scope = 'global'
     AND period_start = v_week_start;

  FOR v_user IN
    SELECT id, xp FROM profiles
     WHERE is_deleted = false AND is_banned = false
     ORDER BY xp DESC
     LIMIT 50
  LOOP
    INSERT INTO leaderboard_snapshots(scope, period_start, period_end,
                                       user_id, rank, points, picks_count)
    VALUES ('global', v_week_start, v_week_end,
            v_user.id, v_rank, v_user.xp, GREATEST(0, 5 - v_rank));
    v_rank := v_rank + 1;
  END LOOP;

  RAISE NOTICE 'leaderboard_snapshots seeded for week of %', v_week_start;
END
$seed_lb$;

SELECT 'leaderboard_snapshots', COUNT(*) FROM leaderboard_snapshots;
