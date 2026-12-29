-- ============================================================
-- SAMPLE DATA FOR STUDENT RECORD MANAGEMENT SYSTEM
-- ============================================================
-- This script populates the database with realistic sample data
-- Run this after executing schema.sql

USE student_management_db;

-- ============================================================
-- INSERT DEPARTMENTS
-- ============================================================
-- Insert 5 departments

INSERT INTO departments (department_name, department_code) VALUES
('Computer Science and Engineering', 'CSE'),
('Information Science and Engineering', 'ISE'),
('Electronics and Communication Engineering', 'ECE'),
('Artificial Intelligence and Data Science', 'AIDS'),
('Mechanical Engineering', 'ME');

-- ============================================================
-- INSERT STUDENTS
-- ============================================================
-- Insert 25 realistic student records across all departments

INSERT INTO students (usn, first_name, last_name, email, phone, gender, date_of_birth, department_id, semester, cgpa, admission_year, address) VALUES
-- CSE Department (5 students)
('1MS21CS001', 'Rahul', 'Sharma', 'rahul.sharma@college.edu', '9876543210', 'Male', '2003-05-15', 1, 5, 8.75, 2021, 'MG Road, Bangalore'),
('1MS21CS015', 'Priya', 'Patel', 'priya.patel@college.edu', '9876543211', 'Female', '2003-08-22', 1, 5, 9.20, 2021, 'Jayanagar, Bangalore'),
('1MS22CS032', 'Arjun', 'Reddy', 'arjun.reddy@college.edu', '9876543212', 'Male', '2004-02-10', 1, 3, 7.85, 2022, 'Koramangala, Bangalore'),
('1MS23CS045', 'Sneha', 'Kumar', 'sneha.kumar@college.edu', '9876543213', 'Female', '2005-11-03', 1, 1, 8.90, 2023, 'Whitefield, Bangalore'),
('1MS21CS089', 'Vikram', 'Singh', 'vikram.singh@college.edu', '9876543214', 'Male', '2003-07-18', 1, 5, 8.50, 2021, 'Indiranagar, Bangalore'),

-- ISE Department (5 students)
('1MS21IS002', 'Anjali', 'Verma', 'anjali.verma@college.edu', '9876543215', 'Female', '2003-04-25', 2, 5, 9.10, 2021, 'HSR Layout, Bangalore'),
('1MS22IS018', 'Karthik', 'Nair', 'karthik.nair@college.edu', '9876543216', 'Male', '2004-09-14', 2, 3, 8.35, 2022, 'BTM Layout, Bangalore'),
('1MS21IS056', 'Divya', 'Menon', 'divya.menon@college.edu', '9876543217', 'Female', '2003-12-05', 2, 5, 8.95, 2021, 'Electronic City, Bangalore'),
('1MS23IS023', 'Rohan', 'Joshi', 'rohan.joshi@college.edu', '9876543218', 'Male', '2005-03-20', 2, 1, 7.60, 2023, 'Marathahalli, Bangalore'),
('1MS22IS067', 'Meera', 'Krishnan', 'meera.krishnan@college.edu', '9876543219', 'Female', '2004-06-11', 2, 3, 9.05, 2022, 'Yelahanka, Bangalore'),

-- ECE Department (5 students)
('1MS21EC003', 'Aditya', 'Gupta', 'aditya.gupta@college.edu', '9876543220', 'Male', '2003-01-30', 3, 5, 8.20, 2021, 'Rajajinagar, Bangalore'),
('1MS22EC025', 'Pooja', 'Desai', 'pooja.desai@college.edu', '9876543221', 'Female', '2004-10-08', 3, 3, 8.65, 2022, 'Malleshwaram, Bangalore'),
('1MS21EC078', 'Nikhil', 'Hegde', 'nikhil.hegde@college.edu', '9876543222', 'Male', '2003-03-17', 3, 5, 7.90, 2021, 'Banashankari, Bangalore'),
('1MS23EC041', 'Kavya', 'Rao', 'kavya.rao@college.edu', '9876543223', 'Female', '2005-07-29', 3, 1, 8.45, 2023, 'JP Nagar, Bangalore'),
('1MS22EC089', 'Siddharth', 'Iyer', 'siddharth.iyer@college.edu', '9876543224', 'Male', '2004-05-22', 3, 3, 8.80, 2022, 'Basavanagudi, Bangalore'),

-- AIDS Department (5 students)
('1MS21AI004', 'Ishita', 'Pandey', 'ishita.pandey@college.edu', '9876543225', 'Female', '2003-09-12', 4, 5, 9.35, 2021, 'Bellandur, Bangalore'),
('1MS22AI019', 'Aman', 'Khanna', 'aman.khanna@college.edu', '9876543226', 'Male', '2004-11-28', 4, 3, 8.55, 2022, 'Sarjapur Road, Bangalore'),
('1MS21AI053', 'Riya', 'Chopra', 'riya.chopra@college.edu', '9876543227', 'Female', '2003-02-16', 4, 5, 9.15, 2021, 'Old Airport Road, Bangalore'),
('1MS23AI034', 'Tanay', 'Mehta', 'tanay.mehta@college.edu', '9876543228', 'Male', '2005-08-07', 4, 1, 7.95, 2023, 'Hennur Road, Bangalore'),
('1MS22AI072', 'Sakshi', 'Pillai', 'sakshi.pillai@college.edu', '9876543229', 'Female', '2004-04-19', 4, 3, 8.70, 2022, 'Kammanahalli, Bangalore'),

-- ME Department (5 students)
('1MS21ME005', 'Harsh', 'Agarwal', 'harsh.agarwal@college.edu', '9876543230', 'Male', '2003-10-24', 5, 5, 7.75, 2021, 'RT Nagar, Bangalore'),
('1MS22ME027', 'Nidhi', 'Saxena', 'nidhi.saxena@college.edu', '9876543231', 'Female', '2004-12-13', 5, 3, 8.40, 2022, 'Vijayanagar, Bangalore'),
('1MS21ME061', 'Varun', 'Malhotra', 'varun.malhotra@college.edu', '9876543232', 'Male', '2003-06-09', 5, 5, 8.10, 2021, 'Hebbal, Bangalore'),
('1MS23ME038', 'Ananya', 'Bhat', 'ananya.bhat@college.edu', '9876543233', 'Female', '2005-01-26', 5, 1, 7.50, 2023, 'Kalyan Nagar, Bangalore'),
('1MS22ME084', 'Yash', 'Kulkarni', 'yash.kulkarni@college.edu', '9876543234', 'Male', '2004-07-31', 5, 3, 8.25, 2022, 'CV Raman Nagar, Bangalore');

-- ============================================================
-- VERIFY DATA
-- ============================================================

-- Count total records
SELECT 'Total Departments' as Metric, COUNT(*) as Count FROM departments
UNION ALL
SELECT 'Total Students', COUNT(*) FROM students;

-- Students per department
SELECT d.department_name, COUNT(s.student_id) as student_count
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id, d.department_name
ORDER BY student_count DESC;

-- Average CGPA per department
SELECT d.department_name, ROUND(AVG(s.cgpa), 2) as avg_cgpa
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id, d.department_name
ORDER BY avg_cgpa DESC;

-- Students by semester
SELECT semester, COUNT(*) as student_count
FROM students
GROUP BY semester
ORDER BY semester;
