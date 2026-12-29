"""
Test database connection and verify tables exist
Run this to verify your database is properly configured
"""

import sys
sys.path.append('app')

from app.database import engine, SessionLocal
from sqlalchemy import text

def test_connection():
    """Test database connection and verify tables"""
    print("Testing database connection...")
    
    try:
        # Test connection
        with engine.connect() as connection:
            print("✓ Database connection successful!")
            
            # Check database name
            result = connection.execute(text("SELECT DATABASE()"))
            db_name = result.scalar()
            print(f"✓ Connected to database: {db_name}")
            
            # Check if tables exist
            result = connection.execute(text("SHOW TABLES"))
            tables = [row[0] for row in result]
            print(f"✓ Tables found: {', '.join(tables)}")
            
            # Count departments
            result = connection.execute(text("SELECT COUNT(*) FROM departments"))
            dept_count = result.scalar()
            print(f"✓ Departments count: {dept_count}")
            
            # Count students
            result = connection.execute(text("SELECT COUNT(*) FROM students"))
            student_count = result.scalar()
            print(f"✓ Students count: {student_count}")
            
            # Verify foreign key
            result = connection.execute(text("""
                SELECT 
                    TABLE_NAME,
                    COLUMN_NAME,
                    CONSTRAINT_NAME,
                    REFERENCED_TABLE_NAME,
                    REFERENCED_COLUMN_NAME
                FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
                WHERE TABLE_SCHEMA = DATABASE()
                AND TABLE_NAME = 'students'
                AND REFERENCED_TABLE_NAME IS NOT NULL
            """))
            
            fks = list(result)
            if fks:
                for fk in fks:
                    print(f"✓ Foreign key found: {fk[0]}.{fk[1]} -> {fk[3]}.{fk[4]}")
            else:
                print("⚠ No foreign keys found!")
            
            # Sample department data
            result = connection.execute(text("SELECT department_id, department_code, department_name FROM departments LIMIT 5"))
            print("\n✓ Sample Departments:")
            for row in result:
                print(f"  {row[0]}: {row[1]} - {row[2]}")
                
        print("\n✅ All tests passed! Database is properly configured.")
        return True
        
    except Exception as e:
        print(f"\n❌ Error: {e}")
        print("\nTroubleshooting:")
        print("1. Check if MySQL server is running")
        print("2. Verify credentials in backend/.env file")
        print("3. Ensure database 'student_management_db' exists")
        return False

if __name__ == "__main__":
    test_connection()
