import { useEffect, useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { ArrowLeft, Save } from 'lucide-react';
import { studentAPI, departmentAPI } from '../services/api';
import '../pages/AddStudent.css';

const EditStudent = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const [departments, setDepartments] = useState([]);
  const [loading, setLoading] = useState(false);
  const [formData, setFormData] = useState(null);

  useEffect(() => {
    fetchData();
  }, [id]);

  const fetchData = async () => {
    try {
      const [studentRes, deptRes] = await Promise.all([
        studentAPI.getById(id),
        departmentAPI.getAll(),
      ]);
      
      const student = studentRes.data;
      setFormData({
        usn: student.usn,
        first_name: student.first_name,
        last_name: student.last_name,
        email: student.email,
        phone: student.phone || '',
        gender: student.gender,
        date_of_birth: student.date_of_birth || '',
        department_id: student.department_id,
        semester: student.semester,
        cgpa: student.cgpa,
        admission_year: student.admission_year,
        address: student.address || '',
      });
      setDepartments(deptRes.data);
    } catch (error) {
      console.error('Error fetching data:', error);
      alert('Failed to load student data');
      navigate('/students');
    }
  };

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData(prev => ({ ...prev, [name]: value }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      setLoading(true);
      const submitData = {
        ...formData,
        department_id: parseInt(formData.department_id),
        semester: parseInt(formData.semester),
        cgpa: parseFloat(formData.cgpa),
        admission_year: parseInt(formData.admission_year),
      };
      await studentAPI.update(id, submitData);
      alert('Student updated successfully!');
      navigate(`/students/${id}`);
    } catch (error) {
      console.error('Error updating student:', error);
      alert(error.response?.data?.detail || 'Failed to update student');
    } finally {
      setLoading(false);
    }
  };

  if (!formData) {
    return <div className="loading">Loading...</div>;
  }

  return (
    <div className="add-student-page">
      <div className="page-header">
        <button className="btn btn-secondary" onClick={() => navigate(`/students/${id}`)}>
          <ArrowLeft size={18} />
          Back to Profile
        </button>
      </div>

      <div className="form-container card">
        <h2 className="form-title">Edit Student</h2>
        <p className="text-secondary mb-lg">Update student information</p>

        <form onSubmit={handleSubmit}>
          <h3 className="section-title">Personal Information</h3>
          <div className="form-grid">
            <div className="form-group">
              <label className="form-label required">USN</label>
              <input type="text" name="usn" className="form-input" value={formData.usn} onChange={handleChange} required />
            </div>
            <div className="form-group">
              <label className="form-label required">First Name</label>
              <input type="text" name="first_name" className="form-input" value={formData.first_name} onChange={handleChange} required />
            </div>
            <div className="form-group">
              <label className="form-label required">Last Name</label>
              <input type="text" name="last_name" className="form-input" value={formData.last_name} onChange={handleChange} required />
            </div>
            <div className="form-group">
              <label className="form-label required">Email</label>
              <input type="email" name="email" className="form-input" value={formData.email} onChange={handleChange} required />
            </div>
            <div className="form-group">
              <label className="form-label">Phone</label>
              <input type="tel" name="phone" className="form-input" value={formData.phone} onChange={handleChange} />
            </div>
            <div className="form-group">
              <label className="form-label">Gender</label>
              <select name="gender" className="form-select" value={formData.gender} onChange={handleChange}>
                <option value="Male">Male</option>
                <option value="Female">Female</option>
                <option value="Other">Other</option>
              </select>
            </div>
            <div className="form-group">
              <label className="form-label">Date of Birth</label>
              <input type="date" name="date_of_birth" className="form-input" value={formData.date_of_birth} onChange={handleChange} />
            </div>
          </div>

          <h3 className="section-title">Academic Information</h3>
          <div className="form-grid">
            <div className="form-group">
              <label className="form-label required">Department</label>
              <select name="department_id" className="form-select" value={formData.department_id} onChange={handleChange} required>
                {departments.map((dept) => (
                  <option key={dept.department_id} value={dept.department_id}>
                    {dept.department_name} ({dept.department_code})
                  </option>
                ))}
              </select>
            </div>
            <div className="form-group">
              <label className="form-label required">Semester</label>
              <select name="semester" className="form-select" value={formData.semester} onChange={handleChange} required>
                {[1, 2, 3, 4, 5, 6, 7, 8].map((sem) => (
                  <option key={sem} value={sem}>Semester {sem}</option>
                ))}
              </select>
            </div>
            <div className="form-group">
              <label className="form-label">CGPA</label>
              <input type="number" name="cgpa" className="form-input" value={formData.cgpa} onChange={handleChange} step="0.01" min="0" max="10" />
            </div>
            <div className="form-group">
              <label className="form-label required">Admission Year</label>
              <input type="number" name="admission_year" className="form-input" value={formData.admission_year} onChange={handleChange} required />
            </div>
          </div>

          <div className="form-group">
            <label className="form-label">Address</label>
            <textarea name="address" className="form-textarea" value={formData.address} onChange={handleChange} rows="3" />
          </div>

          <div className="form-actions">
            <button type="button" className="btn btn-secondary" onClick={() => navigate(`/students/${id}`)}>
              Cancel
            </button>
            <button type="submit" className="btn btn-primary" disabled={loading}>
              <Save size={18} />
              {loading ? 'Saving...' : 'Update Student'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

export default EditStudent;
