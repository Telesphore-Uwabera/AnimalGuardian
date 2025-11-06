<#
.SYNOPSIS
    AnimalGuardian Management Script - Consolidated PowerShell Script for All Operations
    
.DESCRIPTION
    This script provides a comprehensive menu-driven interface for managing all aspects
    of the AnimalGuardian project including backend, frontend, database, and deployment.
    
.EXAMPLE
    .\manage_animalguardian.ps1
#>

$ErrorActionPreference = 'Continue'
$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$flutterBin = Join-Path $env:USERPROFILE "flutter-sdk\flutter\bin"

# Add Flutter to PATH if it exists
if (Test-Path $flutterBin) {
    $env:Path = "$flutterBin;$env:Path"
}

function Show-Menu {
    Clear-Host
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "  AnimalGuardian Management Console" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "1.  Start Backend Server" -ForegroundColor Yellow
    Write-Host "2.  Run Flutter Mobile App" -ForegroundColor Yellow
    Write-Host "3.  Build Flutter App (APK)" -ForegroundColor Yellow
    Write-Host "4.  Check System Status" -ForegroundColor Yellow
    Write-Host "5.  Install/Update Dependencies" -ForegroundColor Yellow
    Write-Host "6.  Database Management" -ForegroundColor Yellow
    Write-Host "7.  Flutter Setup & Configuration" -ForegroundColor Yellow
    Write-Host "8.  Clean Build Files" -ForegroundColor Yellow
    Write-Host "9.  Run Tests" -ForegroundColor Yellow
    Write-Host "10. Quick Start (Backend + Frontend)" -ForegroundColor Yellow
    Write-Host "11. Test Services Status" -ForegroundColor Yellow
    Write-Host "0.  Exit" -ForegroundColor Red
    Write-Host ""
}

function Start-Backend {
    Write-Host "Starting Django Backend Server..." -ForegroundColor Green
    Write-Host ""
    
    Set-Location "$projectRoot\backend"
    
    # Check if virtual environment exists
    if (Test-Path "venv\Scripts\activate") {
        Write-Host "Activating virtual environment..." -ForegroundColor Cyan
        & "venv\Scripts\activate"
    } else {
        Write-Host "Virtual environment not found. Creating one..." -ForegroundColor Yellow
        python -m venv venv
        & "venv\Scripts\activate"
        Write-Host "Installing dependencies..." -ForegroundColor Cyan
        pip install -r requirements.txt
    }
    
    Write-Host "Checking database migrations..." -ForegroundColor Cyan
    python manage.py showmigrations
    
    Write-Host ""
    Write-Host "Applying migrations (if needed)..." -ForegroundColor Cyan
    python manage.py migrate
    
    Write-Host ""
    Write-Host "Starting Django development server..." -ForegroundColor Green
    Write-Host "Server will be available at: http://localhost:8000" -ForegroundColor Cyan
    Write-Host "API endpoints: http://localhost:8000/api" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Yellow
    Write-Host ""
    
    python manage.py runserver
}

function Run-FlutterApp {
    Write-Host "Running Flutter Mobile App..." -ForegroundColor Green
    Write-Host ""
    
    Set-Location "$projectRoot\frontend"
    
    # Check Flutter installation
    if (-not (Test-Path $flutterBin)) {
        Write-Host "Flutter SDK not found at: $flutterBin" -ForegroundColor Red
        Write-Host "Please install Flutter or update the path in this script." -ForegroundColor Yellow
        return
    }
    
    Write-Host "Fetching Flutter dependencies..." -ForegroundColor Cyan
    flutter pub get
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Failed to fetch dependencies" -ForegroundColor Red
        return
    }
    
    Write-Host ""
    Write-Host "Checking for available devices..." -ForegroundColor Cyan
    flutter devices
    
    Write-Host ""
    Write-Host "Building and running the app..." -ForegroundColor Green
    Write-Host "This may take several minutes on first build..." -ForegroundColor Yellow
    Write-Host ""
    
    flutter run
}

function Build-FlutterApp {
    Write-Host "Building Flutter App for Android..." -ForegroundColor Green
    Write-Host ""
    
    Set-Location "$projectRoot\frontend"
    
    Write-Host "Fetching dependencies..." -ForegroundColor Cyan
    flutter pub get
    
    Write-Host ""
    Write-Host "Building APK..." -ForegroundColor Cyan
    flutter build apk --release
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "Build successful!" -ForegroundColor Green
        Write-Host "APK location: frontend\build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor Cyan
    } else {
        Write-Host "Build failed!" -ForegroundColor Red
    }
}

function Check-SystemStatus {
    Write-Host "Checking System Status..." -ForegroundColor Green
    Write-Host ""
    
    # Check Backend
    Write-Host "=== Backend Status ===" -ForegroundColor Cyan
    Set-Location "$projectRoot\backend"
    if (Test-Path "manage.py") {
        Write-Host "✅ Django project found" -ForegroundColor Green
        if (Test-Path "venv") {
            Write-Host "✅ Virtual environment exists" -ForegroundColor Green
        } else {
            Write-Host "⚠️  Virtual environment not found" -ForegroundColor Yellow
        }
        if (Test-Path "db.sqlite3") {
            Write-Host "✅ Database file exists" -ForegroundColor Green
        } else {
            Write-Host "⚠️  Database file not found (run migrations)" -ForegroundColor Yellow
        }
    } else {
        Write-Host "❌ Django project not found" -ForegroundColor Red
    }
    
    Write-Host ""
    
    # Check Frontend
    Write-Host "=== Frontend Status ===" -ForegroundColor Cyan
    Set-Location "$projectRoot\frontend"
    if (Test-Path "pubspec.yaml") {
        Write-Host "✅ Flutter project found" -ForegroundColor Green
        if (Test-Path $flutterBin) {
            Write-Host "✅ Flutter SDK found" -ForegroundColor Green
            Write-Host "Checking Flutter installation..." -ForegroundColor Cyan
            flutter doctor
        } else {
            Write-Host "⚠️  Flutter SDK not found" -ForegroundColor Yellow
            Write-Host "   Expected at: $flutterBin" -ForegroundColor Gray
        }
    } else {
        Write-Host "❌ Flutter project not found" -ForegroundColor Red
    }
    
    Write-Host ""
    Write-Host "Press any key to continue..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Install-Dependencies {
    Write-Host "Installing/Updating Dependencies..." -ForegroundColor Green
    Write-Host ""
    
    Write-Host "=== Backend Dependencies ===" -ForegroundColor Cyan
    Set-Location "$projectRoot\backend"
    
    if (-not (Test-Path "venv")) {
        Write-Host "Creating virtual environment..." -ForegroundColor Cyan
        python -m venv venv
    }
    
    & "venv\Scripts\activate"
    Write-Host "Installing Python packages..." -ForegroundColor Cyan
    pip install -r requirements.txt
    pip install --upgrade pip
    
    Write-Host ""
    Write-Host "=== Frontend Dependencies ===" -ForegroundColor Cyan
    Set-Location "$projectRoot\frontend"
    
    if (Test-Path $flutterBin) {
        Write-Host "Fetching Flutter packages..." -ForegroundColor Cyan
        flutter pub get
        flutter pub upgrade
    } else {
        Write-Host "⚠️  Flutter SDK not found. Skipping Flutter dependencies." -ForegroundColor Yellow
    }
    
    Write-Host ""
    Write-Host "✅ Dependencies installed!" -ForegroundColor Green
}

function Manage-Database {
    Write-Host "Database Management" -ForegroundColor Green
    Write-Host ""
    Write-Host "1. Show migrations" -ForegroundColor Yellow
    Write-Host "2. Apply migrations" -ForegroundColor Yellow
    Write-Host "3. Create migrations" -ForegroundColor Yellow
    Write-Host "4. Reset database (WARNING: Deletes all data)" -ForegroundColor Red
    Write-Host "0. Back" -ForegroundColor Yellow
    Write-Host ""
    
    $choice = Read-Host "Select option"
    
    Set-Location "$projectRoot\backend"
    if (Test-Path "venv\Scripts\activate") {
        & "venv\Scripts\activate"
    }
    
    switch ($choice) {
        "1" {
            Write-Host "Showing migrations..." -ForegroundColor Cyan
            python manage.py showmigrations
        }
        "2" {
            Write-Host "Applying migrations..." -ForegroundColor Cyan
            python manage.py migrate
        }
        "3" {
            Write-Host "Creating migrations..." -ForegroundColor Cyan
            python manage.py makemigrations
        }
        "4" {
            $confirm = Read-Host "Are you sure you want to delete all data? (yes/no)"
            if ($confirm -eq "yes") {
                Write-Host "Deleting database..." -ForegroundColor Red
                Remove-Item "db.sqlite3" -ErrorAction SilentlyContinue
                Write-Host "Recreating database..." -ForegroundColor Cyan
                python manage.py migrate
                Write-Host "Creating superuser..." -ForegroundColor Cyan
                python manage.py createsuperuser
            }
        }
    }
    
    Write-Host ""
    Write-Host "Press any key to continue..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Setup-Flutter {
    Write-Host "Flutter Setup & Configuration" -ForegroundColor Green
    Write-Host ""
    Write-Host "1. Check Flutter installation" -ForegroundColor Yellow
    Write-Host "2. Install Flutter SDK" -ForegroundColor Yellow
    Write-Host "3. Accept Android licenses" -ForegroundColor Yellow
    Write-Host "4. List available emulators" -ForegroundColor Yellow
    Write-Host "5. Launch Android emulator" -ForegroundColor Yellow
    Write-Host "0. Back" -ForegroundColor Yellow
    Write-Host ""
    
    $choice = Read-Host "Select option"
    
    switch ($choice) {
        "1" {
            if (Test-Path $flutterBin) {
                Write-Host "Running Flutter doctor..." -ForegroundColor Cyan
                flutter doctor -v
            } else {
                Write-Host "Flutter SDK not found at: $flutterBin" -ForegroundColor Red
            }
        }
        "2" {
            Write-Host "Installing Flutter SDK..." -ForegroundColor Cyan
            $destRoot = Join-Path $env:USERPROFILE "flutter-sdk"
            New-Item -ItemType Directory -Force -Path $destRoot | Out-Null
            
            $zipPath = Join-Path $destRoot "flutter_windows_stable.zip"
            
            Write-Host "Downloading Flutter SDK (this may take several minutes, ~1.5GB)..." -ForegroundColor Yellow
            try {
                [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                Invoke-WebRequest -Uri "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.24.3-stable.zip" -OutFile $zipPath -UseBasicParsing
                Write-Host "Extracting..." -ForegroundColor Cyan
                Expand-Archive -LiteralPath $zipPath -DestinationPath $destRoot -Force
                Remove-Item $zipPath
                Write-Host "✅ Flutter SDK installed successfully!" -ForegroundColor Green
                Write-Host "Please add to PATH: $destRoot\flutter\bin" -ForegroundColor Yellow
            } catch {
                Write-Host "Installation failed: $_" -ForegroundColor Red
            }
        }
        "3" {
            if (Test-Path $flutterBin) {
                Write-Host "Accepting Android licenses..." -ForegroundColor Cyan
                flutter doctor --android-licenses
            } else {
                Write-Host "Flutter SDK not found" -ForegroundColor Red
            }
        }
        "4" {
            if (Test-Path $flutterBin) {
                Write-Host "Available emulators:" -ForegroundColor Cyan
                flutter emulators
            } else {
                Write-Host "Flutter SDK not found" -ForegroundColor Red
            }
        }
        "5" {
            if (Test-Path $flutterBin) {
                $emulator = Read-Host "Enter emulator name (e.g., Medium_Phone_API_36.0)"
                Write-Host "Launching emulator..." -ForegroundColor Cyan
                flutter emulators --launch $emulator
                Write-Host "Waiting for emulator to start..." -ForegroundColor Yellow
                Start-Sleep -Seconds 30
                flutter devices
            } else {
                Write-Host "Flutter SDK not found" -ForegroundColor Red
            }
        }
    }
    
    Write-Host ""
    Write-Host "Press any key to continue..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Clean-BuildFiles {
    Write-Host "Cleaning Build Files..." -ForegroundColor Green
    Write-Host ""
    
    Write-Host "Cleaning Flutter build files..." -ForegroundColor Cyan
    Set-Location "$projectRoot\frontend"
    if (Test-Path $flutterBin) {
        flutter clean
    }
    
    Write-Host ""
    Write-Host "Cleaning Python cache..." -ForegroundColor Cyan
    Get-ChildItem -Path "$projectRoot\backend" -Recurse -Filter "__pycache__" | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    Get-ChildItem -Path "$projectRoot\backend" -Recurse -Filter "*.pyc" | Remove-Item -Force -ErrorAction SilentlyContinue
    
    Write-Host ""
    Write-Host "✅ Clean complete!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Press any key to continue..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Run-Tests {
    Write-Host "Running Tests..." -ForegroundColor Green
    Write-Host ""
    
    Write-Host "=== Backend Tests ===" -ForegroundColor Cyan
    Set-Location "$projectRoot\backend"
    if (Test-Path "venv\Scripts\activate") {
        & "venv\Scripts\activate"
        python manage.py test
    }
    
    Write-Host ""
    Write-Host "=== Frontend Tests ===" -ForegroundColor Cyan
    Set-Location "$projectRoot\frontend"
    if (Test-Path $flutterBin) {
        flutter test
    }
    
    Write-Host ""
    Write-Host "Press any key to continue..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Start-QuickStart {
    Write-Host "Quick Start - Starting Backend and Frontend..." -ForegroundColor Green
    Write-Host ""
    
    # Start backend in background
    Write-Host "Starting backend server in background..." -ForegroundColor Cyan
    $backendJob = Start-Job -ScriptBlock {
        Set-Location $using:projectRoot\backend
        if (Test-Path "venv\Scripts\activate") {
            & "venv\Scripts\activate"
        }
        python manage.py runserver
    }
    
    Write-Host "Waiting for backend to start..." -ForegroundColor Yellow
    Start-Sleep -Seconds 5
    
    Write-Host "Starting Flutter app..." -ForegroundColor Cyan
    Set-Location "$projectRoot\frontend"
    if (Test-Path $flutterBin) {
        flutter pub get
        flutter run
    }
    
    # Cleanup job when done
    Stop-Job $backendJob
    Remove-Job $backendJob
}

function Test-Services {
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
    
    Write-Host "Press any key to continue..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

# Main menu loop
do {
    Show-Menu
    $choice = Read-Host "Select an option"
    
    switch ($choice) {
        "1" { Start-Backend }
        "2" { Run-FlutterApp }
        "3" { Build-FlutterApp }
        "4" { Check-SystemStatus }
        "5" { Install-Dependencies }
        "6" { Manage-Database }
        "7" { Setup-Flutter }
        "8" { Clean-BuildFiles }
        "9" { Run-Tests }
        "10" { Start-QuickStart }
        "11" { Test-Services }
        "0" { 
            Write-Host "Exiting..." -ForegroundColor Yellow
            break 
        }
        default { 
            Write-Host "Invalid option. Please try again." -ForegroundColor Red
            Start-Sleep -Seconds 2
        }
    }
    
    Set-Location $projectRoot
} while ($choice -ne "0")

Write-Host "Thank you for using AnimalGuardian Management Console!" -ForegroundColor Green








