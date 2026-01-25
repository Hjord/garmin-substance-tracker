# GarminSubstanceTracker - Run Script (User Facing)
# Usage: .\run.ps1 [-Flavor caffeine|alcohol] [-Device fr955]
# Builds the app (via build.ps1) and deploys it to the simulator.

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

$PROJECT_DIR = (Get-Location).Path
$SDK_ROOT = Join-Path $env:APPDATA "Garmin\ConnectIQ\Sdks"
$SDK_DIR = Get-ChildItem -Path $SDK_ROOT -Directory -ErrorAction SilentlyContinue |
    Sort-Object -Property LastWriteTime -Descending |
    Select-Object -First 1
$SDK = if ($SDK_DIR) { $SDK_DIR.FullName } else { $null }

if ($Flavor -eq "caffeine") {
    $OUTPUT = "$PROJECT_DIR\bin\GarminSubstanceTracker.prg"
} else {
    $OUTPUT = "$PROJECT_DIR\bin\GarminSubstanceTracker-$Flavor.prg"
}

# Step 1: Build
Write-Host "Calling build script..." -ForegroundColor Cyan
try {
    & "$PROJECT_DIR\build.ps1" -Flavor $Flavor -Device $Device
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Build failed. Aborting run." -ForegroundColor Red
        exit $LASTEXITCODE
    }
} catch {
    Write-Host "Failed to execute build.ps1: $_" -ForegroundColor Red
    exit 1
}

# Step 2: Check/Start Simulator
$SDK_BIN = if ($SDK) { Join-Path $SDK "bin" } else { $null }
if (-not $SDK_BIN -or -not (Test-Path $SDK_BIN)) {
    Write-Host "Error: No Connect IQ SDK found under $SDK_ROOT" -ForegroundColor Red
    exit 1
}

$simulator = Get-Process -Name "simulator" -ErrorAction SilentlyContinue

if (-not $simulator) {
    Write-Host "Starting simulator..." -ForegroundColor Cyan
    Start-Process (Join-Path $SDK_BIN "connectiq.bat")

    # Wait for simulator to warm up
    Write-Host "Waiting for simulator..."
    $timeoutSeconds = 15
    $start = Get-Date
    while (((Get-Date) - $start).TotalSeconds -lt $timeoutSeconds) {
        Start-Sleep -Seconds 1
        if (Get-Process -Name "simulator" -ErrorAction SilentlyContinue) {
            break
        }
    }

    if (-not (Get-Process -Name "simulator" -ErrorAction SilentlyContinue)) {
        Write-Host "Simulator failed to start within $timeoutSeconds seconds." -ForegroundColor Red
        exit 1
    }
    # Give it a few more seconds to fully initialize
    Start-Sleep -Seconds 2
}

# Step 3: Deploy
Write-Host "Deploying to $Device..." -ForegroundColor Cyan
try {
    & (Join-Path $SDK_BIN "monkeydo.bat") $OUTPUT $Device
    Write-Host "Done! App is running in simulator." -ForegroundColor Green
} catch {
    Write-Host "Failed to deploy: $_" -ForegroundColor Red
    exit 1
}
