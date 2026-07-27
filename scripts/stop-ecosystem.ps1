<#
.SYNOPSIS
    Stops the full MVR microservices ecosystem including Kafka.
    Run from IntelliJ Terminal: .\scripts\stop-ecosystem.ps1
#>
$ErrorActionPreference = "Continue"
$KAFKA_HOME = "$env:USERPROFILE\kafka"
Write-Host "=== MVR Ecosystem - Stop All Services ===" -ForegroundColor Red
Write-Host ""
# Stop Java microservices by port
$ports = @{8080="gateway"; 8081="driver-service"; 8082="vehicle-service"; 8083="license-service"; 8084="violation-service"; 8085="policy-service"; 8086="claims-service"; 8087="notification-service"}
Write-Host "[SERVICES] Stopping microservices..." -ForegroundColor Yellow
foreach ($port in $ports.Keys | Sort-Object -Descending) {
    $line = netstat -ano 2>$null | Select-String "LISTENING" | Select-String ":$port\s" | Select-Object -First 1
    if ($line) {
        $svcPid = ($line.ToString() -split "\s+")[-1]
        try {
            Stop-Process -Id $svcPid -Force -ErrorAction Stop
            Write-Host "  [STOPPED] $($ports[$port]) (port $port, PID $svcPid)" -ForegroundColor Green
        } catch {
            Write-Host "  [WARN] Could not stop port $port" -ForegroundColor Yellow
        }
    } else {
        Write-Host "  [SKIP]    $($ports[$port]) (port $port not running)" -ForegroundColor Gray
    }
}
Start-Sleep -Seconds 3
# Stop Kafka broker
$kafkaLine = netstat -ano 2>$null | Select-String "LISTENING" | Select-String ":9092" | Select-Object -First 1
if ($kafkaLine) {
    Write-Host "[KAFKA]  Stopping Kafka broker..." -ForegroundColor Yellow
    $env:KAFKA_HEAP_OPTS = "-Xmx256M"
    if (Test-Path "$KAFKA_HOME\bin\windows\kafka-server-stop.bat") {
        & "$KAFKA_HOME\bin\windows\kafka-server-stop.bat" 2>&1 | Out-Null
        Start-Sleep -Seconds 5
    }
    $remaining = netstat -ano 2>$null | Select-String "LISTENING" | Select-String ":9092" | Select-Object -First 1
    if ($remaining) {
        $kPid = ($remaining.ToString() -split "\s+")[-1]
        Stop-Process -Id $kPid -Force -ErrorAction SilentlyContinue
    }
    Write-Host "  [STOPPED] Kafka broker" -ForegroundColor Green
} else {
    Write-Host "[SKIP]   Kafka broker not running" -ForegroundColor Gray
}
Start-Sleep -Seconds 3
# Stop Zookeeper
$zkLine = netstat -ano 2>$null | Select-String "LISTENING" | Select-String ":2181" | Select-Object -First 1
if ($zkLine) {
    Write-Host "[ZK]     Stopping Zookeeper..." -ForegroundColor Yellow
    $env:KAFKA_HEAP_OPTS = "-Xmx256M"
    if (Test-Path "$KAFKA_HOME\bin\windows\zookeeper-server-stop.bat") {
        & "$KAFKA_HOME\bin\windows\zookeeper-server-stop.bat" 2>&1 | Out-Null
        Start-Sleep -Seconds 3
    }
    $zkRemaining = netstat -ano 2>$null | Select-String "LISTENING" | Select-String ":2181" | Select-Object -First 1
    if ($zkRemaining) {
        $zPid = ($zkRemaining.ToString() -split "\s+")[-1]
        Stop-Process -Id $zPid -Force -ErrorAction SilentlyContinue
    }
    Write-Host "  [STOPPED] Zookeeper" -ForegroundColor Green
} else {
    Write-Host "[SKIP]   Zookeeper not running" -ForegroundColor Gray
}
# Final check
Start-Sleep -Seconds 2
$stillOpen = netstat -ano 2>$null | Select-String "LISTENING" | Select-String ":808|:9092|:2181"
Write-Host ""
if ($stillOpen) {
    Write-Host "[WARN] Some ports still open:" -ForegroundColor Yellow
    $stillOpen | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
} else {
    Write-Host "=== All services stopped successfully ===" -ForegroundColor Green
}
Write-Host ""
Write-Host "To START: .\scripts\start-ecosystem.ps1" -ForegroundColor Gray
