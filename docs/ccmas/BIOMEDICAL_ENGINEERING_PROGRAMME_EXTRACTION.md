# B.Eng. Biomedical Engineering — Global Course Structure Extraction

**Authority:** National Universities Commission (NUC)  
**Document:** *Core Curriculum and Minimum Academic Standards (CCMAS) for Nigerian Universities: Engineering and Technology*  
**Official PDF:** https://www.nuc.edu.ng/wp-content/uploads/2026/03/Engineering-Technology-CCMAS-2023-FINAL.pdf  
**Programme section:** printed pages 155–190; global course structure printed pp.159–161 (PDF pp.158–160)  
**Working branch:** `feature/ccmas-catalogue-extraction`  
**Extraction scope:** Global course-structure table, course codes, titles, units, status, lecture/practical hours and SIWES notes. Detailed course contents and learning outcomes remain a separate structured extraction task.

## Classification and provenance

The NUC source groups courses by academic level and does not assign every row to a semester in the global course tables. The semester shown below is a **Clariva-derived classification**, not a verbatim NUC semester label. Standard three-digit numeric course suffixes use the first digit for level and final-digit parity for semester. See [Course-Code Level and Semester Rule](COURSE_CODE_LEVEL_AND_SEMESTER_RULE.md). Preserve source level and derived classification separately. The NUC SIWES/Engineering Valuation note is retained as a distinct GPA scheduling instruction.

**Column key:** C = compulsory; E = elective; LH = lecture hours; PH = practical hours. A dash means the source table displays no value. Where line wrapping split a title or value, the row is reconstructed without changing the source wording.

## Global course structure

| Level | GST/ENT | Basic Science | Discipline GET | Programme (BME) | SIWES Courses* | Total |
|---:|---:|---:|---:|---:|---:|---:|
| 100 | 4 | 16 | 3 | 2 | — | 25 |
| 200 | 4 | — | 14 | 8 | 3 | 29 |
| 300 | 4 | — | 10 | 10 | 4 | 28 |
| 400 | — | — | 2 | 8 | 6 | 16 |
| 500 | — | — | 5 | 15 | — | 20 |
| **Total** | **12** | **16** | **32** | **45** | **13*** | **105** |

The source states that all 11 SIWES units and 2 Engineering Valuation units are credited for GPA computation in Second Semester of 400 Level and are not included in CCMAS credit units. Preserve the 105-unit core total separately from the 13* additional units.

## Course tables

### 100 Level — 25 units

| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GST 111 | Communication in English | 2 | C | 15 | 45 | First |
| GST 112 | Nigerian People and Culture | 2 | C | 30 | — | Second |
| MTH 101 | Elementary Mathematics I | 2 | C | 30 | — | First |
| MTH 102 | Elementary Mathematics II | 2 | C | 30 | — | Second |
| PHY 101 | General Physics I | 2 | C | 30 | — | First |
| PHY 103 | General Physics III | 2 | C | 30 | — | First |
| PHY 107 | General Practical Physics I | 1 | C | — | 45 | First |
| PHY 108 | General Practical Physics II | 1 | C | — | 45 | Second |
| CHM 101 | General Chemistry I | 2 | C | 45 | — | First |
| CHM 107 | General Practical Chemistry I | 1 | C | — | 45 | First |
| BIO 101 | General Biology I | 2 | C | 45 | — | First |
| BIO 107 | General Practical Biology I | 1 | C | — | 45 | First |
| GET 101 | Engineer in Society | 1 | C | 15 | — | First |
| GET 102 | Engineering Graphics and Solid Modelling | 2 | C | 15 | 45 | Second |
| BME 102 | Introduction to Biomedical engineering | 2 | C | 30 | — | Second |

### 200 Level — 29 units

| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| ENT 211 | Entrepreneurship and Innovation | 2 | C | 30 | — | First |
| GST 212 | Philosophy, Logic and Human Existence | 2 | C | 30 | — | Second |
| GET 201 | Applied Electricity I | 3 | C | 45 | — | First |
| GET 202 | Engineering Materials | 3 | C | 45 | — | Second |
| GET 204 | Students Workshop Practice | 2 | C | 15 | 45 | Second |
| GET 209 | Engineering Mathematics I | 3 | C | 30 | — | First |
| GET 211 | Computer and Software Engineering | 3 | C | 30 | 45 | First |
| BME 214 | General Biochemistry I | 2 | C | 30 | — | Second |
| BME 215 | Human Genetic I | 2 | C | 30 | — | First |
| BME 211 | Human Anatomy I | 2 | C | 30 | — | First |
| BME 213 | Human Physiology I | 2 | C | 30 | — | First |
| GET 299 | SIWES I: Students Work Experience Scheme | 3 | C | 9 weeks | — | First (code); GPA scheduling: Second Semester, 400 Level |

### 300 Level — 28 units

| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| ENT 312 | Venture Creation | 2 | C | 15 | 45 | Second |
| GST 312 | Peace and Conflict Resolution | 2 | C | 30 | — | Second |
| GET 304 | Technical Writing and Communication | 3 | C | 45 | — | Second |
| GET 305 | Engineering Statistics and Data Analysis | 3 | C | 45 | — | First |
| GET 306 | Renewable Energy Systems and Technology | 3 | C | 30 | 45 | Second |
| GET 307 | Introduction to Artificial Intelligence, Machine Language and Convergent Technologies | 3 | C | 45 | — | First |
| BME 334 | Biomedical Instrumentation | 2 | C | 30 | — | Second |
| BME 351 | Biomaterials Engineering | 2 | C | 30 | — | First |
| BME 332 | Biomedical Electronics | 2 | C | 30 | — | Second |
| BME 316 | General Pharmacology | 2 | C | 30 | — | Second |
| GET 399 | SIWES I: Students Work Experience Scheme | 4 | C | 12 weeks | — | First (code); GPA scheduling: Second Semester, 400 Level |

### 400 Level — 16 units

| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GET 402 | Engineering Project I | 2 | C | 90 | — | Second |
| GET 404 | Engineering Valuation and Costing | 2 | C | 30 | — | Second |
| BME 401 | Biomedical Systems Analysis | 2 | C | 30 | — | First |
| BME 435 | Biomedical Informatics | 2 | C | 30 | — | First |
| BME 453 | Human Biotechnology | 2 | C | 30 | — | First |
| BME 461 | Clinical Engineering | 2 | C | 30 | — | First |
| BME 481 | Rehabilitation Engineering | 2 | E | 30 | — | First |
| GET 499 | SIWES II: Students Work Experience Scheme | 4 | C | 12 weeks | — | First (code); GPA scheduling: Second Semester, 400 Level |

### Separate SIWES and Engineering Valuation schedule — 13* units

| Course code | Source title | Units | Status | Duration | Source scheduling note |
|---|---|---:|:---:|---|---|
| GET 299 | SIWES I | 3 | C | 9 weeks | Credited in Second Semester of 400 Level |
| GET 399 | SIWES II | 4 | C | 12 weeks | Credited in Second Semester of 400 Level |
| GET 499 | SIWES III | 4 | C | 12 weeks | Credited in Second Semester of 400 Level |
| GET 404 | Engineering Valuation | 2 | C | 6 weeks | Credited in Second Semester of 400 Level |
| **Total** | | **13*** | | | **Not included in CCMAS credit units** |

### 500 Level — 20 units

| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GET 501 | Engineering Project Management | 3 | C | 45 | — | First |
| GET 502 | Engineering Law | 2 | C | 30 | — | Second |
| BME 521 | Biomedical Engineering Design | 3 | C | 45 | — | First |
| BME 526 | Computer-Aided Design of Biomedical Systems | 3 | C | 45 | — | Second |
| BME 522 | Equipment Reliability and Safety Technology | 3 | C | 45 | — | Second |
| BME 523 | Biomedical Imaging Systems | 3 | C | 45 | — | First |
| BME 524 | Biomedical Signal Processing | 3 | C | 45 | — | Second |

## Source-derived programme profile

The NUC describes Biomedical Engineering as applying physical-science principles, engineering design and problem-solving techniques to biology and medicine to improve healthcare. The overview identifies specialties including bioengineering, biomedical informatics, bio-process engineering, biotechnology, clinical engineering, dental engineering, medical engineering, neural and regeneration engineering, pharmaceutical engineering and rehabilitation engineering.

## Extraction notes and validation flags

- The global structure totals 105 CCMAS units and 13* separate SIWES/Engineering Valuation units. Do not double-count the additional block.
- The source course table prints “Human Genetic I” for BME 215 and “Machine Language” in the GET 307 title. Preserve these strings in verbatim fields; any editorial correction must be separately reviewed.
- The source course tables label GET 399 as “SIWES I” and GET 499 as “SIWES II” in the 300-/400-level rows, while the separate SIWES schedule labels them SIWES II and SIWES III. Preserve both source contexts and flag the discrepancy; do not silently rewrite the course titles.
- Source level and code-derived semester remain separate. The NUC SIWES/valuation scheduling note explicitly places the additional block in Second Semester of 400 Level for GPA computation.
- Course contents and learning outcomes begin after printed page 161 and require a separate structured extraction pass.
- Source pages for global structure and course rows: printed pp.159–161 (PDF pp.158–160).
