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

$substLine = (subst | Select-String "^$([Regex]::Escape($driveRoot))\\: => ").Line
if ($substLine) {
    $mappedRoot = (($substLine -split "=>", 2)[1]).Trim().TrimEnd("\")
    if ($mappedRoot -ne $repoRoot) {
        throw "Drive $driveRoot already points to $mappedRoot. Choose another drive letter."
    }
} elseif (Get-PSDrive -Name $driveName -ErrorAction SilentlyContinue) {
    throw "Drive $driveRoot already exists and is not managed by subst. Choose another drive letter."
} else {
    subst $driveRoot $repoRoot | Out-Null
    $createdDrive = $true
}

$projectDir = Join-Path "$driveRoot\" $Project
$flutterExe = Join-Path "$driveRoot\" "flutter\bin\flutter.bat"

if (-not (Test-Path $projectDir)) {
    throw "Project directory not found: $projectDir"
}

if (-not (Test-Path $flutterExe)) {
    throw "Flutter executable not found: $flutterExe"
}

Push-Location $projectDir
try {
    & $flutterExe @FlutterArgs
    $exitCode = $LASTEXITCODE
} finally {
    Pop-Location
    if ($createdDrive -and $CleanupDrive -and -not $KeepDrive) {
        subst $driveRoot /d | Out-Null
    }
}

exit $exitCode
