# B.Eng. Mechatronics Engineering — Global Course Structure Extraction

**Authority:** National Universities Commission (NUC)  
**Document:** *Core Curriculum and Minimum Academic Standards (CCMAS) for Nigerian Universities: Engineering and Technology*  
**Official PDF:** https://www.nuc.edu.ng/wp-content/uploads/2026/03/Engineering-Technology-CCMAS-2023-FINAL.pdf  
**Programme section:** printed pages 773–778; PDF pages 772–777  
**Working branch:** `feature/ccmas-catalogue-extraction`  
**Extraction scope:** Global course-structure tables, course codes, titles, units, status, lecture/practical hours and source-level totals. Course contents and learning outcomes remain a separate extraction task.

## Classification and provenance

The NUC source groups courses by academic level but does not assign each row to a semester in the global course tables. The semester shown below is therefore a **Clariva-derived classification**, not a verbatim NUC semester label. Standard three-digit numeric course suffixes use the first digit for level and final-digit parity for semester. See [Course-Code Level and Semester Rule](COURSE_CODE_LEVEL_AND_SEMESTER_RULE.md). Preserve the source level and the derived classification separately in the eventual dataset; validate mismatches and retain explicit source exceptions.

The source's special SIWES/Engineering Valuation note overrides ordinary code parity for GPA scheduling: GET 299, GET 399, GET 499 and GET 404 are credited in Second Semester of 400 Level. This is an additional scheduling context, not a replacement for the code-derived classification.

**Column key:** C = compulsory; E = elective; LH = lecture hours; PH = practical hours. A dash means the source table shows no value. SIWES duration is preserved as printed where shown.

## Global course structure

| Level | GST/ENT | Basic Science | Discipline / GET | Programme (MCE) | SIWES* | Total |
|---:|---:|---:|---:|---:|---:|---:|
| 100 | 4 | 16 | 3 | 2 | — | 25 |
| 200 | 4 | — | 29 | — | 3 | 36 |
| 300 | 4 | — | 18 | 2 | 4 | 28 |
| 400 | — | — | 2 | 10 | 6 | 18 |
| 500 | — | — | 5 | 6 | — | 11 |
| **Total** | **12** | **16** | **55** | **22** | **13*** | **105** |

The NUC footnote states that all 11 SIWES units and 2 Engineering Valuation units are credited in Second Semester of 400 Level and are not added to CCMAS credit units. The displayed level subtotals include the 13* additional units; the core total remains 105.

## Course tables

### 100 Level — 25 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GST 111 | Communication in English | 2 | C | 15 | 45 | First |
| GST 113 | Nigerian Peoples and Culture | 2 | C | 30 | — | First |
| GET 101 | Engineer in Society | 1 | C | 15 | — | First |
| GET 102 | Engineering Graphics & Solid Modelling | 2 | C | 15 | 45 | Second |
| CHM 101 | General Chemistry I | 2 | C | 30 | — | First |
| CHM 102 | General Chemistry II | 2 | C | 30 | — | Second |
| CHM 107 | General Practical Chemistry I | 1 | C | — | 45 | First |
| CHM 108 | General Practical Chemistry II | 1 | C | — | 45 | Second |
| MTH 101 | Elementary Mathematics I | 2 | C | 30 | — | First |
| MTH 102 | Elementary Mathematics II | 2 | C | 30 | — | Second |
| PHY 101 | General Physics I | 2 | C | 30 | — | First |
| PHY 103 | General Physics III | 2 | C | 30 | — | First |
| PHY 107 | General Practical Physics I | 1 | C | — | 45 | First |
| PYH 108 | General Practical Physics II | 1 | C | — | 45 | Second |
| MCE 101 | Introduction to Mechatronics Engineering | 2 | C | 30 | — | First |

### 200 Level — 36 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GST 212 | Philosophy, Logic and Human Existence | 2 | C | 30 | — | Second |
| ENT 211 | Entrepreneurship and Innovation | 2 | C | 30 | — | First |
| GET 201 | Applied Electricity I | 3 | C | 45 | — | First |
| GET 202 | Engineering Materials | 3 | C | 45 | — | Second |
| GET 203 | Engineering Graphics & Solid Modelling II | 3 | C | 15 | 45 | First |
| GET 204 | Students Workshop Practice | 2 | C | 45 | — | Second |
| GET 205 | Fundamentals of Fluid Mechanics | 3 | C | 45 | — | First |
| GET 206 | Fundamentals of Thermodynamics | 3 | C | 45 | — | Second |
| GET 209 | Engineering Mathematics I | 3 | C | 45 | — | First |
| GET 210 | Engineering Mathematics II | 3 | C | 45 | — | Second |
| GET 211 | Computing and Software Engineering | 3 | C | 30 | 45 | First |
| MEE 207 | Applied Mechanics | 3 | C | 45 | — | First |
| GET 299 | SIWES | 3 | C | 9 Weeks | — | First (code); GPA scheduling: Second Semester, 400 Level |

### 300 Level — 28 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GST 312 | Peace and Conflict Resolution | 2 | C | 45 | — | Second |
| ENT 312 | Venture Creation | 2 | C | 15 | 45 | Second |
| GET 301 | Engineering Mathematics III | 3 | C | 30 | — | First |
| GET 302 | Engineering Mathematics IV | 3 | C | 45 | — | Second |
| GET 304 | Technical Writing and Communication (including Seminar Presentation Skills) | 3 | C | 45 | — | Second |
| GET 305 | Engineering Statistics and Data Analytics | 3 | C | 45 | — | First |
| GET 306 | Renewable Energy Systems and Technology | 3 | C | 30 | 45 | Second |
| GET 307 | Introduction to Artificial Intelligence, Machine Learning and Convergent Technologies | 3 | C | 45 | — | First |
| MCE 321 | Design of Mechatronics and Robotics Systems I | 2 | C | 30 | — | First |
| GET 399 | SIWES II | 4 | C | 12 Weeks | — | First (code); GPA scheduling: Second Semester, 400 Level |

### 400 Level — 18 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GET 402 | Engineering Project I | 2 | C | 90 | — | Second |
| GET 404 | Engineering Valuation and Costing | 2 | C | 30 | — | Second |
| MCE 401 | Computer Vision and Image Processing | 2 | C | 30 | — | First |
| MCE 403 | Micro controller and Embedded Systems | 2 | C | 30 | — | First |
| MCE 405 | Control Engineering | 2 | C | 15 | 45 | First |
| MCE 407 | Industrial Automation & Control | 2 | C | 30 | — | First |
| MCE 409 | Sensors and Actuators | 2 | C | 30 | — | First |
| GET 499 | SIWES III | 4 | C | 12 Weeks | — | First (code); GPA scheduling: Second Semester, 400 Level |

### Separate SIWES and Engineering Valuation schedule — 13* units

| Course code | Source title | Units | Source scheduling note |
|---|---|---:|---|
| GET 299 | SIWES I | 3 | Second Semester, 400 Level for GPA |
| GET 399 | SIWES II | 4 | Second Semester, 400 Level for GPA |
| GET 499 | SIWES III | 4 | Second Semester, 400 Level for GPA |
| GET 404 | Engineering Valuation | 2 | Second Semester, 400 Level for GPA |
| **Total** | | **13*** | **Excluded from CCMAS credit-unit total** |

### 500 Level — 11 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GET 501 | Engineering Project Management | 3 | C | 45 | — | First |
| GET 502 | Engineering Law | 2 | C | 30 | — | Second |
| MCE 501 | Design of Mechatronics and Robotics Systems II | 2 | E | — | 90 | First |
| MCE 590 | BEng Project | 6 | C | — | 27 | First |

## Source-derived programme profile

The NUC overview describes Mechatronics as integrating mechanical systems (including hydraulic and pneumatic aspects), electronics (sensors and communication), electrical engineering (control), computing, robotics and information technology. It names applications including medical and agricultural equipment, automobile, oil and gas, home and industrial automation. The stated course content includes mechanism design, motor and sensor integration, microcontroller programming, sensors and actuators, prototyping and design.

## Extraction notes

- The source table prints the 100-level practical physics code as **PYH 108**; preserve this source spelling in the verbatim code field and flag for source-image verification rather than silently changing it to PHY.
- The course table's GET 299/399/499/404 scheduling footnote is stored separately from code-derived semester.
- Source pages for the global course structure: printed pp.776–778 (PDF pp.775–777).
