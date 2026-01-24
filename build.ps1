# OpenCaffeineTracker - Build Script
# Usage: .\build.ps1
# This script compiles the project without launching the simulator.
# Useful for AI agents and CI/CD pipelines.

param(
    [ValidateSet("caffeine", "alcohol")]
    [string]$Flavor = "caffeine"
)

$ErrorActionPreference = "Stop"

# Configuration
$SDK = "C:\Users\nsn\AppData\Roaming\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-8.4.0-2025-12-03-5122605dc"
$KEY = "C:\Users\nsn\code\nickknissen\developer_key"
$DEVICE = "fr955"
$PROJECT_DIR = "C:\Users\nsn\code\nickknissen\OpenCaffeineTracker"

$JUNGLE = "$PROJECT_DIR\$Flavor.jungle"
if (-not (Test-Path $JUNGLE)) {
    Write-Host "Error: Jungle file not found: $JUNGLE" -ForegroundColor Red
    exit 1
}

if ($Flavor -eq "caffeine") {
    $OUTPUT = "$PROJECT_DIR\bin\OpenCaffeineTracker.prg"
} else {
    $OUTPUT = "$PROJECT_DIR\bin\OpenCaffeineTracker-$Flavor.prg"
}

Write-Host "Building OpenCaffeineTracker ($Flavor)..." -ForegroundColor Cyan

# Verify requirements
if (-not (Test-Path $SDK)) {
    Write-Host "Error: SDK not found at $SDK" -ForegroundColor Red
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
    "-d", $DEVICE,
    "-f", $JUNGLE,
    "-o", $OUTPUT,
    "-y", $KEY
)

try {
    $process = Start-Process -FilePath "$SDK\bin\monkeyc.bat" -ArgumentList $buildArgs -Wait -PassThru -NoNewWindow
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
