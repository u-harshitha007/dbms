import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { Users, Building2, TrendingUp, Calendar, ArrowRight } from 'lucide-react';
import { dashboardAPI, studentAPI } from '../services/api';
import './Dashboard.css';

const Dashboard = () => {
  const [stats, setStats] = useState(null);
  const [departmentStats, setDepartmentStats] = useState([]);
  const [semesterStats, setSemesterStats] = useState([]);
  const [recentStudents, setRecentStudents] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchDashboardData();
  }, []);

  const fetchDashboardData = async () => {
    try {
      setLoading(true);
      const [statsRes, deptRes, semRes, recentRes] = await Promise.all([
        dashboardAPI.getStats(),
        dashboardAPI.getDepartmentStats(),
        dashboardAPI.getSemesterStats(),
        studentAPI.getRecent(5),
      ]);

      setStats(statsRes.data);
      setDepartmentStats(deptRes.data);
      setSemesterStats(semRes.data);
      setRecentStudents(recentRes.data);
    } catch (error) {
      console.error('Error fetching dashboard data:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return <div className="loading">Loading dashboard...</div>;
  }

  return (
    <div className="dashboard">
      {/* Stats Cards */}
      <div className="stats-grid">
        <div className="stat-card">
          <div className="stat-icon" style={{ backgroundColor: 'rgba(100, 135, 197, 0.12)' }}>
            <Users size={24} style={{ color: 'var(--accent-primary)' }} />
          </div>
          <div className="stat-content">
            <p className="stat-label">Total Students</p>
            <h2 className="stat-value">{stats?.total_students || 0}</h2>
          </div>
        </div>

        <div className="stat-card">
          <div className="stat-icon" style={{ backgroundColor: 'rgba(61, 155, 118, 0.12)' }}>
            <Building2 size={24} style={{ color: 'var(--success)' }} />
          </div>
          <div className="stat-content">
            <p className="stat-label">Total Departments</p>
            <h2 className="stat-value">{stats?.total_departments || 0}</h2>
          </div>
        </div>

        <div className="stat-card">
          <div className="stat-icon" style={{ backgroundColor: 'rgba(214, 168, 107, 0.12)' }}>
            <TrendingUp size={24} style={{ color: 'var(--warning)' }} />
          </div>
          <div className="stat-content">
            <p className="stat-label">Average CGPA</p>
            <h2 className="stat-value">{stats?.average_cgpa?.toFixed(2) || '0.00'}</h2>
          </div>
        </div>

        <div className="stat-card">
          <div className="stat-icon" style={{ backgroundColor: 'rgba(100, 135, 197, 0.12)' }}>
            <Calendar size={24} style={{ color: 'var(--accent-primary)' }} />
          </div>
          <div className="stat-content">
            <p className="stat-label">Students This Year</p>
            <h2 className="stat-value">{stats?.students_this_year || 0}</h2>
          </div>
        </div>
      </div>

      {/* Recent Students and Department Stats */}
      <div className="dashboard-grid">
        {/* Recent Students */}
        <div className="card">
          <div className="card-header">
            <h3>Recent Students</h3>
            <Link to="/students" className="view-all-link">
              View All <ArrowRight size={16} />
            </Link>
          </div>
          <div className="recent-students-list">
            {recentStudents.length === 0 ? (
              <p className="empty-message">No students added yet</p>
            ) : (
              recentStudents.map((student) => (
                <div key={student.student_id} className="recent-student-item">
                  <div className="student-avatar">
                    {student.first_name.charAt(0)}
                    {student.last_name.charAt(0)}
                  </div>
                  <div className="student-details">
                    <p className="student-name">
                      {student.first_name} {student.last_name}
                    </p>
                    <p className="student-info">
                      {student.usn} • {student.department_code}
                    </p>
                  </div>
                  <div className="student-cgpa">
                    <span className="badge badge-primary">{student.cgpa} CGPA</span>
                  </div>
                </div>
              ))
            )}
          </div>
        </div>

        {/* Department Statistics */}
        <div className="card">
          <div className="card-header">
            <h3>Department Statistics</h3>
            <Link to="/departments" className="view-all-link">
              View All <ArrowRight size={16} />
            </Link>
          </div>
          <div className="department-stats-list">
            {departmentStats.map((dept) => (
              <div key={dept.department_code} className="dept-stat-item">
                <div className="dept-info">
                  <p className="dept-code">{dept.department_code}</p>
                  <p className="dept-name">{dept.department_name}</p>
                </div>
                <div className="dept-metrics">
                  <span className="dept-count">{dept.student_count} students</span>
                  <span className="dept-cgpa">{dept.average_cgpa?.toFixed(2) || '0.00'} avg</span>
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Semester Distribution */}
      <div className="card">
        <h3 className="card-title">Semester-wise Student Distribution</h3>
        <div className="semester-chart">
          {semesterStats.map((sem) => {
            const maxCount = Math.max(...semesterStats.map(s => s.student_count));
            const percentage = (sem.student_count / maxCount) * 100;
            
            return (
              <div key={sem.semester} className="semester-bar">
                <div className="semester-label">Sem {sem.semester}</div>
                <div className="bar-container">
                  <div 
                    className="bar-fill" 
                    style={{ width: `${percentage}%` }}
                  />
                </div>
                <div className="semester-count">{sem.student_count}</div>
              </div>
            );
          })}
        </div>
      </div>

      {/* Quick Actions */}
      <div className="quick-actions">
        <Link to="/add-student" className="btn btn-primary">
          <Users size={18} />
          Add New Student
        </Link>
        <Link to="/students" className="btn btn-secondary">
          View All Students
        </Link>
      </div>
    </div>
  );
};

export default Dashboard;
