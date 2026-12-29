"""
Student API Routes
Handles all student-related endpoints
"""

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from typing import List, Optional
import math

from app.database import get_db
from app import crud, schemas

router = APIRouter(prefix="/students", tags=["Students"])


@router.get("/", response_model=schemas.StudentListResponse)
def get_all_students(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    search: Optional[str] = Query(None),
    department_id: Optional[int] = Query(None),
    semester: Optional[int] = Query(None, ge=1, le=8),
    db: Session = Depends(get_db)
):
    """
    Get all students with optional filtering and pagination
    - skip: Number of records to skip (for pagination)
    - limit: Maximum number of records to return
    - search: Search by name, USN, or email
    - department_id: Filter by department
    - semester: Filter by semester
    """
    students, total = crud.get_students(
        db=db,
        skip=skip,
        limit=limit,
        search=search,
        department_id=department_id,
        semester=semester
    )
    
    # Enrich student data with department information
    student_responses = []
    for student in students:
        student_dict = {
            "student_id": student.student_id,
            "usn": student.usn,
            "first_name": student.first_name,
            "last_name": student.last_name,
            "email": student.email,
            "phone": student.phone,
            "gender": student.gender,
            "date_of_birth": student.date_of_birth,
            "department_id": student.department_id,
            "semester": student.semester,
            "cgpa": student.cgpa,
            "admission_year": student.admission_year,
            "address": student.address,
            "department_name": student.department.department_name if student.department else None,
            "department_code": student.department.department_code if student.department else None
        }
        student_responses.append(schemas.StudentResponse(**student_dict))
    
    total_pages = math.ceil(total / limit) if total > 0 else 0
    page = (skip // limit) + 1
    
    return schemas.StudentListResponse(
        total=total,
        students=student_responses,
        page=page,
        page_size=limit,
        total_pages=total_pages
    )


@router.get("/{student_id}", response_model=schemas.StudentResponse)
def get_student(student_id: int, db: Session = Depends(get_db)):
    """
    Get a specific student by ID
    """
    student = crud.get_student(db, student_id)
    if not student:
        raise HTTPException(status_code=404, detail="Student not found")
    
    student_dict = {
        "student_id": student.student_id,
        "usn": student.usn,
        "first_name": student.first_name,
        "last_name": student.last_name,
        "email": student.email,
        "phone": student.phone,
        "gender": student.gender,
        "date_of_birth": student.date_of_birth,
        "department_id": student.department_id,
        "semester": student.semester,
        "cgpa": student.cgpa,
        "admission_year": student.admission_year,
        "address": student.address,
        "department_name": student.department.department_name if student.department else None,
        "department_code": student.department.department_code if student.department else None
    }
    
    return schemas.StudentResponse(**student_dict)


@router.post("/", response_model=schemas.StudentResponse, status_code=201)
def create_student(student: schemas.StudentCreate, db: Session = Depends(get_db)):
    """
    Create a new student
    """
    # Check if USN already exists
    existing_usn = crud.get_student_by_usn(db, student.usn)
    if existing_usn:
        raise HTTPException(status_code=400, detail="USN already registered")
    
    # Check if email already exists
    existing_email = crud.get_student_by_email(db, student.email)
    if existing_email:
        raise HTTPException(status_code=400, detail="Email already registered")
    
    # Check if department exists
    department = crud.get_department(db, student.department_id)
    if not department:
        raise HTTPException(status_code=400, detail="Department not found")
    
    # Create student
    db_student = crud.create_student(db, student)
    
    student_dict = {
        "student_id": db_student.student_id,
        "usn": db_student.usn,
        "first_name": db_student.first_name,
        "last_name": db_student.last_name,
        "email": db_student.email,
        "phone": db_student.phone,
        "gender": db_student.gender,
        "date_of_birth": db_student.date_of_birth,
        "department_id": db_student.department_id,
        "semester": db_student.semester,
        "cgpa": db_student.cgpa,
        "admission_year": db_student.admission_year,
        "address": db_student.address,
        "department_name": db_student.department.department_name if db_student.department else None,
        "department_code": db_student.department.department_code if db_student.department else None
    }
    
    return schemas.StudentResponse(**student_dict)


@router.put("/{student_id}", response_model=schemas.StudentResponse)
def update_student(student_id: int, student: schemas.StudentUpdate, db: Session = Depends(get_db)):
    """
    Update an existing student
    """
    # Check if student exists
    existing_student = crud.get_student(db, student_id)
    if not existing_student:
        raise HTTPException(status_code=404, detail="Student not found")
    
    # Check USN uniqueness if being updated
    if student.usn and student.usn != existing_student.usn:
        existing_usn = crud.get_student_by_usn(db, student.usn)
        if existing_usn:
            raise HTTPException(status_code=400, detail="USN already registered")
    
    # Check email uniqueness if being updated
    if student.email and student.email != existing_student.email:
        existing_email = crud.get_student_by_email(db, student.email)
        if existing_email:
            raise HTTPException(status_code=400, detail="Email already registered")
    
    # Check department exists if being updated
    if student.department_id:
        department = crud.get_department(db, student.department_id)
        if not department:
            raise HTTPException(status_code=400, detail="Department not found")
    
    # Update student
    updated_student = crud.update_student(db, student_id, student)
    
    student_dict = {
        "student_id": updated_student.student_id,
        "usn": updated_student.usn,
        "first_name": updated_student.first_name,
        "last_name": updated_student.last_name,
        "email": updated_student.email,
        "phone": updated_student.phone,
        "gender": updated_student.gender,
        "date_of_birth": updated_student.date_of_birth,
        "department_id": updated_student.department_id,
        "semester": updated_student.semester,
        "cgpa": updated_student.cgpa,
        "admission_year": updated_student.admission_year,
        "address": updated_student.address,
        "department_name": updated_student.department.department_name if updated_student.department else None,
        "department_code": updated_student.department.department_code if updated_student.department else None
    }
    
    return schemas.StudentResponse(**student_dict)


@router.delete("/{student_id}", status_code=204)
def delete_student(student_id: int, db: Session = Depends(get_db)):
    """
    Delete a student
    """
    success = crud.delete_student(db, student_id)
    if not success:
        raise HTTPException(status_code=404, detail="Student not found")
    
    return None


@router.get("/recent/list", response_model=List[schemas.StudentResponse])
def get_recent_students(limit: int = Query(5, ge=1, le=20), db: Session = Depends(get_db)):
    """
    Get recently added students
    """
    students = crud.get_recent_students(db, limit)
    
    student_responses = []
    for student in students:
        student_dict = {
            "student_id": student.student_id,
            "usn": student.usn,
            "first_name": student.first_name,
            "last_name": student.last_name,
            "email": student.email,
            "phone": student.phone,
            "gender": student.gender,
            "date_of_birth": student.date_of_birth,
            "department_id": student.department_id,
            "semester": student.semester,
            "cgpa": student.cgpa,
            "admission_year": student.admission_year,
            "address": student.address,
            "department_name": student.department.department_name if student.department else None,
            "department_code": student.department.department_code if student.department else None
        }
        student_responses.append(schemas.StudentResponse(**student_dict))
    
    return student_responses
