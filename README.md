# RIVALA

Le réseau social foot où les rivaux se mesurent.

## 🎯 Vision

Rivala combine live scores, prédictions gamifiées, chat en temps réel, et marketplace tipsters dans une expérience premium MENA+Europe. Zéro gambling, 100% social competition.

## 🏗️ Architecture

Monorepo structure:
- `app/` — Flutter mobile (iOS + Android)
- `web/` — Next.js companion (landing + public pages)
- `supabase/` — Backend as code (Postgres + Edge Functions)
- `shared/` — Design tokens + brand assets
- `docs/` — Architecture + specs

## 🚀 Quick Start

### Prerequisites

- Flutter 3.41.0 (CI-pinned in `.github/workflows/flutter-ci.yml`; `pubspec.yaml` tolerates Dart SDK `>=3.4.0 <4.0.0`)
- Node.js 20+
- Supabase CLI for local backend work
- Deno for local Edge Function scripts
- Git

### Setup

```bash
# Clone repo
git clone <repo-url>
cd rivala

# Bootstrap
./scripts/bootstrap.sh

# Start local dev
./scripts/launch_local.sh
```

### Windows / PowerShell

The repo currently includes a local Flutter SDK inside `./flutter`, and Flutter
native asset hooks can fail when the repo lives under a path containing spaces.
Use the Windows wrapper scripts below to run Flutter from a temporary drive
letter without spaces.

```powershell
# Bootstrap local dependencies and copy env templates
powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap_windows.ps1

# Run Flutter tests safely from a no-space drive alias
powershell -ExecutionPolicy Bypass -File .\scripts\flutter_safe.ps1 -Project app test --no-pub

# Run the Flutter app on Chrome
powershell -ExecutionPolicy Bypass -File .\scripts\flutter_safe.ps1 -Project app run --device-id chrome

# Build the Flutter web app without the extra wasm advisory
powershell -ExecutionPolicy Bypass -File .\scripts\flutter_safe.ps1 -Project app build web --no-wasm-dry-run

# Start the web companion
cd web
npm run dev
```

If you want the Boost page to use Supabase locally, copy
`web/.env.local.example` to `web/.env.local` and fill the keys.

## 📚 Documentation

- [CLAUDE.md](./RIVALA_CLAUDE.md) — Repo truth & build blueprint
- [ARCHITECTURE.md](./docs/ARCHITECTURE.md) — Technical architecture
- [DB_SCHEMA.md](./docs/DB_SCHEMA.md) — Database schema
- [SPRINT.md](./docs/SPRINT.md) — Current sprint status
- [STABILIZATION_LOG.md](./docs/STABILIZATION_LOG.md) — Stabilization progress (P22 complete)

## 🎨 Brand

- Primary: `#14E7B8` (Teal néon)
- Accent: `#1FD5FF` (Cyan)
- Background: `#050E12` (Deep dark)
- Typography: Space Grotesk + Inter + JetBrains Mono

## 📱 Platforms

- iOS 14+
- Android 8+ (API 26+)
- Web (modern browsers)

## 🔒 Security

- Row Level Security (RLS) on all tables
- No secrets in repo (`.env` in `.gitignore`)
- Stripe/IAP for all payments
- 18+ age gate

## 📄 License

Proprietary — All rights reserved

## 🌍 Languages

- 🇫🇷 Français
- 🇸🇦 العربية (RTL native)
- 🇬🇧 English

---

**Version**: 1.0.0-beta.2+10  
**Sprint**: S69 repo-truth hardening  
**Target Launch**: 2026-06-01
