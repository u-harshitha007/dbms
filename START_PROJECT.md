# Start Project - Step by Step Guide

## ⚠️ IMPORTANT: Your tables already exist in MySQL!

You mentioned the students and departments tables already exist. This guide will connect to your existing database.

---

## Step 1: Verify Database (1 minute)

Open **MySQL Workbench** and run:

```sql
-- Check database exists
SHOW DATABASES LIKE 'student_management_db';

-- Use the database
USE student_management_db;

-- Verify tables exist
SHOW TABLES;

-- Check departments data
SELECT * FROM departments;

-- Check students data (if any)
SELECT * FROM students;

-- Verify foreign key relationship
SHOW CREATE TABLE students;
```

**Expected Result**: You should see `departments` and `students` tables, with the foreign key constraint visible.

---

## Step 2: Configure Backend (1 minute)

1. Open `backend/.env` file
2. **IMPORTANT**: Update your MySQL password

```env
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=YOUR_ACTUAL_MYSQL_PASSWORD_HERE
DB_NAME=student_management_db

APP_HOST=0.0.0.0
APP_PORT=8000
```

**Replace `YOUR_ACTUAL_MYSQL_PASSWORD_HERE` with your actual password!**

---

## Step 3: Test Backend Connection (2 minutes)

Open **PowerShell** in the project root directory:

```powershell
# Test connection
.\TEST_BACKEND.ps1
```

This will verify:
- ✓ Database connection works
- ✓ Tables exist
- ✓ Foreign keys are configured
- ✓ Sample data exists

**If test passes**, continue to Step 4.  
**If test fails**, check:
- MySQL service is running
- Password is correct in `.env`
- Database name is correct

---

## Step 4: Start Backend (2 minutes)

### First Time Setup:

```powershell
cd backend

# Create virtual environment (only needed once)
python -m venv venv

# Activate virtual environment
.\venv\Scripts\activate

# Install dependencies (only needed once)
pip install -r requirements.txt
```

### Start Backend Server:

```powershell
# Make sure you're in backend folder and venv is activated
# You should see (venv) in your prompt

cd app
uvicorn main:app --reload
```

**Expected Output**:
```
INFO:     Uvicorn running on http://127.0.0.1:8000
INFO:     Application startup complete.
```

**Test it**: Open http://localhost:8000/docs in your browser

---

## Step 5: Start Frontend (3 minutes)

Open a **NEW PowerShell window** (keep backend running):

### First Time Setup:

```powershell
cd frontend

# Install dependencies (only needed once - takes 2-3 minutes)
npm install
```

### Start Frontend Server:

```powershell
npm run dev
```

**Expected Output**:
```
  VITE v5.0.8  ready in 500 ms

  ➜  Local:   http://localhost:5173/
```

Browser should open automatically. If not, open http://localhost:5173

---

## Step 6: Test Department Dropdown (1 minute)

1. In the browser, click **"Add Student"** in the sidebar
2. Scroll to **"Academic Information"** section
3. Click the **"Department"** dropdown

**Expected Result**: 
- Dropdown should show "Loading departments..."
- Then show list of departments (CSE, ISE, ECE, AIDS, ME)

**If dropdown is empty**:

### Troubleshooting Steps:

#### A. Check Backend is Running
- Open http://localhost:8000/docs
- Should see Swagger API documentation

#### B. Check Departments Endpoint
- In Swagger docs, find `GET /api/departments/`
- Click "Try it out"
- Click "Execute"
- Should see list of departments in Response body

#### C. Check Browser Console
- Open browser DevTools (F12)
- Go to Console tab
- Look for errors (red text)
- Check Network tab for failed requests

#### D. Check CORS
- In browser console, if you see CORS error
- Verify backend main.py has correct CORS settings
- Should include: `allow_origins=["http://localhost:5173"]`

---

## Step 7: Test Student Registration (2 minutes)

Fill in the Add Student form:

```
Personal Information:
- USN: 1MS24CS999
- First Name: Test
- Last Name: Student
- Email: test.student@college.edu
- Phone: 9876543210
- Gender: Male
- Date of Birth: 2004-01-15

Academic Information:
- Department: Computer Science and Engineering (CSE)
- Semester: 1
- CGPA: 8.5
- Admission Year: 2024
- Address: Test Address, Bangalore
```

Click **"Add Student"**

**Expected Result**:
- Alert: "Student added successfully!"
- Redirected to Students page
- New student appears in the list

**Verify in MySQL**:
```sql
SELECT * FROM students ORDER BY created_at DESC LIMIT 1;
```

---

## Common Issues & Solutions

### Issue 1: "Failed to load departments"

**Cause**: Backend not running or wrong URL

**Solution**:
1. Check backend is running: http://localhost:8000
2. Check `frontend/src/services/api.js`:
   ```javascript
   const API_BASE_URL = 'http://localhost:8000/api';
   ```

### Issue 2: "Access denied for user"

**Cause**: Wrong MySQL password

**Solution**:
1. Open `backend/.env`
2. Update `DB_PASSWORD` with correct password
3. Restart backend server

### Issue 3: Dropdown shows "Loading..." forever

**Cause**: CORS or network issue

**Solution**:
1. Open browser console (F12)
2. Check Network tab
3. Look for `/api/departments/` request
4. Check if Status is 200 (success) or error
5. If CORS error, verify backend CORS settings

### Issue 4: "Department not found" when submitting

**Cause**: Department ID not matching

**Solution**:
1. Check department IDs in database:
   ```sql
   SELECT department_id, department_code FROM departments;
   ```
2. Verify dropdown values match these IDs

---

## Daily Workflow

### Starting Development:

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

### Stopping Development:
- Press `Ctrl+C` in both terminals

---

## Verifying Everything Works

### ✅ Checklist:

- [ ] MySQL service is running
- [ ] Database `student_management_db` exists
- [ ] Tables `departments` and `students` exist
- [ ] Backend starts without errors (http://localhost:8000)
- [ ] Frontend starts without errors (http://localhost:5173)
- [ ] Can see Dashboard with statistics
- [ ] Department dropdown loads in Add Student page
- [ ] Can add a new student
- [ ] New student appears in Students list
- [ ] New student is in MySQL database

---

## Quick Test Commands

### Test Backend API:
```powershell
# PowerShell
Invoke-RestMethod -Uri "http://localhost:8000/api/departments/" -Method GET
```

### Test MySQL Connection:
```sql
-- MySQL Workbench
USE student_management_db;
SELECT 
    d.department_name,
    COUNT(s.student_id) as student_count
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id;
```

---

## Debug Mode

### Enable Backend Debug Logs:

In `backend/app/routes/departments.py`, the DEBUG logs are already enabled:
```python
print(f"[DEBUG] Fetched {len(departments)} departments")
```

Watch backend terminal for these logs when you load the page.

### Enable Frontend Debug Logs:

In browser console (F12), you'll see:
```
Fetching departments from API...
Departments response: [...]
```

---

## URLs Reference

| Service         | URL                              |
|-----------------|----------------------------------|
| Frontend        | http://localhost:5173            |
| Backend API     | http://localhost:8000            |
| Swagger Docs    | http://localhost:8000/docs       |
| Test Dept API   | http://localhost:8000/api/departments/ |

---

## Need More Help?

1. Run the test script: `.\TEST_BACKEND.ps1`
2. Check both terminal outputs for errors
3. Check browser console for errors
4. Verify MySQL tables: `SHOW TABLES;`
5. Verify data exists: `SELECT * FROM departments;`

---

**Next**: After everything works, try these:
- Add multiple students
- Search students
- Filter by department
- Edit a student
- View student profile
- Check dashboard statistics

---

**Setup Time**: ~10 minutes (most time is `npm install`)
