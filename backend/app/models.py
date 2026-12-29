"""
SQLAlchemy ORM Models
Defines database table structures as Python classes
"""

from sqlalchemy import Column, Integer, String, Date, DECIMAL, Text, TIMESTAMP, ForeignKey, Enum
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.database import Base

class Department(Base):
    """
    Department Model
    Represents the departments table in the database
    """
    __tablename__ = "departments"
    
    department_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    department_name = Column(String(100), nullable=False)
    department_code = Column(String(20), unique=True, nullable=False, index=True)
    created_at = Column(TIMESTAMP, server_default=func.current_timestamp())
    
    # Relationship: One department has many students
    students = relationship("Student", back_populates="department", cascade="all, delete-orphan")


class Student(Base):
    """
    Student Model
    Represents the students table in the database
    """
    __tablename__ = "students"
    
    student_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    usn = Column(String(30), unique=True, nullable=False, index=True)
    first_name = Column(String(50), nullable=False)
    last_name = Column(String(50), nullable=False)
    email = Column(String(100), unique=True, nullable=False, index=True)
    phone = Column(String(15))
    gender = Column(Enum('Male', 'Female', 'Other'), default='Male')
    date_of_birth = Column(Date)
    department_id = Column(Integer, ForeignKey('departments.department_id', ondelete='RESTRICT'), nullable=False)
    semester = Column(Integer, nullable=False)
    cgpa = Column(DECIMAL(3, 2), default=0.00)
    admission_year = Column(Integer, nullable=False)
    address = Column(Text)
    created_at = Column(TIMESTAMP, server_default=func.current_timestamp())
    updated_at = Column(TIMESTAMP, server_default=func.current_timestamp(), onupdate=func.current_timestamp())
    
    # Relationship: Many students belong to one department
    department = relationship("Department", back_populates="students")
