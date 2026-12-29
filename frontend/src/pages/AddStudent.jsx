import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { ArrowLeft, Save } from 'lucide-react';
import { studentAPI, departmentAPI } from '../services/api';
import './AddStudent.css';

const AddStudent = () => {
  const navigate = useNavigate();
  const [departments, setDepartments] = useState([]);
  const [loading, setLoading] = useState(false);
  const [departmentsLoading, setDepartmentsLoading] = useState(true);
  const [errors, setErrors] = useState({});
  const [formData, setFormData] = useState({
    usn: '',
    first_name: '',
    last_name: '',
    email: '',
    phone: '',
    gender: 'Male',
    date_of_birth: '',
    department_id: '',
    semester: '',
    cgpa: '',
    admission_year: new Date().getFullYear(),
    address: '',
  });

  useEffect(() => {
    fetchDepartments();
  }, []);

  const fetchDepartments = async () => {
    try {
      console.log('Fetching departments from API...');
      setDepartmentsLoading(true);
      const response = await departmentAPI.getAll();
      console.log('Departments response:', response.data);
      setDepartments(response.data);
      if (response.data.length === 0) {
        console.warn('No departments found in database');
        alert('No departments found! Please add departments first.');
      }
    } catch (error) {
      console.error('Error fetching departments:', error);
      console.error('Error details:', error.response?.data);
      alert('Failed to load departments. Make sure backend is running on http://localhost:8000');
    } finally {
      setDepartmentsLoading(false);
    }
  };

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData(prev => ({ ...prev, [name]: value }));
    if (errors[name]) {
      setErrors(prev => ({ ...prev, [name]: '' }));
    }
  };

  const validateForm = () => {
    const newErrors = {};

    if (!formData.usn.trim()) newErrors.usn = 'USN is required';
    if (!formData.first_name.trim()) newErrors.first_name = 'First name is required';
    if (!formData.last_name.trim()) newErrors.last_name = 'Last name is required';
    if (!formData.email.trim()) newErrors.email = 'Email is required';
    else if (!/\S+@\S+\.\S+/.test(formData.email)) newErrors.email = 'Invalid email format';
    if (!formData.department_id) newErrors.department_id = 'Department is required';
    if (!formData.semester) newErrors.semester = 'Semester is required';
    if (!formData.admission_year) newErrors.admission_year = 'Admission year is required';
    
    if (formData.cgpa && (parseFloat(formData.cgpa) < 0 || parseFloat(formData.cgpa) > 10)) {
      newErrors.cgpa = 'CGPA must be between 0 and 10';
    }

    setErrors(newErrors);
    return Object.keys(newErrors).length === 0;
  };

  const handleSubmit = async (e) => {
    e.preventDefault();

    if (!validateForm()) return;

    try {
      setLoading(true);
      const submitData = {
        ...formData,
        department_id: parseInt(formData.department_id),
        semester: parseInt(formData.semester),
        cgpa: formData.cgpa ? parseFloat(formData.cgpa) : 0,
        admission_year: parseInt(formData.admission_year),
      };

      await studentAPI.create(submitData);
      alert('Student added successfully!');
      navigate('/students');
    } catch (error) {
      console.error('Error creating student:', error);
      if (error.response?.data?.detail) {
        alert(error.response.data.detail);
      } else {
        alert('Failed to add student. Please try again.');
      }
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="add-student-page">
      <div className="page-header">
        <button className="btn btn-secondary" onClick={() => navigate('/students')}>
          <ArrowLeft size={18} />
          Back to Students
        </button>
      </div>

      <div className="form-container card">
        <h2 className="form-title">Add New Student</h2>
        <p className="text-secondary mb-lg">Fill in the student information below</p>

        <form onSubmit={handleSubmit}>
          {/* Personal Information */}
          <h3 className="section-title">Personal Information</h3>
          <div className="form-grid">
            <div className="form-group">
              <label className="form-label required">USN</label>
              <input
                type="text"
                name="usn"
                className="form-input"
                value={formData.usn}
                onChange={handleChange}
                placeholder="e.g., 1MS21CS001"
              />
              {errors.usn && <div className="form-error">{errors.usn}</div>}
            </div>

            <div className="form-group">
              <label className="form-label required">First Name</label>
              <input
                type="text"
                name="first_name"
                className="form-input"
                value={formData.first_name}
                onChange={handleChange}
              />
              {errors.first_name && <div className="form-error">{errors.first_name}</div>}
            </div>

            <div className="form-group">
              <label className="form-label required">Last Name</label>
              <input
                type="text"
                name="last_name"
                className="form-input"
                value={formData.last_name}
                onChange={handleChange}
              />
              {errors.last_name && <div className="form-error">{errors.last_name}</div>}
            </div>

            <div className="form-group">
              <label className="form-label required">Email</label>
              <input
                type="email"
                name="email"
                className="form-input"
                value={formData.email}
                onChange={handleChange}
                placeholder="student@college.edu"
              />
              {errors.email && <div className="form-error">{errors.email}</div>}
            </div>

            <div className="form-group">
              <label className="form-label">Phone Number</label>
              <input
                type="tel"
                name="phone"
                className="form-input"
                value={formData.phone}
                onChange={handleChange}
                placeholder="9876543210"
              />
            </div>

            <div className="form-group">
              <label className="form-label">Gender</label>
              <select
                name="gender"
                className="form-select"
                value={formData.gender}
                onChange={handleChange}
              >
                <option value="Male">Male</option>
                <option value="Female">Female</option>
                <option value="Other">Other</option>
              </select>
            </div>

            <div className="form-group">
              <label className="form-label">Date of Birth</label>
              <input
                type="date"
                name="date_of_birth"
                className="form-input"
                value={formData.date_of_birth}
                onChange={handleChange}
              />
            </div>
          </div>

          {/* Academic Information */}
          <h3 className="section-title">Academic Information</h3>
          <div className="form-grid">
            <div className="form-group">
              <label className="form-label required">Department</label>
              <select
                name="department_id"
                className="form-select"
                value={formData.department_id}
                onChange={handleChange}
                disabled={departmentsLoading}
              >
                <option value="">
                  {departmentsLoading ? 'Loading departments...' : 'Select Department'}
                </option>
                {departments.map((dept) => (
                  <option key={dept.department_id} value={dept.department_id}>
                    {dept.department_name} ({dept.department_code})
                  </option>
                ))}
              </select>
              {errors.department_id && <div className="form-error">{errors.department_id}</div>}
              {!departmentsLoading && departments.length === 0 && (
                <div className="form-error">No departments available. Please add departments first.</div>
              )}
            </div>

            <div className="form-group">
              <label className="form-label required">Semester</label>
              <select
                name="semester"
                className="form-select"
                value={formData.semester}
                onChange={handleChange}
              >
                <option value="">Select Semester</option>
                {[1, 2, 3, 4, 5, 6, 7, 8].map((sem) => (
                  <option key={sem} value={sem}>
                    Semester {sem}
                  </option>
                ))}
              </select>
              {errors.semester && <div className="form-error">{errors.semester}</div>}
            </div>

            <div className="form-group">
              <label className="form-label">CGPA</label>
              <input
                type="number"
                name="cgpa"
                className="form-input"
                value={formData.cgpa}
                onChange={handleChange}
                step="0.01"
                min="0"
                max="10"
                placeholder="0.00 - 10.00"
              />
              {errors.cgpa && <div className="form-error">{errors.cgpa}</div>}
            </div>

            <div className="form-group">
              <label className="form-label required">Admission Year</label>
              <input
                type="number"
                name="admission_year"
                className="form-input"
                value={formData.admission_year}
                onChange={handleChange}
                min="2000"
                max="2100"
              />
              {errors.admission_year && <div className="form-error">{errors.admission_year}</div>}
            </div>
          </div>

          {/* Address */}
          <div className="form-group">
            <label className="form-label">Address</label>
            <textarea
              name="address"
              className="form-textarea"
              value={formData.address}
              onChange={handleChange}
              rows="3"
              placeholder="Enter complete address"
            />
          </div>

          {/* Submit Buttons */}
          <div className="form-actions">
            <button
              type="button"
              className="btn btn-secondary"
              onClick={() => navigate('/students')}
            >
              Cancel
            </button>
            <button type="submit" className="btn btn-primary" disabled={loading}>
              <Save size={18} />
              {loading ? 'Saving...' : 'Add Student'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

export default AddStudent;
