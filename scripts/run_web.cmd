@echo off
REM v18 — Launch Flutter web on port 5173 wired to local Supabase 64321.
REM Path is C:\RivalaNoSpace\app to dodge the spaces-in-path bug in
REM the objective_c hooks_runner.

cd /d C:\RivalaNoSpace\app
C:\RivalaNoSpace\flutter\bin\flutter.bat run -d chrome ^
  --web-port 5173 ^
  --web-hostname 127.0.0.1 ^
  --dart-define=SUPABASE_URL=http://127.0.0.1:64321 ^
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0
