"""
Department API Routes
Handles all department-related endpoints
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List

from app.database import get_db
from app import crud, schemas

router = APIRouter(prefix="/departments", tags=["Departments"])


@router.get("/", response_model=List[schemas.DepartmentResponse])
def get_all_departments(db: Session = Depends(get_db)):
    """
    Get all departments with student count
    """
    try:
        departments = crud.get_departments_with_count(db)
        print(f"[DEBUG] Fetched {len(departments)} departments")
        for dept in departments:
            print(f"[DEBUG] Department: {dept}")
        return [schemas.DepartmentResponse(**dept) for dept in departments]
    except Exception as e:
        print(f"[ERROR] Failed to fetch departments: {e}")
        raise HTTPException(status_code=500, detail=f"Failed to fetch departments: {str(e)}")


@router.get("/{department_id}", response_model=schemas.DepartmentResponse)
def get_department(department_id: int, db: Session = Depends(get_db)):
    """
    Get a specific department by ID
    """
    department = crud.get_department(db, department_id)
    if not department:
        raise HTTPException(status_code=404, detail="Department not found")
    
    # Get student count
    student_count = len(department.students)
    
    return schemas.DepartmentResponse(
        department_id=department.department_id,
        department_name=department.department_name,
        department_code=department.department_code,
        student_count=student_count
    )


@router.post("/", response_model=schemas.DepartmentResponse, status_code=201)
def create_department(department: schemas.DepartmentCreate, db: Session = Depends(get_db)):
    """
    Create a new department
    """
    # Check if department code already exists
    existing_dept = crud.get_department_by_code(db, department.department_code)
    if existing_dept:
        raise HTTPException(status_code=400, detail="Department code already exists")
    
    db_department = crud.create_department(db, department)
    
    return schemas.DepartmentResponse(
        department_id=db_department.department_id,
        department_name=db_department.department_name,
        department_code=db_department.department_code,
        student_count=0
    )


@router.put("/{department_id}", response_model=schemas.DepartmentResponse)
def update_department(
    department_id: int,
    department: schemas.DepartmentUpdate,
    db: Session = Depends(get_db)
):
    """
    Update an existing department
    """
    # Check if department exists
    existing_dept = crud.get_department(db, department_id)
    if not existing_dept:
        raise HTTPException(status_code=404, detail="Department not found")
    
    # Check department code uniqueness if being updated
    if department.department_code and department.department_code != existing_dept.department_code:
        code_exists = crud.get_department_by_code(db, department.department_code)
        if code_exists:
            raise HTTPException(status_code=400, detail="Department code already exists")
    
    updated_dept = crud.update_department(db, department_id, department)
    student_count = len(updated_dept.students)
    
    return schemas.DepartmentResponse(
        department_id=updated_dept.department_id,
        department_name=updated_dept.department_name,
        department_code=updated_dept.department_code,
        student_count=student_count
    )


@router.delete("/{department_id}", status_code=204)
def delete_department(department_id: int, db: Session = Depends(get_db)):
    """
    Delete a department (only if no students exist)
    """
    # Check if department exists
    department = crud.get_department(db, department_id)
    if not department:
        raise HTTPException(status_code=404, detail="Department not found")
    
    # Try to delete
    success = crud.delete_department(db, department_id)
    if not success:
        raise HTTPException(
            status_code=400,
            detail="Cannot delete department with existing students"
        )
    
    return None
