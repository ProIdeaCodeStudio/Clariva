# B.Eng. Computer Engineering — Global Course Structure Extraction

**Authority:** National Universities Commission (NUC)  
**Document:** *Core Curriculum and Minimum Academic Standards (CCMAS) for Nigerian Universities: Engineering and Technology*  
**Official PDF:** https://www.nuc.edu.ng/wp-content/uploads/2026/03/Engineering-Technology-CCMAS-2023-FINAL.pdf  
**Programme section:** printed pages 269–275; PDF pages 268–274  
**Working branch:** `feature/ccmas-catalogue-extraction`  
**Extraction scope:** Global course-structure tables, course codes, titles, units, status, lecture/practical hours and source-level totals. Course contents and learning outcomes remain a separate extraction task.

## Classification and provenance

The NUC source groups courses by academic level but does not assign each row to a semester in the global course tables. The semester shown below is therefore a **Clariva-derived classification**, not a verbatim NUC semester label. Standard three-digit numeric course suffixes use the first digit for level and final-digit parity for semester. See [Course-Code Level and Semester Rule](COURSE_CODE_LEVEL_AND_SEMESTER_RULE.md). Preserve the source level and the derived classification separately in the eventual dataset; validate mismatches and retain explicit source exceptions.

The source's special SIWES/Engineering Valuation note overrides ordinary code parity for GPA scheduling: GET 299, GET 399, GET 499 and GET 404 are credited in Second Semester of 400 Level. This is an additional scheduling context, not a replacement for the code-derived classification.

**Column key:** C = compulsory; E = elective; LH = lecture hours; PH = practical hours. A dash means the source table shows no value. SIWES duration is preserved as printed where shown.

## Global course structure

| Level | General Studies | Basic Science | Discipline / GET | Programme (CPE) | SIWES* | Total |
|---:|---:|---:|---:|---:|---:|---:|
| 100 | 4 | 10 | 3 | 2 | — | 19 |
| 200 | 4 | — | 22 | — | 3 | 29 |
| 300 | 4 | — | 15 | 9 | 4 | 32 |
| 400 | — | — | 2 | 7 | 6 | 15 |
| 500 | — | — | 5 | 18 | — | 23 |
| **Total** | **12** | **10** | **47** | **36** | **13*** | **105** |

The source footnote states that all 11 SIWES units and 2 Engineering Valuation units are credited for GPA computation in Second Semester of 400 Level and are not included in the CCMAS credit units. The five level table subtotals include the 13* additional units; the core CCMAS total remains 105.

## Course tables

### 100 Level — 19 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GST 111 | Communication in English | 2 | C | 15 | 45 | First |
| GST 112 | Nigerian Peoples and Culture | 2 | C | 30 | — | Second |
| MTH 101 | Elementary Mathematics I: Algebra and Trigonometry | 2 | C | 30 | — | First |
| MTH 102 | Elementary Mathematics II: Calculus | 2 | C | 30 | — | Second |
| PHY 101 | General Physics I | 2 | C | 30 | — | First |
| PHY 103 | General Physics III | 2 | C | 30 | — | First |
| PHY 107 | General Practical Physics I | 1 | C | — | 45 | First |
| PHY 108 | General Practical Physics II | 1 | C | — | 45 | Second |
| GET 101 | Engineer in Society | 1 | C | 15 | — | First |
| GET 102 | Engineering Graphics and Solid Modelling I | 2 | C | 15 | 45 | Second |
| CPE 102 | Introduction to Computer Engineering | 2 | C | 30 | — | Second |

### 200 Level — 29 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GST 211 | Entrepreneurship and Innovation | 2 | C | 30 | — | First |
| GST 212 | Philosophy, Logic and Human Existence | 2 | C | 30 | — | Second |
| GET 201 | Applied Electricity I | 3 | C | 45 | — | First |
| GET 202 | Engineering Materials | 3 | C | 45 | — | Second |
| GET 203 | Engineering Graphics and Solid Modeling II | 2 | C | 15 | 45 | First |
| GET 204 | Students Workshop Practice | 2 | C | 15 | 45 | Second |
| GET 207 | Applied Mechanics | 3 | C | 45 | — | First |
| GET 209 | Engineering Mathematics I | 3 | C | 45 | — | First |
| GET 211 | Computing and Software Engineering | 3 | C | 30 | 45 | First |
| GET 210 | Engineering Mathematics II | 3 | C | 45 | — | Second |
| GET 299 | SIWES I: Students Work Experience Scheme | 3 | C | 9 Weeks | — | First (code); GPA scheduling: Second Semester, 400 Level |

### 300 Level — 32 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GST 312 | Peace and Conflict Resolution | 2 | C | 30 | — | Second |
| ENT 312 | Venture Creation | 2 | C | 15 | 45 | Second |
| GET 301 | Engineering Mathematics III | 3 | C | 45 | — | First |
| GET 302 | Engineering Mathematics IV | 3 | C | 45 | — | Second |
| GET 304 | Engineering Communication, Technical Writing and Presentation | 3 | C | 45 | — | Second |
| GET 305 | Engineering Statistics and Data Analytics | 3 | C | 45 | — | First |
| GET 306 | Renewable Energy Systems and Technologies | 3 | C | 30 | 45 | Second |
| CPE 301 | Computer Organisation and Architecture | 2 | C | 30 | — | First |
| CPE 302 | Measurement and Instrumentation | 3 | C | 30 | 45 | Second |
| EEE 321 | Analogue Electronic Circuits | 2 | C | 15 | 45 | First |
| EEE 322 | Digital Electronic Circuits | 2 | C | 30 | — | Second |
| GET 399 | SIWES II: Students Work Experience Scheme | 4 | C | 12 Weeks | — | First (code); GPA scheduling: Second Semester, 400 Level |

### 400 Level — 15 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GET 402 | Engineering Project I | 2 | E | 90 | — | Second |
| GET 404 | Engineering Valuation and Costing | 2 | C | 30 | — | Second |
| CPE 401 | Microprocessor and Embedded Systems | 3 | C | 30 | 45 | First |
| CPE 403 | Control System | 2 | C | 30 | — | First |
| CPE 405 | Fundamentals of Software Engineering | 2 | C | 30 | — | First |
| CPE 411 | Hardware Design Techniques and Verification | 2 | E | 30 | — | First |
| CPE 413 | Research Methods | 2 | E | 30 | — | First |
| GET 499 | SIWES III: Students Work Experience Scheme | 4 | C | 12 Weeks | — | First (code); GPA scheduling: Second Semester, 400 Level |

### Separate SIWES and Engineering Valuation schedule — 13* units

| Course code | Source title | Units | Source scheduling note |
|---|---|---:|---|
| GET 299 | SIWES I | 3 | Second Semester, 400 Level for GPA |
| GET 399 | SIWES II | 4 | Second Semester, 400 Level for GPA |
| GET 499 | SIWES III | 4 | Second Semester, 400 Level for GPA |
| GET 404 | Engineering Valuation | 2 | Second Semester, 400 Level for GPA |
| **Total** | | **13*** | **Excluded from CCMAS credit-unit total** |

### 500 Level — 23 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GET 501 | Engineering Project Management | 3 | C | 45 | — | First |
| GET 502 | Engineering Law | 2 | C | 30 | — | Second |
| CPE 501 | Testing, Reliability and Maintainability | 2 | C | 30 | — | First |
| CPE 502 | Digital Signal Processing | 3 | C | 45 | — | Second |
| CPE 505 | Digital System Design with VHDL | 2 | C | 30 | — | First |
| CPE 511 | Machine Learning and Applications | 3 | C | 45 | — | First |
| CPE 514 | Professional Practice and Ethics | 2 | C | 30 | — | Second |
| CPE 599 | Final Year Project | 6 | C | — | 270 | First |

## Source-specific notes and validation flags

- Source describes Computer Engineering as spanning software and hardware and lists specialisation areas including Artificial Intelligence, Computer Architecture, Computer Design and Engineering, Robotics, Operating Systems and Networks, and Software Engineering.
- Source course structure includes CPE 401 Microprocessor and Embedded Systems, CPE 403 Control System, CPE 502 Digital Signal Processing, CPE 505 Digital System Design with VHDL and CPE 511 Machine Learning and Applications.
- The source status glyph for GET 201 appears visually similar to a non-Latin C in text extraction; recorded as C from the table context, but the page image should be visually checked before import.
- Course titles and status are transcribed from the NUC table. Do not normalise source spelling or punctuation in the verbatim field.
- Source pages for global structure: printed pp.273–275 (PDF pp.272–274).
