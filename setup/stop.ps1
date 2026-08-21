# AME Bazaar Calling Agent Stop Script
Write-Host "==========================================" -ForegroundColor Green
Write-Host "  Stopping AME Bazaar Platform Services    " -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green

Write-Host "Stopping mock simulator campaign queues..."
Write-Host "No active container teardowns required (keeping local Dograh stack intact)." -ForegroundColor Green
Write-Host "Done." -ForegroundColor Cyan
