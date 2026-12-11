-- ============================================================
-- STUDENT PLACEMENT MANAGEMENT SYSTEM
-- Database: MySQL 8.0+
-- File: Student_Placement_Management_System.sql
--
-- HOW TO RUN:
-- 1. Open MySQL Workbench.
-- 2. Open this file.
-- 3. Execute the entire script (lightning bolt).
-- 4. Refresh Schemas and select PlacementDB.
--
-- This script creates the database, tables, sample data, views,
-- and example queries. It is designed to be re-runnable.
-- ============================================================

-- 1. DATABASE SETUP
CREATE DATABASE IF NOT EXISTS PlacementDB;
USE PlacementDB;

-- Drop dependent objects first so the script can be run again.
DROP VIEW IF EXISTS Placement_Report;
DROP VIEW IF EXISTS Job_Application_Summary;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS Placements;
DROP TABLE IF EXISTS Applications;
DROP TABLE IF EXISTS Jobs;
DROP TABLE IF EXISTS Companies;
DROP TABLE IF EXISTS Students;
SET FOREIGN_KEY_CHECKS = 1;

-- 2. TABLE CREATION

CREATE TABLE Students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    cgpa DECIMAL(3,2) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15),
    graduation_year INT NOT NULL,
    CONSTRAINT chk_student_cgpa CHECK (cgpa BETWEEN 0 AND 10)
);

CREATE TABLE Companies (
    company_id INT PRIMARY KEY AUTO_INCREMENT,
    company_name VARCHAR(100) NOT NULL,
    location VARCHAR(100),
    industry VARCHAR(100)
);

CREATE TABLE Jobs (
    job_id INT PRIMARY KEY AUTO_INCREMENT,
    company_id INT NOT NULL,
    job_role VARCHAR(100) NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    minimum_cgpa DECIMAL(3,2) NOT NULL,
    vacancies INT NOT NULL DEFAULT 1,
    CONSTRAINT chk_job_salary CHECK (salary >= 0),
    CONSTRAINT chk_job_cgpa CHECK (minimum_cgpa BETWEEN 0 AND 10),
    CONSTRAINT chk_job_vacancies CHECK (vacancies >= 0),
    CONSTRAINT fk_jobs_company
        FOREIGN KEY (company_id) REFERENCES Companies(company_id)
);

CREATE TABLE Applications (
    application_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    job_id INT NOT NULL,
    application_date DATE NOT NULL,
    status ENUM('Applied', 'Shortlisted', 'Selected', 'Rejected')
        NOT NULL DEFAULT 'Applied',
    CONSTRAINT fk_applications_student
        FOREIGN KEY (student_id) REFERENCES Students(student_id),
    CONSTRAINT fk_applications_job
        FOREIGN KEY (job_id) REFERENCES Jobs(job_id),
    CONSTRAINT uq_student_job UNIQUE (student_id, job_id)
);

CREATE TABLE Placements (
    placement_id INT PRIMARY KEY AUTO_INCREMENT,
    application_id INT NOT NULL UNIQUE,
    placement_date DATE NOT NULL,
    package DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_placement_package CHECK (package >= 0),
    CONSTRAINT fk_placements_application
        FOREIGN KEY (application_id)
        REFERENCES Applications(application_id)
);

-- 3. SAMPLE DATA

INSERT INTO Students
(name, department, cgpa, email, phone, graduation_year)
VALUES
('Arun',   'CSE', 8.70, 'arun@gmail.com',   '9876543210', 2026),
('Priya',  'IT',  9.10, 'priya@gmail.com',  '9876543211', 2026),
('Karthik','ECE', 7.80, 'karthik@gmail.com','9876543212', 2026),
('Divya',  'CSE', 8.40, 'divya@gmail.com',  '9876543213', 2026),
('Rahul',  'IT',  7.50, 'rahul@gmail.com',  '9876543214', 2026),
('Meena',  'EEE', 8.90, 'meena@gmail.com',  '9876543215', 2026),
('Vijay',  'CSE', 9.30, 'vijay@gmail.com',  '9876543216', 2026),
('Anitha', 'IT',  8.20, 'anitha@gmail.com', '9876543217', 2026);

INSERT INTO Companies (company_name, location, industry)
VALUES
('TCS',       'Chennai',    'IT Services'),
('Infosys',   'Bangalore',  'IT Services'),
('Wipro',     'Coimbatore', 'IT Services'),
('Accenture', 'Chennai',    'Consulting'),
('Zoho',      'Chennai',    'Software');

INSERT INTO Jobs
(company_id, job_role, salary, minimum_cgpa, vacancies)
VALUES
(1, 'Java Developer',     450000, 7.00, 10),
(2, 'Software Engineer',  500000, 7.50,  8),
(3, 'Web Developer',      400000, 7.00,  5),
(4, 'Data Analyst',       550000, 8.00,  6),
(5, 'SQL Developer',      600000, 8.00,  4),
(1, 'System Engineer',    350000, 6.50, 12);

INSERT INTO Applications
(student_id, job_id, application_date, status)
VALUES
(1, 1, '2026-01-10', 'Selected'),
(2, 2, '2026-01-11', 'Selected'),
(3, 3, '2026-01-12', 'Rejected'),
(4, 1, '2026-01-13', 'Shortlisted'),
(5, 4, '2026-01-14', 'Applied'),
(6, 5, '2026-01-15', 'Selected'),
(7, 2, '2026-01-16', 'Shortlisted'),
(8, 3, '2026-01-17', 'Applied'),
(1, 6, '2026-01-18', 'Applied'),
(4, 5, '2026-01-19', 'Selected');

INSERT INTO Placements (application_id, placement_date, package)
VALUES
(1,  '2026-02-01', 450000),
(2,  '2026-02-02', 500000),
(6,  '2026-02-03', 600000),
(10, '2026-02-04', 600000);

-- 4. VIEWS

-- Full placement report with student, company and job information.
CREATE VIEW Placement_Report AS
SELECT
    p.placement_id,
    s.student_id,
    s.name AS student_name,
    s.department,
    c.company_name,
    j.job_role,
    p.package,
    p.placement_date
FROM Placements p
JOIN Applications a ON p.application_id = a.application_id
JOIN Students s ON a.student_id = s.student_id
JOIN Jobs j ON a.job_id = j.job_id
JOIN Companies c ON j.company_id = c.company_id;

-- Number of applications and selected applicants for each job.
CREATE VIEW Job_Application_Summary AS
SELECT
    j.job_id,
    j.job_role,
    c.company_name,
    COUNT(a.application_id) AS total_applications,
    SUM(CASE WHEN a.status = 'Selected' THEN 1 ELSE 0 END)
        AS selected_applicants
FROM Jobs j
JOIN Companies c ON j.company_id = c.company_id
LEFT JOIN Applications a ON j.job_id = a.job_id
GROUP BY j.job_id, j.job_role, c.company_name;

-- 5. BASIC SQL / CRUD EXAMPLES
-- Run these individually when practising. The UPDATE changes Arun's
-- CGPA to 9.00. The DELETE example is commented out to preserve data.

-- READ: Display all students.
SELECT * FROM Students;

-- READ: Display only CSE students.
SELECT * FROM Students WHERE department = 'CSE';

-- READ: Students with CGPA greater than 8.
SELECT name, cgpa FROM Students WHERE cgpa > 8.00;

-- CREATE: Add a new student (uncomment to practise).
-- INSERT INTO Students
-- (name, department, cgpa, email, phone, graduation_year)
-- VALUES ('New Student', 'CSE', 8.10, 'newstudent@gmail.com',
--         '9000000000', 2026);

-- UPDATE: Example update (uncomment to practise).
-- UPDATE Students SET cgpa = 9.00 WHERE student_id = 1;

-- DELETE: Example delete (uncomment only if you intend to remove it).
-- DELETE FROM Students WHERE student_id = 8;

-- 6. INTERVIEW-PRACTICE QUERIES

-- Q1. Sort students by CGPA, highest first.
SELECT name, department, cgpa
FROM Students
ORDER BY cgpa DESC;

-- Q2. Find the highest CGPA.
SELECT MAX(cgpa) AS highest_cgpa FROM Students;

-- Q3. Find the average CGPA.
SELECT ROUND(AVG(cgpa), 2) AS average_cgpa FROM Students;

-- Q4. Count students in each department.
SELECT department, COUNT(*) AS total_students
FROM Students
GROUP BY department;

-- Q5. Departments having more than one student.
SELECT department, COUNT(*) AS total_students
FROM Students
GROUP BY department
HAVING COUNT(*) > 1;

-- Q6. Display each application with student, company and job details.
SELECT
    s.name,
    c.company_name,
    j.job_role,
    a.application_date,
    a.status
FROM Students s
JOIN Applications a ON s.student_id = a.student_id
JOIN Jobs j ON a.job_id = j.job_id
JOIN Companies c ON j.company_id = c.company_id
ORDER BY a.application_id;

-- Q7. Find students whose application status is Selected.
SELECT s.name, j.job_role, a.status
FROM Students s
JOIN Applications a ON s.student_id = a.student_id
JOIN Jobs j ON a.job_id = j.job_id
WHERE a.status = 'Selected';

-- Q8. List students who meet the CGPA requirement for each job.
SELECT
    s.name,
    s.cgpa,
    c.company_name,
    j.job_role,
    j.minimum_cgpa
FROM Students s
CROSS JOIN Jobs j
JOIN Companies c ON j.company_id = c.company_id
WHERE s.cgpa >= j.minimum_cgpa
ORDER BY s.name, c.company_name;

-- Q9. Students whose CGPA is above the overall average.
SELECT name, cgpa
FROM Students
WHERE cgpa > (SELECT AVG(cgpa) FROM Students);

-- Q10. Highest salary offered.
SELECT MAX(salary) AS highest_salary FROM Jobs;

-- Q11. Count applications for every job, including jobs with zero applications.
SELECT
    j.job_role,
    COUNT(a.application_id) AS total_applications
FROM Jobs j
LEFT JOIN Applications a ON j.job_id = a.job_id
GROUP BY j.job_id, j.job_role
ORDER BY j.job_id;

-- Q12. Students who have not applied for any job.
SELECT s.student_id, s.name
FROM Students s
LEFT JOIN Applications a ON s.student_id = a.student_id
WHERE a.application_id IS NULL;

-- Q13. Count job openings for each company.
SELECT
    c.company_name,
    COUNT(j.job_id) AS total_jobs
FROM Companies c
LEFT JOIN Jobs j ON c.company_id = j.company_id
GROUP BY c.company_id, c.company_name;

-- Q14. Average placement package.
SELECT ROUND(AVG(package), 2) AS average_package
FROM Placements;

-- Q15. Student with the highest placement package.
SELECT
    s.name,
    c.company_name,
    j.job_role,
    p.package
FROM Placements p
JOIN Applications a ON p.application_id = a.application_id
JOIN Students s ON a.student_id = s.student_id
JOIN Jobs j ON a.job_id = j.job_id
JOIN Companies c ON j.company_id = c.company_id
ORDER BY p.package DESC
LIMIT 1;

-- Q16. Count applications by status.
SELECT status, COUNT(*) AS total
FROM Applications
GROUP BY status;

-- Q17. Find companies offering salary above 450000.
SELECT c.company_name, j.job_role, j.salary
FROM Companies c
JOIN Jobs j ON c.company_id = j.company_id
WHERE j.salary > 450000
ORDER BY j.salary DESC;

-- Q18. Find students who applied to more than one job.
SELECT
    s.student_id,
    s.name,
    COUNT(a.application_id) AS applications_count
FROM Students s
JOIN Applications a ON s.student_id = a.student_id
GROUP BY s.student_id, s.name
HAVING COUNT(a.application_id) > 1;

-- Q19. Find the number of placements in each department.
SELECT s.department, COUNT(p.placement_id) AS total_placements
FROM Placements p
JOIN Applications a ON p.application_id = a.application_id
JOIN Students s ON a.student_id = s.student_id
GROUP BY s.department;

-- Q20. Placement statistics.
SELECT
    COUNT(*) AS total_placements,
    ROUND(AVG(package), 2) AS average_package,
    MAX(package) AS highest_package,
    MIN(package) AS lowest_package
FROM Placements;

-- 7. VIEW REPORTS
SELECT * FROM Placement_Report;
SELECT * FROM Job_Application_Summary;

-- 8. DATABASE VERIFICATION
SHOW TABLES;
DESCRIBE Students;
DESCRIBE Companies;
DESCRIBE Jobs;
DESCRIBE Applications;
DESCRIBE Placements;

-- End of project.
