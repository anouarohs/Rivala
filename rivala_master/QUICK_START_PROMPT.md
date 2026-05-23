# RIVALA v18.0.6 — QUICK START PROMPT (copy-paste in Claude Code)

```
# RIVALA v18.0.6 → v1.0.0 Production Sprint

## Mission
Solo founder Anouar. WC2026 hard launch 2026-06-10 (19 days from 2026-05-23).
HEAD = origin/main = 9f55950 (v18.0.5).
Stack: Flutter 3.22+ / Riverpod 3.0 / Supabase (115 migrations, 25 EFs) / Next.js 14.
Repo at C:\RivalaNoSpace (junction).

## Full spec
Read docs/RIVALA_v18_0_6_MASTER_CTO_PROMPT.md BEFORE writing any line of code.
The master prompt contains 15 atomic PASSES (P01 through P15), hard rules, 
and acceptance criteria.

## Execution mode
- Zero placeholder, zero TODO, zero mock in release commits.
- ONE PASS = ONE commit pushed to origin/main = ONE acceptance doc.
- After each PASS: `git push origin main`, ship docs/RIVALA_v18_0_6_P<NN>_<NAME>.md, ping user "✅ P0N shipped, commit <hash>, lancer P0N+1 ?".
- `flutter analyze` MUST be 0 errors before commit.
- If blocked > 15 min: ESCALATE to user with logs and 2-3 remediation options.

## Hard rules (invariants)
1. R-Coins virtual only — Apple 5.3.4 safe, NO real money.
2. NO real club logos, NO recognizable player faces.
3. NO purple/violet gradients (AI default to bann).
4. NO emoji in premium UI — SVG glyphs only.
5. NO farming vocabulary — POWER everywhere (Rivala Power).
6. ONLY palette: navy #050E12 + teal #14E7B8 + Anton/Inter/IBMPlexSansArabic fonts.
7. NEVER commit secrets (env/prod.json, *.p12).
8. NEVER ship with debugPrint/print in release.

## Start now
1. Pull main
2. flutter analyze → confirm 0 baseline
3. Read PASS P01 in master prompt
4. Execute P01 (POWER rebrand)
5. Commit + push + acceptance doc
6. Ping user before starting P02

Communication: casual French + EN technical terms preserved.

GO.
```
