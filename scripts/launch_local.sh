#!/bin/bash

echo "🚀 Launching Rivala Local Dev Environment"
echo "========================================="

# Start Supabase
echo "🗄️  Starting Supabase..."
cd supabase
supabase start &
SUPABASE_PID=$!
cd ..

# Wait for Supabase
sleep 5

# Start Next.js
echo "🌐 Starting Next.js..."
cd web
npm run dev &
NEXTJS_PID=$!
cd ..

# Start Flutter (iOS simulator)
echo "📱 Starting Flutter..."
cd app
flutter run &
FLUTTER_PID=$!
cd ..

echo ""
echo "✅ All services started!"
echo ""
echo "📱 Flutter: Check your simulator/emulator"
echo "🌐 Next.js: http://localhost:3000"
echo "🗄️  Supabase Studio: http://localhost:54323"
echo ""
echo "Press Ctrl+C to stop all services"

# Wait for Ctrl+C
trap "kill $SUPABASE_PID $NEXTJS_PID $FLUTTER_PID 2>/dev/null" EXIT
wait
