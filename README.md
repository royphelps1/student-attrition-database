# Student Attrition Database

An end-to-end relational database project investigating student
attrition, academic performance, and educational outcomes using
Oracle SQL and Python.

## Project Objectives

- Design a normalized relational database in Third Normal Form (3NF).
- Develop a reproducible ETL pipeline using Python and pandas.
- Implement database integrity constraints.
- Automate data ingestion using Oracle SQL Loader.
- Analyze relationships between academic performance,
  parental education, and student outcomes.
- Validate database integrity and data reproducibility.

## Technologies

| Technology | Application |
|---|---|
| Oracle SQL | Database development and analytical queries |
| Python 3.13.9 | Data extraction and transformation |
| pandas 3.1.2 | Data preparation |
| SQL Loader | Bulk data ingestion |
| Jupyter Notebook | ETL development |
| Mermaid | Entity-relationship modeling |
| Git | Version control |
| SHA-256 | Data reproducibility validation |

## Database Architecture

The database consists of five normalized relational tables.

![Entity Relationship Diagram](models/implemented_erd.svg)

| Table | Records |
|---|---:|
| ACADEMIC_PROGRAM | 17 |
| STUDENT_OUTCOME | 3 |
| PARENT_QUALIFICATION | 34 |
| STUDENT | 100 |
| ACADEMIC_PERFORMANCE | 200 |
| **Total** | **354** |

## ETL Pipeline

```mermaid
flowchart TD
    A[Raw UCI Dataset] --> B[Python and pandas]
    B --> C[Stratified Sampling]
    C --> D[Data Transformation]
    D --> E[Prepared CSV Files]
    E --> F[Combined CSV]
    F --> G[Oracle SQL Loader]
    G --> H[Normalized Oracle Database]
    H --> I[Validation and Analytical Queries]
```

## Repository Structure

| Directory | Description |
|---|---|
| data/raw/ | Original dataset |
| data/processed/ | Transformed datasets |
| docs/ | Technical documentation |
| loader/ | SQL Loader control file |
| models/ | Database models |
| notebooks/ | Python ETL notebook |
| references/ | Dataset attribution and licensing |
| sql/ | Database creation and validation scripts |

## Installation and Execution

### Prerequisites

- Python 3.13.9 (tested version)
- Oracle Database with an authorized user schema
- Oracle SQL Plus
- Oracle SQL Loader
- Jupyter Notebook or VS Code with Jupyter support

Execute all terminal commands from the repository root.

### 1. Install Python Dependencies

```bash
python -m pip install -r requirements.txt
```

### 2. Execute the ETL Pipeline

Open the following notebook and execute all cells:

`notebooks/INFO605_Data_Preparation.ipynb`

The generated CSV files are saved in `data/processed/`.

The processed dataset is also included in the repository,
allowing the database implementation to be reproduced
without rerunning the ETL notebook.

### 3. Create the Oracle Database Tables

Connect to an authorized Oracle schema:

```bash
sqlplus YOUR_USERNAME@YOUR_SERVICE
```

Execute the database setup script:

```sql
@sql/project_setup.sql
```

**Warning:** This script drops and recreates the five
project tables. Execute it only in an authorized schema
where replacing these tables is permitted.

Exit SQL Plus:

```sql
EXIT;
```

### 4. Load the Prepared Dataset

Execute SQL Loader from the repository root:

```bash
sqlldr userid=YOUR_USERNAME@YOUR_SERVICE control=loader/INFO605_COMBINED.ctl log=loader/INFO605_COMBINED.log bad=loader/INFO605_COMBINED.bad
```

Enter your Oracle password when prompted.

The expected ingestion results are:

- 100 STUDENT records
- 200 ACADEMIC_PERFORMANCE records
- 0 rejected records
- 0 discarded records

### 5. Validate the Database

Reconnect to Oracle:

```bash
sqlplus YOUR_USERNAME@YOUR_SERVICE
```

Execute the validation script:

```sql
@sql/project_validation.sql
```

Expected validation results:

- 5 database tables
- 354 total records
- 24 database constraints
- No duplicate primary keys
- No orphan records
- Expected ORA-02290 constraint violation during
  the invalid-grade boundary test
- Successful rollback and preservation of the original grade

## Data Quality and Validation

The database implementation was validated using:

- Table and record counts
- 24 database constraints
- Primary and foreign key integrity checks
- Duplicate record detection
- Orphan record detection
- Expected constraint failure testing
- Transaction rollback verification
- SHA-256 checksum comparison

The regenerated combined dataset produced the same SHA-256
checksum as the original validated dataset, confirming
byte-for-byte reproducibility.

## Key Analytical Findings

Average first-semester grades by student outcome:

| Outcome | Students | Average Grade |
|---|---:|---:|
| Graduate | 34 | 13.15 |
| Enrolled | 33 | 10.58 |
| Dropout | 33 | 6.69 |

The exploratory analysis identified differences in academic
performance across student outcome groups. These findings
represent associations rather than causal relationships.

## Limitations

The project uses an outcome-balanced sample of 100 students.
The sample is intended for database development and exploratory
analysis rather than population-level statistical inference.

## Dataset Attribution

Predict Students' Dropout and Academic Success

UCI Machine Learning Repository (2021)

https://doi.org/10.24432/C5MC89

Licensed under CC BY 4.0.

Additional attribution is available in
[Dataset Attribution](references/data_source.md).

## Technical Documentation

- [Database Model](models/implemented_erd.svg)
- [Python ETL Notebook](notebooks/INFO605_Data_Preparation.ipynb)
- [Database Setup](sql/project_setup.sql)
- [Database Validation](sql/project_validation.sql)
- [Technical Report](docs/report.pdf)

## Project Background

Developed as an applied relational database project
for graduate-level database management studies at
Drexel University.