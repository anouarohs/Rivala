-- ════════════════════════════════════════════════════════════════════════
-- 0137 — QA launch-blocker fixes (v18.3.16)
-- ════════════════════════════════════════════════════════════════════════
-- From the S94 multi-agent QA audit. Two TRIVIAL, high-impact, in-code
-- launch-blockers (both confirmed by reading the code + enum):
--
-- [1] coin_tx_reason enum is MISSING 4 values that LIVE code inserts:
--     - referral_signup_bonus / referral_success_bonus — the referral apply
--       (+100) and reward (+250) paths (0027/0049/0132) insert these.
--     - wheel_win / shootout_win — the wheel + shootout Edge Functions insert
--       these on a coin win.
--     Every such insert throws `invalid input value for enum coin_tx_reason`
--     at runtime (credit path casts p_reason::coin_tx_reason, 0033:64). So the
--     ENTIRE referral funnel + wheel coins + shootout goals are broken in
--     code. Never surfaced because the app isn't live yet. Fix: add the values
--     (purely additive — ADD VALUE IF NOT EXISTS, same pattern as 0060/0062).
--
-- [2] Chat-room seed collision: 0017 seeded general/country/league/region/
--     transverse scopes as type='permanent' FIRST; 0019's correct-typed
--     inserts were then skipped by ON CONFLICT(scope) DO NOTHING. The client
--     filters `type IN (general,country,regional,league,transverse)`
--     (chat_repository.dart:28) — so the stuck 'permanent' rows are HIDDEN and
--     the Rooms screen shows almost nothing (general FR/AR/EN, all country,
--     all league rooms invisible). Fix: re-type the stuck rows to what 0019
--     intended; drop the region_* orphans (0019's regional_* are canonical).
--
-- LAW-06: additive enum values + a data re-type/cleanup. No schema dropped.
-- ════════════════════════════════════════════════════════════════════════

-- ── [1] Add the 4 missing coin_tx_reason values (additive, idempotent) ────
ALTER TYPE coin_tx_reason ADD VALUE IF NOT EXISTS 'referral_signup_bonus';
ALTER TYPE coin_tx_reason ADD VALUE IF NOT EXISTS 'referral_success_bonus';
ALTER TYPE coin_tx_reason ADD VALUE IF NOT EXISTS 'wheel_win';
ALTER TYPE coin_tx_reason ADD VALUE IF NOT EXISTS 'shootout_win';

-- ── [2] Fix the chat-room type collision ─────────────────────────────────
-- Guard on type='permanent' = ONLY the 0017-seeded rows (0019's rooms already
-- carry the correct type), so this is safe + targeted.
UPDATE chat_rooms SET type = 'general'
 WHERE type = 'permanent' AND scope LIKE 'general%';

UPDATE chat_rooms SET type = 'country'
 WHERE type = 'permanent' AND scope LIKE 'country%';

UPDATE chat_rooms SET type = 'league'
 WHERE type = 'permanent' AND scope LIKE 'league%';

UPDATE chat_rooms SET type = 'transverse'
 WHERE type = 'permanent' AND scope IN ('pronos_du_jour', 'lounge_tipsters');

-- region_* (0017, permanent) are orphan duplicates of regional_* (0019,
-- canonical, already type='regional' so excluded by the guard). Remove them.
DELETE FROM chat_rooms
 WHERE type = 'permanent' AND scope LIKE 'region%';

COMMENT ON TYPE coin_tx_reason IS
  'v18.3.16 — added referral_signup_bonus / referral_success_bonus / wheel_win '
  '/ shootout_win (were used by live code but missing from the enum → runtime '
  'throw on referral + wheel + shootout coin credits).';
