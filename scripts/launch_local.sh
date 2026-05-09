#!/usr/bin/env bash
# Rivala — local dev launcher (verified S73.4).
# Spins up Supabase locally (auto-applies every migration including the
# S72/S73 batch 0053-0062), starts Next.js, and optionally launches the
# Flutter app.
#
# Usage:
#   ./scripts/launch_local.sh             # Supabase + Next.js
#   FLUTTER=1 ./scripts/launch_local.sh   # also `flutter run`
#
# Windows users: use `scripts/flutter_safe.ps1` instead.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${REPO_ROOT}"

echo "🚀 Rivala local dev — verified S73.4"
echo "===================================="

# ── 1. Supabase up + migrations applied ─────────────────────────────
echo ""
echo "🗄️  Supabase: starting + applying 62 migrations (0001-0062)..."
(
  cd supabase
  supabase start
)
echo "    ✓ migrations applied (verify: \`supabase db reset --debug\`)"

# Seed Edge Function secrets if a local file exists. The runtime auto-
# injects SUPABASE_URL + SUPABASE_SERVICE_ROLE_KEY but third-party keys
# (API-Football, Apple/Google IAP, Stripe, FCM, Mistral, Resend) need a
# manual seed.
if [[ -f supabase/functions/.env ]]; then
  echo "    Seeding Edge Function secrets from supabase/functions/.env..."
  ( cd supabase && supabase secrets set --env-file functions/.env ) || \
    echo "    (note: \`secrets set\` only matters for deploy; \`serve\` reads functions/.env directly)"
else
  echo "    ⚠️  supabase/functions/.env missing — copy from functions/.env.example for live EF tests."
fi

# ── 2. Web companion (Next.js) ──────────────────────────────────────
echo ""
echo "🌐 Next.js: installing + starting (port 3000)..."
(
  cd web
  if [[ ! -d node_modules ]]; then
    echo "    First run — installing deps..."
    npm install
  fi
  if [[ ! -f .env.local ]]; then
    echo "    ⚠️  web/.env.local missing — copy from .env.local.example."
  fi
  npm run dev &
)
NEXTJS_PID=$!

# ── 3. Flutter (optional) ───────────────────────────────────────────
FLUTTER_PID=""
if [[ "${FLUTTER:-0}" == "1" ]]; then
  echo ""
  echo "📱 Flutter: starting on first available device..."
  (
    cd app
    flutter pub get
    flutter run \
      --dart-define=SUPABASE_URL=http://localhost:54321 \
      --dart-define=SUPABASE_ANON_KEY="$(cd ../supabase && supabase status -o json | jq -r '.anon_key // empty' 2>/dev/null || echo '')" \
      &
  )
  FLUTTER_PID=$!
fi

echo ""
echo "✅ All services started."
echo ""
echo "  🌐 Next.js            http://localhost:3000"
echo "  🗄️  Supabase Studio    http://localhost:54323"
echo "  🔌 Supabase API       http://localhost:54321"
echo "  🐘 Postgres           localhost:54322 (postgres / postgres)"
if [[ "${FLUTTER:-0}" == "1" ]]; then
  echo "  📱 Flutter            check your simulator / emulator"
else
  echo "  📱 Flutter            (run with FLUTTER=1 ./scripts/launch_local.sh)"
fi
echo ""
echo "Press Ctrl+C to stop everything."

trap 'echo ""; echo "Stopping..."; \
  ( cd "${REPO_ROOT}/supabase" && supabase stop || true ); \
  [[ -n "${NEXTJS_PID}" ]] && kill ${NEXTJS_PID} 2>/dev/null || true; \
  [[ -n "${FLUTTER_PID}" ]] && kill ${FLUTTER_PID} 2>/dev/null || true; \
  exit 0' INT TERM

# Hold until Ctrl+C.
wait
