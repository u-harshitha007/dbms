import { useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Search, Filter, Edit, Trash2, Eye, ChevronLeft, ChevronRight } from 'lucide-react';
import { studentAPI, departmentAPI } from '../services/api';
import './Students.css';

const Students = () => {
  const navigate = useNavigate();
  const [students, setStudents] = useState([]);
  const [departments, setDepartments] = useState([]);
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedDept, setSelectedDept] = useState('');
  const [selectedSem, setSelectedSem] = useState('');
  const [pagination, setPagination] = useState({
    page: 1,
    pageSize: 10,
    total: 0,
    totalPages: 0,
  });
  const [deleteModal, setDeleteModal] = useState({ show: false, student: null });

  useEffect(() => {
    fetchDepartments();
  }, []);

  useEffect(() => {
    fetchStudents();
  }, [searchTerm, selectedDept, selectedSem, pagination.page]);

  const fetchDepartments = async () => {
    try {
      const response = await departmentAPI.getAll();
      setDepartments(response.data);
    } catch (error) {
      console.error('Error fetching departments:', error);
    }
  };

  const fetchStudents = async () => {
    try {
      setLoading(true);
      const params = {
        skip: (pagination.page - 1) * pagination.pageSize,
        limit: pagination.pageSize,
      };
      
      if (searchTerm) params.search = searchTerm;
      if (selectedDept) params.department_id = selectedDept;
      if (selectedSem) params.semester = selectedSem;

      const response = await studentAPI.getAll(params);
      setStudents(response.data.students);
      setPagination(prev => ({
        ...prev,
        total: response.data.total,
        totalPages: response.data.total_pages,
      }));
    } catch (error) {
      console.error('Error fetching students:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleDelete = async () => {
    if (!deleteModal.student) return;

    try {
      await studentAPI.delete(deleteModal.student.student_id);
      setDeleteModal({ show: false, student: null });
      fetchStudents();
    } catch (error) {
      console.error('Error deleting student:', error);
      alert('Failed to delete student');
    }
  };

  const handleSearch = (e) => {
    setSearchTerm(e.target.value);
    setPagination(prev => ({ ...prev, page: 1 }));
  };

  const handleDeptFilter = (e) => {
    setSelectedDept(e.target.value);
    setPagination(prev => ({ ...prev, page: 1 }));
  };

  const handleSemFilter = (e) => {
    setSelectedSem(e.target.value);
    setPagination(prev => ({ ...prev, page: 1 }));
  };

  return (
    <div className="students-page">
      {/* Header */}
      <div className="page-header">
        <div>
          <h2>Students Management</h2>
          <p className="text-secondary">Manage and view all student records</p>
        </div>
        <Link to="/add-student" className="btn btn-primary">
          Add Student
        </Link>
      </div>

      {/* Filters */}
      <div className="filters-bar card">
        <div className="search-input">
          <Search size={18} />
          <input
            type="text"
            placeholder="Search by name, USN, or email..."
            value={searchTerm}
            onChange={handleSearch}
          />
        </div>

        <select
          className="form-select"
          value={selectedDept}
          onChange={handleDeptFilter}
        >
          <option value="">All Departments</option>
          {departments.map((dept) => (
            <option key={dept.department_id} value={dept.department_id}>
              {dept.department_code}
            </option>
          ))}
        </select>

        <select
          className="form-select"
          value={selectedSem}
          onChange={handleSemFilter}
        >
          <option value="">All Semesters</option>
          {[1, 2, 3, 4, 5, 6, 7, 8].map((sem) => (
            <option key={sem} value={sem}>
              Semester {sem}
            </option>
          ))}
        </select>
      </div>

      {/* Students Table */}
      <div className="card">
        {loading ? (
          <div className="loading">Loading students...</div>
        ) : students.length === 0 ? (
          <div className="empty-state">
            <p>No students found</p>
          </div>
        ) : (
          <>
            <div className="table-container">
              <table>
                <thead>
                  <tr>
                    <th>USN</th>
                    <th>Student Name</th>
                    <th>Email</th>
                    <th>Department</th>
                    <th>Semester</th>
                    <th>CGPA</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {students.map((student) => (
                    <tr key={student.student_id}>
                      <td><strong>{student.usn}</strong></td>
                      <td>{student.first_name} {student.last_name}</td>
                      <td>{student.email}</td>
                      <td><span className="badge badge-primary">{student.department_code}</span></td>
                      <td>{student.semester}</td>
                      <td><strong>{student.cgpa}</strong></td>
                      <td>
                        <div className="action-buttons">
                          <button
                            className="icon-btn-sm"
                            onClick={() => navigate(`/students/${student.student_id}`)}
                            title="View"
                          >
                            <Eye size={16} />
                          </button>
                          <button
                            className="icon-btn-sm"
                            onClick={() => navigate(`/students/${student.student_id}/edit`)}
                            title="Edit"
                          >
                            <Edit size={16} />
                          </button>
                          <button
                            className="icon-btn-sm danger"
                            onClick={() => setDeleteModal({ show: true, student })}
                            title="Delete"
                          >
                            <Trash2 size={16} />
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            {/* Pagination */}
            <div className="pagination">
              <span className="pagination-info">
                Showing {((pagination.page - 1) * pagination.pageSize) + 1} to{' '}
                {Math.min(pagination.page * pagination.pageSize, pagination.total)} of{' '}
                {pagination.total} students
              </span>
              <div className="pagination-controls">
                <button
                  className="btn btn-sm btn-secondary"
                  onClick={() => setPagination(prev => ({ ...prev, page: prev.page - 1 }))}
                  disabled={pagination.page === 1}
                >
                  <ChevronLeft size={16} />
                  Previous
                </button>
                <span className="page-number">Page {pagination.page} of {pagination.totalPages}</span>
                <button
                  className="btn btn-sm btn-secondary"
                  onClick={() => setPagination(prev => ({ ...prev, page: prev.page + 1 }))}
                  disabled={pagination.page >= pagination.totalPages}
                >
                  Next
                  <ChevronRight size={16} />
                </button>
              </div>
            </div>
          </>
        )}
      </div>

      {/* Delete Modal */}
      {deleteModal.show && (
        <div className="modal-overlay" onClick={() => setDeleteModal({ show: false, student: null })}>
          <div className="modal" onClick={(e) => e.stopPropagation()}>
            <div className="modal-header">
              <h3 className="modal-title">Delete Student</h3>
            </div>
            <div className="modal-body">
              <p>
                Are you sure you want to delete {deleteModal.student?.first_name}{' '}
                {deleteModal.student?.last_name} ({deleteModal.student?.usn})?
              </p>
              <p style={{ color: 'var(--error)', marginTop: '0.5rem' }}>
                This action cannot be undone.
              </p>
            </div>
            <div className="modal-footer">
              <button
                className="btn btn-secondary"
                onClick={() => setDeleteModal({ show: false, student: null })}
              >
                Cancel
              </button>
              <button className="btn btn-danger" onClick={handleDelete}>
                Delete
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default Students;
