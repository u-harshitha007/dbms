# Troubleshooting Guide - Department Dropdown Issue

## Problem: "Select dept is not working"

This guide will help you fix the department dropdown in the Add Student form.

---

## Quick Diagnosis

### Step 1: Is Backend Running?

Open browser: **http://localhost:8000**

✅ **Should see**: 
```json
{
  "message": "Student Record Management System API",
  "version": "1.0.0",
  "documentation": "/docs"
}
```

❌ **If not**: Backend is not running. Go to [Start Backend](#start-backend)

---

### Step 2: Does API Return Departments?

Open browser: **http://localhost:8000/api/departments/**

✅ **Should see**: JSON array with departments
```json
[
  {
    "department_id": 1,
    "department_name": "Computer Science and Engineering",
    "department_code": "CSE",
    "student_count": 0
  },
  ...
]
```

❌ **If error**: Go to [Fix Backend](#fix-backend-connection)

---

### Step 3: Check Browser Console

1. Open your app: http://localhost:5173
2. Click "Add Student"
3. Press **F12** to open DevTools
4. Go to **Console** tab

Look for:
- ✅ "Fetching departments from API..."
- ✅ "Departments response: [...]"
- ❌ Any errors in red

---

## Common Issues & Solutions

### Issue 1: Backend Not Running

**Symptoms**:
- http://localhost:8000 doesn't load
- Console shows "Network Error"

**Solution**:

```powershell
cd backend
.\venv\Scripts\activate
cd app
uvicorn main:app --reload
```

**Verify**: Visit http://localhost:8000/docs

---

### Issue 2: Database Connection Failed

**Symptoms**:
- Backend starts but API returns errors
- Console shows "Failed to fetch departments"

**Solution**:

1. **Check MySQL is running**:
   - Open MySQL Workbench
   - Try connecting to localhost

2. **Check password in `.env`**:
   ```powershell
   # Open .env file
   notepad backend\.env
   ```
   
   Verify:
   ```env
   DB_HOST=localhost
   DB_PORT=3306
   DB_USER=root
   DB_PASSWORD=YOUR_ACTUAL_PASSWORD  ← Check this!
   DB_NAME=student_management_db
   ```

3. **Restart backend** after changing .env:
   - Press Ctrl+C in backend terminal
   - Run: `uvicorn main:app --reload`

---

### Issue 3: No Departments in Database

**Symptoms**:
- API returns empty array: `[]`
- Dropdown shows "No departments available"

**Solution**:

Run in MySQL Workbench:

```sql
USE student_management_db;

-- Check departments
SELECT * FROM departments;

-- If empty, insert departments
INSERT INTO departments (department_name, department_code) VALUES
('Computer Science and Engineering', 'CSE'),
('Information Science and Engineering', 'ISE'),
('Electronics and Communication Engineering', 'ECE'),
('Artificial Intelligence and Data Science', 'AIDS'),
('Mechanical Engineering', 'ME');

-- Verify
SELECT * FROM departments;
```

---

### Issue 4: CORS Error

**Symptoms**:
- Browser console shows: "Access to fetch... has been blocked by CORS policy"

**Solution**:

1. Check `backend/app/main.py` has:
   ```python
   app.add_middleware(
       CORSMiddleware,
       allow_origins=["http://localhost:5173"],
       allow_credentials=True,
       allow_methods=["*"],
       allow_headers=["*"],
   )
   ```

2. Restart backend

---

### Issue 5: Wrong API URL

**Symptoms**:
- Console shows "404 Not Found"
- Request goes to wrong URL

**Solution**:

Check `frontend/src/services/api.js`:

```javascript
const API_BASE_URL = 'http://localhost:8000/api';  // ← Should be this
```

If changed, restart frontend:
```powershell
# In frontend terminal
# Press Ctrl+C
npm run dev
```

---

## Step-by-Step Fix Process

### 1. Verify Database

```sql
-- In MySQL Workbench
USE student_management_db;

-- Check tables exist
SHOW TABLES;

-- Should see: departments, students

-- Check departments have data
SELECT * FROM departments;

-- Should see 5 departments (CSE, ISE, ECE, AIDS, ME)
```

**If tables missing**: Run `database/schema.sql`  
**If departments missing**: Run inserts from `database/sample_data.sql`

---

### 2. Test Backend Connection

```powershell
# In project root
.\TEST_BACKEND.ps1
```

This will show:
- ✓ Database connection successful
- ✓ Connected to database: student_management_db
- ✓ Tables found: departments, students
- ✓ Departments count: 5
- ✓ Foreign key found

**If any ✗ or ❌**: Fix the reported issue

---

### 3. Start Backend

```powershell
cd backend
.\venv\Scripts\activate
cd app
uvicorn main:app --reload
```

**Watch for**:
```
INFO:     Uvicorn running on http://127.0.0.1:8000
INFO:     Application startup complete.
```

**Test**: Open http://localhost:8000/docs

---

### 4. Test Department API Directly

In Swagger docs (http://localhost:8000/docs):

1. Find **GET /api/departments/**
2. Click **"Try it out"**
3. Click **"Execute"**

**Expected Response**:
```json
[
  {
    "department_id": 1,
    "department_name": "Computer Science and Engineering",
    "department_code": "CSE",
    "student_count": 0
  },
  ...
]
```

---

### 5. Start Frontend

**New terminal window**:

```powershell
cd frontend
npm run dev
```

**Wait for**:
```
Local: http://localhost:5173/
```

---

### 6. Test in Browser

1. Open http://localhost:5173
2. Click "Add Student" in sidebar
3. Scroll to "Academic Information"
4. Click "Department" dropdown

**Should see**:
- Brief "Loading departments..." 
- Then list of 5 departments

---

## Debug Mode

### Enable Detailed Logging

**Backend** - Already enabled in `routes/departments.py`:
```python
print(f"[DEBUG] Fetched {len(departments)} departments")
```

Watch backend terminal when you load the page.

**Frontend** - Already enabled in `AddStudent.jsx`:
```javascript
console.log('Fetching departments from API...');
console.log('Departments response:', response.data);
```

Watch browser console (F12 → Console tab).

---

## Manual Testing Steps

### Test 1: Direct API Call

```powershell
# PowerShell
Invoke-RestMethod -Uri "http://localhost:8000/api/departments/" -Method GET
```

Should return departments JSON.

---

### Test 2: Browser Network Tab

1. Open http://localhost:5173/add-student
2. Press F12 → Network tab
3. Look for request to `departments`
4. Click on it
5. Check:
   - **Status**: Should be 200
   - **Response**: Should show departments JSON

---

### Test 3: SQL Query

```sql
-- In MySQL Workbench
USE student_management_db;

-- Exact query the backend runs
SELECT 
    d.department_id,
    d.department_name,
    d.department_code,
    COUNT(s.student_id) as student_count
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id, d.department_name, d.department_code;
```

Should return 5 rows.

---

## Still Not Working?

### Check These Files:

1. **Backend .env**:
   ```powershell
   cat backend\.env
   ```
   Verify password is correct

2. **API Service**:
   ```powershell
   cat frontend\src\services\api.js
   ```
   Verify: `const API_BASE_URL = 'http://localhost:8000/api';`

3. **Main FastAPI file**:
   ```powershell
   cat backend\app\main.py
   ```
   Verify CORS includes `"http://localhost:5173"`

---

## Complete Reset (Last Resort)

### 1. Stop Everything
- Press Ctrl+C in both terminals

### 2. Reset Backend
```powershell
cd backend
Remove-Item -Recurse -Force venv
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
```

### 3. Verify Database
Run `database/verify_and_fix.sql` in MySQL Workbench

### 4. Test Connection
```powershell
.\TEST_BACKEND.ps1
```

### 5. Start Backend
```powershell
cd backend
.\venv\Scripts\activate
cd app
uvicorn main:app --reload
```

### 6. Start Frontend
```powershell
cd frontend
npm run dev
```

---

## Success Indicators

When everything works, you should see:

**Backend Terminal**:
```
INFO:     127.0.0.1:xxxxx - "GET /api/departments/ HTTP/1.1" 200 OK
[DEBUG] Fetched 5 departments
```

**Browser Console**:
```
Fetching departments from API...
Departments response: (5) [{…}, {…}, {…}, {…}, {…}]
```

**Department Dropdown**:
```
Select Department ▼
  Computer Science and Engineering (CSE)
  Information Science and Engineering (ISE)
  Electronics and Communication Engineering (ECE)
  Artificial Intelligence and Data Science (AIDS)
  Mechanical Engineering (ME)
```

---

## Contact/Help

If still having issues, check:

1. Both terminals are running (backend + frontend)
2. MySQL service is running
3. All URLs are correct (8000 for backend, 5173 for frontend)
4. .env password is correct
5. No firewall blocking ports

**Files to verify**:
- `backend/.env` - Database credentials
- `frontend/src/services/api.js` - API URL
- `backend/app/main.py` - CORS settings

---

## Quick Reference

| What to Check | Where | Expected Value |
|---------------|-------|----------------|
| Backend Running | http://localhost:8000 | JSON response |
| API Docs | http://localhost:8000/docs | Swagger UI |
| Departments API | http://localhost:8000/api/departments/ | Array with 5 items |
| Frontend | http://localhost:5173 | App loads |
| Database | MySQL Workbench | Tables exist |
| Backend Logs | Terminal 1 | No errors |
| Browser Console | F12 → Console | No errors |
| Network Requests | F12 → Network | Status 200 |

---

**Most Common Fix**: Wrong password in `backend/.env` → Update it → Restart backend
