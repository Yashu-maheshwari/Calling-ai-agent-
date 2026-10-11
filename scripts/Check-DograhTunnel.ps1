<#
.SYNOPSIS
    Health and Status Diagnostics for Dograh SSH Tunnel
#>
[CmdletBinding()]
param(
    [string]$LogPath = "D:\Projects\Calling-ai-agent-\logs\dograh-ssh-tunnel.log"
)

Write-Host "=============================================" -ForegroundColor Green
Write-Host "     Dograh SSH Tunnel Diagnostics           " -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Green

# 1. Scheduled Task Status
$taskName = "Dograh_SSH_Tunnel"
$task = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if ($task) {
    Write-Host "[Task Scheduler] Status: $($task.State)" -ForegroundColor $(if ($task.State -eq 'Running') { 'Green' } else { 'Yellow' })
} else {
    Write-Host "[Task Scheduler] Status: NOT REGISTERED" -ForegroundColor Red
}

# 2. Running Processes
$supervisors = Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like "*Start-DograhTunnel.ps1*" }
if ($supervisors) {
    foreach ($s in $supervisors) {
        Write-Host "[Supervisor PID] $($s.ProcessId) is active" -ForegroundColor Green
    }
} else {
    Write-Host "[Supervisor PID] No supervisor process detected" -ForegroundColor Yellow
}

# 3. Port Diagnostics
$ports = @(
    @{ Port = 3010; Name = "Dograh UI Dashboard"; TestUri = "http://127.0.0.1:3010" },
    @{ Port = 8000; Name = "Dograh API Engine";   TestUri = "http://127.0.0.1:8000/docs" },
    @{ Port = 9000; Name = "Dograh MinIO Storage"; TestUri = "http://127.0.0.1:9000/minio/health/live" }
)

Write-Host "`n--- Port Forwarding Status ---" -ForegroundColor Cyan
foreach ($p in $ports) {
    $conns = Get-NetTCPConnection -LocalPort $p.Port -State Listen -ErrorAction SilentlyContinue
    if ($conns) {
        $pids = ($conns | Select-Object -ExpandProperty OwningProcess -Unique) -join ", "
        Write-Host "  [OK] Port $($p.Port) ($($p.Name)) is LISTENING (PID: $pids)" -ForegroundColor Green
        
        # Test HTTP
        try {
            $resp = Invoke-WebRequest -Uri $p.TestUri -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
            Write-Host "       HTTP Probe: Status $($resp.StatusCode) OK" -ForegroundColor Green
        } catch {
            Write-Host "       HTTP Probe: Error ($($_.Exception.Message))" -ForegroundColor Yellow
        }
    } else {
        Write-Host "  [DOWN] Port $($p.Port) ($($p.Name)) is NOT LISTENING" -ForegroundColor Red
    }
}

# 4. Recent Logs
Write-Host "`n--- Recent Log Entries ---" -ForegroundColor Cyan
if (Test-Path $LogPath) {
    Get-Content $LogPath -Tail 8 | ForEach-Object {
        Write-Host "  $_" -ForegroundColor Gray
    }
} else {
    Write-Host "  Log file not created yet." -ForegroundColor Gray
}

Write-Host "=============================================" -ForegroundColor Green
