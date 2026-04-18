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

- Flutter 3.22+
- Node.js 20+
- Supabase CLI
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

## 📚 Documentation

- [CLAUDE.md](./RIVALA_CLAUDE.md) — Repo truth & build blueprint
- [ARCHITECTURE.md](./docs/ARCHITECTURE.md) — Technical architecture
- [DB_SCHEMA.md](./docs/DB_SCHEMA.md) — Database schema
- [SPRINT.md](./docs/SPRINT.md) — Current sprint status
- [STABILIZATION_LOG.md](./docs/STABILIZATION_LOG.md) — Stabilization progress (Pass 1 complete)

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

**Version**: 0.2.0-stabilized  
**Sprint**: Stabilization — Pass 1 (✅ Complete)  
**Target Launch**: 2026-06-01
