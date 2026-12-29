/**
 * API Service - Centralized API calls
 * Handles all HTTP requests to the backend
 */

import axios from 'axios';

const API_BASE_URL = 'http://localhost:8000/api';

const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

// ============================================================
// STUDENT API CALLS
// ============================================================

export const studentAPI = {
  // Get all students with optional filters
  getAll: (params = {}) => api.get('/students/', { params }),
  
  // Get student by ID
  getById: (id) => api.get(`/students/${id}`),
  
  // Create new student
  create: (data) => api.post('/students/', data),
  
  // Update student
  update: (id, data) => api.put(`/students/${id}`, data),
  
  // Delete student
  delete: (id) => api.delete(`/students/${id}`),
  
  // Get recent students
  getRecent: (limit = 5) => api.get('/students/recent/list', { params: { limit } }),
};

// ============================================================
// DEPARTMENT API CALLS
// ============================================================

export const departmentAPI = {
  // Get all departments
  getAll: () => api.get('/departments/'),
  
  // Get department by ID
  getById: (id) => api.get(`/departments/${id}`),
  
  // Create new department
  create: (data) => api.post('/departments/', data),
  
  // Update department
  update: (id, data) => api.put(`/departments/${id}`, data),
  
  // Delete department
  delete: (id) => api.delete(`/departments/${id}`),
};

// ============================================================
// DASHBOARD API CALLS
// ============================================================

export const dashboardAPI = {
  // Get dashboard statistics
  getStats: () => api.get('/dashboard/stats'),
  
  // Get department-wise statistics
  getDepartmentStats: () => api.get('/dashboard/department-stats'),
  
  // Get semester-wise statistics
  getSemesterStats: () => api.get('/dashboard/semester-stats'),
};

export default api;
