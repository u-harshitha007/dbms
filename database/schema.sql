-- ============================================================
-- STUDENT RECORD MANAGEMENT SYSTEM - DATABASE SCHEMA
-- ============================================================
-- This script creates the database and tables for the Student Record Management System
-- Demonstrates: Primary Keys, Foreign Keys, Constraints, Relationships, Normalization

-- Create Database
CREATE DATABASE IF NOT EXISTS student_management_db;
USE student_management_db;

-- ============================================================
-- TABLE 1: departments
-- ============================================================
-- Stores department information
-- Normalized to 3NF - no transitive dependencies

CREATE TABLE IF NOT EXISTS departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    department_code VARCHAR(20) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Constraints
    CONSTRAINT chk_dept_code_length CHECK (LENGTH(department_code) >= 2),
    INDEX idx_dept_code (department_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- TABLE 2: students
-- ============================================================
-- Stores student information
-- Foreign Key relationship with departments (Many-to-One)
-- Normalized to 3NF - all non-key attributes depend only on primary key

CREATE TABLE IF NOT EXISTS students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    usn VARCHAR(30) UNIQUE NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(15),
    gender ENUM('Male', 'Female', 'Other') DEFAULT 'Male',
    date_of_birth DATE,
    department_id INT NOT NULL,
    semester INT NOT NULL,
    cgpa DECIMAL(3,2) DEFAULT 0.00,
    admission_year INT NOT NULL,
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Constraints
    CONSTRAINT fk_department 
        FOREIGN KEY (department_id) 
        REFERENCES departments(department_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    CONSTRAINT chk_semester CHECK (semester BETWEEN 1 AND 8),
    CONSTRAINT chk_cgpa CHECK (cgpa BETWEEN 0.00 AND 10.00),
    CONSTRAINT chk_admission_year CHECK (admission_year BETWEEN 2000 AND 2100),
    CONSTRAINT chk_email_format CHECK (email LIKE '%@%.%'),
    
    -- Indexes for better query performance
    INDEX idx_usn (usn),
    INDEX idx_email (email),
    INDEX idx_department (department_id),
    INDEX idx_semester (semester),
    INDEX idx_admission_year (admission_year),
    INDEX idx_full_name (first_name, last_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- NORMALIZATION EXPLANATION
-- ============================================================
-- 1NF (First Normal Form):
--   - All attributes contain atomic values
--   - No repeating groups
--   - Each column contains values of a single type

-- 2NF (Second Normal Form):
--   - Satisfies 1NF
--   - No partial dependencies (all non-key attributes fully depend on primary key)
--   - Student attributes depend on student_id
--   - Department attributes depend on department_id

-- 3NF (Third Normal Form):
--   - Satisfies 2NF
--   - No transitive dependencies
--   - Department information separated into departments table
--   - Student doesn't store department_name (would create transitive dependency)
--   - Only department_id is stored as foreign key

-- ============================================================
-- RELATIONSHIP EXPLANATION
-- ============================================================
-- One-to-Many Relationship:
--   - One department can have many students
--   - Each student belongs to exactly one department
--   - Implemented via foreign key: students.department_id -> departments.department_id

-- ============================================================
-- VERIFY SCHEMA
-- ============================================================
-- Show all tables
SHOW TABLES;

-- Describe departments table
DESCRIBE departments;

-- Describe students table
DESCRIBE students;

-- Show indexes
SHOW INDEX FROM students;
SHOW INDEX FROM departments;
