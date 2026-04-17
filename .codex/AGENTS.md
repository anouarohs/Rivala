# RIVALA Agent Instructions

## Context

This is the Rivala monorepo. Always read `RIVALA_CLAUDE.md` first — it's the source of truth.

## Rules

1. Never commit secrets or `.env` files
2. All database tables must have RLS enabled
3. Use exact design tokens from `shared/tokens.json`
4. Follow Flutter clean architecture (data/domain/features)
5. Use TypeScript strict mode for Next.js
6. All migrations are append-only
7. Never use gambling vocabulary in user-facing code
8. Respect the non-negotiables in RIVALA_CLAUDE.md section 1.4

## Workflow

1. Check `BOOTSTRAP.md` for current sprint status
2. Update `docs/SPRINT.md` after each pass
3. Run validation before committing
4. Update `CHANGELOG.md` with changes

## Key Files

- `RIVALA_CLAUDE.md` — Master blueprint
- `BOOTSTRAP.md` — Bootstrap checklist
- `docs/SPRINT.md` — Current sprint
- `docs/TODO.md` — Task list
- `shared/tokens.json` — Design tokens source of truth
