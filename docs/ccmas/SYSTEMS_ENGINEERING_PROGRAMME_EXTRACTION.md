# B.Eng. Systems Engineering — Global Course Structure Extraction

**Authority:** National Universities Commission (NUC)  
**Document:** *Core Curriculum and Minimum Academic Standards (CCMAS) for Nigerian Universities: Engineering and Technology*  
**Official PDF:** https://www.nuc.edu.ng/wp-content/uploads/2026/03/Engineering-Technology-CCMAS-2023-FINAL.pdf  
**Programme section:** printed pages 1195–1199; PDF pages 1194–1198  
**Working branch:** `feature/ccmas-catalogue-extraction`  
**Extraction scope:** Global course-structure tables, course codes, titles, units, status, lecture/practical hours and source-level totals. Course contents and learning outcomes remain a separate extraction task.

## Classification and provenance

The NUC source groups courses by academic level but does not assign each row to a semester in the global course tables. The semester shown below is therefore a **Clariva-derived classification**, not a verbatim NUC semester label. Standard three-digit numeric course suffixes use the first digit for level and final-digit parity for semester. See [Course-Code Level and Semester Rule](COURSE_CODE_LEVEL_AND_SEMESTER_RULE.md). Preserve the source level and the derived classification separately in the eventual dataset; validate mismatches and retain explicit source exceptions.

The source's special SIWES/Engineering Valuation note overrides ordinary code parity for GPA scheduling: GET 299, GET 399, GET 499 and GET 404 are credited in Second Semester of 400 Level. This is an additional scheduling context, not a replacement for the code-derived classification.

**Column key:** C = compulsory; E = elective; LH = lecture hours; PH = practical hours. A dash means the source table shows no value. SIWES duration is preserved as printed where shown.

## Global course structure

| Level | GST/ENT | Basic Science | GET | SSG | SIWES* | Total |
|---:|---:|---:|---:|---:|---:|---:|
| 100 | 4 | 18 | 3 | — | — | 25 |
| 200 | 4 | — | 24 | 2 | 3 | 33 |
| 300 | 4 | — | 18 | 4 | 4 | 30 |
| 400 | — | — | 2 | 7 | 6 | 15 |
| 500 | — | — | 5 | 10 | — | 15 |
| **Total** | **12** | **18** | **52** | **23** | **13*** | **105** |

The NUC footnote states that all 11 SIWES units and 2 Engineering Valuation units are credited in Second Semester of 400 Level and are not added to the 105 units of the 70% CCMAS. The level subtotals include the 13* additional units.

## Course tables

### 100 Level — 25 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GST 111 | Communication in English | 2 | C | 15 | 45 | First |
| GST 112 | Nigerian Peoples and Culture | 2 | C | 30 | — | Second |
| GET 101 | Engineer in Society | 1 | C | 15 | — | First |
| GET 102 | Introduction to Graphics and Solid Modelling I | 2 | C | 15 | 45 | Second |
| CHM 101 | General Chemistry I | 2 | C | 30 | — | First |
| CHM 102 | General Chemistry II | 2 | C | 30 | — | Second |
| CHM 107 | General Practical Chemistry I | 1 | C | — | 45 | First |
| CHM 108 | General Practical Chemistry II | 1 | C | — | 45 | Second |
| MTH 101 | Elementary Mathematics I | 2 | C | 30 | — | First |
| MTH 102 | Elementary Mathematics II | 2 | C | 30 | — | Second |
| PHY 101 | General Physics I | 2 | C | 30 | — | First |
| PHY 103 | General Physics III | 2 | C | 30 | — | First |
| PHY 107 | General Practical Physics I | 1 | C | — | 45 | First |
| PHY 108 | General Practical Physics II | 1 | C | — | 45 | Second |
| SSG 102 | Introduction to Systems Engineering | 2 | C | 30 | — | Second |

### 200 Level — 33 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| ENT 211 | Entrepreneurship and Innovation | 2 | C | 30 | — | First |
| GST 212 | Philosophy, Logic and Human Existence | 2 | C | 30 | — | Second |
| GET 201 | Applied Electricity I | 3 | C | 45 | — | First |
| GET 202 | Engineering Materials | 3 | C | 45 | — | Second |
| GET 205 | Fundamentals of Fluid Mechanics | 3 | C | 45 | — | First |
| GET 206 | Fundamentals of Thermodynamics | 3 | C | 45 | — | Second |
| GET 208 | Strength of Materials | 3 | C | 45 | — | Second |
| GET 209 | Engineering Mathematics I | 3 | C | 45 | — | First |
| GET 210 | Engineering Mathematics II | 3 | C | 45 | — | Second |
| GET 211 | Computing and Software Engineering | 3 | C | 30 | 45 | First |
| SSG 203 | Solid Modelling and Design | 2 | C | 30 | — | First |
| GET 299 | SIWES I: Students Work Experience Scheme | 3 | C | 9 Weeks | — | First (code); GPA scheduling: Second Semester, 400 Level |

### 300 Level — 30 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| ENT 312 | Venture Creation | 2 | C | 15 | 45 | Second |
| GST 312 | Peace and Conflict Resolution | 2 | C | 30 | — | Second |
| GET 301 | Engineering Mathematics III | 3 | C | 45 | — | First |
| GET 302 | Engineering Mathematics IV | 3 | C | 45 | — | Second |
| GET 304 | Technical Writing and Communication (including Seminar Presentation Skills) | 3 | C | 45 | — | Second |
| GET 305 | Engineering Statistics and Data Analytics. | 3 | C | 45 | — | First |
| GET 306 | Renewable Energy Systems and Technology | 3 | C | 45 | — | Second |
| GET 307 | Introduction to Artificial Intelligence, Machine Learning and Convergent Technologies | 3 | C | 30 | 45 | First |
| SSG 321 | Continuum Mechanics I | 2 | C | 30 | — | First |
| SSG 322 | Control Theory I | 2 | C | 30 | — | Second |
| GET 399 | SIWES II: Students Work Experience Scheme | 4 | C | 12 Weeks | — | First (code); GPA scheduling: Second Semester, 400 Level |

### 400 Level — 15 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GET 402 | Engineering Project I | 2 | C | 90 | — | Second |
| GET 404 | Engineering Valuation and Costing | 2 | C | 30 | — | Second |
| SSG 415 | Mechatronics & Robotics | 2 | C | 30 | — | First |
| SSG 431 | Continuum Mechanics II | 2 | C | 30 | — | First |
| SSG 433 | Introduction to Micro Electromechanical Systems | 2 | E | 30 | — | First |
| SSG 435 | Control Systems | 3 | C | 45 | — | First |
| GET 499 | SIWES III: Students Work Experience Scheme | 4 | C | 12 Weeks | — | First (code); GPA scheduling: Second Semester, 400 Level |

### Separate SIWES and Engineering Valuation schedule — 13* units

| Course code | Source title | Units | Source scheduling note |
|---|---|---:|---|
| GET 299 | SIWES I | 3 | Second Semester, 400 Level for GPA |
| GET 399 | SIWES II | 4 | Second Semester, 400 Level for GPA |
| GET 499 | SIWES III | 4 | Second Semester, 400 Level for GPA |
| GET 404 | Engineering Valuation | 2 | Second Semester, 400 Level for GPA |
| **Total** | | **13*** | **Excluded from CCMAS credit-unit total** |

### 500 Level — 15 units
| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GET 501 | Engineering Project Management | 3 | C | 45 | — | First |
| GET 502 | Engineering Law | 2 | C | 30 | — | Second |
| SSG 518 | Machine Learning & AI | 2 | C | 15 | 45 | Second |
| SSG 531- | Final Year Project 1 | 3 | C | 15 | 90 | First |
| SSG 532 | Design Simulation, Analysis and Optimization | 2 | C | 15 | 45 | Second |
| SSG 560 | Final Year Project II | 3 | C | — | 135 | Second |

## Source-derived programme profile

The NUC describes Systems Engineering as a synthetic, multidisciplinary and multiphysical approach to engineering problems. It identifies four broad course areas: Multiphysical Design, Artificial Intelligence & Machine Learning, Industrial Systems, and Electronics & Controls Systems. The overview also discusses applications spanning mechanical, civil, chemical, electrical/electronics, software, AI and data analytics domains.

## Extraction notes

- The NUC global summary reports 105 CCMAS units and a separate 13* SIWES/Engineering Valuation units. The level subtotals include those additional units; preserve both the 105-unit core total and the separately identified 13* scheduling block.
- The source table prints “GET 305 Engineering Statistics and Data Analytics.” with a terminal full stop; preserve it in the verbatim title field.
- The source table prints “Artificial Intellegence” in the GET 307 title; preserve this spelling in the verbatim title field rather than silently correcting it.
- The source prints the 500-Level code as “SSG 531-” with a trailing hyphen; preserve the printed code pending page-image review.
- The code-derived classification is not a substitute for an institution's actual semester timetable.
- Source pages for global structure: printed pp.1197–1199 (PDF pp.1196–1198).
