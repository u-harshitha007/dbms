"""
FastAPI Main Application
Entry point for the Student Record Management System backend
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.routes import students, departments, dashboard
from app.database import engine, Base

# Note: Tables should already exist in MySQL
# Uncomment below only if you need to create tables programmatically
# Base.metadata.create_all(bind=engine)

# Initialize FastAPI app
app = FastAPI(
    title="Student Record Management System API",
    description="REST API for managing student records and departments",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# Configure CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173", "http://localhost:3000"],  # React dev server
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(students.router, prefix="/api")
app.include_router(departments.router, prefix="/api")
app.include_router(dashboard.router, prefix="/api")


@app.get("/")
def root():
    """Root endpoint"""
    return {
        "message": "Student Record Management System API",
        "version": "1.0.0",
        "documentation": "/docs"
    }


@app.get("/health")
def health_check():
    """Health check endpoint"""
    return {"status": "healthy"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
