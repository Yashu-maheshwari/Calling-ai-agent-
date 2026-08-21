# AME Bazaar Platform Health Checker
Write-Host "==========================================" -ForegroundColor Green
Write-Host "  AME Bazaar Platform Health Diagnostics  " -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green

$healthy = $true

# 1. Check directories
Write-Host "`n[1/4] Verifying Directories..."
$dirs = @("config", "database", "integration", "setup", "docs", "tests")
foreach ($dir in $dirs) {
    $path = Join-Path $PSScriptRoot "..\" $dir
    if (Test-Path $path) {
        Write-Host "  [OK] Directory '$dir' is present." -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] Directory '$dir' is missing!" -ForegroundColor Red
        $healthy = $false
    }
}

# 2. Check local env configuration
Write-Host "`n[2/4] Verifying .env Configuration..."
$envPath = Join-Path $PSScriptRoot "..\.env"
if (Test-Path $envPath) {
    Write-Host "  [OK] .env file is present." -ForegroundColor Green
} else {
    Write-Host "  [FAIL] .env file is missing! Run setup-windows.ps1 first." -ForegroundColor Red
    $healthy = $false
}

# 3. Check Docker containers
Write-Host "`n[3/4] Verifying Core Docker Containers..."
if (Get-Command docker -ErrorAction SilentlyContinue) {
    $containers = docker ps --format "{{.Names}}"
    $required = @("dograh-api-1", "dograh-ui-1", "dograh-postgres-1", "dograh-redis-1", "minio")
    
    foreach ($c in $required) {
        if ($containers -contains $c) {
            Write-Host "  [OK] Container '$c' is running." -ForegroundColor Green
        } else {
            Write-Host "  [WARNING] Container '$c' is not running." -ForegroundColor Yellow
        }
    }
} else {
    Write-Warning "  [FAIL] Docker command is not available."
    $healthy = $false
}

# 4. Check Config File Schemas
Write-Host "`n[4/4] Verifying Configuration Schemas..."
$schemas = @("campaign_schema.json", "agent_configuration.json", "business_configuration.json")
foreach ($s in $schemas) {
    $path = Join-Path $PSScriptRoot "..\config\" $s
    if (Test-Path $path) {
        Write-Host "  [OK] Config schema '$s' is loaded." -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] Config schema '$s' is missing!" -ForegroundColor Red
        $healthy = $false
    }
}

Write-Host "`n==========================================" -ForegroundColor Green
if ($healthy) {
    Write-Host "System Health: EXCELLENT (telephony-agnostic layer ready)" -ForegroundColor Green
} else {
    Write-Host "System Health: INCOMPLETE (please resolve failures logged above)" -ForegroundColor Red
}
Write-Host "==========================================" -ForegroundColor Green
