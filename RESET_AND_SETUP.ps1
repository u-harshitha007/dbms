# MySQL Setup and Database Creation Script
# Run this as Administrator

Write-Host "=== MySQL Database Setup ===" -ForegroundColor Cyan
Write-Host ""

# Stop MySQL service
Write-Host "Stopping MySQL service..." -ForegroundColor Yellow
Stop-Service MySQL80 -ErrorAction SilentlyContinue
Start-Sleep -Seconds 3

# Create init file to reset password
$initFile = "C:\mysql-init.txt"
$newPassword = "student123"

Write-Host "Creating password reset file..." -ForegroundColor Yellow
@"
ALTER USER 'root'@'localhost' IDENTIFIED BY '$newPassword';
FLUSH PRIVILEGES;
"@ | Out-File -FilePath $initFile -Encoding ASCII

# Start MySQL with init file
Write-Host "Resetting MySQL root password to: $newPassword" -ForegroundColor Yellow
$mysqlPath = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqld.exe"

if (Test-Path $mysqlPath) {
    Start-Process -FilePath $mysqlPath -ArgumentList "--init-file=`"$initFile`"" -NoNewWindow -PassThru
    Start-Sleep -Seconds 5
    
    # Stop the temporary MySQL process
    Stop-Process -Name mysqld -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
    
    # Remove init file
    Remove-Item $initFile -ErrorAction SilentlyContinue
    
    # Start MySQL service normally
    Write-Host "Starting MySQL service..." -ForegroundColor Yellow
    Start-Service MySQL80
    Start-Sleep -Seconds 3
    
    Write-Host "✓ MySQL password reset complete!" -ForegroundColor Green
    Write-Host ""
    
    # Update .env file
    $envPath = "c:\Users\Harshitha\OneDrive\Desktop\sql\mini proj\backend\.env"
    Write-Host "Updating .env file..." -ForegroundColor Yellow
    
    $envContent = Get-Content $envPath
    $envContent = $envContent -replace "DB_PASSWORD=.*", "DB_PASSWORD=$newPassword"
    $envContent | Set-Content $envPath
    
    Write-Host "✓ .env file updated!" -ForegroundColor Green
    Write-Host ""
    
    # Create database and tables
    Write-Host "Creating database and tables..." -ForegroundColor Yellow
    
    $sqlSetup = @"
-- Create database
CREATE DATABASE IF NOT EXISTS student_management_db;
USE student_management_db;

-- Create departments table
CREATE TABLE IF NOT EXISTS departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_code VARCHAR(10) UNIQUE NOT NULL,
    department_name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create students table
CREATE TABLE IF NOT EXISTS students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(15),
    department_id INT,
    enrollment_date DATE,
    gpa DECIMAL(3, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

-- Insert sample departments
INSERT IGNORE INTO departments (department_code, department_name) VALUES
('CSE', 'Computer Science'),
('ECE', 'Electronics'),
('ME', 'Mechanical Engineering'),
('CE', 'Civil Engineering'),
('EEE', 'Electrical Engineering');

-- Insert sample students
INSERT IGNORE INTO students (student_name, email, phone, department_id, enrollment_date, gpa) VALUES
('John Doe', 'john@example.com', '1234567890', 1, '2024-01-15', 3.75),
('Jane Smith', 'jane@example.com', '0987654321', 1, '2024-01-16', 3.90),
('Bob Wilson', 'bob@example.com', '5551234567', 2, '2024-01-17', 3.50);
"@
    
    $sqlFile = "C:\temp-setup.sql"
    $sqlSetup | Out-File -FilePath $sqlFile -Encoding ASCII
    
    # Execute SQL file
    & "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root --password=$newPassword -e "source $sqlFile" 2>&1
    
    Remove-Item $sqlFile -ErrorAction SilentlyContinue
    
    Write-Host "✓ Database setup complete!" -ForegroundColor Green
    Write-Host ""
    Write-Host "=== Setup Summary ===" -ForegroundColor Cyan
    Write-Host "Database: student_management_db" -ForegroundColor White
    Write-Host "Username: root" -ForegroundColor White
    Write-Host "Password: $newPassword" -ForegroundColor White
    Write-Host ""
    Write-Host "Now test the connection:" -ForegroundColor Yellow
    Write-Host "cd backend" -ForegroundColor Gray
    Write-Host "python test_connection.py" -ForegroundColor Gray
    
} else {
    Write-Host "ERROR: MySQL not found at expected location" -ForegroundColor Red
    Write-Host "Please install MySQL Server 8.0 or update the path in this script" -ForegroundColor Red
}
