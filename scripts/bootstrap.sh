#!/bin/bash
set -e

echo "🚀 Rivala Bootstrap Script"
echo "=========================="

# Check prerequisites
echo "📋 Checking prerequisites..."

if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter not found. Install from https://flutter.dev"
    exit 1
fi

if ! command -v node &> /dev/null; then
    echo "❌ Node.js not found. Install from https://nodejs.org"
    exit 1
fi

if ! command -v supabase &> /dev/null; then
    echo "⚠️  Supabase CLI not found. Install with: npm install -g supabase"
    echo "   Continuing without Supabase setup..."
fi

echo "✅ Prerequisites OK"

# Flutter setup
echo ""
echo "📱 Setting up Flutter app..."
cd app
if [ ! -f "pubspec.yaml" ]; then
    echo "⚠️  Flutter project not initialized yet"
    echo "   Run: flutter create . --org app.rivala --project-name rivala"
else
    flutter pub get
    echo "✅ Flutter dependencies installed"
fi
cd ..

# Next.js setup
echo ""
echo "🌐 Setting up Next.js web..."
cd web
if [ ! -f "package.json" ]; then
    echo "⚠️  Next.js project not initialized yet"
    echo "   Initialize manually or wait for next bootstrap step"
else
    npm install
    echo "✅ Next.js dependencies installed"
fi
cd ..

# Supabase setup
echo ""
echo "🗄️  Setting up Supabase..."
if command -v supabase &> /dev/null; then
    cd supabase
    if [ ! -f "config.toml" ]; then
        supabase init
        echo "✅ Supabase initialized"
    fi
    supabase start
    echo "✅ Supabase local running"
    cd ..
else
    echo "⚠️  Skipping Supabase setup (CLI not installed)"
fi

# Generate tokens
echo ""
echo "🎨 Generating design tokens..."
if [ -f "scripts/gen_tokens.sh" ]; then
    bash scripts/gen_tokens.sh
else
    echo "⚠️  gen_tokens.sh not created yet"
fi

# Copy .env.example
echo ""
echo "🔐 Setting up environment..."
if [ ! -f ".env" ]; then
    cp .env.example .env
    echo "✅ .env created from .env.example"
    echo "⚠️  Remember to fill in your API keys!"
else
    echo "✅ .env already exists"
fi

echo ""
echo "✅ Bootstrap complete!"
echo ""
echo "Next steps:"
echo "1. Fill in .env with your API keys"
echo "2. Run: ./scripts/launch_local.sh"
echo "3. Check docs/SPRINT.md for current tasks"
