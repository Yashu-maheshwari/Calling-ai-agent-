<#
.SYNOPSIS
    Stop and Terminate the Dograh SSH Tunnel and Task
.PARAMETER DisableTask
    If specified, also disables the Windows Scheduled Task to prevent auto-restart.
.PARAMETER RemoveTask
    If specified, unregisters/removes the Windows Scheduled Task completely.
#>
[CmdletBinding()]
param(
    [switch]$DisableTask,
    [switch]$RemoveTask
)

Write-Host "Stopping Dograh SSH Tunnel..." -ForegroundColor Yellow

# 1. Stop Scheduled Task if running
$taskName = "Dograh_SSH_Tunnel"
$task = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if ($task) {
    if ($task.State -eq "Running") {
        Write-Host "Stopping Scheduled Task '$taskName'..." -ForegroundColor Cyan
        Stop-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
    }
    if ($DisableTask) {
        Write-Host "Disabling Scheduled Task '$taskName'..." -ForegroundColor Cyan
        Disable-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
    }
    if ($RemoveTask) {
        Write-Host "Unregistering Scheduled Task '$taskName'..." -ForegroundColor Cyan
        Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue
    }
}

# 2. Terminate any running Start-DograhTunnel PowerShell instances
Get-CimInstance Win32_Process | Where-Object {
    $_.CommandLine -like "*Start-DograhTunnel.ps1*"
} | ForEach-Object {
    Write-Host "Stopping supervisor process (PID $($_.ProcessId))..." -ForegroundColor Cyan
    Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue
}

# 3. Terminate any ssh.exe holding the tunnels
$ports = @(3010, 8000, 9000)
foreach ($p in $ports) {
    $conns = Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue
    if ($conns) {
        foreach ($c in $conns) {
            $proc = Get-Process -Id $c.OwningProcess -ErrorAction SilentlyContinue
            if ($proc -and $proc.ProcessName -eq "ssh") {
                Write-Host "Stopping SSH forwarder on port $p (PID $($proc.Id))..." -ForegroundColor Cyan
                Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
            }
        }
    }
}

Write-Host "Dograh SSH Tunnel stopped successfully." -ForegroundColor Green
