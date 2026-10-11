<#
.SYNOPSIS
    Registers and Activates the Dograh SSH Tunnel Auto-Start Task in Windows Task Scheduler
#>
[CmdletBinding()]
param(
    [string]$TaskName = "Dograh_SSH_Tunnel",
    [string]$ScriptDir = "D:\Projects\Calling-ai-agent-\scripts",
    [switch]$StartImmediately
)

Write-Host "=============================================" -ForegroundColor Green
Write-Host "   Registering Dograh SSH Tunnel Auto-Start  " -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Green

# 1. Pre-Flight: Check for Port Conflicts
Write-Host "[1/4] Checking for local port conflicts on 3010, 8000, 9000..." -ForegroundColor Cyan
$requiredPorts = @(3010, 8000, 9000)
$conflicts = @()
foreach ($p in $requiredPorts) {
    $conns = Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue
    if ($conns) {
        foreach ($c in $conns) {
            $proc = Get-Process -Id $c.OwningProcess -ErrorAction SilentlyContinue
            $procName = if ($proc) { $proc.ProcessName } else { "Unknown" }
            $conflicts += [PSCustomObject]@{
                Port = $p
                PID  = $c.OwningProcess
                Name = $procName
            }
        }
    }
}

if ($conflicts) {
    Write-Warning "Local ports already in use:"
    foreach ($cf in $conflicts) {
        Write-Warning "  - Port $($cf.Port) is bound by Process '$($cf.Name)' (PID: $($cf.PID))"
    }
    # If the process is ssh, check if it's already a dograh tunnel
    $nonSshConflicts = $conflicts | Where-Object { $_.Name -ne "ssh" }
    if ($nonSshConflicts) {
        Write-Error "Cannot enable task while third-party processes occupy ports 3010, 8000, or 9000."
        exit 1
    } else {
        Write-Host "Existing SSH forwarders detected. They will be coordinated by the supervisor." -ForegroundColor Yellow
    }
} else {
    Write-Host "  [OK] Ports 3010, 8000, 9000 are all free and available." -ForegroundColor Green
}

# 2. Verify File Paths
Write-Host "`n[2/4] Verifying script and key paths..." -ForegroundColor Cyan
$vbsPath = Join-Path $ScriptDir "Run-DograhTunnel-Hidden.vbs"
$psPath = Join-Path $ScriptDir "Start-DograhTunnel.ps1"
$keyPath = "D:\Projects\dograh-voice-key.pem"

if (-not (Test-Path $vbsPath)) { Write-Error "VBS launcher not found at $vbsPath"; exit 1 }
if (-not (Test-Path $psPath))  { Write-Error "PowerShell script not found at $psPath"; exit 1 }
if (-not (Test-Path $keyPath)) { Write-Error "SSH Private Key not found at $keyPath"; exit 1 }
Write-Host "  [OK] All script components and keys verified." -ForegroundColor Green

# 3. Create Task Scheduler Definition
Write-Host "`n[3/4] Registering Task '$TaskName' in Task Scheduler..." -ForegroundColor Cyan

# Action: Launch via wscript to avoid visible console window
$wscriptExe = "$env:SystemRoot\System32\wscript.exe"
$action = New-ScheduledTaskAction -Execute $wscriptExe -Argument "`"$vbsPath`"" -WorkingDirectory $ScriptDir

# Trigger: User Logon
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME

# Principal: Interactive user session
$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Limited

# Settings: Unlimited execution time, restart on failure, run when available, battery tolerance
$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -RunOnlyIfNetworkAvailable `
    -ExecutionTimeLimit ([TimeSpan]::Zero) `
    -RestartCount 3 `
    -RestartInterval (New-TimeSpan -Minutes 1)

$description = "Maintains persistent Dograh SSH tunnel (local 3010, 8000, 9000 to AWS EC2 44.204.31.240) with auto-restart."

Register-ScheduledTask `
    -TaskName $TaskName `
    -Action $action `
    -Trigger $trigger `
    -Principal $principal `
    -Settings $settings `
    -Description $description `
    -Force | Out-Null

Write-Host "  [OK] Task '$TaskName' registered successfully." -ForegroundColor Green

# 4. Activation
if ($StartImmediately) {
    Write-Host "`n[4/4] Starting Task '$TaskName' now..." -ForegroundColor Cyan
    Start-ScheduledTask -TaskName $TaskName
    Start-Sleep -Seconds 3
    $state = (Get-ScheduledTask -TaskName $TaskName).State
    Write-Host "  [OK] Task state is now: $state" -ForegroundColor Green
} else {
    Write-Host "`n[4/4] Task registered. It will automatically start upon next logon." -ForegroundColor Yellow
}

Write-Host "`nRegistration complete!" -ForegroundColor Green
