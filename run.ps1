# OpenCaffeineTracker - Build and Run Script
# Usage: .\run.ps1

$ErrorActionPreference = "Stop"

$SDK = "C:\Users\nsn\AppData\Roaming\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-8.4.0-2025-12-03-5122605dc"
$KEY = "C:\Users\nsn\code\nickknissen\developer_key"
$DEVICE = "fr955"
$PROJECT_DIR = "C:\Users\nsn\code\nickknissen\OpenCaffeineTracker"
$OUTPUT = "$PROJECT_DIR\bin\OpenCaffeineTracker.prg"
$JUNGLE = "$PROJECT_DIR\monkey.jungle"

Write-Host "Building OpenCaffeineTracker..." -ForegroundColor Cyan

# Build the app
$buildArgs = @(
    "-d", $DEVICE,
    "-f", $JUNGLE,
    "-o", $OUTPUT,
    "-y", $KEY
)

$process = Start-Process -FilePath "$SDK\bin\monkeyc.bat" -ArgumentList $buildArgs -Wait -PassThru -NoNewWindow
if ($process.ExitCode -ne 0) {
    Write-Host "Build FAILED!" -ForegroundColor Red
    exit 1
}

Write-Host "Build successful!" -ForegroundColor Green

# Check if simulator is already running
$simulator = Get-Process -Name "simulator" -ErrorAction SilentlyContinue

if (-not $simulator) {
    Write-Host "Starting simulator..." -ForegroundColor Cyan
    Start-Process "$SDK\bin\connectiq.bat"
    Start-Sleep -Seconds 5
}

# Deploy to simulator
Write-Host "Deploying to $DEVICE..." -ForegroundColor Cyan
Start-Process -FilePath "$SDK\bin\monkeydo.bat" -ArgumentList @($OUTPUT, $DEVICE) -Wait -NoNewWindow

Write-Host "Done! App is running in simulator." -ForegroundColor Green
