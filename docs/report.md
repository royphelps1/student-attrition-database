**Developer:** ~~~ Roy Phelps ~~~



# Student Attrition Analysis: A Relational Database Approach
> **Historical proposal:** Sections 1–6 retain the original project planning perspective. Future descriptions below reflect what was proposed at the time; implementation updates follow in Sections 7–12.

## 1. Problem Statement
Student attrition is a complex issue that may involve academic, financial, and personal circumstances. Students may discontinue their education because of financial pressures, competing work responsibilities, changes in academic interests, or a combination of factors. Understanding patterns associated with student attrition can help university administrators and institutional researchers evaluate student outcomes and identify areas that may warrant further investigation.

This project proposes the design and implementation of a relational database using Oracle SQL to organize and analyze student information from a publicly available student dropout and academic success dataset.

The database will focus on selected academic, financial, and demographic characteristics, such as academic performance, tuition payment status, scholarship status, and academic program. By organizing this information into related tables, the project will support SQL queries that examine differences between students who drop out, remain enrolled, or graduate.

The purpose is not to determine the exact cause of an individual student's departure, but to investigate patterns and associations that may provide useful insight into student attrition.

## 2. Research Questions
### Research Question 1
How do student dropout rates differ across academic programs? **Primary focus:** Program level attrition

### Research Question 2
How does first semester academic performance differ among students who drop out, remain enrolled, or graduate **Primary focus:** Academic performance

### Research Question 3
Is having at least one parent with a completed higher education degree associated with a different student dropout rate? **Primary focus:** Parental education and student attrition

### Research Question 4
Are students with lower first semester academic performance more likely to be classified as dropouts? **Primary focus:** Academic risk factors

## 3. Proposed Database Design
The proposed database will use a relational structure to organize student demographic, academic, and enrollment outcome information.

### 3.1 Proposed Tables
| Table Name | Description |
|---|---|
| STUDENT | Stores student demographic information. |
| ACADEMIC_PROGRAM | Stores academic program information. |
| PARENT_QUALIFICATION | Stores parental education qualifications. |
| ACADEMIC_PERFORMANCE | Stores semester academic performance. |
| STUDENT_OUTCOME | Stores student enrollment outcomes. |

### 3.2 Primary and Foreign Keys
The `STUDENT` table will use `student_id` as its primary key. The `ACADEMIC_PERFORMANCE` table will use a composite primary key consisting of `student_id` and `semester_number`. Foreign key constraints connect the related tables and help maintain data integrity.

### 3.3 Relationships
- One academic program can have many students.

- One student can have multiple semester records.

- One enrollment outcome can apply to many students.

- One parental qualification can be referenced by many students.  Both the mother's and the father's qualification fields in the `STUDENT` will reference the `PARENT_QUALIFICATION` table. 

## 4. Data Source and Data Quality
The project will use the publicly available **Predict Students' Dropout and Academic Success** dataset from the UCI Machine Learning repository (Realinho et al., 2021).  The dataset contains approximately 4,424 student records with demographic, academic, financial, and enrollment outcome information with 36 features in the dataset.  

The dataset includes variables such as academic program, parental education qualifications, tuition payment status, scholarship status, first and second semester academic performance, and student outcome (Dropout, Enrolled, or Graduate).

### 4.1 Data Quality
Before importing the data into Oracle, the dataset will be examined for missing values, duplicate records, invalid codes, and inconsistencies. The source data will be reviewed to determine appropriate data types and constraints.

Because the dataset does not provide a unique student identifier, a surrogate `student_id` will be generated for each student record. Categorical values will be validated against the dataset's documentation before being loaded into the corresponding lookup tables.

### 4.2 Privacy and Limitations 
The dataset is publicly available and does not contain directly identifying student information. The analysis will focus on aggregated patterns rather than individual students.

Because the data represents student characteristics and outcomes rather than a complete enrollment history, the project will examine associations with attrition rather than attempt to establish the causes of student departure.

Data Source: UCI Machine Learning Repository — Predict Students' Dropout and Academic Success.

https://archive.ics.uci.edu/dataset/697/predict+students+dropout+and+academic+success

## 5. Initial Entity-Relationship Diagram (ERD)
> **Historical diagram:** This shows the initial proposed design. The initial diagram reflects the proposal. Section 7 contains the implemented design; notably, `completed_degree` is stored as `NUMBER(1)` rather than a string.

The following diagram illustrates the proposed tables, primary keys, foreign keys, and relationships.

```mermaid
erDiagram

ACADEMIC_PROGRAM ||--o{ STUDENT : has
STUDENT_OUTCOME ||--o{ STUDENT : classifies
PARENT_QUALIFICATION ||--o{ STUDENT : mother
PARENT_QUALIFICATION ||--o{ STUDENT : father
STUDENT ||--o{ ACADEMIC_PERFORMANCE : has
STUDENT {
        int student_id PK
        int program_id FK
        int outcome_id FK
        int mother_qualification_id FK
        int father_qualification_id FK
        int age_at_enrollment
        int marital_status
    }

ACADEMIC_PROGRAM {
        int program_id PK
        string program_name
    }

PARENT_QUALIFICATION {
        int qualification_id PK
        string qualification_description
        string completed_degree
    }

STUDENT_OUTCOME {
        int outcome_id PK
        string outcome_description
    }

ACADEMIC_PERFORMANCE {
        int student_id PK,FK
        int semester_number PK
        decimal average_grade
        int units_approved
    }
```

## 6. Implementation Plan and Risks
### 6.1 Implementation Plan
The project will be developed using Oracle SQL and SQLPlus. The implementation will involve the following steps:

1. Review and prepare the source dataset, including validating categorical codes and identifying data quality issues.

2. Create the relational database tables with appropriate primary keys, foreign keys, and data constraints.

3. Import the student data into the database and populate the related lookup tables.

4. Develop SQL queries to investigate student attrition patterns across academic programs, parental education qualifications, and academic performance.

5. Validate query results using record counts, aggregate comparisons, and referential integrity checks.

6. Document the database design, SQL queries, validation results, and findings.

### 6.2 Potential Risks and Limitations
Potential challenges include inconsistencies in the source data, incorrect interpretation of categorical codes, and difficulties transforming the original dataset into the proposed relational structure.

The dataset does not provide a unique student identifier, so surrogate keys will need to be generated. In addition, the academic performance data is limited to first and second semester summaries rather than a complete enrollment history.

To reduce these risks, the source documentation will be reviewed, data transformations will be validated, and SQL queries will be checked against the original dataset where possible.

The analysis will focus on identifying associations between student characteristics and enrollment outcomes rather than establishing causal relationships.

## 7. Revised Schema and Data Preparation

### 7.1 Implemented Relational Schema

The Oracle implementation retains the five table relational design: `ACADEMIC_PROGRAM`, `STUDENT_OUTCOME`, `PARENT_QUALIFICATION`, `STUDENT`, and `ACADEMIC_PERFORMANCE`. The `STUDENT` table references the three lookup tables, including separate foreign keys for the mother's and father's qualifications. `ACADEMIC_PERFORMANCE` references `STUDENT` and has a composite primary key (`student_id`, `semester_number`).

The database enforces primary keys, foreign keys, and domain checks. In particular, `semester_number` must be 1 or 2; NON NULL `average_grade` values must be between 0 and 20; and NON NULL `units_approved` values must be nonnegative. The `completed_degree` indicator is stored as `NUMBER(1)` and contains 0, 1, or NULL in the qualification lookup data. The grade CHECK constraint alone does not prohibit NULL grades.

**Implemented ERD (logical representation of the Oracle schema):**

```mermaid
erDiagram
    ACADEMIC_PROGRAM ||--o{ STUDENT : has
    STUDENT_OUTCOME ||--o{ STUDENT : classifies
    PARENT_QUALIFICATION |o--o{ STUDENT : mother
    PARENT_QUALIFICATION |o--o{ STUDENT : father
    STUDENT ||--o{ ACADEMIC_PERFORMANCE : has

    ACADEMIC_PROGRAM {
        int program_id PK
        string program_name
    }
    STUDENT_OUTCOME {
        int outcome_id PK
        string outcome_description
    }
    PARENT_QUALIFICATION {
        int qualification_id PK
        string qualification_description
        int completed_degree
    }
    STUDENT {
        int student_id PK
        int program_id FK
        int outcome_id FK
        int mother_qualification_id FK
        int father_qualification_id FK
        int age_at_enrollment
        int marital_status
    }
    ACADEMIC_PERFORMANCE {
        int student_id PK,FK
        int semester_number PK
        decimal average_grade
        int units_approved
    }
```

*The diagram shows logical types; the executable Oracle `CREATE TABLE` statements in `project_setup.sql` define exact `NUMBER` precision, `VARCHAR2` lengths, and constraints.*

### 7.2 Data Source and ETL Methodology

The project uses the UCI Machine Learning Repository's *Predict Students' Dropout and Academic Success* dataset, containing 4,424 student observations. Python and pandas were used to prepare a stratified development sample of 100 students: 33 Dropout, 33 Enrolled, and 34 Graduate. A fixed random seed of 605 supports reproducibility.

Selected source attributes were transformed into two prepared CSV files: `INFO605_STUDENT_Prepared.csv` (100 student records) and `INFO605_ACADEMIC_PERFORMANCE_Prepared.csv` (200 academic performance records). Generated student identifiers link the tables. Each student has a first and second semester record; grades were rounded to two decimal places to match the Oracle schema. The original generated SQL INSERT records were compared with the prepared CSV data and found to match.

**Loading method:** The initial implementation used two SQL Loader control files, `INFO605_STUDENT.ctl` and `INFO605_ACADEMIC_PERFORMANCE.ctl`, to load the prepared student and semester CSVs separately into the fully constrained Oracle schema. Both initial loads succeeded (100 and 200 records).

For the final implementation package, an additional step was incorporated into the Python data-preparation notebook using the built-in `csv` module to consolidate the two prepared datasets into a single, headerless CSV file containing 300 records. The resulting `INFO605_COMBINED.csv` uses Unix LF line endings and includes an `S` (student) or `P` (academic performance) indicator at the beginning of each record. The unified SQL Loader control file, `INFO605_COMBINED.ctl`, uses `WHEN` clauses and filler fields to direct records to their respective Oracle tables. Student records precede academic performance records to satisfy the foreign key dependency.

The notebook generated combined CSV was compared with the previously tested implementation file and verified to be identical. The original prepared CSVs and individual control files were kept as development artifacts rather than included in the streamlined implementation package.

The implementation focuses on the selected attributes needed for the research questions. Although the source dataset includes tuition and scholarship variables, those variable are not included in the final five table relationsl schema. Because the sample was intentionally balanced by outcome, its class proportions differ from the full dataset; findings are exploratory and not population estimates.

**Data License:** The dataset is publicly available under the Creative Commons Attribution 4.0 International (CC BY 4.0) license, which allows the data to be used, modified, and shared with proper credit to the original authors. The data was sampled and transformed for this project, and generated student IDs were used to identify records within the database.

License: https://creativecommons.org/licenses/by/4.0/


### 7.3 Normalization and Design Justification

The database was designed to follow the first three normal forms (1NF, 2NF, and 3NF) to reduce duplicate data and maintain data integrity.

- **First Normal Form (1NF):** Each column contains a single value, and each record can be uniquely identified by its primary key.

- **Second Normal Form (2NF):** In the ACADEMIC_PERFORMANCE table, the average grade and units approved depend on both the student ID and semester number, rather than only one part of the composite primary key.

- **Third Normal Form (3NF):** Academic program names, parental qualification descriptions, and student outcome descriptions are stored in separate lookup tables rather than repeated in the STUDENT table. This reduces redundancy and removes transitive dependencies.

Separating the data into five related tables also helps prevent insertion, update, and deletion anomalies. For example, an academic program name can be updated in the ACADEMIC_PROGRAM table without having to update every student enrolled in that program.

The five table design was selected because it provides the information needed to answer the four research questions without adding unnecessary tables or complexity.


## 8. Oracle Database Implementation and Validation

### 8.1 Ordered SQL and SQL Loader Implementation

The final five file implementation package uses two SQL Plus scripts, one SQL Loader control file, one combined CSV, and a README, rather than the original monolithic INSERT-based `Project.sql`.

1. **`project_setup.sql`:** Drops the five existing project tables in reverse foreign key dependency order, recreates the tables and constraints, inserts the 54 lookup records, and commits. This operation is destructive to existing project tables and should only be performed for an intentional fresh rebuild.

2. **`INFO605_COMBINED.csv`:** Contains 100 `S` student records followed by 200 `P` academic performance records, with Unix LF line endings and no header.

3. **`INFO605_COMBINED.ctl`:** Uses SQL Loader `WHEN` conditions to route both record types to `STUDENT` and `ACADEMIC_PERFORMANCE`, respectively. The second record type field explicitly uses `POSITION(1)` to restart parsing at the beginning of each input record.

4. **`project_validation.sql`:** Executes Part F row count and integrity checks, Part G analytical queries, and Part H's intentional CHECK constraint violation test.

5. **`README.md`:** Specifies the required files, execution order, SQL Loader command, and expected validation results.

The SQL Loader command is executed from the package directory so that its relative CSV path resolves correctly:

```bash
sqlldr userid=YOUR_USERNAME@ike control=INFO605_COMBINED.ctl log=INFO605_COMBINED.log bad=INFO605_COMBINED.bad
```

The original `Project.sql` is retained as a historical development artifact and is not required for the final implementation. Executing its student and performance INSERT statements after the SQL*Loader operation would conflict with existing records.

The complete five file implementation package was successfully tested through a full rebuild of the constrained Oracle schema on November 21, 2026.

### 8.2 Verified Database and Import Results

The successful checkpoint rebuild produced the following record counts:

| Table | Verified rows | Loading method |
|---|---:|---|
| ACADEMIC_PROGRAM | 17 | Setup SQL lookup INSERTs |
| STUDENT_OUTCOME | 3 | Setup SQL lookup INSERTs |
| PARENT_QUALIFICATION | 34 | Setup SQL lookup INSERTs |
| STUDENT | 100 | Unified SQL Loader |
| ACADEMIC_PERFORMANCE | 200 | Unified SQL Loader |
| **Total** | **354** | |

The unified SQL Loader operation successfully populated the `STUDENT` and `ACADEMIC_PERFORMANCE` tables within the fully constrained Oracle schema.

The development sample includes 33 Dropout, 33 Enrolled, and 34 Graduate students. Each of the 100 students has exactly two academic performance records.

The Part F referential integrity and data quality queries returned no exception rows. All four Part G analytical queries executed successfully, and the Part H deliberate CHECK constraint violation produced the expected Oracle error.

These results demonstrate that the implementation package can recreate and populate the relational database while maintaining the defined integrity constraints.

### 8.3 Unified Loader Development and Experimental Verification

Prior to integrating the unified SQL Loader control file into the final implementation package, two isolated experiments were conducted on November 21, 2026.

The combined control file was first tested against empty experimental tables. The successful run loaded 100 student records and 200 academic performance records. Bidirectional `MINUS` comparisons with the existing official tables returned zero missing and zero extra records for each dataset, and the orphan performance check returned zero.

An earlier attempt using CRLF line endings failed when processing the final numeric performance field. Converting the combined CSV to Unix LF line endings resolved the issue.

A second isolated test used experimental tables with enforced primary keys (`STUDENT_ID` for students and the composite `STUDENT_ID, SEMESTER_NUMBER` for academic performance) and an immediate foreign key from academic performance to students.

The unified loader successfully populated both experimental tables with 100 and 200 records, respectively. Bidirectional comparisons again returned zero differences.

Although the experimental tables did not reproduce every official CHECK constraint or foreign key to lookup tables, these tests verified the unified record routing, imported values, primary keys, and student to performance relationship.

Following successful experimental verification, the unified loader was integrated into the complete implementation package and tested through a full rebuild of the official constrained Oracle schema. The resulting database contained all 354 expected records and passed the existing validation checks.

### 8.4 Final Database Rebuild and Validation

On December 5, 2026, a final database rebuild was performed within the authorized CCI Oracle schema to verify the reproducibility of the database implementation.

The `project_setup.sql` script successfully recreated the five project tables, established the required constraints, and populated the lookup tables. SQL Loader was then used to populate the STUDENT and ACADEMIC_PERFORMANCE tables using the combined CSV file.


**SQL Loader Results**

| Metric | Result |
|---|---:|
| Student records loaded | 100 |
| Academic performance records loaded | 200 |
| Total logical records read | 300 |
| Records skipped | 0 |
| Records rejected | 0 |
| Records discarded | 0 |
| Elapsed time | 12.69 seconds |


**Final Database Row Counts**

| Table | Row Count |
|---|---:|
| ACADEMIC_PROGRAM | 17 |
| STUDENT_OUTCOME | 3 |
| PARENT_QUALIFICATION | 34 |
| STUDENT | 100 |
| ACADEMIC_PERFORMANCE | 200 |
| **Total** | **354** |

![verify](./images/P9.png)

**Database Object and Constraint Counts**

| Object or Constraint Type | Count |
|---|---:|
| Tables | 5 |
| Primary Key | 5 |
| Foreign Key | 5 |
| Check / Not Null | 13 |
| Unique | 1 |
| **Total Constraints** | **24** |

![verify](./images/P6.png)

The `project_validation.sql` script was executed following the rebuild. All data integrity checks returned the expected results, with no orphan records, duplicate primary keys, invalid academic performance values, or students with an incorrect number of semester records.

All four analytical queries executed successfully and reproduced the previously documented results.

The deliberate boundary test attempted to assign an invalid academic grade of 25. Oracle returned the expected ORA-02290 constraint violation. The transaction was rolled back to the designated savepoint, and the original grade of 14.6 was verified.

These results demonstrate that the database can be successfully rebuilt, populated, and validated using the provided implementation files.

## 9. Analytical Queries (Part G)

Four analytical queries were executed successfully in SQL Plus. All results below are based on the 100 student development sample.

### 9.1 G1 — Dropout Rates by Academic Program

```sql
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
```

The query joins `STUDENT` with `ACADEMIC_PROGRAM` and calculates student counts, dropout counts, and dropout percentages for each program, addressing Research Question 1. It returned **16 program rows** represented in the sample (the lookup table contains 17 program categories).

![verify](./images/P1.png)

For example, Oral Hygiene had 2 dropouts among 3 students (66.67%), Tourism had 3 among 6 (50.00%), Basic Education had 5 among 11 (45.45%), and Nursing had 4 among 22 (18.18%). Rates from small groups should be interpreted cautiously.

**Execution result:** Successful; 16 rows returned.

### 9.2 G2 — First-Semester Grades by Enrollment Outcome

```sql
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
```

The query joins `STUDENT`, `STUDENT_OUTCOME`, and first semester `ACADEMIC_PERFORMANCE` records and calculates average grades by outcome, addressing Research Question 2.

![verify](./images/P2.png)

| Outcome | Students | Average first-semester grade |
|---|---:|---:|
| Graduate | 34 | 13.15 |
| Enrolled | 33 | 10.58 |
| Dropout | 33 | 6.69 |

The dropout group had the lowest observed average grade, while the graduate group had the highest. This is an association in the development sample, not evidence of causation.

**Execution result:** Successful; 3 rows returned.

### 9.3 G3 — Parental Education and Student Dropout Rates

```sql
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
```

The revised query addresses Research Question 3 directly: whether having **at least one parent with a completed higher education degree** is associated with a different dropout rate. `STUDENT` is joined to `PARENT_QUALIFICATION` twice using `LEFT JOIN`, once for each parent. A `CASE` expression assigns each student to `At Least One Degree`, `Neither Parent Has Degree`, or `Unknown` based on the two `completed_degree` indicators. A common table expression (CTE) is then grouped to calculate student counts, dropout counts, and percentages.

![verify](./images/P3.png)

| Parental degree status | Total students | Dropouts | Dropout percentage |
|---|---:|---:|---:|
| At Least One Degree | 23 | 11 | 47.83% |
| Neither Parent Has Degree | 77 | 22 | 28.57% |
| **Total** | **100** | **33** | — |

No students in this sample were classified as `Unknown`. The observed dropout rate was **19.26 percentage points higher** in the at least one degree group. This unexpected direction should not be interpreted as evidence that parental degrees cause attrition: the sample is small and deliberately stratified by outcome.

**Execution result:** Successful; 2 rows returned. All 100 students and 33 dropouts accounted for.

### 9.4 G4 — First-Semester Grade Ranges by Outcome

```sql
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
```


This query addresses a refined version of Research Question 4: How do first semester grade ranges differ among students who drop out, remain enrolled, or graduate?  The query calculates the minimum, maximum, and average first semester grades for each student outcome. This allows us to compare academic performance across the three outcome groups.


![verify](./images/P4.png)

| Outcome | Students | Minimum grade | Maximum grade | Average grade |
|---|---:|---:|---:|---:|
| Dropout | 33 | 0.00 | 14.91 | 6.69 |
| Enrolled | 33 | 0.00 | 15.80 | 10.58 |
| Graduate | 34 | 10.80 | 15.00 | 13.15 |

The lower mean grade among dropouts is consistent with an association between weaker first semester performance and dropout classification. The overlapping grade ranges show that grades alone do not fully distinguish outcomes. This query describes outcomes by grade statistics; it does not estimate dropout probabilities within grade bands.

**Execution result:** Successful; 3 rows returned.

### 9.5 Interpretation Limitations

The development sample is small, intentionally balanced across outcome categories, and not representative of the full 4,424 student distribution. Subgroup rates may be unstable, particularly when denominators are small. The analyses identify associations, not causal effects.

## 10. Deliberate Error Test

A deliberate error test was performed to verify that the CHECK constraint on the `average_grade` column prevents invalid academic grades from being stored in the ACADEMIC_PERFORMANCE table.

The valid grade range is 0 to 20. The following SQL statements attempt to assign an invalid grade of 25 while using a savepoint to protect the original data.

```sql
SET AUTOCOMMIT OFF

SAVEPOINT grade_test;

WHENEVER SQLERROR CONTINUE

UPDATE ACADEMIC_PERFORMANCE
SET average_grade = 25
WHERE student_id = 1
AND semester_number = 1;

WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

ROLLBACK TO grade_test;

SELECT student_id, semester_number, average_grade
FROM ACADEMIC_PERFORMANCE
WHERE student_id = 1
AND semester_number = 1;
```

### Test Results

![verify](./images/P8.png)

During the final database validation on December 5, 2026, Oracle returned the expected error:

```text
ORA-02290: check constraint
(RP994.CHK_PERFORMANCE_GRADE) violated
```

The rollback completed successfully, and the following query results confirmed that the original grade was preserved.

| Student ID | Semester Number | Average Grade |
|---:|---:|---:|
| 1 | 1 | 14.6 |

This test demonstrates that the database correctly enforces the academic grade constraint and that transaction control protects the original data during deliberate error testing.

## 11. Checkpoint Progress Note

### Completed Work

- Preserved the original proposal (Sections 1–6) and documented the implemented five table relational schema.
- Prepared a reproducible, outcome stratified 100-student development sample with Python and pandas (random seed 605).
- Generated 100 student records and 200 semester performance records in prepared CSV files.
- Created and populated five Oracle tables with primary key, foreign key, and domain constraints.
- Successfully executed the original two SQL Loader control files against the constrained official schema, then consolidated the import into one combined CSV and one SQL Loader control file.
- Experimentally loaded 100 students and 200 performance records using the unified loader, including a separate primary key/foreign key test; bidirectional data comparisons returned zero differences.
- Verified **354 records** across all five tables and no exception rows from the Part F integrity checks.
- Executed four analytical queries, including G3's evaluation of both parents' degree classifications.
- Passed the deliberate Part H CHECK constraint test: Oracle rejected a grade of 25 and preserved the original grade of 14.6.
- Organized a streamlined five file implementation package containing setup SQL, validation SQL, one combined CSV, one unified SQL Loader control file, and README instructions.
- The complete five file implementation package was tested through a full database rebuild. All five tables were recreated, 54 lookup records were inserted, 300 student and academic performance records were loaded using the unified SQL Loader control file, and the final validation script completed with the expected results, including successful referential integrity checks and rejection of an invalid grade.

### Risks and Limitations

- The 100 student development sample is small and outcome-balanced; its class distribution does not match the full dataset.
- Small subgroup counts can produce unstable dropout percentages.
- The source provides first and second semester performance summaries, not a complete enrollment history.
- Findings are associations and cannot establish the causes of student attrition.
- The original proposal ERD and original monolithic SQL are historical development artifacts; the implemented ERD and `project_setup.sql` represent the current schema.

## 12. Final Project Reflection

This project provided an opportunity to apply relational database concepts to a real world dataset. Throughout the project, I gained a better understanding of database normalization, primary and foreign key relationships, composite keys, and the importance of enforcing data integrity through database constraints.

The project also strengthened my understanding of data preparation, SQL Loader, transaction control, and database validation. Developing separate scripts for database creation, data ingestion, and validation helped me recognize the importance of reproducibility.

One of the most valuable lessons was understanding how database design decisions affect data quality and analytical results. Although the dataset was limited to a sample of 100 students, the implemented database provides a foundation that could be expanded to accommodate the complete dataset and additional analytical questions.

Overall, this project strengthened my ability to design, implement, populate, and validate a relational database using Oracle.

## References

Realinho, V., Machado, J., Baptista, L., & Martins, M. V. (2021). *Predict students' dropout and academic success* [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5MC89

Realinho, V., Vieira Martins, M., Machado, J., & Baptista, L. (2022). Predicting student dropout and academic success. *Data, 7*(11), Article 146. https://doi.org/10.3390/data7110146