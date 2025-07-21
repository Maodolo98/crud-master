# tests/test_project.ps1 - Script PowerShell pour Windows

# Configuration
$GATEWAY_URL = "http://192.168.56.10:5000"
$ErrorActionPreference = "Continue"

# Fonctions utilitaires
function Write-Success($message) {
    Write-Host "✅ $message" -ForegroundColor Green
}

function Write-Error($message) {
    Write-Host "❌ $message" -ForegroundColor Red
}

function Write-Info($message) {
    Write-Host "ℹ️  $message" -ForegroundColor Yellow
}

# Test 1: Vérification de l'état des VMs
function Test-VMsStatus {
    Write-Info "Testing VMs status..."
    
    try {
        $vagrantStatus = vagrant status
        
        if ($vagrantStatus -match "gateway-vm.*running") {
            Write-Success "Gateway VM is running"
        } else {
            Write-Error "Gateway VM is not running"
            return $false
        }
        
        if ($vagrantStatus -match "inventory-vm.*running") {
            Write-Success "Inventory VM is running"
        } else {
            Write-Error "Inventory VM is not running"
            return $false
        }
        
        if ($vagrantStatus -match "billing-vm.*running") {
            Write-Success "Billing VM is running"
        } else {
            Write-Error "Billing VM is not running"
            return $false
        }
        
        return $true
    }
    catch {
        Write-Error "Error checking VM status: $_"
        return $false
    }
}

# Test 2: Health checks
function Test-HealthChecks {
    Write-Info "Testing health checks..."
    
    try {
        $response = Invoke-WebRequest -Uri "$GATEWAY_URL/health" -Method GET -UseBasicParsing
        if ($response.StatusCode -eq 200) {
            Write-Success "Gateway health check passed"
            return $true
        } else {
            Write-Error "Gateway health check failed"
            return $false
        }
    }
    catch {
        Write-Error "Gateway health check failed: $_"
        return $false
    }
}

# Test 3: Movies API endpoints
function Test-MoviesAPI {
    Write-Info "Testing Movies API endpoints..."
    
    try {
        # Test POST /api/movies
        $movieData = @{
            title = "Test Movie"
            description = "Test Description"
        } | ConvertTo-Json
        
        $headers = @{
            'Content-Type' = 'application/json'
        }
        
        $response = Invoke-WebRequest -Uri "$GATEWAY_URL/api/movies" -Method POST -Body $movieData -Headers $headers -UseBasicParsing
        
        if ($response.StatusCode -eq 201) {
            Write-Success "POST /api/movies - Movie created"
            $movieObj = $response.Content | ConvertFrom-Json
            $movieId = $movieObj.id
        } else {
            Write-Error "POST /api/movies - Failed to create movie"
            return $false
        }
        
        # Test GET /api/movies
        $response = Invoke-WebRequest -Uri "$GATEWAY_URL/api/movies" -Method GET -UseBasicParsing
        if ($response.StatusCode -eq 200 -and $response.Content -like "*Test Movie*") {
            Write-Success "GET /api/movies - Movies retrieved"
        } else {
            Write-Error "GET /api/movies - Failed to retrieve movies"
            return $false
        }
        
        # Test GET /api/movies/:id
        $response = Invoke-WebRequest -Uri "$GATEWAY_URL/api/movies/$movieId" -Method GET -UseBasicParsing
        if ($response.StatusCode -eq 200 -and $response.Content -like "*Test Movie*") {
            Write-Success "GET /api/movies/:id - Movie retrieved by ID"
        } else {
            Write-Error "GET /api/movies/:id - Failed to retrieve movie by ID"
            return $false
        }
        
        return $true
    }
    catch {
        Write-Error "Error testing Movies API: $_"
        return $false
    }
}

# Test 4: Billing API
function Test-BillingAPI {
    Write-Info "Testing Billing API..."
    
    try {
        $billingData = @{
            user_id = "100"
            number_of_items = "5"
            total_amount = "99.99"
        } | ConvertTo-Json
        
        $headers = @{
            'Content-Type' = 'application/json'
        }
        
        $response = Invoke-WebRequest -Uri "$GATEWAY_URL/api/billing" -Method POST -Body $billingData -Headers $headers -UseBasicParsing
        
        if ($response.StatusCode -eq 200 -and $response.Content -like "*Message published*") {
            Write-Success "POST /api/billing - Billing message sent"
            return $true
        } else {
            Write-Error "POST /api/billing - Failed to send billing message"
            return $false
        }
    }
    catch {
        Write-Error "Error testing Billing API: $_"
        return $false
    }
}

# Test 5: PM2 processes
function Test-PM2Processes {
    Write-Info "Testing PM2 processes..."
    
    try {
        # Gateway
        $gatewayResult = vagrant ssh gateway-vm -c "sudo pm2 list | grep gateway_app | grep online"
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Gateway PM2 process is running"
        } else {
            Write-Error "Gateway PM2 process not running"
        }
        
        # Inventory
        $inventoryResult = vagrant ssh inventory-vm -c "sudo pm2 list | grep inventory_app | grep online"
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Inventory PM2 process is running"
        } else {
            Write-Error "Inventory PM2 process not running"
        }
        
        # Billing
        $billingResult = vagrant ssh billing-vm -c "sudo pm2 list | grep billing_app | grep online"
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Billing PM2 process is running"
        } else {
            Write-Error "Billing PM2 process not running"
        }
        
        return $true
    }
    catch {
        Write-Error "Error testing PM2 processes: $_"
        return $false
    }
}

# Main test execution
function Main {
    Write-Host "=" * 50
    Write-Host "🚀 Microservices Platform - Automated Tests (Windows)"
    Write-Host "=" * 50
    
    # Wait for services to be ready
    Write-Info "Waiting for services to be ready..."
    Start-Sleep -Seconds 10
    
    # Run tests
    $results = @()
    $results += Test-VMsStatus
    $results += Test-HealthChecks
    $results += Test-PM2Processes
    $results += Test-MoviesAPI
    $results += Test-BillingAPI
    
    # Summary
    Write-Host ""
    Write-Host "=" * 50
    if ($results -contains $false) {
        Write-Error "❌ Some tests failed!"
    } else {
        Write-Success "🎉 All tests passed successfully!"
    }
    Write-Host "=" * 50
    
    Write-Info "🌐 Access points:"
    Write-Info "- API Gateway: $GATEWAY_URL"
    Write-Info "- RabbitMQ Management: http://192.168.56.12:15672"
}

# Execute main function
Main

# Alternative batch file version
# tests/test_project.bat
@echo off
setlocal

echo ============================================
echo 🚀 Microservices Platform - Windows Tests
echo ============================================

set GATEWAY_URL=http://192.168.56.10:5000

echo ℹ️ Testing VM status...
vagrant status | findstr "running" >nul
if %errorlevel% equ 0 (
    echo ✅ VMs are running
) else (
    echo ❌ Some VMs are not running
    goto :end
)

echo ℹ️ Testing Gateway health...
    echo ✅ Gateway health check passed
) else (
    echo ❌ Gateway health check failed
    goto :end
)

echo ℹ️ Testing Movies API...
curl -s -X POST %GATEWAY_URL%/api/movies -H "Content-Type: application/json" -d "{\"title\":\"Test Movie\",\"description\":\"Test Description\"}" | findstr "Test Movie" >nul
if %errorlevel% equ 0 (
    echo ✅ Movies API working
) else (
    echo ❌ Movies API failed
)

echo ℹ️ Testing Billing API...
curl -s -X POST %GATEWAY_URL%/api/billing -H "Content-Type: application/json" -d "{\"user_id\":\"123\",\"number_of_items\":\"5\",\"total_amount\":\"99.99\"}" | findstr "Message published" >nul
if %errorlevel% equ 0 (
    echo ✅ Billing API working
) else (
    echo ❌ Billing API failed
)

echo.
echo ============================================
echo 🎉 Windows testing completed!
echo ============================================
echo.
echo 🌐 Access points:
echo - API Gateway: %GATEWAY_URL%
echo - RabbitMQ Management: http://192.168.56.12:15672

:end
pause