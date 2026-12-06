
-- ------------------------------------------------------------
-- ~~~ Roy Phelps ~~~
-- Student Dropout and Academic Success Database
-- Part A - Environment Setup and Cleanup
-- ------------------------------------------------------------

SET SQLBLANKLINES ON
SET DEFINE OFF
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON

-- Stop script execution if a SQL statement fails.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

-- Drop existing project tables in reverse dependency order.
-- Ignore ORA-00942 (table does not exist).


BEGIN
EXECUTE IMMEDIATE 'DROP TABLE ACADEMIC_PERFORMANCE';
EXCEPTION
WHEN OTHERS THEN
IF SQLCODE != -942 THEN -- -942 is the table does not exist 
RAISE;
END IF;
END;
/
BEGIN
EXECUTE IMMEDIATE 'DROP TABLE STUDENT';
EXCEPTION
WHEN OTHERS THEN
IF SQLCODE != -942 THEN
RAISE;
END IF;
END;
/
BEGIN
EXECUTE IMMEDIATE 'DROP TABLE PARENT_QUALIFICATION';
EXCEPTION
WHEN OTHERS THEN
IF SQLCODE != -942 THEN
RAISE;
END IF;
END;
/
BEGIN
EXECUTE IMMEDIATE 'DROP TABLE STUDENT_OUTCOME';
EXCEPTION
WHEN OTHERS THEN
IF SQLCODE != -942 THEN
RAISE;
END IF;
END;
/
BEGIN
EXECUTE IMMEDIATE 'DROP TABLE ACADEMIC_PROGRAM';
EXCEPTION
WHEN OTHERS THEN
IF SQLCODE != -942 THEN
RAISE;
END IF;
END;
/

-- ------------------------------------------------------------
-- PART B: CREATE DATABASE TABLES
-- ------------------------------------------------------------


-- ------------------------------------------------------------
-- ACADEMIC_PROGRAM
-- Stores academic programs available to students.
-- ------------------------------------------------------------

CREATE TABLE ACADEMIC_PROGRAM 
(
    program_id NUMBER(5) PRIMARY KEY,
    program_name VARCHAR2(100) NOT NULL
);


-- ------------------------------------------------------------
-- STUDENT_OUTCOME
-- Stores the three possible student outcomes.
-- ------------------------------------------------------------

CREATE TABLE STUDENT_OUTCOME 
(
outcome_id NUMBER(1) PRIMARY KEY,
outcome_description VARCHAR2(20) NOT NULL,
CONSTRAINT uq_student_outcome_description
UNIQUE (outcome_description),
CONSTRAINT chk_student_outcome_description
CHECK (outcome_description IN (
        'Dropout',
        'Enrolled',
        'Graduate'
        ))
);


-- ------------------------------------------------------------
-- PARENT_QUALIFICATION
-- Stores parental education qualification codes.
-- ------------------------------------------------------------

CREATE TABLE PARENT_QUALIFICATION 
(
qualification_id NUMBER(2) PRIMARY KEY,
qualification_description VARCHAR2(100) NOT NULL,
completed_degree NUMBER(1),
CONSTRAINT chk_parent_completed_degree
CHECK (completed_degree IN (0, 1))
);


-- ------------------------------------------------------------
-- Table 4: STUDENT
-- Stores student information and foreign keys
-- to the program, outcome, and parent qualifications.
-- ------------------------------------------------------------

CREATE TABLE STUDENT 
(
student_id NUMBER(6) PRIMARY KEY,
program_id NUMBER(5) NOT NULL,
outcome_id NUMBER(1) NOT NULL,
mother_qualification_id NUMBER(2),
father_qualification_id NUMBER(2),
age_at_enrollment NUMBER(3),
marital_status NUMBER(2),
CONSTRAINT fk_student_program
FOREIGN KEY (program_id)
REFERENCES ACADEMIC_PROGRAM(program_id),
CONSTRAINT fk_student_outcome
FOREIGN KEY (outcome_id)
REFERENCES STUDENT_OUTCOME(outcome_id),
CONSTRAINT fk_student_mother_qualification
FOREIGN KEY (mother_qualification_id)
REFERENCES PARENT_QUALIFICATION(qualification_id),
CONSTRAINT fk_student_father_qualification
FOREIGN KEY (father_qualification_id)
REFERENCES PARENT_QUALIFICATION(qualification_id),
CONSTRAINT chk_student_age
CHECK (age_at_enrollment > 0)
);


-- ------------------------------------------------------------
-- Table 5: ACADEMIC_PERFORMANCE
-- Stores academic performance by student and semester.
-- Composite Primary Key: (student_id, semester_number)
-- ------------------------------------------------------------

CREATE TABLE ACADEMIC_PERFORMANCE 
(
student_id NUMBER(6) NOT NULL,
semester_number NUMBER(1) NOT NULL,
average_grade NUMBER(5,2),
units_approved NUMBER(3),
CONSTRAINT pk_academic_performance
PRIMARY KEY (student_id, semester_number),
CONSTRAINT fk_performance_student
FOREIGN KEY (student_id)
REFERENCES STUDENT(student_id),
CONSTRAINT chk_performance_semester
CHECK (semester_number IN (1, 2)),
CONSTRAINT chk_performance_grade
CHECK (average_grade BETWEEN 0 AND 20),
CONSTRAINT chk_performance_units
CHECK (units_approved >= 0)
);


-- ------------------------------------------------------------
-- PART C: LOAD LOOKUP TABLES
-- ------------------------------------------------------------
-- Load academic programs, outcomes, and parent qualifications.
-- These records must exist before loading STUDENT.
-- ------------------------------------------------------------


-- C1: STUDENT_OUTCOME

INSERT INTO STUDENT_OUTCOME
(outcome_id, outcome_description)
VALUES (1, 'Dropout');
INSERT INTO STUDENT_OUTCOME
(outcome_id, outcome_description)
VALUES (2, 'Enrolled');
INSERT INTO STUDENT_OUTCOME
(outcome_id, outcome_description)
VALUES (3, 'Graduate');


-- ------------------------------------------------------------
-- C2: ACADEMIC_PROGRAM
-- Load academic program codes from the UCI dataset.
-- ------------------------------------------------------------

INSERT INTO ACADEMIC_PROGRAM VALUES
(33, 'Biofuel Production Technologies');
INSERT INTO ACADEMIC_PROGRAM VALUES
(171, 'Animation and Multimedia Design');
INSERT INTO ACADEMIC_PROGRAM VALUES
(8014, 'Social Service (evening attendance)');
INSERT INTO ACADEMIC_PROGRAM VALUES
(9003, 'Agronomy');
INSERT INTO ACADEMIC_PROGRAM VALUES
(9070, 'Communication Design');
INSERT INTO ACADEMIC_PROGRAM VALUES
(9085, 'Veterinary Nursing');
INSERT INTO ACADEMIC_PROGRAM VALUES
(9119, 'Informatics Engineering');
INSERT INTO ACADEMIC_PROGRAM VALUES
(9130, 'Equinculture');
INSERT INTO ACADEMIC_PROGRAM VALUES
(9147, 'Management');
INSERT INTO ACADEMIC_PROGRAM VALUES
(9238, 'Social Service');
INSERT INTO ACADEMIC_PROGRAM VALUES
(9254, 'Tourism');
INSERT INTO ACADEMIC_PROGRAM VALUES
(9500, 'Nursing');
INSERT INTO ACADEMIC_PROGRAM VALUES
(9556, 'Oral Hygiene');
INSERT INTO ACADEMIC_PROGRAM VALUES
(9670, 'Advertising and Marketing Management');
INSERT INTO ACADEMIC_PROGRAM VALUES
(9773, 'Journalism and Communication');
INSERT INTO ACADEMIC_PROGRAM VALUES
(9853, 'Basic Education');
INSERT INTO ACADEMIC_PROGRAM VALUES
(9991, 'Management (evening attendance)');



-- ------------------------------------------------------------
-- C3: PARENT_QUALIFICATION
-- Load parental qualification codes from the UCI dataset.
--
-- completed_degree:
--   1    = Completed higher education degree indicated
--   0    = No completed higher education degree indicated
--   NULL = Unknown or ambiguous
-- ------------------------------------------------------------

INSERT INTO PARENT_QUALIFICATION VALUES
(1, 'Secondary Education - 12th Year', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(2, 'Higher Education - Bachelor Degree', 1);
INSERT INTO PARENT_QUALIFICATION VALUES
(3, 'Higher Education - Degree', 1);
INSERT INTO PARENT_QUALIFICATION VALUES
(4, 'Higher Education - Master Degree', 1);
INSERT INTO PARENT_QUALIFICATION VALUES
(5, 'Higher Education - Doctorate', 1);
INSERT INTO PARENT_QUALIFICATION VALUES
(6, 'Frequency of Higher Education', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(9, '12th Year - Not Completed', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(10, '11th Year - Not Completed', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(11, '7th Year - Old System', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(12, 'Other - 11th Year of Schooling', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(13, '2nd Year Complementary High School', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(14, '10th Year of Schooling', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(18, 'General Commerce Course', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(19, 'Basic Education - 3rd Cycle', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(20, 'Complementary High School Course', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(22, 'Technical-Professional Course', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(25, 'Complementary High School - Not Concluded', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(26, '7th Year of Schooling', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(27, '2nd Cycle General High School Course', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(29, '9th Year - Not Completed', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(30, '8th Year of Schooling', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(31, 'General Administration and Commerce', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(33, 'Supplementary Accounting and Administration', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(34, 'Unknown', NULL);
INSERT INTO PARENT_QUALIFICATION VALUES
(35, 'Cannot Read or Write', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(36, 'Can Read - Below 4th Year', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(37, 'Basic Education - 1st Cycle', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(38, 'Basic Education - 2nd Cycle', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(39, 'Technological Specialization Course', 0);
INSERT INTO PARENT_QUALIFICATION VALUES
(40, 'Higher Education - Degree (1st Cycle)', 1);
INSERT INTO PARENT_QUALIFICATION VALUES
(41, 'Specialized Higher Studies Course', NULL);
INSERT INTO PARENT_QUALIFICATION VALUES
(42, 'Professional Higher Technical Course', NULL);
INSERT INTO PARENT_QUALIFICATION VALUES
(43, 'Higher Education - Master (2nd Cycle)', 1);
INSERT INTO PARENT_QUALIFICATION VALUES
(44, 'Higher Education - Doctorate (3rd Cycle)', 1);



-- -------------------------------------------------------------

-- Commit lookup data before running SQL*Loader
COMMIT;
