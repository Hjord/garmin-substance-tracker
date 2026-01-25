# GarminSubstanceTracker - Build Script
# Usage: .\build.ps1 [-Flavor caffeine|alcohol] [-Device fr955]
# This script compiles the project without launching the simulator.
# Useful for AI agents and CI/CD pipelines.

param(
    [ValidateSet("caffeine", "alcohol")]
    [string]$Flavor = "caffeine",
    [string]$Device = "fr955"
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
if ($PSVersionTable.PSVersion.Major -ge 7) {
    $PSNativeCommandUseErrorActionPreference = $true
}

# Configuration
$PROJECT_DIR = (Get-Location).Path
$SDK_ROOT = Join-Path $env:APPDATA "Garmin\ConnectIQ\Sdks"
$SDK_DIR = Get-ChildItem -Path $SDK_ROOT -Directory -ErrorAction SilentlyContinue |
    Sort-Object -Property LastWriteTime -Descending |
    Select-Object -First 1
$SDK = if ($SDK_DIR) { $SDK_DIR.FullName } else { $null }
$keyDefault = Join-Path (Split-Path $PROJECT_DIR -Parent) "developer_key"
$KEY = if ($env:CIQ_DEV_KEY) { $env:CIQ_DEV_KEY } else { $keyDefault }

$JUNGLE = "$PROJECT_DIR\$Flavor.jungle"
if (-not (Test-Path $JUNGLE)) {
    Write-Host "Error: Jungle file not found: $JUNGLE" -ForegroundColor Red
    exit 1
}

if ($Flavor -eq "caffeine") {
    $OUTPUT = "$PROJECT_DIR\bin\GarminSubstanceTracker.prg"
} else {
    $OUTPUT = "$PROJECT_DIR\bin\GarminSubstanceTracker-$Flavor.prg"
}

Write-Host "Building GarminSubstanceTracker ($Flavor)..." -ForegroundColor Cyan

# Verify requirements
if (-not $SDK -or -not (Test-Path $SDK)) {
    Write-Host "Error: No Connect IQ SDK found under $SDK_ROOT" -ForegroundColor Red
    exit 1
}
if (-not (Test-Path $KEY)) {
    Write-Host "Error: Developer key not found at $KEY" -ForegroundColor Red
    exit 1
}

# Ensure bin directory exists
$binDir = Split-Path $OUTPUT -Parent
if (-not (Test-Path $binDir)) {
    New-Item -ItemType Directory -Path $binDir | Out-Null
}

# Build the app
$buildArgs = @(
    "-d", $Device,
    "-f", $JUNGLE,
    "-o", $OUTPUT,
    "-y", $KEY
)

$sdkBin = Join-Path $SDK "bin"
$monkeyc = Join-Path $sdkBin "monkeyc.bat"

try {
    $process = Start-Process -FilePath $monkeyc -ArgumentList $buildArgs -Wait -PassThru -NoNewWindow
    if ($process.ExitCode -ne 0) {
        Write-Host "Build FAILED with exit code $($process.ExitCode)" -ForegroundColor Red
        exit $process.ExitCode
    }
} catch {
    Write-Host "Error executing monkeyc: $_" -ForegroundColor Red
    exit 1
}

Write-Host "Build successful! Output: $OUTPUT" -ForegroundColor Green
exit 0
