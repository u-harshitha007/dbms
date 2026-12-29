import { useEffect, useState } from 'react';
import { Building2, Users, Edit, Trash2, Plus } from 'lucide-react';
import { departmentAPI } from '../services/api';
import './Departments.css';

const Departments = () => {
  const [departments, setDepartments] = useState([]);
  const [loading, setLoading] = useState(true);
  const [showModal, setShowModal] = useState(false);
  const [editingDept, setEditingDept] = useState(null);
  const [formData, setFormData] = useState({
    department_name: '',
    department_code: '',
  });

  useEffect(() => {
    fetchDepartments();
  }, []);

  const fetchDepartments = async () => {
    try {
      setLoading(true);
      const response = await departmentAPI.getAll();
      setDepartments(response.data);
    } catch (error) {
      console.error('Error fetching departments:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      if (editingDept) {
        await departmentAPI.update(editingDept.department_id, formData);
        alert('Department updated successfully!');
      } else {
        await departmentAPI.create(formData);
        alert('Department added successfully!');
      }
      setShowModal(false);
      setEditingDept(null);
      setFormData({ department_name: '', department_code: '' });
      fetchDepartments();
    } catch (error) {
      console.error('Error saving department:', error);
      alert(error.response?.data?.detail || 'Failed to save department');
    }
  };

  const handleEdit = (dept) => {
    setEditingDept(dept);
    setFormData({
      department_name: dept.department_name,
      department_code: dept.department_code,
    });
    setShowModal(true);
  };

  const handleDelete = async (dept) => {
    if (!confirm(`Delete ${dept.department_name}?`)) return;
    try {
      await departmentAPI.delete(dept.department_id);
      alert('Department deleted successfully!');
      fetchDepartments();
    } catch (error) {
      console.error('Error deleting department:', error);
      alert(error.response?.data?.detail || 'Failed to delete department');
    }
  };

  const openAddModal = () => {
    setEditingDept(null);
    setFormData({ department_name: '', department_code: '' });
    setShowModal(true);
  };

  return (
    <div className="departments-page">
      <div className="page-header">
        <div>
          <h2>Departments</h2>
          <p className="text-secondary">Manage college departments</p>
        </div>
        <button className="btn btn-primary" onClick={openAddModal}>
          <Plus size={18} />
          Add Department
        </button>
      </div>

      {loading ? (
        <div className="loading">Loading departments...</div>
      ) : (
        <div className="departments-grid">
          {departments.map((dept) => (
            <div key={dept.department_id} className="dept-card">
              <div className="dept-card-header">
                <div className="dept-icon">
                  <Building2 size={28} />
                </div>
                <div className="dept-actions">
                  <button className="icon-btn-sm" onClick={() => handleEdit(dept)}>
                    <Edit size={16} />
                  </button>
                  <button className="icon-btn-sm danger" onClick={() => handleDelete(dept)}>
                    <Trash2 size={16} />
                  </button>
                </div>
              </div>
              <h3 className="dept-code">{dept.department_code}</h3>
              <p className="dept-name">{dept.department_name}</p>
              <div className="dept-stats">
                <Users size={16} />
                <span>{dept.student_count || 0} Students</span>
              </div>
            </div>
          ))}
        </div>
      )}

      {showModal && (
        <div className="modal-overlay" onClick={() => setShowModal(false)}>
          <div className="modal" onClick={(e) => e.stopPropagation()}>
            <div className="modal-header">
              <h3 className="modal-title">
                {editingDept ? 'Edit Department' : 'Add Department'}
              </h3>
            </div>
            <form onSubmit={handleSubmit}>
              <div className="modal-body">
                <div className="form-group">
                  <label className="form-label required">Department Name</label>
                  <input
                    type="text"
                    className="form-input"
                    value={formData.department_name}
                    onChange={(e) =>
                      setFormData({ ...formData, department_name: e.target.value })
                    }
                    required
                  />
                </div>
                <div className="form-group">
                  <label className="form-label required">Department Code</label>
                  <input
                    type="text"
                    className="form-input"
                    value={formData.department_code}
                    onChange={(e) =>
                      setFormData({ ...formData, department_code: e.target.value })
                    }
                    required
                  />
                </div>
              </div>
              <div className="modal-footer">
                <button
                  type="button"
                  className="btn btn-secondary"
                  onClick={() => setShowModal(false)}
                >
                  Cancel
                </button>
                <button type="submit" className="btn btn-primary">
                  {editingDept ? 'Update' : 'Add'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
};

export default Departments;
