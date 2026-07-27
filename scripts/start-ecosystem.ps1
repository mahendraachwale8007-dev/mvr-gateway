<#
.SYNOPSIS
    Starts the full MVR microservices ecosystem including Kafka.
    Run from IntelliJ Terminal: .\scripts\start-ecosystem.ps1
#>
$ErrorActionPreference = "Continue"
$GATEWAY_DIR = Split-Path -Parent $PSScriptRoot
$ECOSYSTEM   = Split-Path -Parent $GATEWAY_DIR
$KAFKA_HOME  = "$env:USERPROFILE\kafka"
Write-Host "=== MVR Ecosystem - Start All Services ===" -ForegroundColor Cyan
Write-Host ""
# Verify Kafka install
if (-not (Test-Path "$KAFKA_HOME\bin\windows\kafka-server-start.bat")) {
    Write-Host "[ERROR] Kafka not found at $KAFKA_HOME" -ForegroundColor Red
    Write-Host "        Download Kafka and extract to $KAFKA_HOME" -ForegroundColor Yellow
    exit 1
}
# Start Zookeeper
$zkRunning = netstat -ano 2>$null | Select-String "LISTENING" | Select-String ":2181"
if ($zkRunning) {
    Write-Host "[SKIP] Zookeeper already running on port 2181" -ForegroundColor Yellow
} else {
    Write-Host "[START] Zookeeper on port 2181..." -ForegroundColor Green
    Start-Process -FilePath "cmd.exe" `
        -ArgumentList "/k set KAFKA_HEAP_OPTS=-Xmx256M -Xms128M && $KAFKA_HOME\bin\windows\zookeeper-server-start.bat $KAFKA_HOME\config\zookeeper.properties" `
        -WindowStyle Minimized
    Write-Host "        Waiting 10s for Zookeeper..." -ForegroundColor Gray
    Start-Sleep -Seconds 10
}
# Start Kafka broker
$kafkaRunning = netstat -ano 2>$null | Select-String "LISTENING" | Select-String ":9092"
if ($kafkaRunning) {
    Write-Host "[SKIP] Kafka broker already running on port 9092" -ForegroundColor Yellow
} else {
# Clean stale Kafka lock files before starting broker
$kafkaLogDir = "$env:USERPROFILE\kafka-logs"
if (Test-Path "$kafkaLogDir\.lock") {
    Remove-Item "$kafkaLogDir\.lock" -Force -ErrorAction SilentlyContinue
    Write-Host "        Cleaned stale lock file." -ForegroundColor Gray
}
    Write-Host "[START] Kafka broker on port 9092..." -ForegroundColor Green
    Start-Process -FilePath "cmd.exe" `
        -ArgumentList "/k set KAFKA_HEAP_OPTS=-Xmx512M -Xms256M && $KAFKA_HOME\bin\windows\kafka-server-start.bat $KAFKA_HOME\config\server.properties" `
        -WindowStyle Minimized
    Write-Host "        Waiting 30s for Kafka broker..." -ForegroundColor Gray
    Start-Sleep -Seconds 30
}
# Create Kafka topics
$env:KAFKA_HEAP_OPTS = "-Xmx256M"
Write-Host "[TOPICS] Creating Kafka topics..." -ForegroundColor Green
& "$KAFKA_HOME\bin\windows\kafka-topics.bat" --create --topic driver-created --bootstrap-server localhost:9092 --partitions 1 --replication-factor 1 --if-not-exists 2>&1 | Out-Null
& "$KAFKA_HOME\bin\windows\kafka-topics.bat" --create --topic claim-created  --bootstrap-server localhost:9092 --partitions 1 --replication-factor 1 --if-not-exists 2>&1 | Out-Null
Write-Host "         Topics ready: driver-created, claim-created" -ForegroundColor Gray
# Start microservices
$services = @(
    @{ name = "driver-service";       jar = "mvr-driver-service\target\mvr-driver-service-1.0.0-SNAPSHOT.jar";                port = 8081 },
    @{ name = "vehicle-service";      jar = "mvr-vehicle-service\target\mvr-vehicle-service-1.0.0-SNAPSHOT.jar";              port = 8082 },
    @{ name = "license-service";      jar = "mvr-license-service\target\mvr-license-service-1.0.0-SNAPSHOT.jar";              port = 8083 },
    @{ name = "violation-service";    jar = "mvr-violation-service\target\mvr-violation-service-1.0.0-SNAPSHOT.jar";          port = 8084 },
    @{ name = "policy-service";       jar = "mvr-policy-service\target\mvr-policy-service-1.0.0-SNAPSHOT.jar";                port = 8085 },
    @{ name = "claims-service";       jar = "mvr-claims-service\target\mvr-claims-service-1.0.0-SNAPSHOT.jar";                port = 8086 },
    @{ name = "notification-service"; jar = "mvr-notification-service\target\mvr-notification-service-1.0.0-SNAPSHOT.jar";   port = 8087 },
    @{ name = "gateway";              jar = "mvr-gateway\target\mvr-gateway-1.0.0-SNAPSHOT.jar";                              port = 8080 }
)
Write-Host ""
Write-Host "[SERVICES] Starting microservices..." -ForegroundColor Green
foreach ($svc in $services) {
    $alreadyUp = netstat -ano 2>$null | Select-String "LISTENING" | Select-String ":$($svc.port)"
    if ($alreadyUp) {
        Write-Host "  [SKIP] $($svc.name) already on port $($svc.port)" -ForegroundColor Yellow
        continue
    }
    $jarPath = Join-Path $ECOSYSTEM $svc.jar
    if (-not (Test-Path $jarPath)) {
        Write-Host "  [WARN] JAR missing: $($svc.jar) -- run rebuild-all.ps1 first" -ForegroundColor Yellow
        continue
    }
    Write-Host "  [+] $($svc.name) on port $($svc.port)" -ForegroundColor Cyan
    Start-Process -FilePath "java" -ArgumentList @("-jar", $jarPath) -WindowStyle Minimized
    Start-Sleep -Seconds 2
}
Write-Host ""
Write-Host "Waiting 30s for services to initialize..." -ForegroundColor Gray
Start-Sleep -Seconds 30
# Health check
Write-Host ""
Write-Host "=== Health Check ===" -ForegroundColor Cyan
$checks = @(
    @{ name = "Zookeeper        :2181"; url = $null; port = 2181 },
    @{ name = "Kafka Broker     :9092"; url = $null; port = 9092 },
    @{ name = "gateway          :8080"; url = "http://localhost:8080/api/health";           port = 8080 },
    @{ name = "driver-service   :8081"; url = "http://localhost:8081/drivers/health";       port = 8081 },
    @{ name = "vehicle-service  :8082"; url = "http://localhost:8082/vehicles/health";      port = 8082 },
    @{ name = "license-service  :8083"; url = "http://localhost:8083/licenses/health";      port = 8083 },
    @{ name = "violation-service:8084"; url = "http://localhost:8084/violations/health";    port = 8084 },
    @{ name = "policy-service   :8085"; url = "http://localhost:8085/policies/health";      port = 8085 },
    @{ name = "claims-service   :8086"; url = "http://localhost:8086/claims/health";        port = 8086 },
    @{ name = "notification-svc :8087"; url = "http://localhost:8087/notifications/health"; port = 8087 }
)
foreach ($hc in $checks) {
    if ($hc.url) {
        try {
            $resp = Invoke-WebRequest -Uri $hc.url -TimeoutSec 5 -UseBasicParsing -ErrorAction Stop
            Write-Host "  [UP]   $($hc.name) -> $($resp.Content)" -ForegroundColor Green
        } catch {
            Write-Host "  [DOWN] $($hc.name)" -ForegroundColor Red
        }
    } else {
        $portOpen = netstat -ano 2>$null | Select-String "LISTENING" | Select-String ":$($hc.port)"
        if ($portOpen) { Write-Host "  [UP]   $($hc.name)" -ForegroundColor Green }
        else           { Write-Host "  [DOWN] $($hc.name)" -ForegroundColor Red }
    }
}
Write-Host ""
Write-Host "Gateway  : http://localhost:8080/api" -ForegroundColor Yellow
Write-Host "HTTP File: open test-requests.http in IntelliJ to test endpoints" -ForegroundColor Yellow
Write-Host ""
Write-Host "To STOP: .\scripts\stop-ecosystem.ps1" -ForegroundColor Gray

