-- ============================================================
-- VERIFY AND FIX DATABASE
-- ============================================================
-- Run this script to verify your existing database is properly configured
-- This will NOT delete any existing data

USE student_management_db;

-- ============================================================
-- 1. VERIFY TABLES EXIST
-- ============================================================
SELECT 
    'Tables Check' as Check_Type,
    CASE 
        WHEN COUNT(*) = 2 THEN '✓ Both tables exist'
        ELSE '✗ Missing tables'
    END as Status
FROM information_schema.tables 
WHERE table_schema = 'student_management_db' 
AND table_name IN ('departments', 'students');

-- Show all tables
SHOW TABLES;

-- ============================================================
-- 2. VERIFY DEPARTMENTS DATA
-- ============================================================
SELECT 
    'Departments Data' as Check_Type,
    COUNT(*) as Count,
    CASE 
        WHEN COUNT(*) >= 5 THEN '✓ Departments exist'
        WHEN COUNT(*) > 0 THEN '⚠ Few departments'
        ELSE '✗ No departments'
    END as Status
FROM departments;

-- Show departments
SELECT * FROM departments ORDER BY department_id;

-- ============================================================
-- 3. INSERT DEPARTMENTS IF MISSING
-- ============================================================
-- Only inserts if departments don't exist

INSERT IGNORE INTO departments (department_id, department_name, department_code) VALUES
(1, 'Computer Science and Engineering', 'CSE'),
(2, 'Information Science and Engineering', 'ISE'),
(3, 'Electronics and Communication Engineering', 'ECE'),
(4, 'Artificial Intelligence and Data Science', 'AIDS'),
(5, 'Mechanical Engineering', 'ME');

SELECT 'Departments inserted (if missing)' as Action;

-- Verify again
SELECT * FROM departments ORDER BY department_id;

-- ============================================================
-- 4. VERIFY FOREIGN KEY CONSTRAINT
-- ============================================================
SELECT 
    'Foreign Key Check' as Check_Type,
    CONSTRAINT_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME,
    '✓ Foreign key exists' as Status
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'student_management_db'
AND TABLE_NAME = 'students'
AND REFERENCED_TABLE_NAME = 'departments';

-- ============================================================
-- 5. VERIFY STUDENTS TABLE STRUCTURE
-- ============================================================
DESCRIBE students;

-- ============================================================
-- 6. CHECK EXISTING STUDENTS
-- ============================================================
SELECT 
    'Students Data' as Check_Type,
    COUNT(*) as Count,
    CASE 
        WHEN COUNT(*) > 0 THEN '✓ Students exist'
        ELSE 'ℹ No students yet'
    END as Status
FROM students;

-- Show sample students if any
SELECT 
    s.student_id,
    s.usn,
    s.first_name,
    s.last_name,
    d.department_code,
    s.semester,
    s.cgpa
FROM students s
LEFT JOIN departments d ON s.department_id = d.department_id
LIMIT 5;

-- ============================================================
-- 7. VERIFY CONSTRAINTS
-- ============================================================

-- Check UNIQUE constraints
SELECT 
    'Unique Constraints' as Check_Type,
    COLUMN_NAME,
    '✓ Unique constraint' as Status
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'student_management_db'
AND TABLE_NAME = 'students'
AND CONSTRAINT_NAME LIKE '%unique%' OR CONSTRAINT_NAME = 'usn' OR CONSTRAINT_NAME = 'email';

-- Check if CHECK constraints exist (MySQL 8.0+)
SELECT 
    'Check Constraints' as Check_Type,
    CONSTRAINT_NAME,
    CHECK_CLAUSE
FROM INFORMATION_SCHEMA.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'student_management_db';

-- ============================================================
-- 8. VERIFY DEPARTMENT-STUDENT RELATIONSHIP
-- ============================================================
SELECT 
    d.department_name,
    d.department_code,
    COUNT(s.student_id) as student_count
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id, d.department_name, d.department_code
ORDER BY d.department_id;

-- ============================================================
-- 9. TEST QUERIES
-- ============================================================

-- Test 1: Can we insert a student?
-- (This is just a test, we'll roll it back)
START TRANSACTION;

INSERT INTO students (
    usn, first_name, last_name, email, 
    department_id, semester, cgpa, admission_year
) VALUES (
    'TEST_USN_001', 'Test', 'Student', 'test@test.com',
    1, 1, 8.5, 2024
);

SELECT 'Test insert successful ✓' as Test_Result;

ROLLBACK;

SELECT 'Test insert rolled back (no data was actually saved)' as Note;

-- ============================================================
-- 10. SUMMARY
-- ============================================================
SELECT '============================================' as Summary;
SELECT 'DATABASE VERIFICATION COMPLETE' as Summary;
SELECT '============================================' as Summary;

SELECT 
    (SELECT COUNT(*) FROM departments) as Total_Departments,
    (SELECT COUNT(*) FROM students) as Total_Students,
    (SELECT COUNT(*) 
     FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
     WHERE TABLE_SCHEMA = 'student_management_db'
     AND TABLE_NAME = 'students'
     AND REFERENCED_TABLE_NAME = 'departments') as Foreign_Keys;

-- ============================================================
-- TROUBLESHOOTING QUERIES
-- ============================================================

-- If you need to see the exact foreign key definition:
-- SHOW CREATE TABLE students;

-- If you need to drop and recreate foreign key:
-- ALTER TABLE students DROP FOREIGN KEY fk_department;
-- ALTER TABLE students ADD CONSTRAINT fk_department 
--     FOREIGN KEY (department_id) REFERENCES departments(department_id)
--     ON DELETE RESTRICT ON UPDATE CASCADE;

-- If you need to reset auto_increment:
-- ALTER TABLE students AUTO_INCREMENT = 1;
-- ALTER TABLE departments AUTO_INCREMENT = 1;
