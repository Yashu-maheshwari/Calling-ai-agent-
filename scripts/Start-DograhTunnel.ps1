<#
.SYNOPSIS
    Persistent SSH Tunnel Daemon for Dograh Voice Services (AME Bazaar)
.DESCRIPTION
    Maintains local port forwardings to the remote Dograh EC2 instance:
      - Local 3010 -> 127.0.0.1:3010 (Dograh Web Dashboard)
      - Local 8000 -> 127.0.0.1:8000 (Dograh API Engine)
      - Local 9000 -> 127.0.0.1:9000 (Dograh MinIO Storage)
    Features:
      - Automatic reconnect with adaptive backoff
      - Port conflict detection
      - Single-instance mutex lock
      - Safe log rotation without credential exposure
      - Strict host key checking enforcement
#>

[CmdletBinding()]
param(
    [string]$KeyPath = "D:\Projects\dograh-voice-key.pem",
    [string]$RemoteHost = "44.204.31.240",
    [string]$RemoteUser = "ubuntu",
    [string]$LogPath = "D:\Projects\Calling-ai-agent-\logs\dograh-ssh-tunnel.log"
)

# Enforce Single-Instance Mutex
$mutexName = "Local\AME_Bazaar_Dograh_SSH_Tunnel_Mutex"
$mutex = $null
try {
    $mutex = New-Object System.Threading.Mutex($false, $mutexName)
    $hasHandle = $mutex.WaitOne(0, $false)
    if (-not $hasHandle) {
        Write-Warning "Another instance of Start-DograhTunnel is already running. Exiting."
        exit 0
    }
}
catch {
    Write-Warning "Failed to acquire single-instance mutex: $_"
}

# Ensure Logs Directory Exists
$logDir = [System.IO.Path]::GetDirectoryName($LogPath)
if (-not (Test-Path -Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir -Force | Out-Null
}

function Write-TunnelLog {
    param(
        [Parameter(Mandatory = $true)][string]$Message,
        [ValidateSet("INFO", "WARN", "ERROR")][string]$Level = "INFO"
    )

    $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    $logLine = "[$timestamp] [$Level] $Message"

    # Rotate log if size exceeds 5 MB
    try {
        if (Test-Path $LogPath) {
            $fileItem = Get-Item $LogPath -ErrorAction SilentlyContinue
            if ($fileItem -and $fileItem.Length -gt (5 * 1024 * 1024)) {
                $oldLog = "$LogPath.1"
                if (Test-Path $oldLog) { Remove-Item $oldLog -Force -ErrorAction SilentlyContinue }
                Move-Item -Path $LogPath -Destination $oldLog -Force -ErrorAction SilentlyContinue
            }
        }
        Add-Content -Path $LogPath -Value $logLine -ErrorAction SilentlyContinue
    }
    catch {}

    if ([Environment]::UserInteractive) {
        switch ($Level) {
            "INFO"  { Write-Host $logLine -ForegroundColor Cyan }
            "WARN"  { Write-Host $logLine -ForegroundColor Yellow }
            "ERROR" { Write-Host $logLine -ForegroundColor Red }
        }
    }
}

function Test-LocalPortConflict {
    param([int[]]$Ports)
    $conflicts = @()
    foreach ($p in $Ports) {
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
    return $conflicts
}

Write-TunnelLog "=== Dograh SSH Tunnel Service Initializing ===" "INFO"
Write-TunnelLog "Target Host: $RemoteUser@$RemoteHost" "INFO"
Write-TunnelLog "Port Forwards: 3010 -> 127.0.0.1:3010, 8000 -> 127.0.0.1:8000, 9000 -> 127.0.0.1:9000" "INFO"

# Validate SSH Key
if (-not (Test-Path -Path $KeyPath)) {
    Write-TunnelLog "SSH Private Key not found at '$KeyPath'. Tunnel cannot start." "ERROR"
    if ($mutex) { $mutex.ReleaseMutex(); $mutex.Dispose() }
    exit 1
}

# Main Supervisor Loop
$backoffSeconds = 5
$maxBackoffSeconds = 60
$requiredPorts = @(3010, 8000, 9000)

try {
    while ($true) {
        # Check for port conflicts by non-ssh processes
        $conflicts = Test-LocalPortConflict -Ports $requiredPorts
        if ($conflicts) {
            $conflictDetails = ($conflicts | ForEach-Object { "Port $($_.Port) (PID $($_.PID): $($_.Name))" }) -join ", "
            Write-TunnelLog "Local port conflict detected: $conflictDetails. Waiting $backoffSeconds seconds..." "WARN"
            Start-Sleep -Seconds $backoffSeconds
            continue
        }

        Write-TunnelLog "Spawning OpenSSH tunnel process..." "INFO"
        $startTime = [DateTime]::UtcNow

        # SSH Arguments
        $sshArgs = @(
            "-i", "`"$KeyPath`"",
            "-N",
            "-L", "3010:127.0.0.1:3010",
            "-L", "8000:127.0.0.1:8000",
            "-L", "9000:127.0.0.1:9000",
            "-o", "ServerAliveInterval=30",
            "-o", "ServerAliveCountMax=3",
            "-o", "ExitOnForwardFailure=yes",
            "-o", "TCPKeepAlive=yes",
            "-o", "StrictHostKeyChecking=yes",
            "$RemoteUser@$RemoteHost"
        )

        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = "ssh.exe"
        $psi.Arguments = $sshArgs -join " "
        $psi.RedirectStandardError = $true
        $psi.RedirectStandardOutput = $true
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true

        $process = New-Object System.Diagnostics.Process
        $process.StartInfo = $psi

        try {
            $started = $process.Start()
            if (-not $started) {
                Write-TunnelLog "Failed to start ssh.exe process." "ERROR"
                Start-Sleep -Seconds $backoffSeconds
                continue
            }
        }
        catch {
            Write-TunnelLog "Exception while starting ssh.exe: $_" "ERROR"
            Start-Sleep -Seconds $backoffSeconds
            continue
        }

        # Read error stream asynchronously
        $stderrReader = $process.StandardError
        $stderrContent = $stderrReader.ReadToEndAsync()

        Write-TunnelLog "SSH tunnel active (PID $($process.Id)). Monitoring connection..." "INFO"

        $process.WaitForExit()
        $exitCode = $process.ExitCode
        $duration = ([DateTime]::UtcNow - $startTime).TotalSeconds
        $errOutput = $stderrContent.Result

        # Clean sanitized error message
        $sanitizedErr = if ($errOutput) { $errOutput.Trim() -replace "`r?`n", " | " } else { "" }

        if ($exitCode -eq 0) {
            Write-TunnelLog "SSH tunnel exited cleanly (Code 0, Up for $([Math]::Round($duration, 1))s)." "INFO"
        }
        else {
            if ($sanitizedErr) {
                Write-TunnelLog "SSH tunnel disconnected (Code $exitCode, Up for $([Math]::Round($duration, 1))s): $sanitizedErr" "WARN"
            }
            else {
                Write-TunnelLog "SSH tunnel disconnected (Code $exitCode, Up for $([Math]::Round($duration, 1))s)." "WARN"
            }
        }

        # Adaptive backoff calculation
        if ($duration -gt 60) {
            $backoffSeconds = 5
        }
        else {
            $backoffSeconds = [Math]::Min($backoffSeconds * 2, $maxBackoffSeconds)
        }

        Write-TunnelLog "Reconnecting in $backoffSeconds seconds..." "INFO"
        Start-Sleep -Seconds $backoffSeconds
    }
}
finally {
    Write-TunnelLog "Tunnel supervisor terminating. Cleaning up resources..." "INFO"
    if ($mutex) {
        $mutex.ReleaseMutex()
        $mutex.Dispose()
    }
}
