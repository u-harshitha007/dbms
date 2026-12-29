# Quick Setup Guide - Student Record Management System

## Prerequisites Checklist

- [ ] MySQL Server installed (version 8.0+)
- [ ] MySQL Workbench installed
- [ ] Python installed (version 3.8+)
- [ ] Node.js installed (version 16+)
- [ ] npm installed (comes with Node.js)

---

## Setup Steps (Windows)

### 1. Database Setup (5 minutes)

Open MySQL Workbench and execute these commands in order:

```sql
-- Step 1: Create Database
CREATE DATABASE student_management_db;

-- Step 2: Select Database
USE student_management_db;
```

Then:
1. Open `database/schema.sql` in MySQL Workbench
2. Click ⚡ Execute button
3. Open `database/sample_data.sql`
4. Click ⚡ Execute button

Verify:
```sql
SELECT COUNT(*) FROM students;  -- Should return 25
SELECT COUNT(*) FROM departments;  -- Should return 5
```

### 2. Backend Setup (3 minutes)

Open PowerShell in project directory:

```powershell
# Navigate to backend
cd backend

# Create virtual environment
python -m venv venv

# Activate virtual environment
.\venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Configure database (IMPORTANT!)
# Edit backend\.env file and set your MySQL password
# DB_PASSWORD=your_actual_password

# Start backend server
cd app
uvicorn main:app --reload
```

✅ Backend running at: http://localhost:8000  
✅ API Docs at: http://localhost:8000/docs

### 3. Frontend Setup (3 minutes)

Open NEW PowerShell window in project directory:

```powershell
# Navigate to frontend
cd frontend

# Install dependencies (this takes 2-3 minutes)
npm install

# Start development server
npm run dev
```

✅ Frontend running at: http://localhost:5173  
✅ Browser should open automatically

---

## Verification Checklist

After setup, verify these work:

- [ ] Can see Dashboard with statistics
- [ ] Can view student list (25 sample students)
- [ ] Can add a new student
- [ ] Can search students
- [ ] Can filter by department
- [ ] Can view student profile
- [ ] Can edit student
- [ ] Can delete student
- [ ] Can view departments
- [ ] All data persists after page refresh

---

## Common Issues & Solutions

### ❌ "Access denied for user"
**Solution**: Update `backend\.env` with correct MySQL password

### ❌ Backend won't start
**Solution**: 
1. Make sure virtual environment is activated (you should see `(venv)` in terminal)
2. Run: `pip install -r requirements.txt` again

### ❌ Frontend shows "Network Error"
**Solution**: 
1. Ensure backend is running on port 8000
2. Check http://localhost:8000 in browser - should show API info

### ❌ "npm command not found"
**Solution**: Install Node.js from https://nodejs.org/

### ❌ Database connection failed
**Solution**: 
1. Ensure MySQL service is running
2. Check credentials in `backend\.env`
3. Verify database exists: `SHOW DATABASES;`

---

## Daily Development Workflow

### Starting the Application

**Terminal 1 - Backend**:
```powershell
cd backend
.\venv\Scripts\activate
cd app
uvicorn main:app --reload
```

**Terminal 2 - Frontend**:
```powershell
cd frontend
npm run dev
```

### Stopping the Application

Press `Ctrl+C` in both terminals

---

## Important URLs

| Service         | URL                              |
|-----------------|----------------------------------|
| Frontend        | http://localhost:5173            |
| Backend API     | http://localhost:8000            |
| API Docs        | http://localhost:8000/docs       |
| Redoc           | http://localhost:8000/redoc      |

---

## Database Credentials

Default settings in `backend\.env`:

```
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=[YOUR_PASSWORD]
DB_NAME=student_management_db
```

**⚠️ IMPORTANT**: Update `DB_PASSWORD` with your actual MySQL password!

---

## Project Structure Quick Reference

```
student-record-system/
├── backend/           # FastAPI backend
│   ├── app/          # Application code
│   │   ├── routes/   # API endpoints
│   │   ├── main.py   # Main app file
│   │   └── ...
│   ├── .env          # Database credentials (UPDATE THIS!)
│   └── requirements.txt
│
├── frontend/         # React frontend
│   ├── src/
│   │   ├── pages/    # Page components
│   │   ├── services/ # API calls
│   │   └── ...
│   └── package.json
│
├── database/         # SQL scripts
│   ├── schema.sql    # Create tables
│   ├── sample_data.sql  # Insert data
│   └── queries.sql   # Example queries
│
└── README.md         # Full documentation
```

---

## Testing Your Setup

### Test 1: Backend API
1. Open browser: http://localhost:8000/docs
2. Try GET /api/students/ endpoint
3. Should see list of students

### Test 2: Frontend
1. Open browser: http://localhost:5173
2. Should see Dashboard with statistics
3. Click "Students" - should see 25 sample students

### Test 3: Add Student
1. Click "Add Student"
2. Fill form with test data
3. Submit
4. Verify student appears in list

### Test 4: Database Persistence
1. Add a new student
2. Refresh browser (F5)
3. Student should still be there
4. Check in MySQL Workbench:
   ```sql
   SELECT * FROM students ORDER BY created_at DESC LIMIT 1;
   ```

---

## For DBMS Viva/Demo

### Key Points to Explain

1. **Database Design**
   - Show ER diagram in README
   - Explain relationships (One-to-Many)
   - Explain normalization (3NF)

2. **SQL Concepts**
   - Open `database/queries.sql`
   - Demonstrate JOINs, GROUP BY, aggregations
   - Show constraints and foreign keys

3. **CRUD Operations**
   - Create: Add student
   - Read: View students
   - Update: Edit student
   - Delete: Remove student

4. **Features**
   - Show search and filter
   - Show dashboard statistics
   - Show department management
   - Show analytics

---

## Backup & Export

### Export Database
```sql
-- In MySQL Workbench
-- Server > Data Export
-- Select student_management_db
-- Export to Self-Contained File
```

### Backup Project
```powershell
# Create zip of entire project
# Exclude: node_modules/, venv/, __pycache__/
```

---

## Need Help?

1. Check **README.md** for detailed documentation
2. Check **database/queries.sql** for SQL examples
3. Visit http://localhost:8000/docs for API documentation
4. Check console/terminal for error messages

---

**Setup Time**: ~15 minutes (including npm install)  
**Last Updated**: December 2026
