# RIVALA — DOC INDEX (the full map, so nothing is lost)

> Every doc in the repo, categorized. **Source-of-truth priority:** committed code
> > `RIVALA_CLAUDE.md` > `CHANGELOG.md` > `ROADMAP.md` > `TODO.md` > audits.
> Anything here older than the current migration count (137) may be stale — **code wins.**

## 0. Operating guides & agentic infra (read first)
- **`CLAUDE.md`** (root) — current always-loaded agent context (gates, doctrine, gotchas). ← entry point.
- **`RIVALA_CLAUDE.md`** (root) — legacy repo-truth guide: **LAW-01→33**, the 4 quality gates (LAW-32), reusable SQL/Flutter patterns, human-blocker table. Dated 2026-05-13 @ migration ~70 → **stale** on some facts (says `profiles.coins`; code = `coins_balance`).
- **`BOOTSTRAP.md`** (root) — environment bootstrap.
- **`.kiro/agents/rivala-cto.md`** — pre-existing CTO agent (references `RIVALA_CLAUDE.md`).
- **`.claude/agents/*.md`** — new reusable subagents: qa-auditor, supabase-migration, flutter-ui, research-scout.
- Automation: `scripts/` → `verify_i18n.py`/`i18n_audit.py` (parity), `audit_migrations.py` (collision/DDL), `copy_audit.py` (no-gambling), `fetch_premium_assets.py`, `gen_*` (crests/brand/web).

## 1. Product vision & architecture
- **`rivala_master_blueprint.md`** — the canonical vision: *"Enter the Arena"*, FotMob×Discord×FUT, ego>money, the design system + signature components.
- `ARCHITECTURE.md` · `RIVALA_ARCHITECTURE_MAP.md` · `REPO_MAP.md` · `DB_SCHEMA.md` · `API_CONTRACTS.md` · `RIVALA_v17_3STAND_ARCHITECTURE.md`.

## 2. Brand / design / UX
- **`BRAND.md`** (canon: colors, fonts, no-purple, loss-red) · `BRAND_VOICE.md` · `HOOK_MODEL_RIVALA.md` (Trigger→Action→Reward→Investment) · `HAPTIC_TAXONOMY.md` · `RIVALA_v18_BADGE_STRATEGY.md` · `RIVALA_v18_ASSET_INVENTORY.md` · `CLAUDE_DESIGN_MASTER_PROMPT.md` · `RIVALA_v18_0_9_DESIGN_INSPIRATION_BRIEF.md` · `DESIGN_V10_AUDIT.md`.
- **This session:** `RIVALA_S92_ASSET_STRATEGY_V2.md` · `RIVALA_S92_UI_MASTER_TRACKER.md` · `RIVALA_S95_PREMIUM_AGENTIC_PLAN.md` · `RIVALA_S88_UX_MATRIX_MASTER.md` · `RIVALA_S88_ASSET_STRATEGY_PREMIUM.md`.

## 3. Economy & tokenomics
- `RIVALA_v18_2_ECONOMY_WEB3_MASTER_MAP.md` · `PRICING_MATRIX.md` · `TIPSTER_ECONOMY_AUDIT.md`.
- **This session:** `RIVALA_S90_ECONOMY_SIMULATION_QA.md` · `RIVALA_S91_FAIR_ECONOMY_BLUEPRINT.md` · `RIVALA_S93_MASTER_CTO_BRAINSTORM.md` (ad-monetized model).

## 4. Audits, QA & CTO matrices
- QA/sim: `PRE_LAUNCH_QA.md` · `RIVALA_v18_QA_MASSIVE.md` · `RIVALA_v17_50USER_SIMULATION.md` · **`RIVALA_S94_QA_AUDIT_MASTER.md`** (current, 12 launch-blockers).
- Audits: `RIVALA_S88_MASTER_CTO_AUDIT.md` · `RIVALA_v18_AUDIT_MATRIX_FINAL.md` · `..._AUDIT_VERIFIED_DELTA.md` · `..._CTO_DESIGNER_AUDIT.md` · `..._AUDIT_MASTER_CTO_USER.md` · `..._COMPLETE_MAPPING_AUDIT.md` · `..._UI_AUDIT_CTO.md` · `RIVALA_v18_1_7_RLS_PERF_AUDIT.md` · `S74_MATCH_DETAIL_AUDIT.md` · `AUDIT_S74_7_STABILIZATION.md`.
- CTO decision matrices: `RIVALA_v15_CTO_MATRIX_RESPONSES.md` · `v16_...` · `RIVALA_v18_MASTER_CTO_TABLE(_V2/_V3).md` · `RIVALA_S89_COMPETITIVE_POSITIONING_SKILLS.md`.

## 5. Sprints & execution logs (history)
- Planning: `SPRINT.md` · `SPRINT_V2.md` · `SPRINT_S79_MARKETING_SEO.md` · `RIVALA_v17_EXECUTION_LOG.md`.
- Reports/closures: `RIVALA_v18_SPRINT_FINAL.md` · `RIVALA_v18_1_5_to_9_SPRINT_REPORT.md` · `_1_10_to_14_` · `_2_0_to_5_` · `RIVALA_v18_2_10_SPRINT_CLOSURE.md` · `RIVALA_v18_3_FLAGSHIP_CLUSTER_CLOSURE.md`.
- Shipped-feature logs (cluster): `RIVALA_v18_0_2_SHIPPED.md` … `_0_3_VISUAL_UPGRADE` · `_0_8_BRAND_CANON` · `_0_9_INSPIRATION_REFACTOR` · `_0_10/11_HOME_SPLIT` · `_0_12/13_CHAT_SPLIT` · `_0_24_MEGA_SCREEN_QUEUE_CLOSED` · `RIVALA_v18_1_PREMIUM_UX_SHIPPED.md` · `RIVALA_v18_0_6_P01_POWER.md`.

## 6. Launch / TODO / blockers
- **`ROADMAP.md`** · **`TODO.md`** · `RIVALA_v18_TODO_BLOCKERS_FINAL.md` · `LAUNCH_CHECKLIST.md` · `STORE_SUBMISSION_RC1.md` · **`RIVALA_HUMAN_ACTIONS_REPORT.md`** (this session — the consolidated human blockers; cf. `RIVALA_CLAUDE.md §8`).

## 7. Ops / runbooks / perf
- `DEPLOYMENT_RUNBOOK.md` · `SENTRY_RUNBOOK.md` · `INCIDENT_RUNBOOK.md` · `WAR_ROOM_PLAYBOOK_2026-06-10.md` · `PERF_MONITORING.md` · `IMPELLER_VALIDATION.md` · `RUN_LOCAL.md` · `RLS_PATTERNS.md` · `REALTIME_PATTERNS.md` · `STABILIZATION_LOG.md` · `runtime/S0_COMPLETION_REPORT.md`.

## 8. Marketing / ASO / store
- `ASO_STRATEGY.md` · `ASO_METADATA.md` · `ASO_LISTINGS.md` · `SPRINT_S79_MARKETING_SEO.md`.

## 9. Changelog & quickstart
- **`CHANGELOG.md`** (Section-21 reports) · `QUICK_START_PROMPT.md` · `RIVALA_v18_0_6_MASTER_CTO_PROMPT.md`.

---
### Reconciliation notes (this session found)
- **`flutter test` is NOT blocked** — run via the junction `C:\RivalaNoSpace` (exists).
- **Append-only = LAW-23** (my migrations cited "LAW-06" loosely — the canonical is LAW-23; harmless but imprecise).
- **`RIVALA_CLAUDE.md` is stale** (migration ~70): `coins`→`coins_balance`, role enum evolved, bundle-id drift (`app.rivala` vs native `app.rivala.mobile` vs web `com.rivala.app`). Per its own rule, code wins + it should be refreshed.
- Extra gates exist and should be run: `copy_audit.py`, `verify_i18n.py`, `audit_migrations.py`.
