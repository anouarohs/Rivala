# gate_all.ps1 - S102 Step 0.1 : les 6 gates Rivala, exit 2 si un seul est rouge.
# Invoque par le hook TaskCompleted (.claude/settings.json). Deterministe :
# un agent ne peut pas " oublier " un gate ni halluciner son resultat.
# NOTE : flutter analyze ~3 min sur ce repo -> ce script est PAR T?CHE,
# jamais par edit (un hook PostToolUse par edit tuerait la boucle).

$ErrorActionPreference = 'Continue'
$fail = @()

Write-Host '=== GATE 1/6 : flutter analyze (junction, PowerShell-only) ==='
Set-Location C:\RivalaNoSpace\app
$analyze = & C:\RivalaNoSpace\flutter\bin\flutter.bat analyze --no-fatal-infos 2>&1
$issues = $analyze | Select-String -Pattern '^\s*(error|warning) '
if ($issues) { $fail += 'analyze'; $issues | Select-Object -First 5 | Write-Host }

Write-Host '=== GATE 2/6 : flutter test ==='
& C:\RivalaNoSpace\flutter\bin\flutter.bat test 2>&1 | Select-Object -Last 1 | Tee-Object -Variable testOut | Write-Host
if (-not ($testOut -match 'All tests passed')) { $fail += 'test' }

Set-Location C:\RivalaNoSpace
Write-Host '=== GATE 3/6 : i18n parity fr/en/ar ==='
$i18n = python scripts/verify_i18n.py 2>&1 | Select-Object -Last 2
$i18n | Write-Host
if (-not ($i18n -match 'Parity: OK')) { $fail += 'i18n' }

Write-Host '=== GATE 4/6 : copy audit (LAW-13) ==='
$copy = python scripts/copy_audit.py 2>&1 | Select-Object -Last 1
$copy | Write-Host
if (-not ($copy -match 'clean')) { $fail += 'copy' }

Write-Host '=== GATE 5/6 : migrations audit ==='
$mig = python scripts/audit_migrations.py 2>&1 | Select-Object -Last 1
$mig | Write-Host
if (-not ($mig -match 'NO ISSUES')) { $fail += 'migrations' }

# S120 — la vitrine web n'avait AUCUN filet, ce qui a laisse 102 chaines
# francaises survivre a deux commits annoncant l'i18n faite. Elle en a un.
# Branche seulement maintenant qu'il est VERT : brancher une porte rouge,
# c'est la faire desactiver.
Write-Host '=== GATE 6/6 : i18n vitrine web (parite + francais en dur) ==='
$webi18n = python scripts/verify_web_i18n.py 2>&1 | Select-Object -Last 1
$webi18n | Write-Host
if (-not ($webi18n -match 'OK')) { $fail += 'web-i18n' }

if ($fail.Count -gt 0) {
    Write-Host "GATES ROUGES: $($fail -join ', ') - tache NON complete." -ForegroundColor Red
    exit 2
}
Write-Host 'TOUS LES GATES VERTS.' -ForegroundColor Green
exit 0
