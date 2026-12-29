"""
Dashboard API Routes
Handles dashboard statistics endpoints
"""

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from typing import List

from app.database import get_db
from app import crud, schemas

router = APIRouter(prefix="/dashboard", tags=["Dashboard"])


@router.get("/stats", response_model=schemas.DashboardStats)
def get_dashboard_stats(db: Session = Depends(get_db)):
    """
    Get overall dashboard statistics
    - Total students
    - Total departments
    - Average CGPA
    - Students admitted this year
    """
    stats = crud.get_dashboard_stats(db)
    return schemas.DashboardStats(**stats)


@router.get("/department-stats", response_model=List[schemas.DepartmentStats])
def get_department_stats(db: Session = Depends(get_db)):
    """
    Get department-wise statistics
    - Student count per department
    - Average CGPA per department
    """
    stats = crud.get_department_stats(db)
    return [schemas.DepartmentStats(**stat) for stat in stats]


@router.get("/semester-stats", response_model=List[schemas.SemesterStats])
def get_semester_stats(db: Session = Depends(get_db)):
    """
    Get semester-wise statistics
    - Student count per semester
    """
    stats = crud.get_semester_stats(db)
    return [schemas.SemesterStats(**stat) for stat in stats]
