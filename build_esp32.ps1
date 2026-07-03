# ESP32 (original) CSI Node Build Script
# Run this from ESP-IDF PowerShell or Command Prompt
#
# Prerequisites:
#   1. ESP-IDF v5.2+ installed (run export.bat / export.ps1 first)
#   2. Python with esptool installed (pip install esptool)
#
# Usage:
#   .\build_esp32.ps1          # Build firmware
#   .\build_esp32.ps1 -Flash   # Build and flash to COM port

param(
    [switch]$Flash = $false,
    [string]$Port = "COM3",
    [switch]$Clean = $false
)

$ErrorActionPreference = "Stop"
$FirmwareDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# Backup original idf_component.yml and use minimal version
$OrigYml = Join-Path $FirmwareDir "main\idf_component.yml"
$Esp32Yml = Join-Path $FirmwareDir "main\idf_component_esp32.yml"
$BackupYml = Join-Path $FirmwareDir "main\idf_component.yml.bak"

if (Test-Path $Esp32Yml) {
    Write-Host "Swapping idf_component.yml for ESP32 build..." -ForegroundColor Yellow
    Copy-Item $OrigYml $BackupYml -Force
    Copy-Item $Esp32Yml $OrigYml -Force
}

# Copy ESP32 sdkconfig defaults
$SdkDefaults = Join-Path $FirmwareDir "sdkconfig.defaults"
$SdkEsp32 = Join-Path $FirmwareDir "sdkconfig.defaults.esp32"
$SdkBackup = Join-Path $FirmwareDir "sdkconfig.defaults.bak"

if (Test-Path $SdkEsp32) {
    Write-Host "Using ESP32 sdkconfig defaults..." -ForegroundColor Yellow
    Copy-Item $SdkDefaults $SdkBackup -Force
    Copy-Item $SdkEsp32 $SdkDefaults -Force
}

try {
    Push-Location $FirmwareDir

    if ($Clean) {
        Write-Host "Cleaning build..." -ForegroundColor Yellow
        Remove-Item -Recurse -Force build -ErrorAction SilentlyContinue
        Remove-Item -Force sdkconfig -ErrorAction SilentlyContinue
    }

    # Set target to ESP32
    Write-Host "Setting target to ESP32..." -ForegroundColor Cyan
    idf.py set-target esp32
    if ($LASTEXITCODE -ne 0) { throw "Failed to set target" }

    # Build
    Write-Host "Building firmware..." -ForegroundColor Cyan
    idf.py build
    if ($LASTEXITCODE -ne 0) { throw "Build failed" }

    Write-Host "`nBuild successful!" -ForegroundColor Green
    Write-Host "Firmware binary: build\esp32-csi-node.bin" -ForegroundColor Green

    if ($Flash) {
        Write-Host "`nFlashing to $Port..." -ForegroundColor Cyan
        idf.py -p $Port flash
        if ($LASTEXITCODE -ne 0) { throw "Flash failed" }
        Write-Host "Flash successful!" -ForegroundColor Green
    } else {
        Write-Host "`nTo flash manually:" -ForegroundColor Yellow
        Write-Host "  idf.py -p $Port flash" -ForegroundColor Yellow
        Write-Host "  OR" -ForegroundColor Yellow
        Write-Host "  python -m esptool --chip esp32 --port $Port --baud 460800 write_flash 0x0 build\bootloader.bin 0x8000 build\partition_table\partition-table.bin 0xf000 build\ota_data_initial.bin 0x20000 build\esp32-csi-node.bin" -ForegroundColor Yellow
    }
}
finally {
    # Restore original files
    if (Test-Path $BackupYml) {
        Write-Host "Restoring original idf_component.yml..." -ForegroundColor Yellow
        Copy-Item $BackupYml $OrigYml -Force
        Remove-Item $BackupYml -Force
    }
    if (Test-Path $SdkBackup) {
        Write-Host "Restoring original sdkconfig.defaults..." -ForegroundColor Yellow
        Copy-Item $SdkBackup $SdkDefaults -Force
        Remove-Item $SdkBackup -Force
    }
    Pop-Location
}
