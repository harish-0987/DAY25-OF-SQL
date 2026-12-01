-- ====================================================================
-- DAY 25 OF SQL: ADVANCED ER & ENHANCED ER (EER) MODELING IN SQL
-- Topic: Weak Entities, Participation Constraints, Ternary & EER Hierarchies
-- ====================================================================

-- --------------------------------------------------------------------
-- SETUP: DATABASE
-- --------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS day25_db;
USE day25_db;

DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS doctors;
DROP TABLE IF EXISTS instructors;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS employee_dependents;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

-- ====================================================================
-- 1. PARTICIPATION CONSTRAINTS (TOTAL vs PARTIAL) & UNARY RELATIONSHIP
-- ====================================================================
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE
);

-- Demonstrates:
--   - Total Participation (Mandatory): NOT NULL on dept_id (every employee MUST belong to a dept)
--   - Partial Participation (Optional) + Unary/Recursive Relationship: manager_id allows NULL
CREATE TABLE employees (
    emp_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_name VARCHAR(50) NOT NULL,
    dept_id INT NOT NULL,              -- Total participation (Mandatory)
    manager_id INT NULL,               -- Partial participation (Optional) & Unary Self-Relationship
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id),
    FOREIGN KEY (manager_id) REFERENCES employees(emp_id)
);


-- ====================================================================
-- 2. WEAK ENTITY & IDENTIFYING RELATIONSHIP
-- ====================================================================
-- Dependent cannot exist without an Employee (Owner Entity).
-- Uses Composite Primary Key: (emp_id [Owner PK], dependent_name [Partial Key])
-- ON DELETE CASCADE ensures weak entities are removed if the owner is deleted.
CREATE TABLE employee_dependents (
    emp_id INT NOT NULL,
    dependent_name VARCHAR(50) NOT NULL, -- Partial Key (Discriminator)
    relationship VARCHAR(30) NOT NULL,
    birth_date DATE NOT NULL,
    PRIMARY KEY (emp_id, dependent_name),
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id) ON DELETE CASCADE
);


-- ====================================================================
-- 3. ENHANCED ER (EER): SPECIALIZATION / GENERALIZATION (SUPERTYPE -> SUBTYPES)
-- ====================================================================
-- Supertype Entity: Users (Shared common attributes)
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(60) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    user_role ENUM('Student', 'Instructor') NOT NULL,
    created_at DATE DEFAULT (CURRENT_DATE)
);

-- Subtype 1: Students (Inherits user_id as both PK and FK)
CREATE TABLE students (
    user_id INT PRIMARY KEY,
    enrollment_no VARCHAR(20) NOT NULL UNIQUE,
    major VARCHAR(50) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Subtype 2: Instructors (Inherits user_id as both PK and FK)
CREATE TABLE instructors (
    user_id INT PRIMARY KEY,
    specialization VARCHAR(50) NOT NULL,
    hourly_rate DECIMAL(8, 2) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);


-- ====================================================================
-- 4. TERNARY RELATIONSHIP (DEGREE 3: DOCTOR - PATIENT - CLINIC ROOM)
-- ====================================================================
CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    doctor_name VARCHAR(50) NOT NULL,
    department VARCHAR(50) NOT NULL
);

CREATE TABLE patients (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_name VARCHAR(50) NOT NULL,
    phone VARCHAR(20) NOT NULL
);

-- Ternary Associative Entity linking Doctor, Patient, and Appointment Date/Slot
CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,
    doctor_id INT NOT NULL,
    patient_id INT NOT NULL,
    room_no VARCHAR(10) NOT NULL,
    appointment_date DATETIME NOT NULL,
    diagnosis VARCHAR(100),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);


-- ====================================================================
-- 5. INSERT SAMPLE DATA
-- ====================================================================
INSERT INTO departments VALUES (1, 'Engineering'), (2, 'HR');

INSERT INTO employees (emp_name, dept_id, manager_id) VALUES
('Harish', 1, NULL), -- Top-level manager (Partial participation in 'manages')
('Rahul',  1, 1),    -- Reports to Harish
('Priya',  2, 1);    -- Reports to Harish

INSERT INTO employee_dependents VALUES
(1, 'Aarav', 'Child',  '2019-06-15'),
(1, 'Meera', 'Spouse', '1997-02-10'),
(2, 'Rohan', 'Child',  '2021-09-20');

INSERT INTO users (full_name, email, user_role) VALUES
('Ananya Iyer', 'ananya@edu.org', 'Student'),
('Vikram Rao',  'vikram@edu.org', 'Instructor');

INSERT INTO students (user_id, enrollment_no, major) VALUES
(1, 'STU-2026-01', 'Data Science');

INSERT INTO instructors (user_id, specialization, hourly_rate) VALUES
(2, 'Database Systems', 1500.00);

INSERT INTO doctors (doctor_name, department) VALUES ('Dr. Nair', 'Cardiology');
INSERT INTO patients (patient_name, phone) VALUES ('Suresh', '9876501234');
INSERT INTO appointments (doctor_id, patient_id, room_no, appointment_date, diagnosis) VALUES
(1, 1, 'R-204', '2026-12-05 10:30:00', 'Routine Checkup');


-- ====================================================================
-- 6. QUERIES: EXPLORING ADVANCED ER RELATIONSHIPS
-- ====================================================================

-- Query 1: Weak Entity Lookup (Employees & their Dependents)
SELECT 
    e.emp_name AS employee,
    d.dependent_name,
    d.relationship,
    d.birth_date
FROM employees e
INNER JOIN employee_dependents d ON e.emp_id = d.emp_id;

-- Query 2: Unary (Recursive) Relationship (Employee -> Manager)
SELECT 
    e.emp_name AS employee,
    COALESCE(m.emp_name, 'Executive / No Manager') AS reports_to
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id;

-- Query 3: EER Supertype-Subtype Query (Users + Student/Instructor details)
SELECT 
    u.user_id,
    u.full_name,
    u.user_role,
    s.enrollment_no,
    s.major,
    i.specialization,
    i.hourly_rate
FROM users u
LEFT JOIN students s ON u.user_id = s.user_id
LEFT JOIN instructors i ON u.user_id = i.user_id;

-- Query 4: Ternary Relationship Query (Doctor + Patient + Room Appointment)
SELECT 
    a.appointment_id,
    d.doctor_name,
    p.patient_name,
    a.room_no,
    a.appointment_date,
    a.diagnosis
FROM appointments a
INNER JOIN doctors d ON a.doctor_id = d.doctor_id
INNER JOIN patients p ON a.patient_id = p.patient_id;
