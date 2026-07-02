-- ════════════════════════════════════════════════════════════════════════
-- 0148 — B14: revoke the two dead legacy-`coins` v1 RPCs (v18.3.29)
-- ════════════════════════════════════════════════════════════════════════
-- Legacy-coins sweep (S97 sprint, method that found B13). Result:
--   * All LIVE economy functions write coins_balance (verified: latest defs of
--     purchase_store_item_v1 / open_pack (0049), buy_match_shares /
--     sell_match_shares (0045), claim_daily_bonus (0138), buy_streak_shield
--     (0049), claim_mission_reward (0146)). No live B13-shape bug remains.
--   * TWO superseded v1 functions still write the dead legacy `coins` column
--     and are still EXECUTE-granted:
--       - submit_quiz_answers (0024, GRANT authenticated!) — superseded by
--         submit_quiz_answers_v2 (0033). DANGEROUS while callable: it inserts
--         a coin_transactions row (auto-mine trigger fires → FREE mint into
--         the airdrop ledger) while crediting only the dead `coins` column,
--         and its per-quiz guard bypasses v2's one-per-24h window → farmable
--         on every active quiz.
--       - settle_prediction (0023, GRANT service_role) — superseded by
--         settle_prediction_v3 (latest 0059). Dead but shouldn't stay callable.
--
-- Fix: revoke EXECUTE everywhere. We deliberately REVOKE rather than DROP —
-- zero risk to any straggler tooling referencing the symbol, and LAW-06 keeps
-- history intact. No caller exists in app/lib or supabase/functions (grepped).
-- ════════════════════════════════════════════════════════════════════════

REVOKE EXECUTE ON FUNCTION submit_quiz_answers(uuid, jsonb)
  FROM PUBLIC, authenticated, anon;

REVOKE EXECUTE ON FUNCTION settle_prediction(uuid, prediction_status, int, int)
  FROM PUBLIC, authenticated, anon, service_role;

COMMENT ON FUNCTION submit_quiz_answers(uuid, jsonb) IS
  'v18.3.29 B14 — DEAD (superseded by submit_quiz_answers_v2). Revoked: wrote '
  'legacy `coins` + minted the ledger for free while authenticated-callable.';

COMMENT ON FUNCTION settle_prediction(uuid, prediction_status, int, int) IS
  'v18.3.29 B14 — DEAD (superseded by settle_prediction_v3). Revoked.';
