<#
.SYNOPSIS
    Rebuilds all MVR services in the correct dependency order.
    Run from IntelliJ Terminal: .\scripts\rebuild-all.ps1
    Add -Restart flag to also restart services after build.
#>
param([switch]$Restart)
$ErrorActionPreference = "Continue"
$GATEWAY_DIR = Split-Path -Parent $PSScriptRoot
$ECOSYSTEM   = Split-Path -Parent $GATEWAY_DIR
Write-Host "=== MVR Ecosystem - Rebuild All ===" -ForegroundColor Cyan
Write-Host ""
$buildOrder = @(
    @{ name = "mvr-shared-model";         install = $true  },
    @{ name = "mvr-common-library";       install = $true  },
    @{ name = "mvr-driver-service";       install = $false },
    @{ name = "mvr-vehicle-service";      install = $false },
    @{ name = "mvr-license-service";      install = $false },
    @{ name = "mvr-violation-service";    install = $false },
    @{ name = "mvr-policy-service";       install = $false },
    @{ name = "mvr-claims-service";       install = $false },
    @{ name = "mvr-notification-service"; install = $false },
    @{ name = "mvr-gateway";              install = $false }
)
$failed = @()
foreach ($item in $buildOrder) {
    $dir  = Join-Path $ECOSYSTEM $item.name
    $goal = if ($item.install) { "install" } else { "package" }
    Write-Host "  Building $($item.name)..." -ForegroundColor Cyan -NoNewline
    Push-Location $dir
    $out = mvn clean $goal -DskipTests -q 2>&1
    $ok  = $LASTEXITCODE
    Pop-Location
    if ($ok -eq 0) {
        Write-Host " OK" -ForegroundColor Green
    } else {
        Write-Host " FAILED" -ForegroundColor Red
        $failed += $item.name
        $out | Select-Object -Last 5 | ForEach-Object { Write-Host "    $_" -ForegroundColor Red }
    }
}
Write-Host ""
if ($failed.Count -eq 0) {
    Write-Host "All builds succeeded." -ForegroundColor Green
    if ($Restart) {
        Write-Host "Restarting services..." -ForegroundColor Yellow
        & "$PSScriptRoot\stop-ecosystem.ps1"
        Start-Sleep -Seconds 5
        & "$PSScriptRoot\start-ecosystem.ps1"
    }
} else {
    Write-Host "Failed builds: $($failed -join ', ')" -ForegroundColor Red
}
