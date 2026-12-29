# Push to GitHub - Complete Guide

## Step 1: Initialize Git (if not already done)

```powershell
cd "c:\Users\Harshitha\OneDrive\Desktop\sql\mini proj"
git init
```

## Step 2: Check .gitignore

Make sure sensitive files are ignored. Your `.gitignore` should include:
- `backend/.env` (IMPORTANT - contains your password!)
- `node_modules/`
- `venv/`
- `__pycache__/`

## Step 3: Stage Your Files

```powershell
# Add all files except those in .gitignore
git add .

# Check what will be committed (make sure .env is NOT listed!)
git status
```

## Step 4: Commit Your Changes

```powershell
git commit -m "Initial commit: Student Management System"
```

## Step 5: Create GitHub Repository

1. Go to https://github.com/new
2. Enter repository name: `student-management-system`
3. Choose Public or Private
4. DON'T initialize with README (we already have files)
5. Click "Create repository"

## Step 6: Connect and Push

```powershell
# Add remote (replace YOUR_USERNAME with your GitHub username)
git remote add origin https://github.com/YOUR_USERNAME/student-management-system.git

# Push to GitHub
git branch -M main
git push -u origin main
```

## Step 7: Verify

- Go to your GitHub repository URL
- Check that files are uploaded
- **VERIFY .env file is NOT visible** (security check!)

## Future Updates

After making changes:
```powershell
git add .
git commit -m "Description of changes"
git push
```

---

## ⚠️ SECURITY CHECKLIST

Before pushing, verify:
- [ ] `.env` file is in `.gitignore`
- [ ] No passwords visible in code
- [ ] `git status` does NOT show `.env`
- [ ] Database credentials are safe

---

## Troubleshooting

**If you accidentally committed .env:**
```powershell
git rm --cached backend/.env
git commit -m "Remove .env from tracking"
git push
```

**If git push asks for credentials:**
- Use GitHub Personal Access Token instead of password
- Generate at: https://github.com/settings/tokens
