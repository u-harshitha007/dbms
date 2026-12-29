# Test Backend Connection Script
# Run this to verify backend is working properly

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "Testing Backend Connection" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Check if virtual environment exists
if (-Not (Test-Path "backend\venv")) {
    Write-Host "❌ Virtual environment not found!" -ForegroundColor Red
    Write-Host "Run: cd backend; python -m venv venv" -ForegroundColor Yellow
    exit 1
}

Write-Host "✓ Virtual environment found" -ForegroundColor Green

# Activate virtual environment and test
Push-Location backend
& ".\venv\Scripts\python.exe" test_connection.py
$testResult = $LASTEXITCODE
Pop-Location

if ($testResult -eq 0) {
    Write-Host ""
    Write-Host "=====================================" -ForegroundColor Green
    Write-Host "✅ Backend is ready!" -ForegroundColor Green
    Write-Host "=====================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "To start backend:" -ForegroundColor Cyan
    Write-Host "cd backend" -ForegroundColor Yellow
    Write-Host ".\venv\Scripts\activate" -ForegroundColor Yellow
    Write-Host "cd app" -ForegroundColor Yellow
    Write-Host "uvicorn main:app --reload" -ForegroundColor Yellow
} else {
    Write-Host ""
    Write-Host "=====================================" -ForegroundColor Red
    Write-Host "❌ Backend has issues!" -ForegroundColor Red
    Write-Host "=====================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Check:" -ForegroundColor Yellow
    Write-Host "1. MySQL password in backend\.env" -ForegroundColor White
    Write-Host "2. MySQL service is running" -ForegroundColor White
    Write-Host "3. Database 'student_management_db' exists" -ForegroundColor White
}
