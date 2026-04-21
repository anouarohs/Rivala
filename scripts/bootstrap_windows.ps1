param(
    [string]$SubstDrive = "R"
)

$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path

Write-Host "Rivala Windows bootstrap" -ForegroundColor Cyan
Write-Host "========================" -ForegroundColor Cyan

if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
    throw "npm is not installed or not available in PATH."
}

if (-not (Test-Path (Join-Path $repoRoot ".env"))) {
    Copy-Item (Join-Path $repoRoot ".env.example") (Join-Path $repoRoot ".env")
    Write-Host "Created .env from .env.example"
} else {
    Write-Host ".env already exists"
}

$webEnvExample = Join-Path $repoRoot "web\.env.local.example"
$webEnvLocal = Join-Path $repoRoot "web\.env.local"
if ((Test-Path $webEnvExample) -and -not (Test-Path $webEnvLocal)) {
    Copy-Item $webEnvExample $webEnvLocal
    Write-Host "Created web/.env.local from web/.env.local.example"
} elseif (Test-Path $webEnvLocal) {
    Write-Host "web/.env.local already exists"
}

if (Get-Command supabase -ErrorAction SilentlyContinue) {
    Write-Host "Supabase CLI detected"
} else {
    Write-Warning "Supabase CLI not found. Local Supabase commands will stay unavailable until you install it."
}

if (Get-Command deno -ErrorAction SilentlyContinue) {
    Write-Host "Deno detected"
} else {
    Write-Warning "Deno not found. Edge function local utilities will stay unavailable until you install it."
}

Write-Host ""
Write-Host "Installing Flutter dependencies through no-space wrapper..."
& (Join-Path $PSScriptRoot "flutter_safe.ps1") -Project "app" -SubstDrive $SubstDrive pub get

Write-Host ""
Write-Host "Installing web dependencies..."
Push-Location (Join-Path $repoRoot "web")
try {
    npm install
} finally {
    Pop-Location
}

Write-Host ""
Write-Host "Bootstrap complete." -ForegroundColor Green
Write-Host "Next useful commands:"
Write-Host "  powershell -ExecutionPolicy Bypass -File .\scripts\flutter_safe.ps1 -Project app test --no-pub"
Write-Host "  powershell -ExecutionPolicy Bypass -File .\scripts\flutter_safe.ps1 -Project app run --device-id chrome"
Write-Host "  cd web; npm run dev"
