#!/usr/bin/env bash
# Rivala — local validation gate (S73.4).
# Runs the 4 quality gates (LAW-32) plus a few cross-stack consistency
# checks before any commit. CI runs the same set against `main`.

set -uo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${REPO_ROOT}"

PASS_COUNT=0
FAIL_COUNT=0

green() { printf "\033[32m%s\033[0m\n" "$1"; }
red()   { printf "\033[31m%s\033[0m\n" "$1"; }
note()  { printf "\033[33m%s\033[0m\n" "$1"; }

run() {
  local label="$1"; shift
  printf "▶ %s ... " "$label"
  if "$@" > /tmp/rivala_validate.log 2>&1; then
    green "OK"
    PASS_COUNT=$((PASS_COUNT + 1))
  else
    red "FAIL"
    tail -10 /tmp/rivala_validate.log | sed 's/^/    /'
    FAIL_COUNT=$((FAIL_COUNT + 1))
  fi
}

echo "🧪 Rivala — local validation"
echo "============================"

# ── Gate 1: flutter analyze ──────────────────────────────────────────
run "flutter analyze (zero issues)" \
  bash -c 'cd app && flutter analyze 2>&1 | grep -qE "^No issues found!"'

# ── Gate 2: flutter test (Windows: use C:\\RivalaNoSpace\\app) ───────
if [[ "$(uname -s 2>/dev/null)" =~ MINGW|MSYS|CYGWIN ]]; then
  if [[ -d /c/RivalaNoSpace/app ]]; then
    run "flutter test via junction" \
      bash -c 'cd /c/RivalaNoSpace/app && /c/RivalaNoSpace/flutter/bin/flutter.bat test 2>&1 | grep -qE "All tests passed!"'
  else
    note "skipped: junction C:\\RivalaNoSpace not set up — see RIVALA_CLAUDE.md §1.1"
  fi
else
  run "flutter test" \
    bash -c 'cd app && flutter test 2>&1 | grep -qE "All tests passed!"'
fi

# ── Gate 3: copy_audit ──────────────────────────────────────────────
run "copy_audit.py (i18n parity + LAW-13)" \
  python scripts/copy_audit.py

# ── Gate 4: copy_audit --asometa ────────────────────────────────────
run "copy_audit.py --asometa (character counts)" \
  python scripts/copy_audit.py --asometa

# ── Cross-stack: env files exist ────────────────────────────────────
run ".env.example exists" test -f .env.example
run "web/.env.local.example exists" test -f web/.env.local.example
run "supabase/functions/.env.example exists" test -f supabase/functions/.env.example

# ── Cross-stack: migrations + EFs counts ────────────────────────────
EXPECTED_MIGRATIONS=62
ACTUAL_MIGRATIONS=$(ls supabase/migrations/*.sql 2>/dev/null | wc -l | tr -d ' ')
if [[ "$ACTUAL_MIGRATIONS" -ge "$EXPECTED_MIGRATIONS" ]]; then
  green "▶ migrations >= ${EXPECTED_MIGRATIONS} (have ${ACTUAL_MIGRATIONS})  OK"
  PASS_COUNT=$((PASS_COUNT + 1))
else
  red "▶ migrations >= ${EXPECTED_MIGRATIONS} ... FAIL (have ${ACTUAL_MIGRATIONS})"
  FAIL_COUNT=$((FAIL_COUNT + 1))
fi

EF_COUNT=$(ls supabase/functions/ | grep -v -E '^(_shared|deno\.json|\.env(\.example)?)$' | wc -l | tr -d ' ')
if [[ "$EF_COUNT" -ge 18 ]]; then
  green "▶ Edge Functions >= 18 (have ${EF_COUNT})  OK"
  PASS_COUNT=$((PASS_COUNT + 1))
else
  red "▶ Edge Functions >= 18 ... FAIL (have ${EF_COUNT})"
  FAIL_COUNT=$((FAIL_COUNT + 1))
fi

# ── Summary ─────────────────────────────────────────────────────────
echo ""
echo "──────────────────────────────"
if [[ "$FAIL_COUNT" -eq 0 ]]; then
  green "✅ ${PASS_COUNT} checks passed, 0 failed."
  exit 0
else
  red   "❌ ${FAIL_COUNT} checks failed, ${PASS_COUNT} passed."
  exit 1
fi
