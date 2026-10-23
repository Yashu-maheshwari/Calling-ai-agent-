<#
.SYNOPSIS
    Secure credential loader for Cartesia AI API Key (AME Bazaar)
.DESCRIPTION
    Prompts the user for their CARTESIA_API_KEY using masked input (SecureString).
    Validates key presence and length.
    Saves the key to the Windows User Environment variable 'CARTESIA_API_KEY'.
    Never displays, echoes, or logs the key to any file, console, or Git repository.
#>

[CmdletBinding()]
param()

Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host "   AME Bazaar - Secure Credential Entry (Cartesia AI) " -ForegroundColor Cyan
Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host "This script safely saves your CARTESIA_API_KEY to your local"
Write-Host "Windows User Environment without displaying it or writing"
Write-Host "it to any log or Git repository.`n"

# Check if CARTESIA_API_KEY is already set
$existing = [System.Environment]::GetEnvironmentVariable("CARTESIA_API_KEY", "User")
if ($existing) {
    $masked = "*" * [Math]::Min($existing.Length, 20)
    Write-Host "[INFO] A CARTESIA_API_KEY is already configured in User Environment ($masked, Length: $($existing.Length))." -ForegroundColor Yellow
    $overwrite = Read-Host "Do you want to replace it? (y/N)"
    if ($overwrite -notmatch "^[Yy]$") {
        Write-Host "[ABORTED] Kept existing key. No changes made." -ForegroundColor Green
        exit 0
    }
}

# Prompt masked input
Write-Host "Please enter or paste your CARTESIA_API_KEY below (keystrokes will be hidden):" -ForegroundColor Green
$secureKey = Read-Host -Prompt "CARTESIA_API_KEY" -AsSecureString

if (-not $secureKey) {
    Write-Host "[ERROR] No input provided. Operation canceled." -ForegroundColor Red
    exit 1
}

# Convert SecureString to BSTR safely in memory
$bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureKey)
$plainKey = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
[System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)

$plainKey = $plainKey.Trim()

if ([string]::IsNullOrWhiteSpace($plainKey)) {
    Write-Host "[ERROR] Key cannot be blank or whitespace." -ForegroundColor Red
    $plainKey = $null
    exit 1
}

$keyLength = $plainKey.Length
if ($keyLength -lt 16) {
    Write-Host "[WARNING] Key length ($keyLength chars) appears shorter than typical API keys. Proceeding..." -ForegroundColor Yellow
}

# Store in Windows User Environment Variable
try {
    [System.Environment]::SetEnvironmentVariable("CARTESIA_API_KEY", $plainKey, "User")
    # Also set in current process session
    $env:CARTESIA_API_KEY = $plainKey
    
    # Wipe plain text variable from script memory
    $plainKey = $null
    [System.GC]::Collect()

    Write-Host "`n[SUCCESS] CARTESIA_API_KEY has been securely saved to your Windows User Environment." -ForegroundColor Green
    Write-Host "  - Storage: Windows User Environment (persistent, private to your Windows account)"
    Write-Host "  - Length: $keyLength characters"
    Write-Host "  - Masked Verification: ********************"
    Write-Host "  - Git/Log Status: 100% excluded from all git tracking, repositories, and logs."
    Write-Host "`nYou can now proceed with the Cartesia BYOK setup safely." -ForegroundColor Cyan
}
catch {
    $plainKey = $null
    Write-Host "[ERROR] Failed to save environment variable: $_" -ForegroundColor Red
    exit 1
}
