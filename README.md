# Student Record Management System

A complete full-stack web application for managing student records in a college/university environment. Built with React, FastAPI, and MySQL.

---

## Introduction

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
