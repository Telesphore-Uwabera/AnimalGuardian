#!/usr/bin/env powershell
# AnimalGuardian Service Verification Script

Write-Host "`n========================================`n" -ForegroundColor Cyan
Write-Host "  AnimalGuardian Service Check" -ForegroundColor Cyan
Write-Host "`n========================================`n" -ForegroundColor Cyan

$servicesRunning = @{
    "Backend (Django)" = "http://localhost:8000/admin/"
    "Web Dashboard" = "http://localhost:3000"
    "USSD Service" = "http://localhost:5000/health"
}

$allOk = $true

foreach ($service in $servicesRunning.GetEnumerator()) {
    Write-Host "Checking $($service.Key)..." -NoNewline
    
    try {
        if ($service.Key -eq "USSD Service") {
            $response = Invoke-RestMethod -Uri $service.Value -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
            Write-Host " ✓ RUNNING" -ForegroundColor Green
            if ($response.status -eq "healthy") {
                Write-Host "    Health: $($response.status)" -ForegroundColor Gray
            }
        } else {
            $response = Invoke-WebRequest -Uri $service.Value -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
            Write-Host " ✓ RUNNING" -ForegroundColor Green
        }
    } catch {
        if ($service.Key -eq "USSD Service") {
            Write-Host " ○ NOT RUNNING (Optional)" -ForegroundColor Yellow
        } else {
            Write-Host " ✗ NOT RUNNING" -ForegroundColor Red
            $allOk = $false
        }
    }
}

Write-Host "`n========================================`n" -ForegroundColor Cyan

if ($allOk) {
    Write-Host "All required services are running!" -ForegroundColor Green
    Write-Host "`nAccess Points:" -ForegroundColor Cyan
    Write-Host "  Backend API: http://localhost:8000" -ForegroundColor White
    Write-Host "  Admin Panel: http://localhost:8000/admin" -ForegroundColor White
    Write-Host "  API Docs: http://localhost:8000/api/docs" -ForegroundColor White
    Write-Host "  Web Dashboard: http://localhost:3000" -ForegroundColor White
    Write-Host "  USSD Service: http://localhost:5000" -ForegroundColor White
    Write-Host "`n"
} else {
    Write-Host "Some services are not running!" -ForegroundColor Red
    Write-Host "`nTo start services:" -ForegroundColor Yellow
    Write-Host "  1. Backend: cd backend; .\venv\Scripts\Activate.ps1; python manage.py runserver" -ForegroundColor White
    Write-Host "  2. Web Dashboard: cd web-dashboard; npm start" -ForegroundColor White
    Write-Host "  3. USSD Service: cd ussd-service; .\venv\Scripts\Activate.ps1; python app.py" -ForegroundColor White
    Write-Host "`n"
}

