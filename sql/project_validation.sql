SET SQLBLANKLINES ON
SET MARKUP CSV ON DELIMITER | QUOTE ON

-- -------------------------------------------------------------
-- PART F: DATABASE VALIDATION QUERIES
-- -------------------------------------------------------------


-- F1: Validate row counts for all five tables

SELECT 'ACADEMIC_PROGRAM' AS table_name,
COUNT(*) AS row_count
FROM ACADEMIC_PROGRAM

UNION ALL

SELECT 'STUDENT_OUTCOME', COUNT(*)
FROM STUDENT_OUTCOME

UNION ALL

SELECT 'PARENT_QUALIFICATION', COUNT(*)
FROM PARENT_QUALIFICATION

UNION ALL

SELECT 'STUDENT', COUNT(*)
FROM STUDENT

UNION ALL

SELECT 'ACADEMIC_PERFORMANCE', COUNT(*)
FROM ACADEMIC_PERFORMANCE;



-- F2: Identify students with missing semester records

SELECT s.student_id,
COUNT(ap.semester_number) AS semester_count
FROM STUDENT s
LEFT JOIN ACADEMIC_PERFORMANCE ap
ON s.student_id = ap.student_id
GROUP BY s.student_id
HAVING
COUNT(ap.semester_number) <> 2
ORDER BY s.student_id;

-- F3: Check for orphaned academic performance records

SELECT ap.student_id, ap.semester_number
FROM ACADEMIC_PERFORMANCE ap
LEFT JOIN STUDENT s
ON ap.student_id = s.student_id
WHERE s.student_id IS NULL;

-- F4: Check for invalid student lookup references

SELECT s.student_id, s.program_id, s.outcome_id
FROM STUDENT s
LEFT JOIN ACADEMIC_PROGRAM p
ON s.program_id = p.program_id
LEFT JOIN STUDENT_OUTCOME o
ON s.outcome_id = o.outcome_id
WHERE p.program_id IS NULL
OR o.outcome_id IS NULL;

-- F5: Check for invalid parental qualification references

SELECT s.student_id, s.mother_qualification_id, s.father_qualification_id
FROM STUDENT s
LEFT JOIN PARENT_QUALIFICATION m
ON s.mother_qualification_id = m.qualification_id
LEFT JOIN PARENT_QUALIFICATION f
ON s.father_qualification_id = f.qualification_id
WHERE
(s.mother_qualification_id IS NOT NULL
AND m.qualification_id IS NULL)
OR (s.father_qualification_id IS NOT NULL
AND f.qualification_id IS NULL);

-- F6: Check for invalid academic performance values

SELECT student_id, semester_number, average_grade, units_approved
FROM ACADEMIC_PERFORMANCE
WHERE semester_number NOT IN (1, 2)
OR average_grade NOT BETWEEN 0 AND 20
OR units_approved < 0
OR average_grade IS NULL
OR units_approved IS NULL;


-- -------------------------------------------------------------
-- PART G: ANALYTICAL QUERIES
-- -------------------------------------------------------------


-- G1: Dropout Rate by Academic Program

SELECT p.program_name,
COUNT(*) AS total_students,
COUNT(CASE WHEN s.outcome_id = 1 THEN 1 END) AS dropouts,
ROUND
(
    COUNT(CASE WHEN s.outcome_id = 1 THEN 1 END)
    * 100 / COUNT(*), 2  
) 
AS dropout_percentage
FROM STUDENT s
JOIN ACADEMIC_PROGRAM p
ON s.program_id = p.program_id
GROUP BY p.program_name
ORDER BY dropout_percentage DESC;


-- G2: First-Semester Performance by Student Outcome

SELECT o.outcome_description,
COUNT(*) AS total_students,
ROUND(AVG(ap.average_grade), 2) AS avg_grade
FROM STUDENT s
JOIN STUDENT_OUTCOME o
ON s.outcome_id = o.outcome_id
JOIN ACADEMIC_PERFORMANCE ap
ON s.student_id = ap.student_id
WHERE ap.semester_number = 1
GROUP BY o.outcome_description
ORDER BY avg_grade DESC;


-- G3: Parental Education and Student Dropout Rates

WITH parent_status AS
(
SELECT s.student_id, s.outcome_id,
CASE
WHEN m.completed_degree = 1
OR f.completed_degree = 1
THEN 'At Least One Degree'

WHEN m.completed_degree = 0
AND f.completed_degree = 0
THEN 'Neither Parent Has Degree'

ELSE 'Unknown'
END AS parent_degree_status
FROM STUDENT s
LEFT JOIN PARENT_QUALIFICATION m
ON s.mother_qualification_id = m.qualification_id
LEFT JOIN PARENT_QUALIFICATION f
ON s.father_qualification_id = f.qualification_id
)
SELECT parent_degree_status,
COUNT(*) AS total_students,
COUNT(CASE WHEN outcome_id = 1 THEN 1 END) AS dropouts,
ROUND
(
    COUNT(CASE WHEN outcome_id = 1 THEN 1 END)
    * 100 / COUNT(*), 2
) 
AS dropout_percentage
FROM parent_status
GROUP BY parent_degree_status
ORDER BY parent_degree_status;




-- G4: First-Semester Grades and Student Outcomes

SELECT o.outcome_description,
COUNT(*) AS total_students,
MIN(ap.average_grade) AS lowest_grade,
MAX(ap.average_grade) AS highest_grade,
ROUND(AVG(ap.average_grade), 2) AS average_grade
FROM STUDENT s
JOIN STUDENT_OUTCOME o
ON s.outcome_id = o.outcome_id
JOIN ACADEMIC_PERFORMANCE ap
ON s.student_id = ap.student_id
WHERE ap.semester_number = 1
GROUP BY o.outcome_description
ORDER BY average_grade;


-- -------------------------------------------------------------
-- PART H: DELIBERATE ERROR TEST
-- -------------------------------------------------------------

-- Allow the script to continue after the expected error.
WHENEVER SQLERROR CONTINUE

-- Test the CHECK constraint with an invalid grade.
UPDATE ACADEMIC_PERFORMANCE
SET average_grade = 25
WHERE student_id = 1
AND semester_number = 1;

-- Restore normal error handling.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

-- Verify that the original grade was not changed.
SELECT student_id, semester_number, average_grade
FROM ACADEMIC_PERFORMANCE
WHERE student_id = 1
AND semester_number = 1;



