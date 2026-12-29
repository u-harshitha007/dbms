"""
CRUD Operations (Create, Read, Update, Delete)
Database query functions for students and departments
"""

from sqlalchemy.orm import Session
from sqlalchemy import func, extract, or_
from app import models, schemas
from typing import List, Optional
from datetime import datetime

# ============================================================
# STUDENT CRUD OPERATIONS
# ============================================================

def get_students(
    db: Session,
    skip: int = 0,
    limit: int = 100,
    search: Optional[str] = None,
    department_id: Optional[int] = None,
    semester: Optional[int] = None
) -> tuple[List[models.Student], int]:
    """
    Get list of students with optional filtering
    Returns: (students, total_count)
    """
    query = db.query(models.Student)
    
    # Apply search filter
    if search:
        search_filter = or_(
            models.Student.first_name.ilike(f"%{search}%"),
            models.Student.last_name.ilike(f"%{search}%"),
            models.Student.usn.ilike(f"%{search}%"),
            models.Student.email.ilike(f"%{search}%")
        )
        query = query.filter(search_filter)
    
    # Apply department filter
    if department_id:
        query = query.filter(models.Student.department_id == department_id)
    
    # Apply semester filter
    if semester:
        query = query.filter(models.Student.semester == semester)
    
    # Get total count
    total = query.count()
    
    # Get paginated results
    students = query.order_by(models.Student.student_id.desc()).offset(skip).limit(limit).all()
    
    return students, total


def get_student(db: Session, student_id: int) -> Optional[models.Student]:
    """Get a single student by ID"""
    return db.query(models.Student).filter(models.Student.student_id == student_id).first()


def get_student_by_usn(db: Session, usn: str) -> Optional[models.Student]:
    """Get a student by USN"""
    return db.query(models.Student).filter(models.Student.usn == usn).first()


def get_student_by_email(db: Session, email: str) -> Optional[models.Student]:
    """Get a student by email"""
    return db.query(models.Student).filter(models.Student.email == email).first()


def create_student(db: Session, student: schemas.StudentCreate) -> models.Student:
    """Create a new student"""
    db_student = models.Student(**student.dict())
    db.add(db_student)
    db.commit()
    db.refresh(db_student)
    return db_student


def update_student(db: Session, student_id: int, student: schemas.StudentUpdate) -> Optional[models.Student]:
    """Update an existing student"""
    db_student = get_student(db, student_id)
    if not db_student:
        return None
    
    # Update only provided fields
    update_data = student.dict(exclude_unset=True)
    for field, value in update_data.items():
        setattr(db_student, field, value)
    
    db.commit()
    db.refresh(db_student)
    return db_student


def delete_student(db: Session, student_id: int) -> bool:
    """Delete a student"""
    db_student = get_student(db, student_id)
    if not db_student:
        return False
    
    db.delete(db_student)
    db.commit()
    return True


def get_recent_students(db: Session, limit: int = 5) -> List[models.Student]:
    """Get recently added students"""
    return db.query(models.Student).order_by(models.Student.created_at.desc()).limit(limit).all()


# ============================================================
# DEPARTMENT CRUD OPERATIONS
# ============================================================

def get_departments(db: Session) -> List[models.Department]:
    """Get all departments"""
    return db.query(models.Department).order_by(models.Department.department_name).all()


def get_department(db: Session, department_id: int) -> Optional[models.Department]:
    """Get a single department by ID"""
    return db.query(models.Department).filter(models.Department.department_id == department_id).first()


def get_department_by_code(db: Session, code: str) -> Optional[models.Department]:
    """Get a department by code"""
    return db.query(models.Department).filter(models.Department.department_code == code).first()


def create_department(db: Session, department: schemas.DepartmentCreate) -> models.Department:
    """Create a new department"""
    db_department = models.Department(**department.dict())
    db.add(db_department)
    db.commit()
    db.refresh(db_department)
    return db_department


def update_department(db: Session, department_id: int, department: schemas.DepartmentUpdate) -> Optional[models.Department]:
    """Update an existing department"""
    db_department = get_department(db, department_id)
    if not db_department:
        return None
    
    update_data = department.dict(exclude_unset=True)
    for field, value in update_data.items():
        setattr(db_department, field, value)
    
    db.commit()
    db.refresh(db_department)
    return db_department


def delete_department(db: Session, department_id: int) -> bool:
    """Delete a department (only if no students exist)"""
    db_department = get_department(db, department_id)
    if not db_department:
        return False
    
    # Check if department has students
    student_count = db.query(models.Student).filter(models.Student.department_id == department_id).count()
    if student_count > 0:
        return False
    
    db.delete(db_department)
    db.commit()
    return True


def get_departments_with_count(db: Session) -> List[dict]:
    """Get all departments with student count"""
    results = db.query(
        models.Department.department_id,
        models.Department.department_name,
        models.Department.department_code,
        func.count(models.Student.student_id).label('student_count')
    ).outerjoin(
        models.Student, models.Department.department_id == models.Student.department_id
    ).group_by(
        models.Department.department_id,
        models.Department.department_name,
        models.Department.department_code
    ).all()
    
    return [
        {
            "department_id": r.department_id,
            "department_name": r.department_name,
            "department_code": r.department_code,
            "student_count": r.student_count
        }
        for r in results
    ]


# ============================================================
# DASHBOARD STATISTICS
# ============================================================

def get_dashboard_stats(db: Session) -> dict:
    """Get dashboard statistics"""
    total_students = db.query(models.Student).count()
    total_departments = db.query(models.Department).count()
    
    # Calculate average CGPA
    avg_cgpa_result = db.query(func.avg(models.Student.cgpa)).scalar()
    average_cgpa = round(float(avg_cgpa_result), 2) if avg_cgpa_result else 0.0
    
    # Count students admitted this year
    current_year = datetime.now().year
    students_this_year = db.query(models.Student).filter(
        models.Student.admission_year == current_year
    ).count()
    
    return {
        "total_students": total_students,
        "total_departments": total_departments,
        "average_cgpa": average_cgpa,
        "students_this_year": students_this_year
    }


def get_department_stats(db: Session) -> List[dict]:
    """Get department-wise statistics"""
    results = db.query(
        models.Department.department_name,
        models.Department.department_code,
        func.count(models.Student.student_id).label('student_count'),
        func.avg(models.Student.cgpa).label('average_cgpa')
    ).outerjoin(
        models.Student, models.Department.department_id == models.Student.department_id
    ).group_by(
        models.Department.department_id,
        models.Department.department_name,
        models.Department.department_code
    ).all()
    
    return [
        {
            "department_name": r.department_name,
            "department_code": r.department_code,
            "student_count": r.student_count,
            "average_cgpa": round(float(r.average_cgpa), 2) if r.average_cgpa else 0.0
        }
        for r in results
    ]


def get_semester_stats(db: Session) -> List[dict]:
    """Get semester-wise statistics"""
    results = db.query(
        models.Student.semester,
        func.count(models.Student.student_id).label('student_count')
    ).group_by(
        models.Student.semester
    ).order_by(
        models.Student.semester
    ).all()
    
    return [
        {
            "semester": r.semester,
            "student_count": r.student_count
        }
        for r in results
    ]
