# RIVALA Bootstrap Guide

## Sprint S0 — Bootstrap Checklist

### Phase 1: Repo Structure ✅

- [x] Create monorepo layout
- [x] Setup .gitignore
- [x] Create .env.example
- [x] Create VERSION file
- [x] Update README.md

### Phase 2: Flutter App Setup

- [ ] Initialize Flutter project
- [ ] Setup analysis_options.yaml
- [ ] Configure pubspec.yaml with dependencies
- [ ] Create core folder structure
- [ ] Setup l10n (FR/AR/EN)
- [ ] Create theme system
- [ ] Setup Riverpod providers

### Phase 3: Next.js Web Setup

- [ ] Initialize Next.js 14 App Router
- [ ] Setup TypeScript strict
- [ ] Configure Tailwind + shadcn/ui
- [ ] Create design tokens CSS
- [ ] Setup i18n (next-intl)
- [ ] Create landing page skeleton

### Phase 4: Supabase Setup

- [ ] Create Supabase project (dev)
- [ ] Initialize Supabase CLI locally
- [ ] Create initial schema migration
- [ ] Setup RLS policies
- [ ] Create seed data
- [ ] Setup Edge Functions structure

### Phase 5: Shared Assets

- [ ] Create design tokens JSON
- [ ] Add brand assets (logo SVG)
- [ ] Create token generation scripts
- [ ] Setup copy files (FR/AR/EN)

### Phase 6: Documentation

- [ ] Create ARCHITECTURE.md
- [ ] Create DB_SCHEMA.md
- [ ] Create API_CONTRACTS.md
- [ ] Create SPRINT.md
- [ ] Create TODO.md

### Phase 7: CI/CD

- [ ] Setup GitHub Actions for Flutter
- [ ] Setup GitHub Actions for Next.js
- [ ] Setup GitHub Actions for Supabase
- [ ] Configure Husky pre-commit hooks

### Phase 8: First Integration Test

- [ ] Import 1 fixture from API-Football
- [ ] Display fixture in Flutter app
- [ ] Display fixture on Next.js page
- [ ] Verify Supabase realtime sync

## Commands

```bash
# Bootstrap everything
./scripts/bootstrap.sh

# Generate design tokens
./scripts/gen_tokens.sh

# Generate Supabase types
./scripts/gen_types.sh

# Seed dev data
./scripts/seed_dev.ts

# Validate all
./scripts/validate_all.sh

# Launch local dev
./scripts/launch_local.sh
```

## Success Criteria

S0 is complete when:

1. ✅ Monorepo structure created
2. ⏳ Flutter app runs on iOS simulator
3. ⏳ Flutter app runs on Android emulator
4. ⏳ Next.js web runs on localhost:3000
5. ⏳ Supabase local runs on localhost:54323
6. ⏳ 1 fixture imported from API-Football
7. ⏳ Fixture displayed in Flutter app
8. ⏳ Fixture displayed on Next.js page
9. ⏳ All docs created
10. ⏳ CI/CD pipelines green

## Next Sprint

S1 — Auth & Onboarding
