-- ============================================================
-- IMPORTANT SQL QUERIES FOR DBMS MINI PROJECT
-- ============================================================
-- This file demonstrates various SQL concepts and operations
-- Each query showcases different DBMS concepts

USE student_management_db;

-- ============================================================
-- 1. BASIC SELECT WITH JOIN
-- ============================================================
-- Display all students with their department names
-- Concept: INNER JOIN, SELECT

SELECT 
    s.student_id,
    s.usn,
    CONCAT(s.first_name, ' ', s.last_name) AS full_name,
    s.email,
    d.department_name,
    d.department_code,
    s.semester,
    s.cgpa,
    s.admission_year
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
ORDER BY s.student_id;

-- ============================================================
-- 2. FILTERING WITH WHERE CLAUSE
-- ============================================================
-- Find students with CGPA above 8.5
-- Concept: WHERE, Comparison Operators

SELECT 
    s.usn,
    CONCAT(s.first_name, ' ', s.last_name) AS full_name,
    d.department_name,
    s.cgpa
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
WHERE s.cgpa > 8.5
ORDER BY s.cgpa DESC;

-- ============================================================
-- 3. AGGREGATE FUNCTION - COUNT
-- ============================================================
-- Count students in each department
-- Concept: COUNT, GROUP BY, INNER JOIN

SELECT 
    d.department_name,
    d.department_code,
    COUNT(s.student_id) AS total_students
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id, d.department_name, d.department_code
ORDER BY total_students DESC;

-- ============================================================
-- 4. AGGREGATE FUNCTION - AVG
-- ============================================================
-- Calculate average CGPA by department
-- Concept: AVG, GROUP BY, ROUND function

SELECT 
    d.department_name,
    COUNT(s.student_id) AS student_count,
    ROUND(AVG(s.cgpa), 2) AS average_cgpa,
    MAX(s.cgpa) AS highest_cgpa,
    MIN(s.cgpa) AS lowest_cgpa
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id, d.department_name
ORDER BY average_cgpa DESC;

-- ============================================================
-- 5. FILTERING BY SEMESTER
-- ============================================================
-- Find all students in a particular semester (e.g., semester 5)
-- Concept: WHERE with specific value

SELECT 
    s.usn,
    CONCAT(s.first_name, ' ', s.last_name) AS full_name,
    d.department_name,
    s.semester,
    s.cgpa
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
WHERE s.semester = 5
ORDER BY s.cgpa DESC;

-- ============================================================
-- 6. FINDING MAXIMUM VALUE
-- ============================================================
-- Find the student with the highest CGPA
-- Concept: Subquery, MAX function

SELECT 
    s.usn,
    CONCAT(s.first_name, ' ', s.last_name) AS full_name,
    d.department_name,
    s.semester,
    s.cgpa
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
WHERE s.cgpa = (SELECT MAX(cgpa) FROM students);

-- Alternative using ORDER BY and LIMIT
SELECT 
    s.usn,
    CONCAT(s.first_name, ' ', s.last_name) AS full_name,
    d.department_name,
    s.semester,
    s.cgpa
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
ORDER BY s.cgpa DESC
LIMIT 1;

-- ============================================================
-- 7. COUNTING BY ADMISSION YEAR
-- ============================================================
-- Count students admitted in a particular year
-- Concept: WHERE, COUNT, GROUP BY

SELECT 
    admission_year,
    COUNT(*) AS students_admitted
FROM students
WHERE admission_year = 2021
GROUP BY admission_year;

-- Students admitted per year (all years)
SELECT 
    admission_year,
    COUNT(*) AS students_admitted
FROM students
GROUP BY admission_year
ORDER BY admission_year DESC;

-- ============================================================
-- 8. SEARCHING BY USN
-- ============================================================
-- Search for a student by their USN
-- Concept: WHERE with specific column, LIKE for pattern matching

-- Exact match
SELECT 
    s.student_id,
    s.usn,
    CONCAT(s.first_name, ' ', s.last_name) AS full_name,
    s.email,
    s.phone,
    d.department_name,
    s.semester,
    s.cgpa
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
WHERE s.usn = '1MS21CS001';

-- Pattern match (all CSE students)
SELECT 
    s.usn,
    CONCAT(s.first_name, ' ', s.last_name) AS full_name,
    d.department_name
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
WHERE s.usn LIKE '%CS%'
ORDER BY s.usn;

-- ============================================================
-- 9. SEARCHING BY NAME
-- ============================================================
-- Search students by name (partial match)
-- Concept: LIKE, OR, CONCAT

SELECT 
    s.usn,
    CONCAT(s.first_name, ' ', s.last_name) AS full_name,
    s.email,
    d.department_name,
    s.cgpa
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
WHERE s.first_name LIKE '%a%' OR s.last_name LIKE '%a%'
ORDER BY s.first_name;

-- ============================================================
-- 10. UPDATE OPERATION
-- ============================================================
-- Update student details
-- Concept: UPDATE, SET, WHERE

-- Update a student's CGPA
UPDATE students
SET cgpa = 9.50, updated_at = CURRENT_TIMESTAMP
WHERE usn = '1MS21CS001';

-- Update multiple fields
UPDATE students
SET 
    semester = 6,
    cgpa = 8.95,
    phone = '9999999999',
    updated_at = CURRENT_TIMESTAMP
WHERE student_id = 1;

-- ============================================================
-- 11. DELETE OPERATION
-- ============================================================
-- Delete a student record
-- Concept: DELETE, WHERE

-- Delete by student_id
DELETE FROM students
WHERE student_id = 999;

-- Delete by USN (safer with unique constraint)
DELETE FROM students
WHERE usn = 'TEMP_USN_001';

-- ============================================================
-- 12. COMPLEX QUERY WITH MULTIPLE CONDITIONS
-- ============================================================
-- Find students in CSE department with CGPA > 8.0 in semester 5
-- Concept: Multiple WHERE conditions with AND

SELECT 
    s.usn,
    CONCAT(s.first_name, ' ', s.last_name) AS full_name,
    s.email,
    s.cgpa,
    s.semester
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
WHERE d.department_code = 'CSE'
    AND s.cgpa > 8.0
    AND s.semester = 5
ORDER BY s.cgpa DESC;

-- ============================================================
-- 13. SUBQUERY EXAMPLE
-- ============================================================
-- Find students with CGPA above department average
-- Concept: Correlated subquery

SELECT 
    s.usn,
    CONCAT(s.first_name, ' ', s.last_name) AS full_name,
    d.department_name,
    s.cgpa,
    (SELECT ROUND(AVG(cgpa), 2) 
     FROM students 
     WHERE department_id = s.department_id) AS dept_avg_cgpa
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
WHERE s.cgpa > (
    SELECT AVG(cgpa) 
    FROM students 
    WHERE department_id = s.department_id
)
ORDER BY s.cgpa DESC;

-- ============================================================
-- 14. HAVING CLAUSE
-- ============================================================
-- Find departments with average CGPA > 8.0
-- Concept: HAVING (filtering on aggregate results)

SELECT 
    d.department_name,
    COUNT(s.student_id) AS student_count,
    ROUND(AVG(s.cgpa), 2) AS avg_cgpa
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id, d.department_name
HAVING AVG(s.cgpa) > 8.0
ORDER BY avg_cgpa DESC;

-- ============================================================
-- 15. DASHBOARD STATISTICS QUERY
-- ============================================================
-- Get all important statistics in one query
-- Concept: Multiple aggregate functions, Subqueries

SELECT 
    (SELECT COUNT(*) FROM students) AS total_students,
    (SELECT COUNT(*) FROM departments) AS total_departments,
    (SELECT ROUND(AVG(cgpa), 2) FROM students) AS overall_avg_cgpa,
    (SELECT COUNT(*) FROM students WHERE admission_year = YEAR(CURDATE())) AS students_this_year,
    (SELECT MAX(cgpa) FROM students) AS highest_cgpa,
    (SELECT MIN(cgpa) FROM students) AS lowest_cgpa;

-- ============================================================
-- 16. SEMESTER-WISE DISTRIBUTION
-- ============================================================
-- Get student count per semester
-- Concept: GROUP BY with ORDER BY

SELECT 
    semester,
    COUNT(*) AS student_count
FROM students
GROUP BY semester
ORDER BY semester;

-- ============================================================
-- 17. GENDER-WISE STATISTICS
-- ============================================================
-- Get statistics by gender
-- Concept: GROUP BY, aggregate functions

SELECT 
    gender,
    COUNT(*) AS student_count,
    ROUND(AVG(cgpa), 2) AS avg_cgpa
FROM students
GROUP BY gender
ORDER BY student_count DESC;

-- ============================================================
-- 18. RECENT ADMISSIONS
-- ============================================================
-- Find recently added students
-- Concept: ORDER BY with timestamp, LIMIT

SELECT 
    s.usn,
    CONCAT(s.first_name, ' ', s.last_name) AS full_name,
    d.department_name,
    s.created_at
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
ORDER BY s.created_at DESC
LIMIT 10;

-- ============================================================
-- 19. LEFT JOIN EXAMPLE
-- ============================================================
-- Show all departments even if they have no students
-- Concept: LEFT JOIN (returns all records from left table)

SELECT 
    d.department_name,
    d.department_code,
    COUNT(s.student_id) AS student_count
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id, d.department_name, d.department_code
ORDER BY d.department_name;

-- ============================================================
-- 20. CASE STATEMENT
-- ============================================================
-- Categorize students based on CGPA
-- Concept: CASE WHEN (conditional logic in SQL)

SELECT 
    s.usn,
    CONCAT(s.first_name, ' ', s.last_name) AS full_name,
    s.cgpa,
    CASE
        WHEN s.cgpa >= 9.0 THEN 'Outstanding'
        WHEN s.cgpa >= 8.0 THEN 'Excellent'
        WHEN s.cgpa >= 7.0 THEN 'Good'
        WHEN s.cgpa >= 6.0 THEN 'Average'
        ELSE 'Below Average'
    END AS performance_category
FROM students s
ORDER BY s.cgpa DESC;
