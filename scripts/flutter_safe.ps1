[CmdletBinding(PositionalBinding = $false)]
param(
    [string]$Project = "app",
    [string]$SubstDrive = "R",
    [switch]$KeepDrive,
    [switch]$CleanupDrive,
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$FlutterArgs
)

$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path.TrimEnd("\")
$driveName = $SubstDrive.TrimEnd(":")
$driveRoot = "$driveName`:"
$createdDrive = $false
$exitCode = 0

if (-not $FlutterArgs -or $FlutterArgs.Count -eq 0) {
    throw "No Flutter arguments supplied. Example: .\scripts\flutter_safe.ps1 -Project app test --no-pub"
}

# Mount drive
$substOutput = subst 2>&1
$substLine = ($substOutput | Select-String "^$([Regex]::Escape($driveRoot))\\").Line
if ($substLine) {
    $mappedRoot = (($substLine -split "=>", 2)[1]).Trim().TrimEnd("\")
    if ($mappedRoot -ne $repoRoot) {
        subst $driveRoot /d | Out-Null
        subst $driveRoot $repoRoot | Out-Null
        $createdDrive = $true
    }
} elseif (Get-PSDrive -Name $driveName -ErrorAction SilentlyContinue) {
    throw "Drive $driveRoot already exists and is not a subst mapping. Re-run with -SubstDrive <free-letter>."
} else {
    subst $driveRoot $repoRoot | Out-Null
    $createdDrive = $true
}

$projectDir = Join-Path "$driveRoot" $Project
$flutterExe = Join-Path "$driveRoot" "flutter\bin\flutter.bat"

if (-not (Test-Path $projectDir)) {
    throw "Project directory not found: $projectDir"
}

if (-not (Test-Path $flutterExe)) {
    $flutterExe = "flutter"
}

# Pub cache must stay on the subst drive so Kotlin incremental compilation
# does not see plugin sources on a different filesystem root than the app.
$pubCacheDir = Join-Path $projectDir ".pub-cache"
if (-not (Test-Path $pubCacheDir)) {
    New-Item -ItemType Directory -Force $pubCacheDir | Out-Null
}
$env:PUB_CACHE = $pubCacheDir
$env:FLUTTER_PUB_CACHE = $pubCacheDir

# Run
Push-Location $projectDir
try {
    & $flutterExe @FlutterArgs
    $exitCode = $LASTEXITCODE
} finally {
    Pop-Location
    if ($createdDrive -and -not $KeepDrive -and $CleanupDrive) {
        subst $driveRoot /d | Out-Null
    }
}

exit $exitCode
