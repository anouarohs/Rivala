# serve_mobile_web.ps1 — voir l'app MOBILE Rivala dans un navigateur.
#
# PROUVÉ (S104) : l'app Flutter se compile en web et boote. Ça débloque le
# feedback loop — le founder n'a pas de device, le web build est sa fenêtre
# sur le mobile réel (splash, onboarding, home, nav, tous les systèmes
# signature : Floodlight, cloth shader, division materials, LED, odometer).
#
# Mode PROFILE : saute l'assert release qui exige les dart-defines Supabase,
# et pointe sur le fallback local. Les écrans de DONNÉES seront vides (pas de
# Supabase prod), mais toute la LANGUE VISUELLE se rend — c'est ce qui compte
# pour juger « premium vs cheap ».
#
# Usage :  powershell -File scripts/serve_mobile_web.ps1
# Puis ouvrir  http://127.0.0.1:8899  dans Chrome/Edge.
# (Avec un vrai Supabase : rebuild --release + --dart-define=SUPABASE_URL=… )

$ErrorActionPreference = 'Stop'
$port = 8899

Write-Host '=== Build web (profile + LOCAL_VIEW, ~2-3 min) ===' -ForegroundColor Cyan
# LOCAL_VIEW=true : saute l'age-gate pour que TOUS les ecrans soient
# navigables sans backend (verification visuelle). Jamais en prod.
Set-Location C:\RivalaNoSpace\app
& C:\RivalaNoSpace\flutter\bin\flutter.bat build web --profile --no-wasm-dry-run --dart-define=LOCAL_VIEW=true

if ($LASTEXITCODE -ne 0) {
    Write-Host 'BUILD ÉCHOUÉ.' -ForegroundColor Red
    exit 1
}

Write-Host "=== Serveur sur http://127.0.0.1:$port (Ctrl+C pour arrêter) ===" -ForegroundColor Green
Write-Host 'Ouvre cette URL dans Chrome/Edge pour voir l''app mobile.' -ForegroundColor Green
Set-Location C:\RivalaNoSpace\app\build\web
python -m http.server $port --bind 127.0.0.1
