# Complete System Check Script
# Run this to diagnose all potential issues

$ErrorActionPreference = "Continue"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Student Record Management System - Complete Check" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Track issues
$issues = @()

# ============================================
# 1. Check Prerequisites
# ============================================
Write-Host "1. Checking Prerequisites..." -ForegroundColor Yellow
Write-Host ""

# Check Python
try {
    $pythonVersion = python --version 2>&1
    Write-Host "  ✓ Python installed: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "  ✗ Python not found!" -ForegroundColor Red
    $issues += "Python not installed"
}

# Check Node
try {
    $nodeVersion = node --version
    Write-Host "  ✓ Node.js installed: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "  ✗ Node.js not found!" -ForegroundColor Red
    $issues += "Node.js not installed"
}

# Check npm
try {
    $npmVersion = npm --version
    Write-Host "  ✓ npm installed: v$npmVersion" -ForegroundColor Green
} catch {
    Write-Host "  ✗ npm not found!" -ForegroundColor Red
    $issues += "npm not installed"
}

Write-Host ""

# ============================================
# 2. Check MySQL Connection
# ============================================
Write-Host "2. Checking MySQL..." -ForegroundColor Yellow
Write-Host ""

# Check if MySQL port is open
$mysqlPort = Test-NetConnection -ComputerName localhost -Port 3306 -WarningAction SilentlyContinue
if ($mysqlPort.TcpTestSucceeded) {
    Write-Host "  ✓ MySQL port 3306 is open" -ForegroundColor Green
} else {
    Write-Host "  ✗ MySQL port 3306 is not responding" -ForegroundColor Red
    Write-Host "    Make sure MySQL service is running" -ForegroundColor Yellow
    $issues += "MySQL not running"
}

Write-Host ""

# ============================================
# 3. Check Backend Files
# ============================================
Write-Host "3. Checking Backend Files..." -ForegroundColor Yellow
Write-Host ""

# Check virtual environment
if (Test-Path "backend\venv") {
    Write-Host "  ✓ Virtual environment exists" -ForegroundColor Green
} else {
    Write-Host "  ✗ Virtual environment not found" -ForegroundColor Red
    Write-Host "    Run: cd backend; python -m venv venv" -ForegroundColor Yellow
    $issues += "No virtual environment"
}

# Check .env file
if (Test-Path "backend\.env") {
    Write-Host "  ✓ .env file exists" -ForegroundColor Green
    
    # Check if password is set
    $envContent = Get-Content "backend\.env" -Raw
    if ($envContent -match "DB_PASSWORD=\s*$" -or $envContent -match "DB_PASSWORD=$") {
        Write-Host "  ⚠ WARNING: DB_PASSWORD is empty in .env" -ForegroundColor Yellow
        Write-Host "    Update backend\.env with your MySQL password" -ForegroundColor Yellow
        $issues += "Empty MySQL password"
    } else {
        Write-Host "  ✓ DB_PASSWORD is set" -ForegroundColor Green
    }
} else {
    Write-Host "  ✗ .env file not found" -ForegroundColor Red
    $issues += "No .env file"
}

Write-Host ""

# ============================================
# 4. Check Frontend Files
# ============================================
Write-Host "4. Checking Frontend Files..." -ForegroundColor Yellow
Write-Host ""

# Check node_modules
if (Test-Path "frontend\node_modules") {
    Write-Host "  ✓ node_modules exists" -ForegroundColor Green
} else {
    Write-Host "  ✗ node_modules not found" -ForegroundColor Red
    Write-Host "    Run: cd frontend; npm install" -ForegroundColor Yellow
    $issues += "No node_modules"
}

# Check package.json
if (Test-Path "frontend\package.json") {
    Write-Host "  ✓ package.json exists" -ForegroundColor Green
} else {
    Write-Host "  ✗ package.json not found" -ForegroundColor Red
    $issues += "No package.json"
}

Write-Host ""

# ============================================
# 5. Test Backend Connection (if venv exists)
# ============================================
if (Test-Path "backend\venv") {
    Write-Host "5. Testing Backend Database Connection..." -ForegroundColor Yellow
    Write-Host ""
    
    Push-Location backend
    & ".\venv\Scripts\python.exe" test_connection.py
    Pop-Location
} else {
    Write-Host "5. Skipping Backend Test (no virtual environment)" -ForegroundColor Yellow
}

Write-Host ""

# ============================================
# 6. Check if Ports are Available
# ============================================
Write-Host "6. Checking Port Availability..." -ForegroundColor Yellow
Write-Host ""

# Check port 8000 (backend)
$port8000 = Test-NetConnection -ComputerName localhost -Port 8000 -WarningAction SilentlyContinue
if ($port8000.TcpTestSucceeded) {
    Write-Host "  ⚠ Port 8000 is in use (backend might be running)" -ForegroundColor Yellow
} else {
    Write-Host "  ✓ Port 8000 is available" -ForegroundColor Green
}

# Check port 5173 (frontend)
$port5173 = Test-NetConnection -ComputerName localhost -Port 5173 -WarningAction SilentlyContinue
if ($port5173.TcpTestSucceeded) {
    Write-Host "  ⚠ Port 5173 is in use (frontend might be running)" -ForegroundColor Yellow
} else {
    Write-Host "  ✓ Port 5173 is available" -ForegroundColor Green
}

Write-Host ""

# ============================================
# 7. Check Database Files
# ============================================
Write-Host "7. Checking Database Files..." -ForegroundColor Yellow
Write-Host ""

if (Test-Path "database\schema.sql") {
    Write-Host "  ✓ schema.sql exists" -ForegroundColor Green
} else {
    Write-Host "  ✗ schema.sql not found" -ForegroundColor Red
}

if (Test-Path "database\sample_data.sql") {
    Write-Host "  ✓ sample_data.sql exists" -ForegroundColor Green
} else {
    Write-Host "  ✗ sample_data.sql not found" -ForegroundColor Red
}

Write-Host ""

# ============================================
# Summary
# ============================================
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Summary" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

if ($issues.Count -eq 0) {
    Write-Host "✅ All checks passed!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next Steps:" -ForegroundColor Cyan
    Write-Host "1. Start backend: cd backend; .\venv\Scripts\activate; cd app; uvicorn main:app --reload" -ForegroundColor White
    Write-Host "2. Start frontend (new terminal): cd frontend; npm run dev" -ForegroundColor White
    Write-Host "3. Open: http://localhost:5173" -ForegroundColor White
} else {
    Write-Host "⚠ Found $($issues.Count) issue(s):" -ForegroundColor Yellow
    Write-Host ""
    foreach ($issue in $issues) {
        Write-Host "  • $issue" -ForegroundColor Yellow
    }
    Write-Host ""
    Write-Host "Refer to TROUBLESHOOTING.md for solutions" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "For detailed troubleshooting, see:" -ForegroundColor Cyan
Write-Host "  • TROUBLESHOOTING.md" -ForegroundColor White
Write-Host "  • START_PROJECT.md" -ForegroundColor White
Write-Host "============================================" -ForegroundColor Cyan
