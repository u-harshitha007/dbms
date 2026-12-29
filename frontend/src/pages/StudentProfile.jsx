import { useEffect, useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { ArrowLeft, Edit, Trash2, Mail, Phone, Calendar, MapPin, User } from 'lucide-react';
import { studentAPI } from '../services/api';
import './StudentProfile.css';

const StudentProfile = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const [student, setStudent] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchStudent();
  }, [id]);

  const fetchStudent = async () => {
    try {
      setLoading(true);
      const response = await studentAPI.getById(id);
      setStudent(response.data);
    } catch (error) {
      console.error('Error fetching student:', error);
      alert('Student not found');
      navigate('/students');
    } finally {
      setLoading(false);
    }
  };

  const handleDelete = async () => {
    if (!confirm('Are you sure you want to delete this student?')) return;
    try {
      await studentAPI.delete(id);
      alert('Student deleted successfully!');
      navigate('/students');
    } catch (error) {
      console.error('Error deleting student:', error);
      alert('Failed to delete student');
    }
  };

  if (loading) {
    return <div className="loading">Loading student profile...</div>;
  }

  if (!student) {
    return <div className="empty-state">Student not found</div>;
  }

  return (
    <div className="student-profile-page">
      <div className="page-header">
        <button className="btn btn-secondary" onClick={() => navigate('/students')}>
          <ArrowLeft size={18} />
          Back to Students
        </button>
        <div className="profile-actions">
          <button
            className="btn btn-secondary"
            onClick={() => navigate(`/students/${id}/edit`)}
          >
            <Edit size={18} />
            Edit
          </button>
          <button className="btn btn-danger" onClick={handleDelete}>
            <Trash2 size={18} />
            Delete
          </button>
        </div>
      </div>

      <div className="profile-container">
        <div className="profile-header card">
          <div className="profile-avatar">
            <User size={48} />
          </div>
          <div className="profile-info">
            <h2>{student.first_name} {student.last_name}</h2>
            <p className="profile-usn">{student.usn}</p>
            <div className="profile-badges">
              <span className="badge badge-primary">{student.department_code}</span>
              <span className="badge badge-success">Semester {student.semester}</span>
              <span className="badge badge-primary">{student.cgpa} CGPA</span>
            </div>
          </div>
        </div>

        <div className="profile-details-grid">
          <div className="card">
            <h3 className="card-title">Personal Information</h3>
            <div className="detail-list">
              <div className="detail-item">
                <Mail size={18} />
                <div>
                  <p className="detail-label">Email</p>
                  <p className="detail-value">{student.email}</p>
                </div>
              </div>
              <div className="detail-item">
                <Phone size={18} />
                <div>
                  <p className="detail-label">Phone</p>
                  <p className="detail-value">{student.phone || 'Not provided'}</p>
                </div>
              </div>
              <div className="detail-item">
                <User size={18} />
                <div>
                  <p className="detail-label">Gender</p>
                  <p className="detail-value">{student.gender}</p>
                </div>
              </div>
              <div className="detail-item">
                <Calendar size={18} />
                <div>
                  <p className="detail-label">Date of Birth</p>
                  <p className="detail-value">
                    {student.date_of_birth || 'Not provided'}
                  </p>
                </div>
              </div>
              <div className="detail-item">
                <MapPin size={18} />
                <div>
                  <p className="detail-label">Address</p>
                  <p className="detail-value">{student.address || 'Not provided'}</p>
                </div>
              </div>
            </div>
          </div>

          <div className="card">
            <h3 className="card-title">Academic Information</h3>
            <div className="detail-list">
              <div className="detail-row">
                <span className="detail-label">Department</span>
                <span className="detail-value">{student.department_name}</span>
              </div>
              <div className="detail-row">
                <span className="detail-label">Department Code</span>
                <span className="detail-value">{student.department_code}</span>
              </div>
              <div className="detail-row">
                <span className="detail-label">Semester</span>
                <span className="detail-value">{student.semester}</span>
              </div>
              <div className="detail-row">
                <span className="detail-label">CGPA</span>
                <span className="detail-value">{student.cgpa}</span>
              </div>
              <div className="detail-row">
                <span className="detail-label">Admission Year</span>
                <span className="detail-value">{student.admission_year}</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default StudentProfile;
