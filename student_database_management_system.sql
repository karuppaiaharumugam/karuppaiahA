CREATE TABLE departments (
    department_id NUMBER PRIMARY KEY,
    department_name VARCHAR2(100) NOT NULL UNIQUE
);

CREATE TABLE students (
    student_id NUMBER PRIMARY KEY,
    student_name VARCHAR2(100) NOT NULL,
    gender VARCHAR2(10),
    date_of_birth DATE,
    email VARCHAR2(100) UNIQUE,
    phone VARCHAR2(15),
    admission_date DATE DEFAULT SYSDATE,
    department_id NUMBER,
    CONSTRAINT fk_student_department
        FOREIGN KEY (department_id)
        REFERENCES departments(department_id)
);

CREATE TABLE faculty (
    faculty_id NUMBER PRIMARY KEY,
    faculty_name VARCHAR2(100) NOT NULL,
    email VARCHAR2(100) UNIQUE,
    department_id NUMBER REFERENCES
        departments(department_id)
);

CREATE TABLE courses (
    course_id NUMBER PRIMARY KEY,
    course_name VARCHAR2(100) NOT NULL,
    credits NUMBER(2),
    department_id NUMBER REFERENCES
        departments(department_id),
    faculty_id NUMBER REFERENCES faculty(faculty_id),
    CONSTRAINT chk_credits CHECK (credits BETWEEN 1 AND 6)
);

CREATE TABLE enrollments (
    enrollment_id NUMBER PRIMARY KEY,
    student_id NUMBER REFERENCES students(student_id),
    course_id NUMBER REFERENCES courses(course_id),
    semester NUMBER(2),
    academic_year VARCHAR2(9),
    CONSTRAINT uq_enrollment UNIQUE
        (student_id, course_id, academic_year)
);

CREATE TABLE marks (
    mark_id NUMBER PRIMARY KEY,
    enrollment_id NUMBER REFERENCES
        enrollments(enrollment_id),
    exam_type VARCHAR2(20),
    marks_obtained NUMBER(5,2),
    CONSTRAINT chk_marks CHECK
        (marks_obtained BETWEEN 0 AND 100),
    CONSTRAINT uq_exam UNIQUE
        (enrollment_id, exam_type)
);

CREATE TABLE attendance (
    attendance_id NUMBER PRIMARY KEY,
    enrollment_id NUMBER REFERENCES
        enrollments(enrollment_id),
    attendance_date DATE NOT NULL,
    status VARCHAR2(10) CHECK
        (status IN ('Present', 'Absent')),
    CONSTRAINT uq_attendance UNIQUE
        (enrollment_id, attendance_date)
);

-- 8. Fee payments
CREATE TABLE fee_payments (
    payment_id NUMBER PRIMARY KEY,
    student_id NUMBER REFERENCES students(student_id),
    amount_due NUMBER(10,2) NOT NULL,
    amount_paid NUMBER(10,2) DEFAULT 0,
    payment_date DATE,
    CONSTRAINT chk_fee CHECK
        (amount_due >= 0 AND amount_paid >= 0
         AND amount_paid <= amount_due)
);

INSERT INTO departments VALUES (1, 'Computer Science');
INSERT INTO departments VALUES (2, 'Mechanical');
INSERT INTO departments VALUES (3, 'Electrical');
INSERT INTO departments VALUES (4, 'Civil');

INSERT INTO students VALUES
(101, 'Arun Kumar', 'Male',
 DATE '2004-05-12', 'arun@example.com',
 '9000000001', DATE '2023-08-01', 1);

INSERT INTO students VALUES
(102, 'Priya Devi', 'Female',
 DATE '2004-07-18', 'priya@example.com',
 '9000000002', DATE '2023-08-01', 1);

INSERT INTO students VALUES
(103, 'Karthik Raj', 'Male',
 DATE '2003-11-22', 'karthik@example.com',
 '9000000003', DATE '2023-08-02', 2);

INSERT INTO students VALUES
(104, 'Divya S', 'Female',
 DATE '2004-02-15', 'divya@example.com',
 '9000000004', DATE '2023-08-02', 3);

INSERT INTO students VALUES
(105, 'Rahul M', 'Male',
 DATE '2004-09-10', 'rahul@example.com',
 '9000000005', DATE '2023-08-03', 1);

-- Faculty
INSERT INTO faculty VALUES
(201, 'Dr. Kumar', 'kumar@example.com', 1);

INSERT INTO faculty VALUES
(202, 'Dr. Meena', 'meena@example.com', 2);

INSERT INTO faculty VALUES
(203, 'Dr. Ravi', 'ravi@example.com', 3);

-- Courses
INSERT INTO courses VALUES
(301, 'Database Management', 4, 1, 201);

INSERT INTO courses VALUES
(302, 'Python Programming', 4, 1, 201);

INSERT INTO courses VALUES
(303, 'Thermodynamics', 3, 2, 202);

INSERT INTO courses VALUES
(304, 'Electrical Circuits', 3, 3, 203);

-- Enrollments
INSERT INTO enrollments VALUES
(401, 101, 301, 5, '2025-2026');

INSERT INTO enrollments VALUES
(402, 102, 301, 5, '2025-2026');

INSERT INTO enrollments VALUES
(403, 103, 303, 5, '2025-2026');

INSERT INTO enrollments VALUES
(404, 104, 304, 5, '2025-2026');

INSERT INTO enrollments VALUES
(405, 105, 302, 5, '2025-2026');

INSERT INTO enrollments VALUES
(406, 101, 302, 5, '2025-2026');

-- Marks
INSERT INTO marks VALUES (501, 401, 'Final', 92);
INSERT INTO marks VALUES (502, 402, 'Final', 85);
INSERT INTO marks VALUES (503, 403, 'Final', 76);
INSERT INTO marks VALUES (504, 404, 'Final', 88);
INSERT INTO marks VALUES (505, 405, 'Final', 35);
INSERT INTO marks VALUES (506, 406, 'Final', 95);

-- Attendance
INSERT INTO attendance VALUES
(601, 401, DATE '2025-09-01', 'Present');
INSERT INTO attendance VALUES
(602, 401, DATE '2025-09-02', 'Absent');
INSERT INTO attendance VALUES
(603, 402, DATE '2025-09-01', 'Present');
INSERT INTO attendance VALUES
(604, 402, DATE '2025-09-02', 'Present');
INSERT INTO attendance VALUES
(605, 403, DATE '2025-09-01', 'Absent');
INSERT INTO attendance VALUES
(606, 403, DATE '2025-09-02', 'Present');
INSERT INTO attendance VALUES
(607, 404, DATE '2025-09-01', 'Present');
INSERT INTO attendance VALUES
(608, 404, DATE '2025-09-02', 'Present');
INSERT INTO attendance VALUES
(609, 405, DATE '2025-09-01', 'Absent');
INSERT INTO attendance VALUES
(610, 405, DATE '2025-09-02', 'Absent');

-- Fees
INSERT INTO fee_payments VALUES
(701, 101, 50000, 50000, DATE '2025-08-10');

INSERT INTO fee_payments VALUES
(702, 102, 50000, 40000, DATE '2025-08-11');

INSERT INTO fee_payments VALUES
(703, 103, 45000, 45000, DATE '2025-08-12');

INSERT INTO fee_payments VALUES
(704, 104, 48000, 30000, DATE '2025-08-13');

INSERT INTO fee_payments VALUES
(705, 105, 50000, 20000, DATE '2025-08-14');


COMMIT;

SELECT s.student_id, s.student_name,
       d.department_name
FROM students s
INNER JOIN departments d
ON s.department_id = d.department_id;

SELECT s.student_name, c.course_name,
       m.marks_obtained
FROM marks m
JOIN enrollments e
ON m.enrollment_id = e.enrollment_id
JOIN students s
ON e.student_id = s.student_id
JOIN courses c
ON e.course_id = c.course_id
WHERE m.exam_type = 'Final'
ORDER BY m.marks_obtained DESC
FETCH FIRST 3 ROWS ONLY;

select * from attendance;

select student_name, phone
from students
where gender = 'Female';

SELECT
    CASE
        WHEN marks_obtained >= 50 THEN 'Pass'
        ELSE 'Fail'
    END AS result,
    COUNT(*) AS total_students
FROM marks
GROUP BY
    CASE
        WHEN marks_obtained >= 50 THEN 'Pass'
        ELSE 'Fail'
    END;
    
SELECT s.student_name,
       m.marks_obtained,
       RANK() OVER (
           ORDER BY m.marks_obtained DESC
       ) AS student_rank
FROM students s
JOIN enrollments e
ON s.student_id = e.student_id
JOIN marks m
ON e.enrollment_id = m.enrollment_id;

SELECT s.student_name,
       m.marks_obtained,
       CASE
           WHEN m.marks_obtained >= 90 THEN 'A+'
           WHEN m.marks_obtained >= 80 THEN 'A'
           WHEN m.marks_obtained >= 70 THEN 'B'
           WHEN m.marks_obtained >= 60 THEN 'C'
           WHEN m.marks_obtained >= 50 THEN 'D'
           ELSE 'Fail'
       END AS grade
FROM students s
JOIN enrollments e
ON s.student_id = e.student_id
JOIN marks m
ON e.enrollment_id = m.enrollment_id;

SELECT COUNT(*) AS total_students
FROM students;