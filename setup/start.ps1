# AME Bazaar Calling Agent Start Script
Write-Host "==========================================" -ForegroundColor Green
Write-Host "  Starting AME Bazaar Platform Services   " -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green

# Verify Docker daemon is running
if (docker ps -q -ErrorAction SilentlyContinue) {
    Write-Host "Docker daemon is active." -ForegroundColor Cyan
} else {
    Write-Warning "Docker daemon is not running. Please launch Docker Desktop."
    exit
}

# Check if local Dograh stack is already running
Write-Host "`nChecking running Docker containers..."
$containers = docker ps --format "{{.Names}}"
if ($containers -contains "dograh-api-1") {
    Write-Host "Dograh stack is already running!" -ForegroundColor Green
    Write-Host "Local Dashboard: http://localhost:3010" -ForegroundColor Cyan
    Write-Host "API Endpoint: http://localhost:8000" -ForegroundColor Cyan
} else {
    Write-Host "Local Dograh container stack not detected. Launching in Local Mock Simulation Mode..." -ForegroundColor Yellow
    Write-Host "To start the actual Dograh container stack, run start_docker script from C:\Users\user\dograh directory." -ForegroundColor Cyan
}

Write-Host "`nTelephony-agnostic dry-run engine ready. Run 'npm test' or the test runner to execute simulations." -ForegroundColor Green
