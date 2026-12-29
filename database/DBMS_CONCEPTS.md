# DBMS Concepts Reference - For Viva/Presentation

## 1. Relational Database Concepts

### What is a Relational Database?
A relational database organizes data into tables (relations) with rows and columns. Tables can be linked using relationships.

**In our project**:
- `departments` table stores department information
- `students` table stores student information
- Both are linked via `department_id` foreign key

---

## 2. Database Normalization

### First Normal Form (1NF)
**Rule**: No repeating groups, atomic values only

**Example in our project**:
✅ GOOD (1NF):
```
students table:
| student_id | first_name | last_name |
|------------|------------|-----------|
| 1          | John       | Doe       |
```

❌ BAD (violates 1NF):
```
| student_id | name           | phones              |
|------------|----------------|---------------------|
| 1          | John Doe       | 9876,9999,8888      |
```

### Second Normal Form (2NF)
**Rule**: Must be in 1NF + No partial dependencies

**Explanation**: All non-key attributes must depend on the ENTIRE primary key

**In our project**:
- Student attributes (first_name, email, etc.) fully depend on `student_id`
- No composite keys, so no partial dependencies possible

### Third Normal Form (3NF)
**Rule**: Must be in 2NF + No transitive dependencies

**Explanation**: Non-key attributes should not depend on other non-key attributes

**Example in our project**:

❌ BAD (violates 3NF):
```sql
CREATE TABLE students (
    student_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    department_id INT,
    department_name VARCHAR(100),  -- ❌ Depends on department_id
    department_code VARCHAR(20)    -- ❌ Depends on department_id
);
```

✅ GOOD (3NF):
```sql
-- Separate departments table
CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100),
    department_code VARCHAR(20)
);

-- Students only store department_id
CREATE TABLE students (
    student_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    department_id INT,  -- ✅ Foreign key reference only
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);
```

**Benefits**:
- No data redundancy
- Easy to update (change dept name once, reflects everywhere)
- Prevents update anomalies

---

## 3. Keys

### Primary Key
**Definition**: Unique identifier for each row in a table

**In our project**:
```sql
-- departments table
department_id INT PRIMARY KEY AUTO_INCREMENT

-- students table
student_id INT PRIMARY KEY AUTO_INCREMENT
```

**Properties**:
- Must be UNIQUE
- Cannot be NULL
- Each table has exactly one primary key

### Foreign Key
**Definition**: Column that references primary key of another table

**In our project**:
```sql
FOREIGN KEY (department_id) 
REFERENCES departments(department_id)
ON DELETE RESTRICT
ON UPDATE CASCADE
```

**What this means**:
- Each student MUST belong to a valid department
- Cannot delete department if students exist (`RESTRICT`)
- If department_id changes, it updates in students too (`CASCADE`)

### Unique Key
**Definition**: Column(s) that must have unique values (but can have one NULL)

**In our project**:
```sql
usn VARCHAR(30) UNIQUE NOT NULL
email VARCHAR(100) UNIQUE NOT NULL
department_code VARCHAR(20) UNIQUE NOT NULL
```

**Why**: Prevents duplicate USNs, emails, and department codes

---

## 4. Constraints

### NOT NULL
```sql
first_name VARCHAR(50) NOT NULL  -- Cannot be empty
```

### CHECK
```sql
CONSTRAINT chk_cgpa CHECK (cgpa BETWEEN 0.00 AND 10.00)
CONSTRAINT chk_semester CHECK (semester BETWEEN 1 AND 8)
```

### DEFAULT
```sql
cgpa DECIMAL(3,2) DEFAULT 0.00
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
```

### AUTO_INCREMENT
```sql
student_id INT AUTO_INCREMENT  -- Automatically generates IDs
```

---

## 5. Relationships

### One-to-Many (1:M)
**Definition**: One record in Table A relates to many records in Table B

**In our project**:
```
departments (1) ----< (Many) students
```

**Explanation**:
- One department (CSE) has MANY students
- Each student belongs to ONE department

**Implementation**:
```sql
-- departments table (One side)
CREATE TABLE departments (
    department_id INT PRIMARY KEY
);

-- students table (Many side)
CREATE TABLE students (
    student_id INT PRIMARY KEY,
    department_id INT,  -- Foreign key
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);
```

---

## 6. SQL Queries

### SELECT
```sql
-- Get all students
SELECT * FROM students;

-- Get specific columns
SELECT first_name, last_name, cgpa FROM students;

-- With condition
SELECT * FROM students WHERE cgpa > 8.5;
```

### INSERT
```sql
INSERT INTO students (usn, first_name, last_name, email, department_id, semester, cgpa, admission_year)
VALUES ('1MS21CS999', 'Jane', 'Smith', 'jane@college.edu', 1, 5, 9.2, 2021);
```

### UPDATE
```sql
UPDATE students
SET cgpa = 9.5, semester = 6
WHERE student_id = 1;
```

### DELETE
```sql
DELETE FROM students WHERE student_id = 999;
```

---

## 7. JOINS

### INNER JOIN
**Definition**: Returns rows that have matching values in both tables

```sql
-- Get students with their department names
SELECT 
    s.usn,
    s.first_name,
    s.last_name,
    d.department_name
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id;
```

**Result**: Only students with valid departments

### LEFT JOIN
**Definition**: Returns all rows from left table + matching rows from right

```sql
-- Get all departments even if no students
SELECT 
    d.department_name,
    COUNT(s.student_id) AS student_count
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id;
```

**Result**: All departments, with 0 count if no students

---

## 8. Aggregate Functions

### COUNT
```sql
-- Count total students
SELECT COUNT(*) FROM students;

-- Count students per department
SELECT department_id, COUNT(*) as student_count
FROM students
GROUP BY department_id;
```

### AVG
```sql
-- Average CGPA
SELECT AVG(cgpa) FROM students;

-- Average CGPA per department
SELECT 
    d.department_name,
    AVG(s.cgpa) as avg_cgpa
FROM departments d
JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id;
```

### MAX / MIN
```sql
-- Highest and lowest CGPA
SELECT MAX(cgpa), MIN(cgpa) FROM students;
```

### SUM
```sql
-- Total students across all departments
SELECT SUM(student_count) FROM 
    (SELECT COUNT(*) as student_count FROM students GROUP BY department_id) AS counts;
```

---

## 9. GROUP BY

**Purpose**: Group rows with same values

```sql
-- Students per semester
SELECT 
    semester,
    COUNT(*) as student_count
FROM students
GROUP BY semester
ORDER BY semester;
```

**Output**:
```
| semester | student_count |
|----------|---------------|
| 1        | 5             |
| 3        | 10            |
| 5        | 10            |
```

---

## 10. HAVING

**Purpose**: Filter groups (WHERE filters rows, HAVING filters groups)

```sql
-- Departments with more than 5 students
SELECT 
    department_id,
    COUNT(*) as student_count
FROM students
GROUP BY department_id
HAVING COUNT(*) > 5;
```

---

## 11. Subqueries

### Single-row Subquery
```sql
-- Student with highest CGPA
SELECT * FROM students
WHERE cgpa = (SELECT MAX(cgpa) FROM students);
```

### Multi-row Subquery
```sql
-- Students in departments with high average CGPA
SELECT * FROM students
WHERE department_id IN (
    SELECT department_id 
    FROM students 
    GROUP BY department_id 
    HAVING AVG(cgpa) > 8.5
);
```

### Correlated Subquery
```sql
-- Students with CGPA above their department average
SELECT s1.* FROM students s1
WHERE s1.cgpa > (
    SELECT AVG(s2.cgpa)
    FROM students s2
    WHERE s2.department_id = s1.department_id
);
```

---

## 12. ORDER BY

```sql
-- Sort by CGPA descending
SELECT * FROM students ORDER BY cgpa DESC;

-- Sort by multiple columns
SELECT * FROM students 
ORDER BY semester ASC, cgpa DESC;
```

---

## 13. LIKE Operator

```sql
-- Search students with 'a' in first name
SELECT * FROM students WHERE first_name LIKE '%a%';

-- USN starting with '1MS21CS'
SELECT * FROM students WHERE usn LIKE '1MS21CS%';
```

**Wildcards**:
- `%` - Any number of characters
- `_` - Exactly one character

---

## 14. Indexes

**Purpose**: Speed up data retrieval

**In our project**:
```sql
-- Automatically created on:
- PRIMARY KEY (student_id, department_id)
- UNIQUE constraints (usn, email, department_code)

-- Manually created on:
INDEX idx_semester (semester)
INDEX idx_department (department_id)
```

**Why**: Faster searching on USN, email, semester, etc.

---

## 15. Transactions (ACID Properties)

### Atomicity
All operations succeed or all fail

```sql
START TRANSACTION;
UPDATE students SET semester = semester + 1;
-- If error occurs
ROLLBACK;
-- If successful
COMMIT;
```

### Consistency
Database remains in valid state

**Example**: Foreign key ensures student can't reference non-existent department

### Isolation
Transactions don't interfere with each other

### Durability
Committed changes are permanent

---

## Real-World Examples from Our Project

### Example 1: Get Students with CGPA > 8.5
```sql
SELECT 
    s.usn,
    CONCAT(s.first_name, ' ', s.last_name) AS full_name,
    d.department_name,
    s.cgpa
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
WHERE s.cgpa > 8.5
ORDER BY s.cgpa DESC;
```

**Concepts used**: SELECT, INNER JOIN, WHERE, ORDER BY, CONCAT

### Example 2: Department Statistics
```sql
SELECT 
    d.department_name,
    COUNT(s.student_id) AS total_students,
    ROUND(AVG(s.cgpa), 2) AS avg_cgpa,
    MAX(s.cgpa) AS highest_cgpa,
    MIN(s.cgpa) AS lowest_cgpa
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id, d.department_name
ORDER BY avg_cgpa DESC;
```

**Concepts used**: LEFT JOIN, COUNT, AVG, MAX, MIN, GROUP BY, ORDER BY, ROUND

### Example 3: Students Admitted in 2021
```sql
SELECT 
    COUNT(*) as total_students,
    ROUND(AVG(cgpa), 2) as avg_cgpa
FROM students
WHERE admission_year = 2021;
```

**Concepts used**: COUNT, AVG, WHERE

---

## Common Viva Questions & Answers

**Q: Why use foreign keys?**  
A: To maintain referential integrity. Ensures students can only belong to valid departments. Prevents orphan records.

**Q: Difference between WHERE and HAVING?**  
A: WHERE filters rows before grouping. HAVING filters groups after GROUP BY.

**Q: Why normalize databases?**  
A: To eliminate redundancy, prevent update anomalies, and improve data integrity.

**Q: What is the difference between INNER JOIN and LEFT JOIN?**  
A: INNER JOIN returns only matching rows. LEFT JOIN returns all rows from left table plus matching rows from right.

**Q: Why use indexes?**  
A: To speed up queries. Like an index in a book - helps find data faster.

**Q: What happens if you try to delete a department with students?**  
A: The operation fails due to RESTRICT constraint on foreign key. This prevents orphaned student records.

---

## Key Statistics from Sample Data

- Total Students: 25
- Total Departments: 5
- Students per Department: 5 each
- Semester Distribution: 5 in Sem 1, 10 in Sem 3, 10 in Sem 5
- CGPA Range: 7.50 to 9.35

---

**For Demo**: Open `database/queries.sql` and run these queries in MySQL Workbench to demonstrate concepts.
