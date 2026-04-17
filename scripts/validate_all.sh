#!/bin/bash
set -e

echo "🔍 Validating Rivala Codebase"
echo "=============================="

ERRORS=0

# Check Flutter
echo "📱 Validating Flutter..."
cd app
if [ -f "pubspec.yaml" ]; then
    flutter analyze
    if [ $? -ne 0 ]; then
        ERRORS=$((ERRORS + 1))
    fi
else
    echo "⚠️  Flutter project not initialized"
fi
cd ..

# Check Next.js
echo "🌐 Validating Next.js..."
cd web
if [ -f "package.json" ]; then
    npm run lint
    if [ $? -ne 0 ]; then
        ERRORS=$((ERRORS + 1))
    fi
else
    echo "⚠️  Next.js project not initialized"
fi
cd ..

# Check Supabase migrations
echo "🗄️  Validating Supabase..."
cd supabase
if [ -d "migrations" ]; then
    supabase db lint
    if [ $? -ne 0 ]; then
        ERRORS=$((ERRORS + 1))
    fi
else
    echo "⚠️  No migrations found"
fi
cd ..

# Check for secrets in repo
echo "🔐 Checking for secrets..."
if git grep -E "(SUPABASE_SERVICE_ROLE_KEY|STRIPE_SECRET_KEY|API_FOOTBALL_KEY)" -- ':!.env.example' ':!scripts/validate_all.sh'; then
    echo "❌ Secrets found in repo!"
    ERRORS=$((ERRORS + 1))
else
    echo "✅ No secrets found"
fi

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "✅ All validations passed!"
    exit 0
else
    echo "❌ $ERRORS validation(s) failed"
    exit 1
fi
