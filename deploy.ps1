# GarminSubstanceTracker - Deploy Script
# Usage: .\deploy.ps1 [-Flavor caffeine|alcohol] [-Device fr955]
# Builds the app and copies it to the connected Garmin watch.

param(
    [ValidateSet("caffeine", "alcohol")]
    [string]$Flavor = "caffeine",
    [string]$Device = "fr955",
    [string]$WatchPath = $null,
    [switch]$Debug = $false
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
if ($PSVersionTable.PSVersion.Major -ge 7) {
    $PSNativeCommandUseErrorActionPreference = $true
}

$PROJECT_DIR = (Get-Location).Path

if ($Flavor -eq "caffeine") {
    $OUTPUT = "$PROJECT_DIR\bin\GarminSubstanceTracker.prg"
} else {
    $OUTPUT = "$PROJECT_DIR\bin\GarminSubstanceTracker-$Flavor.prg"
}

# Step 1: Build
Write-Host "Building $Flavor flavor for $Device..." -ForegroundColor Cyan
try {
    & "$PROJECT_DIR\build.ps1" -Flavor $Flavor -Device $Device
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Build failed. Aborting deployment." -ForegroundColor Red
        exit $LASTEXITCODE
    }
} catch {
    Write-Host "Failed to execute build.ps1: $_" -ForegroundColor Red
    exit 1
}

# Verify the build output exists
if (-not (Test-Path $OUTPUT)) {
    Write-Host "Error: Build output not found at $OUTPUT" -ForegroundColor Red
    exit 1
}

# Step 2: Find and copy to watch
Write-Host "Looking for connected Garmin watch..." -ForegroundColor Cyan

# If manual path provided, use it
$mtpWatchPath = $null
$isShellPath = $false
if ($WatchPath) {
    Write-Host "Using manual path: $WatchPath" -ForegroundColor Cyan

    # Check if it's a Shell namespace path (starts with "This PC" or "::")
    if ($WatchPath -like "This PC\*" -or $WatchPath -like "::{*") {
        $isShellPath = $true
        $mtpWatchPath = $WatchPath
        Write-Host "Detected Shell namespace path (MTP device)" -ForegroundColor Green
    } elseif (Test-Path $WatchPath) {
        $mtpWatchPath = $WatchPath
        Write-Host "Manual path is valid!" -ForegroundColor Green
    } else {
        Write-Host "Warning: Manual path does not exist" -ForegroundColor Yellow
    }
}

# Try to find the watch by looking for a drive with GARMIN\Apps folder
$driveWatchPath = $null

# Method 1: Check all removable drives for GARMIN\Apps
if (-not $mtpWatchPath) {
    $drives = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Root -match '^[A-Z]:\\$' }
    foreach ($drive in $drives) {
        $garminAppsPath = Join-Path $drive.Root "GARMIN\Apps"
        if (Test-Path $garminAppsPath) {
            $driveWatchPath = $garminAppsPath
            Write-Host "Found watch at: $($drive.Root)" -ForegroundColor Green
            break
        }
    }
}

# Method 2: Try MTP device using Shell COM object
if (-not $mtpWatchPath -and -not $driveWatchPath) {
    if ($Debug) {
        Write-Host "Debug: Enumerating devices in This PC..." -ForegroundColor Magenta
    }

    try {
        $shell = New-Object -ComObject Shell.Application
        $rootComputerDirectory = $shell.NameSpace(0x11) # Computer/This PC

        # Try to find Garmin device
        $deviceNames = @("Forerunner 955 Solar", "*Forerunner*", "*Garmin*")

        foreach ($deviceName in $deviceNames) {
            $phoneDirectory = $rootComputerDirectory.Items() | Where-Object { $_.Name -like $deviceName } | Select-Object -First 1

            if ($null -ne $phoneDirectory) {
                $actualDeviceName = $phoneDirectory.Name
                Write-Host "Found MTP device: $actualDeviceName" -ForegroundColor Yellow

                try {
                    # Navigate: Device -> Internal Storage -> GARMIN -> Apps
                    $deviceFolder = $shell.NameSpace($phoneDirectory.Path)
                    if ($null -eq $deviceFolder) { continue }

                    $internalStorage = $deviceFolder.Items() | Where-Object { $_.Name -like "*Internal*" } | Select-Object -First 1
                    if ($null -eq $internalStorage) {
                        Write-Host "  Could not find Internal Storage" -ForegroundColor Red
                        continue
                    }
                    Write-Host "  Found: $($internalStorage.Name)" -ForegroundColor Yellow

                    # For MTP devices, we need to use GetFolder to access the folder object
                    # Give MTP device time to enumerate contents
                    Start-Sleep -Milliseconds 500

                    $storageFolder = $null
                    try {
                        # Try using GetFolder property (for FolderItem)
                        if ($internalStorage.GetFolder) {
                            $storageFolder = $internalStorage.GetFolder
                        } else {
                            # Fallback: try creating namespace from path
                            $storageFolder = $shell.NameSpace($internalStorage.Path)
                        }
                    } catch {
                        Write-Host "  Error accessing Internal Storage: $_" -ForegroundColor Red
                    }

                    if ($null -eq $storageFolder) {
                        Write-Host "  Could not access Internal Storage (MTP access issue)" -ForegroundColor Red
                        Write-Host "  Try: Unlock your watch and enable file transfer mode" -ForegroundColor Yellow
                        continue
                    }

                    # Try to enumerate items with a longer timeout for MTP
                    Write-Host "  Scanning Internal Storage..." -ForegroundColor Yellow
                    Start-Sleep -Milliseconds 1000

                    $storageItems = @()
                    try {
                        $storageItems = @($storageFolder.Items())
                    } catch {
                        Write-Host "  Error enumerating Internal Storage contents: $_" -ForegroundColor Red
                        continue
                    }

                    if ($Debug -or $storageItems.Count -eq 0) {
                        Write-Host "  Debug: Found $($storageItems.Count) items in Internal Storage" -ForegroundColor Magenta
                        if ($storageItems.Count -gt 0) {
                            foreach ($item in $storageItems) {
                                try {
                                    Write-Host "    - $($item.Name)" -ForegroundColor Magenta
                                } catch {
                                    Write-Host "    - [Error reading item name]" -ForegroundColor Red
                                }
                            }
                        }
                    }

                    $garmin = $storageItems | Where-Object { $_.Name -eq "GARMIN" } | Select-Object -First 1
                    if ($null -eq $garmin) {
                        Write-Host "  Could not find GARMIN folder" -ForegroundColor Red
                        Write-Host "  Make sure your watch is unlocked and set to file transfer mode" -ForegroundColor Yellow
                        continue
                    }
                    Write-Host "  Found: GARMIN" -ForegroundColor Yellow

                    # Navigate into GARMIN using GetFolder.Items() (MTP-compatible approach)
                    Write-Host "  Scanning GARMIN folder..." -ForegroundColor Yellow
                    Start-Sleep -Milliseconds 500

                    $garminItems = @()
                    try {
                        $garminItems = @($garmin.GetFolder.Items())
                    } catch {
                        Write-Host "  Error accessing GARMIN folder: $_" -ForegroundColor Red
                        continue
                    }

                    if ($Debug) {
                        Write-Host "  Debug: Found $($garminItems.Count) items in GARMIN" -ForegroundColor Magenta
                        foreach ($item in $garminItems) {
                            try {
                                Write-Host "    - $($item.Name)" -ForegroundColor Magenta
                            } catch { }
                        }
                    }

                    $apps = $garminItems | Where-Object { $_.Name -eq "Apps" } | Select-Object -First 1
                    if ($null -eq $apps) {
                        Write-Host "  Could not find Apps folder" -ForegroundColor Red
                        continue
                    }
                    Write-Host "  Found: Apps" -ForegroundColor Yellow

                    # Use GetFolder to get the folder object for copying
                    $appsFolder = $apps.GetFolder
                    if ($null -eq $appsFolder) {
                        Write-Host "  Could not access Apps folder" -ForegroundColor Red
                        continue
                    }

                    # Successfully found the Apps folder - copy file
                    Write-Host "Copying to watch via MTP..." -ForegroundColor Cyan
                    $appsFolder.CopyHere($OUTPUT, 16) # 16 = Yes to all

                    # Wait for copy to complete
                    Start-Sleep -Seconds 3

                    Write-Host "Successfully deployed to watch!" -ForegroundColor Green
                    Write-Host "File: $(Split-Path $OUTPUT -Leaf)" -ForegroundColor Green
                    exit 0

                } catch {
                    Write-Host "  Error navigating device: $_" -ForegroundColor Red
                    continue
                }

                # If we processed this device (even if unsuccessful), break to avoid duplicate processing
                break
            }
        }

        if ($Debug) {
            Write-Host "Debug: No Garmin device found. Available devices:" -ForegroundColor Magenta
            $rootComputerDirectory.Items() | ForEach-Object {
                Write-Host "  - $($_.Name)" -ForegroundColor Magenta
            }
        }
    } catch {
        Write-Host "Error accessing MTP devices: $_" -ForegroundColor Red
    }
}

# Use whichever method found the watch
$finalPath = if ($mtpWatchPath) { $mtpWatchPath } else { $driveWatchPath }

if ($finalPath) {
    try {
        $fileName = Split-Path $OUTPUT -Leaf

        # Handle Shell namespace paths differently
        if ($isShellPath -or $finalPath -like "This PC\*" -or $finalPath -like "::{*") {
            Write-Host "Copying $fileName to watch via MTP..." -ForegroundColor Cyan

            # Use Shell COM to copy to MTP device
            $shell = New-Object -ComObject Shell.Application
            $destination = $shell.NameSpace($finalPath)

            if ($null -eq $destination) {
                Write-Host "Error: Could not access MTP path: $finalPath" -ForegroundColor Red
                Write-Host "Make sure your watch is connected and the path is correct." -ForegroundColor Yellow
                exit 1
            }

            # Copy file using Shell (16 = Yes to all prompts)
            $destination.CopyHere($OUTPUT, 16)

            # Wait for copy to complete
            Start-Sleep -Seconds 2

            Write-Host "Successfully deployed to watch via MTP!" -ForegroundColor Green
            Write-Host "File: $fileName" -ForegroundColor Green
        } else {
            # Regular filesystem path
            $destination = Join-Path $finalPath $fileName
            Write-Host "Copying $fileName to watch..." -ForegroundColor Cyan
            Copy-Item -Path $OUTPUT -Destination $destination -Force
            Write-Host "Successfully deployed to watch!" -ForegroundColor Green
            Write-Host "Location: $destination" -ForegroundColor Green
        }
        exit 0
    } catch {
        Write-Host "Failed to copy file: $_" -ForegroundColor Red
        exit 1
    }
}

# If we get here, we couldn't find the watch
Write-Host "Error: Could not find connected Garmin watch." -ForegroundColor Red
Write-Host ""
Write-Host "Please ensure your watch is connected via USB and visible in 'This PC'." -ForegroundColor Yellow
Write-Host "The watch should have a GARMIN\Apps folder accessible." -ForegroundColor Yellow
Write-Host ""
Write-Host "To manually specify the path, use:" -ForegroundColor Cyan
Write-Host '  For MTP devices: .\deploy.ps1 -WatchPath "This PC\Forerunner 955 Solar\Internal Storage\GARMIN\Apps"' -ForegroundColor Cyan
Write-Host '  For USB drives:  .\deploy.ps1 -WatchPath "X:\GARMIN\Apps"' -ForegroundColor Cyan
Write-Host ""
Write-Host "To see debug output of all detected devices, use:" -ForegroundColor Cyan
Write-Host "  .\deploy.ps1 -Debug" -ForegroundColor Cyan
Write-Host ""
Write-Host "You can also manually copy the file from:" -ForegroundColor Yellow
Write-Host "  $OUTPUT" -ForegroundColor Yellow
exit 1
