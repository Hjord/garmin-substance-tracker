# OpenCaffeineTracker - Run Script (User Facing)
# Usage: .\run.ps1
# Builds the app (via build.ps1) and deploys it to the simulator.

param(
    [ValidateSet("caffeine", "alcohol")]
    [string]$Flavor = "caffeine"
)

$ErrorActionPreference = "Stop"

$SDK = "C:\Users\nsn\AppData\Roaming\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-8.4.0-2025-12-03-5122605dc"
$DEVICE = "fr955"
$PROJECT_DIR = "C:\Users\nsn\code\nickknissen\OpenCaffeineTracker"

if ($Flavor -eq "caffeine") {
    $OUTPUT = "$PROJECT_DIR\bin\OpenCaffeineTracker.prg"
} else {
    $OUTPUT = "$PROJECT_DIR\bin\OpenCaffeineTracker-$Flavor.prg"
}

# Step 1: Build
Write-Host "Calling build script..." -ForegroundColor Cyan
try {
    & "$PROJECT_DIR\build.ps1" -Flavor $Flavor
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Build failed. Aborting run." -ForegroundColor Red
        exit $LASTEXITCODE
    }
} catch {
    Write-Host "Failed to execute build.ps1: $_" -ForegroundColor Red
    exit 1
}

# Step 2: Check/Start Simulator
$simulator = Get-Process -Name "simulator" -ErrorAction SilentlyContinue

if (-not $simulator) {
    Write-Host "Starting simulator..." -ForegroundColor Cyan
    Start-Process "$SDK\bin\connectiq.bat"
    
    # Wait for simulator to warm up
    Write-Host "Waiting for simulator..."
    $retries = 10
    while ($retries -gt 0) {
        Start-Sleep -Seconds 1
        if (Get-Process -Name "simulator" -ErrorAction SilentlyContinue) {
            break
        }
        $retries--
    }
    
    if ($retries -eq 0) {
        Write-Host "Simulator failed to start." -ForegroundColor Red
        exit 1
    }
    # Give it a few more seconds to fully initialize
    Start-Sleep -Seconds 2
}

# Step 3: Deploy
Write-Host "Deploying to $DEVICE..." -ForegroundColor Cyan
try {
    & "$SDK\bin\monkeydo.bat" $OUTPUT $DEVICE
    Write-Host "Done! App is running in simulator." -ForegroundColor Green
} catch {
    Write-Host "Failed to deploy: $_" -ForegroundColor Red
    exit 1
}
