# Student Record Management System

A complete full-stack web application for managing student records in a college/university environment. Built with React, FastAPI, and MySQL.

---

## Table of Contents

1. [Project Introduction](#project-introduction)
2. [Problem Statement](#problem-statement)
3. [Project Objectives](#project-objectives)
4. [Technology Stack](#technology-stack)
5. [System Architecture](#system-architecture)
6. [Database Design](#database-design)
7. [Features](#features)
8. [Installation Guide](#installation-guide)
9. [API Documentation](#api-documentation)
10. [SQL Concepts Demonstrated](#sql-concepts-demonstrated)
11. [Screenshots](#screenshots)

---

## Project Introduction

The Student Record Management System is a comprehensive web-based application designed to streamline the management of student information in educational institutions. It provides administrators with an efficient platform to register students, manage academic records, track departmental statistics, and generate insightful analytics.

This project demonstrates core Database Management System (DBMS) concepts including:
- Relational database design
- Database normalization (up to 3NF)
- CRUD operations
- SQL joins and aggregations
- Foreign key relationships
- Data integrity constraints

---

## Problem Statement

Educational institutions handle large volumes of student data including personal information, academic records, and departmental affiliations. Manual or inefficient management systems lead to:

- **Data Inconsistency**: Duplicate or conflicting student records
- **Time Wastage**: Manual processes for registration and record updates
- **Poor Accessibility**: Difficulty in quickly retrieving student information
- **Limited Analytics**: Inability to generate department-wise or semester-wise statistics
- **Scalability Issues**: Growing student population overwhelms existing systems

**Solution**: A centralized, database-driven web application that automates student record management, ensures data integrity through constraints, and provides real-time analytics.

---

## Project Objectives

1. **Design a normalized relational database** to store student and department information
2. **Implement complete CRUD operations** for students and departments
3. **Demonstrate SQL concepts** including joins, aggregations, and constraints
4. **Provide a professional user interface** for administrators
5. **Enable efficient search and filtering** capabilities
6. **Generate real-time analytics** and statistics
7. **Ensure data integrity** through database constraints and validations
8. **Create a scalable architecture** that can handle growing data volumes

---

## Technology Stack

### Frontend
- **React.js** - UI library for building interactive user interfaces
- **Vite** - Fast development build tool
- **React Router** - Client-side routing
- **Axios** - HTTP client for API calls
- **Lucide React** - Icon library
- **CSS3** - Styling with custom dark theme

### Backend
- **Python 3.x** - Programming language
- **FastAPI** - Modern web framework for building APIs
- **SQLAlchemy** - ORM for database operations
- **Pydantic** - Data validation using Python type annotations
- **Uvicorn** - ASGI web server

### Database
- **MySQL** - Relational database management system
- **MySQL Workbench** - Database design and administration tool

### Development Tools
- **Git** - Version control
- **npm** - Package manager for frontend
- **pip** - Package manager for backend
- **Virtual Environment** - Python dependency isolation

---

## System Architecture

```
┌─────────────────┐
│   React Frontend │  (Port 5173)
│   - User Interface
│   - Form Validation
│   - API Calls
└────────┬────────┘
         │
         │ HTTP/REST API
         │
┌────────▼────────┐
│  FastAPI Backend │  (Port 8000)
│  - API Endpoints
│  - Business Logic
│  - Data Validation
└────────┬────────┘
         │
         │ SQLAlchemy ORM
         │
┌────────▼────────┐
│  MySQL Database  │  (Port 3306)
│  - Data Storage
│  - Constraints
│  - Relationships
└─────────────────┘
```

**Data Flow**:
1. User interacts with React frontend
2. Frontend sends HTTP requests to FastAPI backend
3. Backend validates data using Pydantic schemas
4. SQLAlchemy ORM translates operations to SQL queries
5. MySQL executes queries and returns results
6. Backend formats response and sends to frontend
7. Frontend displays data to user

---

## Database Design

### Entity-Relationship Diagram

```mermaid
erDiagram
    DEPARTMENTS ||--o{ STUDENTS : contains
    
    DEPARTMENTS {
        int department_id PK
        varchar department_name
        varchar department_code UK
        timestamp created_at
    }
    
    STUDENTS {
        int student_id PK
        varchar usn UK
        varchar first_name
        varchar last_name
        varchar email UK
        varchar phone
        enum gender
        date date_of_birth
        int department_id FK
        int semester
        decimal cgpa
        int admission_year
        text address
        timestamp created_at
        timestamp updated_at
    }
```

### Table: departments

| Column           | Type         | Constraints                  | Description                    |
|------------------|--------------|------------------------------|--------------------------------|
| department_id    | INT          | PRIMARY KEY, AUTO_INCREMENT  | Unique department identifier   |
| department_name  | VARCHAR(100) | NOT NULL                     | Full department name           |
| department_code  | VARCHAR(20)  | UNIQUE, NOT NULL             | Short department code          |
| created_at       | TIMESTAMP    | DEFAULT CURRENT_TIMESTAMP    | Record creation timestamp      |

**Indexes**: 
- Primary key on `department_id`
- Unique index on `department_code`

### Table: students

| Column          | Type         | Constraints                              | Description                    |
|-----------------|--------------|------------------------------------------|--------------------------------|
| student_id      | INT          | PRIMARY KEY, AUTO_INCREMENT              | Unique student identifier      |
| usn             | VARCHAR(30)  | UNIQUE, NOT NULL                         | University Seat Number         |
| first_name      | VARCHAR(50)  | NOT NULL                                 | Student's first name           |
| last_name       | VARCHAR(50)  | NOT NULL                                 | Student's last name            |
| email           | VARCHAR(100) | UNIQUE, NOT NULL                         | Student email address          |
| phone           | VARCHAR(15)  | NULL                                     | Contact phone number           |
| gender          | ENUM         | ('Male', 'Female', 'Other')              | Student gender                 |
| date_of_birth   | DATE         | NULL                                     | Date of birth                  |
| department_id   | INT          | FOREIGN KEY (departments), NOT NULL      | Reference to department        |
| semester        | INT          | CHECK (1-8), NOT NULL                    | Current semester               |
| cgpa            | DECIMAL(3,2) | CHECK (0-10), DEFAULT 0.00               | Cumulative GPA                 |
| admission_year  | INT          | CHECK (2000-2100), NOT NULL              | Year of admission              |
| address         | TEXT         | NULL                                     | Complete address               |
| created_at      | TIMESTAMP    | DEFAULT CURRENT_TIMESTAMP                | Record creation timestamp      |
| updated_at      | TIMESTAMP    | ON UPDATE CURRENT_TIMESTAMP              | Last update timestamp          |

**Indexes**:
- Primary key on `student_id`
- Unique indexes on `usn` and `email`
- Foreign key index on `department_id`
- Indexes on `semester`, `admission_year` for faster filtering

**Relationships**:
- **One-to-Many**: One department can have many students
- **Foreign Key**: `students.department_id` → `departments.department_id`
- **On Delete**: RESTRICT (cannot delete department with students)
- **On Update**: CASCADE (updates propagate to related records)

---

## Database Normalization

### First Normal Form (1NF)
✅ All attributes contain atomic (indivisible) values  
✅ No repeating groups  
✅ Each column contains values of a single type

### Second Normal Form (2NF)
✅ Satisfies 1NF  
✅ No partial dependencies (all non-key attributes fully depend on primary key)  
✅ Student attributes depend entirely on `student_id`  
✅ Department attributes depend entirely on `department_id`

### Third Normal Form (3NF)
✅ Satisfies 2NF  
✅ No transitive dependencies  
✅ Department information separated into `departments` table  
✅ Student table stores only `department_id` (not `department_name`)  
✅ This eliminates redundancy and update anomalies

**Example of 3NF Design**:
- ❌ BAD: Storing `department_name` in students table (creates redundancy)
- ✅ GOOD: Storing `department_id` and joining with departments table

---

## Features

### 1. Dashboard
- Display total students, departments, average CGPA, and yearly admissions
- Show recently added students
- Department-wise student count and average CGPA
- Semester distribution visualization
- Quick access to add student functionality

### 2. Student Management
- **View Students**: Paginated table with all student records
- **Search**: Search by name, USN, or email
- **Filter**: Filter by department and semester
- **Add Student**: Complete registration form with validation
- **Edit Student**: Update existing student information
- **Delete Student**: Remove student records with confirmation
- **View Profile**: Detailed student profile page

### 3. Department Management
- View all departments with student count
- Add new departments
- Edit department information
- Delete departments (only if no students exist)
- Prevents duplicate department codes

### 4. Analytics
- Department performance comparison
- Student distribution across semesters
- Average CGPA by department
- Real-time statistics from database

### 5. Data Validation
- USN uniqueness check
- Email format and uniqueness validation
- CGPA range validation (0-10)
- Semester range validation (1-8)
- Required field enforcement
- Foreign key integrity

---

## Installation Guide

### Prerequisites

Before starting, ensure you have the following installed:

- **MySQL Server** (version 8.0 or higher)
- **MySQL Workbench** (for database management)
- **Python** (version 3.8 or higher)
- **Node.js** (version 16 or higher)
- **npm** (comes with Node.js)
- **Git** (optional, for version control)

### Step 1: Database Setup

#### 1.1 Create Database

Open MySQL Workbench and execute the following:

```sql
CREATE DATABASE student_management_db;
```

#### 1.2 Execute Schema

Navigate to `database/schema.sql` and execute the entire script in MySQL Workbench.

This will create:
- `departments` table
- `students` table
- All constraints and indexes

#### 1.3 Insert Sample Data

Execute `database/sample_data.sql` to populate the database with:
- 5 departments
- 25 sample students

#### 1.4 Verify Installation

```sql
USE student_management_db;

-- Check tables
SHOW TABLES;

-- Count records
SELECT 'Departments' as Table_Name, COUNT(*) as Count FROM departments
UNION ALL
SELECT 'Students', COUNT(*) FROM students;
```

### Step 2: Backend Setup

#### 2.1 Navigate to Backend Directory

```powershell
cd backend
```

#### 2.2 Create Virtual Environment

```powershell
python -m venv venv
```

#### 2.3 Activate Virtual Environment

```powershell
.\venv\Scripts\activate
```

#### 2.4 Install Dependencies

```powershell
pip install -r requirements.txt
```

#### 2.5 Configure Database Connection

Create a `.env` file in the `backend` directory:

```powershell
copy .env.example .env
```

Edit `.env` and update with your MySQL credentials:

```env
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_mysql_password
DB_NAME=student_management_db

APP_HOST=0.0.0.0
APP_PORT=8000
```

#### 2.6 Start Backend Server

```powershell
cd app
uvicorn main:app --reload
```

Backend will start at `http://localhost:8000`

Verify by visiting: `http://localhost:8000/docs` (Swagger API documentation)

### Step 3: Frontend Setup

#### 3.1 Navigate to Frontend Directory

Open a **new terminal window** and run:

```powershell
cd frontend
```

#### 3.2 Install Dependencies

```powershell
npm install
```

This will install:
- React
- React Router
- Axios
- Lucide React
- Vite

#### 3.3 Start Frontend Development Server

```powershell
npm run dev
```

Frontend will start at `http://localhost:5173`

The application will automatically open in your default browser.

### Step 4: Verify Installation

1. Open `http://localhost:5173` in your browser
2. You should see the Dashboard with statistics
3. Navigate to Students page to view sample records
4. Test adding a new student
5. Test searching and filtering

---

## API Documentation

The FastAPI backend provides automatic API documentation at:
- **Swagger UI**: `http://localhost:8000/docs`
- **ReDoc**: `http://localhost:8000/redoc`

### Base URL
```
http://localhost:8000/api
```

### Student Endpoints

#### Get All Students
```http
GET /students/
```

**Query Parameters**:
- `skip` (int): Number of records to skip (pagination)
- `limit` (int): Maximum records to return (default: 20)
- `search` (string): Search by name, USN, or email
- `department_id` (int): Filter by department
- `semester` (int): Filter by semester

**Response**:
```json
{
  "total": 25,
  "students": [...],
  "page": 1,
  "page_size": 20,
  "total_pages": 2
}
```

#### Get Single Student
```http
GET /students/{student_id}
```

#### Create Student
```http
POST /students/
```

**Request Body**:
```json
{
  "usn": "1MS21CS001",
  "first_name": "John",
  "last_name": "Doe",
  "email": "john.doe@college.edu",
  "phone": "9876543210",
  "gender": "Male",
  "date_of_birth": "2003-05-15",
  "department_id": 1,
  "semester": 5,
  "cgpa": 8.75,
  "admission_year": 2021,
  "address": "123 Main St, Bangalore"
}
```

#### Update Student
```http
PUT /students/{student_id}
```

#### Delete Student
```http
DELETE /students/{student_id}
```

### Department Endpoints

#### Get All Departments
```http
GET /departments/
```

#### Create Department
```http
POST /departments/
```

**Request Body**:
```json
{
  "department_name": "Computer Science and Engineering",
  "department_code": "CSE"
}
```

### Dashboard Endpoints

#### Get Dashboard Statistics
```http
GET /dashboard/stats
```

**Response**:
```json
{
  "total_students": 25,
  "total_departments": 5,
  "average_cgpa": 8.42,
  "students_this_year": 0
}
```

#### Get Department Statistics
```http
GET /dashboard/department-stats
```

#### Get Semester Statistics
```http
GET /dashboard/semester-stats
```

---

## SQL Concepts Demonstrated

### 1. Data Definition Language (DDL)

```sql
-- CREATE TABLE
CREATE TABLE students (...);

-- ALTER TABLE
ALTER TABLE students ADD CONSTRAINT fk_department ...;

-- DROP TABLE
DROP TABLE IF EXISTS students;
```

### 2. Data Manipulation Language (DML)

```sql
-- INSERT
INSERT INTO students (usn, first_name, ...) VALUES (...);

-- UPDATE
UPDATE students SET cgpa = 9.5 WHERE student_id = 1;

-- DELETE
DELETE FROM students WHERE student_id = 999;

-- SELECT
SELECT * FROM students WHERE semester = 5;
```

### 3. INNER JOIN

```sql
-- Display students with department names
SELECT 
    s.usn,
    CONCAT(s.first_name, ' ', s.last_name) AS full_name,
    d.department_name,
    s.cgpa
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id;
```

### 4. LEFT JOIN

```sql
-- Show all departments even if they have no students
SELECT 
    d.department_name,
    COUNT(s.student_id) AS student_count
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id;
```

### 5. Aggregate Functions

```sql
-- COUNT
SELECT COUNT(*) FROM students;

-- AVG
SELECT AVG(cgpa) FROM students;

-- MAX/MIN
SELECT MAX(cgpa), MIN(cgpa) FROM students;

-- SUM
SELECT SUM(student_count) FROM ...;
```

### 6. GROUP BY

```sql
-- Count students per department
SELECT 
    d.department_name,
    COUNT(s.student_id) AS student_count
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id;
```

### 7. HAVING Clause

```sql
-- Departments with average CGPA > 8.0
SELECT 
    d.department_name,
    AVG(s.cgpa) AS avg_cgpa
FROM departments d
JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id
HAVING AVG(s.cgpa) > 8.0;
```

### 8. Subqueries

```sql
-- Student with highest CGPA
SELECT * FROM students 
WHERE cgpa = (SELECT MAX(cgpa) FROM students);

-- Students above department average
SELECT * FROM students s
WHERE s.cgpa > (
    SELECT AVG(cgpa) 
    FROM students 
    WHERE department_id = s.department_id
);
```

### 9. LIKE Operator

```sql
-- Search students by name
SELECT * FROM students 
WHERE first_name LIKE '%John%' OR last_name LIKE '%John%';
```

### 10. ORDER BY

```sql
-- Students ordered by CGPA
SELECT * FROM students ORDER BY cgpa DESC;
```

### 11. Constraints

```sql
-- PRIMARY KEY
department_id INT PRIMARY KEY AUTO_INCREMENT

-- FOREIGN KEY
FOREIGN KEY (department_id) REFERENCES departments(department_id)

-- UNIQUE
usn VARCHAR(30) UNIQUE NOT NULL

-- CHECK
CONSTRAINT chk_cgpa CHECK (cgpa BETWEEN 0.00 AND 10.00)

-- NOT NULL
first_name VARCHAR(50) NOT NULL

-- DEFAULT
cgpa DECIMAL(3,2) DEFAULT 0.00
```

---

## Running the Application

### Starting All Services

**Terminal 1 - Database**:
MySQL should be running as a service.

**Terminal 2 - Backend**:
```powershell
cd backend
.\venv\Scripts\activate
cd app
uvicorn main:app --reload
```

**Terminal 3 - Frontend**:
```powershell
cd frontend
npm run dev
```

### Accessing the Application

- **Frontend**: http://localhost:5173
- **Backend API**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs

---

## Testing Guide

### 1. Test Student CRUD Operations

1. **Create**: Add a new student via "Add Student" page
2. **Read**: View student in list and individual profile
3. **Update**: Edit student details
4. **Delete**: Remove student record
5. **Verify**: Check that changes persist after page refresh

### 2. Test Validation

1. Try adding student with duplicate USN (should fail)
2. Try adding student with invalid email (should fail)
3. Try adding student with CGPA > 10 (should fail)
4. Try adding student without required fields (should fail)

### 3. Test Search and Filter

1. Search by student name
2. Search by USN
3. Filter by department
4. Filter by semester
5. Combine filters

### 4. Test Department Management

1. Add a new department
2. Try adding duplicate department code (should fail)
3. Edit department information
4. Try deleting department with students (should fail)

### 5. Test Dashboard Statistics

1. Verify total counts match database
2. Check average CGPA calculation
3. Verify department statistics
4. Check semester distribution

---

## Project Structure

```
student-record-system/
│
├── backend/
│   ├── app/
│   │   ├── routes/
│   │   │   ├── students.py          # Student API routes
│   │   │   ├── departments.py       # Department API routes
│   │   │   └── dashboard.py         # Dashboard API routes
│   │   ├── main.py                  # FastAPI application entry point
│   │   ├── database.py              # Database configuration
│   │   ├── models.py                # SQLAlchemy ORM models
│   │   ├── schemas.py               # Pydantic validation schemas
│   │   └── crud.py                  # Database operations
│   ├── requirements.txt             # Python dependencies
│   └── .env.example                 # Environment variables template
│
├── frontend/
│   ├── src/
│   │   ├── components/              # Reusable React components
│   │   ├── pages/
│   │   │   ├── Dashboard.jsx        # Dashboard page
│   │   │   ├── Students.jsx         # Student list page
│   │   │   ├── AddStudent.jsx       # Add student form
│   │   │   ├── StudentProfile.jsx   # Student detail page
│   │   │   ├── EditStudent.jsx      # Edit student form
│   │   │   ├── Departments.jsx      # Departments page
│   │   │   └── Analytics.jsx        # Analytics page
│   │   ├── layouts/
│   │   │   ├── MainLayout.jsx       # Main application layout
│   │   │   └── MainLayout.css       # Layout styles
│   │   ├── services/
│   │   │   └── api.js               # API service layer
│   │   ├── styles/
│   │   │   └── global.css           # Global styles
│   │   ├── App.jsx                  # Main App component
│   │   └── main.jsx                 # React entry point
│   ├── index.html                   # HTML template
│   ├── package.json                 # Node dependencies
│   └── vite.config.js               # Vite configuration
│
├── database/
│   ├── schema.sql                   # Database schema creation
│   ├── sample_data.sql              # Sample data insertion
│   └── queries.sql                  # SQL query examples
│
└── README.md                        # Project documentation
```

---

## Troubleshooting

### Backend Issues

**Error: "Access denied for user"**
- Check MySQL credentials in `.env` file
- Ensure MySQL server is running
- Verify user has permissions on database

**Error: "No module named 'fastapi'"**
- Activate virtual environment: `.\venv\Scripts\activate`
- Reinstall dependencies: `pip install -r requirements.txt`

**Error: "Port 8000 already in use"**
- Change port in `.env` file
- Or kill process using port 8000

### Frontend Issues

**Error: "npm command not found"**
- Install Node.js from nodejs.org
- Restart terminal after installation

**Error: "Cannot connect to backend"**
- Ensure backend is running on port 8000
- Check API base URL in `frontend/src/services/api.js`

**Error: "Module not found"**
- Delete `node_modules` folder
- Run `npm install` again

### Database Issues

**Error: "Table doesn't exist"**
- Ensure you executed `schema.sql` script
- Check you're using correct database: `USE student_management_db;`

**Error: "Duplicate entry for key"**
- USN or email already exists
- Check constraints in database

---

## Future Enhancements

1. **Authentication & Authorization**
   - User login system
   - Role-based access control
   - Student vs Admin portals

2. **Advanced Features**
   - Course management
   - Attendance tracking
   - Grade management
   - Fee management
   - Report generation (PDF export)

3. **UI Enhancements**
   - Charts and graphs
   - Data export (Excel, CSV)
   - Print functionality
   - Responsive mobile design improvements

4. **Performance Optimization**
   - Database query optimization
   - Caching mechanism
   - Lazy loading
   - Pagination improvements

---

## Screenshots

> Add screenshots of your application here after deployment:
> - Dashboard
> - Student List
> - Add Student Form
> - Student Profile
> - Departments Page
> - Analytics Page

---

## Contributors

- **Your Name** - Developer

---

## License

This project is created for educational purposes as part of DBMS mini project.

---

## Acknowledgments

- MySQL Documentation
- FastAPI Documentation
- React Documentation
- SQLAlchemy Documentation

---

## Contact

For any queries regarding this project, please contact:
- Email: your.email@example.com
- GitHub: your-github-username

---

**Last Updated**: December 2026
