# AME Bazaar Calling Agent Setup Script
Write-Host "==========================================" -ForegroundColor Green
Write-Host "  AME Bazaar AI Calling Platform Setup  " -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green

# 1. Verify Docker Installation
Write-Host "Step 1: Checking Docker installation..."
if (Get-Command docker -ErrorAction SilentlyContinue) {
    $dockerVersion = docker --version
    Write-Host "Found Docker: $dockerVersion" -ForegroundColor Cyan
} else {
    Write-Warning "Docker Desktop is not installed or not in System PATH. Please install Docker Desktop before continuing."
}

# 2. Check workspace directories
Write-Host "`nStep 2: Configuring directories..."
$dirs = @("config", "database", "integration", "setup", "docs", "tests")
foreach ($dir in $dirs) {
    $path = Join-Path $PSScriptRoot "..\" $dir
    if (-not (Test-Path $path)) {
        New-Item -ItemType Directory -Path $path -Force | Out-Null
        Write-Host "Created directory: $dir"
    } else {
        Write-Host "Directory already exists: $dir"
    }
}

# 3. Create .env from template
Write-Host "`nStep 3: Setting up environment configuration..."
$envTemplatePath = Join-Path $PSScriptRoot "..\config\.env.example"
$envPath = Join-Path $PSScriptRoot "..\.env"

if (-not (Test-Path $envTemplatePath)) {
    # Generate a dummy template
    $templateContent = @"
# AME Bazaar Calling Platform Environment Variables
ENVIRONMENT=local
OSS_JWT_SECRET=$( [guid]::NewGuid().ToString().Replace('-', '') )
POSTGRES_PASSWORD=$( [guid]::NewGuid().ToString().Replace('-', '').Substring(0, 16) )
REDIS_PASSWORD=$( [guid]::NewGuid().ToString().Replace('-', '').Substring(0, 16) )
DOGRAH_SERVICE_KEY=dgr_$( [guid]::NewGuid().ToString().Replace('-', '').Substring(0, 8) )
"@
    Set-Content -Path $envTemplatePath -Value $templateContent
    Write-Host "Generated config\.env.example template."
}

if (-not (Test-Path $envPath)) {
    Copy-Item -Path $envTemplatePath -Destination $envPath
    Write-Host "Created local .env file from template." -ForegroundColor Green
} else {
    Write-Host ".env configuration file already exists. Skipping overwrite to prevent credential loss." -ForegroundColor Yellow
}

Write-Host "`n==========================================" -ForegroundColor Green
Write-Host "Setup Completed successfully!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
