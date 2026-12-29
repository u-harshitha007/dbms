import { useEffect, useState } from 'react';
import { TrendingUp, Users, Award } from 'lucide-react';
import { dashboardAPI } from '../services/api';
import './Analytics.css';

const Analytics = () => {
  const [departmentStats, setDepartmentStats] = useState([]);
  const [semesterStats, setSemesterStats] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchAnalytics();
  }, []);

  const fetchAnalytics = async () => {
    try {
      setLoading(true);
      const [deptRes, semRes] = await Promise.all([
        dashboardAPI.getDepartmentStats(),
        dashboardAPI.getSemesterStats(),
      ]);
      setDepartmentStats(deptRes.data);
      setSemesterStats(semRes.data);
    } catch (error) {
      console.error('Error fetching analytics:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return <div className="loading">Loading analytics...</div>;
  }

  return (
    <div className="analytics-page">
      <div className="page-header">
        <h2>Analytics</h2>
        <p className="text-secondary">Academic performance and distribution statistics</p>
      </div>

      <div className="card">
        <h3 className="card-title">Department Performance</h3>
        <div className="analytics-table">
          <table>
            <thead>
              <tr>
                <th>Department</th>
                <th>Code</th>
                <th>Students</th>
                <th>Avg CGPA</th>
              </tr>
            </thead>
            <tbody>
              {departmentStats.map((dept) => (
                <tr key={dept.department_code}>
                  <td>{dept.department_name}</td>
                  <td><span className="badge badge-primary">{dept.department_code}</span></td>
                  <td>{dept.student_count}</td>
                  <td><strong>{dept.average_cgpa?.toFixed(2) || '0.00'}</strong></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      <div className="card">
        <h3 className="card-title">Semester Distribution</h3>
        <div className="semester-chart">
          {semesterStats.map((sem) => {
            const maxCount = Math.max(...semesterStats.map(s => s.student_count));
            const percentage = (sem.student_count / maxCount) * 100;
            return (
              <div key={sem.semester} className="semester-bar">
                <div className="semester-label">Semester {sem.semester}</div>
                <div className="bar-container">
                  <div className="bar-fill" style={{ width: `${percentage}%` }} />
                </div>
                <div className="semester-count">{sem.student_count}</div>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
};

export default Analytics;
