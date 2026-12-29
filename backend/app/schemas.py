"""
Pydantic Schemas for Request/Response Validation
Defines data structures for API input and output
"""

from pydantic import BaseModel, EmailStr, Field, validator
from typing import Optional
from datetime import date
from decimal import Decimal

# ============================================================
# DEPARTMENT SCHEMAS
# ============================================================

class DepartmentBase(BaseModel):
    """Base schema for Department"""
    department_name: str = Field(..., min_length=3, max_length=100)
    department_code: str = Field(..., min_length=2, max_length=20)

class DepartmentCreate(DepartmentBase):
    """Schema for creating a new department"""
    pass

class DepartmentUpdate(BaseModel):
    """Schema for updating a department"""
    department_name: Optional[str] = Field(None, min_length=3, max_length=100)
    department_code: Optional[str] = Field(None, min_length=2, max_length=20)

class DepartmentResponse(DepartmentBase):
    """Schema for department response"""
    department_id: int
    student_count: Optional[int] = 0
    
    class Config:
        from_attributes = True

# ============================================================
# STUDENT SCHEMAS
# ============================================================

class StudentBase(BaseModel):
    """Base schema for Student"""
    usn: str = Field(..., min_length=5, max_length=30)
    first_name: str = Field(..., min_length=2, max_length=50)
    last_name: str = Field(..., min_length=2, max_length=50)
    email: EmailStr
    phone: Optional[str] = Field(None, max_length=15)
    gender: Optional[str] = Field(default='Male')
    date_of_birth: Optional[date] = None
    department_id: int
    semester: int = Field(..., ge=1, le=8)
    cgpa: Optional[Decimal] = Field(default=Decimal('0.00'), ge=0, le=10)
    admission_year: int = Field(..., ge=2000, le=2100)
    address: Optional[str] = None
    
    @validator('gender')
    def validate_gender(cls, v):
        if v not in ['Male', 'Female', 'Other']:
            raise ValueError('Gender must be Male, Female, or Other')
        return v
    
    @validator('cgpa')
    def validate_cgpa(cls, v):
        if v < 0 or v > 10:
            raise ValueError('CGPA must be between 0 and 10')
        return v

class StudentCreate(StudentBase):
    """Schema for creating a new student"""
    pass

class StudentUpdate(BaseModel):
    """Schema for updating a student"""
    usn: Optional[str] = Field(None, min_length=5, max_length=30)
    first_name: Optional[str] = Field(None, min_length=2, max_length=50)
    last_name: Optional[str] = Field(None, min_length=2, max_length=50)
    email: Optional[EmailStr] = None
    phone: Optional[str] = Field(None, max_length=15)
    gender: Optional[str] = None
    date_of_birth: Optional[date] = None
    department_id: Optional[int] = None
    semester: Optional[int] = Field(None, ge=1, le=8)
    cgpa: Optional[Decimal] = Field(None, ge=0, le=10)
    admission_year: Optional[int] = Field(None, ge=2000, le=2100)
    address: Optional[str] = None

class StudentResponse(StudentBase):
    """Schema for student response"""
    student_id: int
    department_name: Optional[str] = None
    department_code: Optional[str] = None
    
    class Config:
        from_attributes = True

class StudentListResponse(BaseModel):
    """Schema for paginated student list"""
    total: int
    students: list[StudentResponse]
    page: int
    page_size: int
    total_pages: int

# ============================================================
# DASHBOARD SCHEMAS
# ============================================================

class DashboardStats(BaseModel):
    """Schema for dashboard statistics"""
    total_students: int
    total_departments: int
    average_cgpa: float
    students_this_year: int

class DepartmentStats(BaseModel):
    """Schema for department-wise statistics"""
    department_name: str
    department_code: str
    student_count: int
    average_cgpa: Optional[float] = 0.0

class SemesterStats(BaseModel):
    """Schema for semester-wise statistics"""
    semester: int
    student_count: int
