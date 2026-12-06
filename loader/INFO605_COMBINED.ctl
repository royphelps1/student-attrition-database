OPTIONS (ROWS=1)

LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/processed/INFO605_COMBINED.csv'
INSERT

INTO TABLE STUDENT
WHEN record_type = 'S'
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
  record_type FILLER CHAR,
  student_id INTEGER EXTERNAL,
  program_id INTEGER EXTERNAL,
  outcome_id INTEGER EXTERNAL,
  mother_qualification_id INTEGER EXTERNAL,
  father_qualification_id INTEGER EXTERNAL,
  age_at_enrollment INTEGER EXTERNAL,
  marital_status INTEGER EXTERNAL,
  semester_number FILLER CHAR,
  average_grade FILLER CHAR,
  units_approved FILLER CHAR
)

INTO TABLE ACADEMIC_PERFORMANCE
WHEN record_type = 'P'
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
  record_type FILLER POSITION(1) CHAR,
  student_id INTEGER EXTERNAL,
  program_id FILLER CHAR,
  outcome_id FILLER CHAR,
  mother_qualification_id FILLER CHAR,
  father_qualification_id FILLER CHAR,
  age_at_enrollment FILLER CHAR,
  marital_status FILLER CHAR,
  semester_number INTEGER EXTERNAL,
  average_grade DECIMAL EXTERNAL,
  units_approved INTEGER EXTERNAL
)
