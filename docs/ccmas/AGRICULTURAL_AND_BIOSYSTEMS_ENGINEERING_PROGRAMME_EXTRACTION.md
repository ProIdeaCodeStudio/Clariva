# B.Eng. Agricultural and Biosystems Engineering — Global Course Structure Extraction

**Authority:** National Universities Commission (NUC)  
**Document:** *Core Curriculum and Minimum Academic Standards (CCMAS) for Nigerian Universities: Engineering and Technology*  
**Official PDF:** https://www.nuc.edu.ng/wp-content/uploads/2026/03/Engineering-Technology-CCMAS-2023-FINAL.pdf  
**Programme section:** printed pages 75–108; global course structure printed pp.79–81 (PDF pp.78–80)  
**Working branch:** `feature/ccmas-catalogue-extraction`  
**Extraction scope:** Global course-structure table, course codes, titles, units, status, lecture/practical hours, SIWES and programme profile. Detailed course contents and learning outcomes remain to be extracted as a separate structured dataset.

## Classification and provenance

The NUC source groups courses by academic level; the global course structure does not label each individual course by semester. The semester shown below is therefore a **Clariva-derived classification**, not a verbatim NUC semester label. Standard three-digit numeric course suffixes use the first digit for level and final-digit parity for semester. See [Course-Code Level and Semester Rule](COURSE_CODE_LEVEL_AND_SEMESTER_RULE.md). Preserve the source level and derived classification separately. Source scheduling instructions for SIWES and Engineering Valuation override the normal course-code classification for GPA scheduling and are recorded independently.

**Column key:** C = compulsory; E = elective; LH = lecture hours; PH = practical hours. A dash means the source table displays no value. Where line wrapping split a title or a value, the row is reconstructed without changing its wording.

## Global course structure

| Level | GST | ENT | Basic Sciences | Faculty (GET) | Programme (ABE) | SIWES & Engineering Valuation* | Total |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 100 | 4 | 0 | 16 | 3 | 2 | 0 | 25 |
| 200 | 2 | 2 | 0 | 23 | 0 | 3 | 30 |
| 300 | 2 | 2 | 0 | 12 | 18 | 4 | 34 |
| 400 | 0 | 0 | 0 | 2 | 2 | 6 | 10 |
| 500 | 0 | 0 | 0 | 5 | 14 | 0 | 19 |
| **Total** | **8** | **4** | **16** | **43** | **34** | **13*** | **105** |

The NUC table states that the 13* SIWES and Engineering Valuation units are not added to CCMAS credit units. The 105-unit total is the core CCMAS structure.

## Course tables

### 100 Level — 25 units

| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GST 111 | Communication in English | 2 | C | 15 | 45 | First |
| GST 112 | Nigerian People and Culture | 2 | C | 30 | — | Second |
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
| GET 101 | Engineer in Society | 1 | C | 15 | — | First |
| GET 102 | Engineering Graphics and Solid Modelling I | 2 | C | 15 | 45 | Second |
| ABE 102 | Introduction to Agricultural and Biosystem Engineering | 2 | C | 30 | — | Second |

### 200 Level — 30 units

| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GST 212 | Philosophy, Logic and Human Existence | 2 | C | 30 | — | Second |
| ENT 211 | Entrepreneurship and Innovation | 2 | C | 30 | — | First |
| GET 201 | Applied Electricity I | 3 | C | 45 | — | First |
| GET 202 | Engineering Materials | 3 | C | 45 | — | Second |
| GET 204 | Students Workshop Practice | 2 | C | 15 | 45 | Second |
| GET 205 | Fundamentals of Fluid Mechanics | 3 | C | 45 | — | First |
| GET 206 | Fundamentals of Thermodynamics | 3 | C | 45 | — | Second |
| GET 209 | Engineering Mathematics I | 3 | C | 45 | — | First |
| GET 210 | Engineering Mathematics II | 3 | C | 45 | — | Second |
| GET 211 | Computing and Software Engineering | 3 | C | 45 | — | First |
| GET 299 | SIWES I | 3 | C | 9 weeks | — | First (code); GPA scheduling: Second Semester, 400 Level |

### 300 Level — 34 units

| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| ENT 312 | Venture Creation | 2 | C | 15 | 45 | Second |
| GST 312 | Peace and Conflict Resolution | 2 | C | 30 | — | Second |
| GET 304 | Technical Writing and Communication | 3 | C | 45 | — | Second |
| GET 305 | Engineering Statistics and Data Analysis | 3 | C | 45 | — | First |
| GET 306 | Renewable Energy Systems and Technologies | 3 | C | 30 | 45 | Second |
| GET 307 | Introduction to Artificial Intelligence, Machine Learning and Convergent Technologies | 3 | C | 45 | — | First |
| ABE 301 | Design of Machine and Structural Elements | 2 | C | 15 | 45 | First |
| ABE 302 | Animal Production | 2 | C | 30 | — | Second |
| ABE 303 | Crop Production | 2 | C | 30 | — | Third-digit parity: First |
| ABE 304 | Farm Management, Rural Sociology and Agricultural Extension | 2 | C | 30 | — | Second |
| ABE 305 | Soil Science | 2 | C | 30 | — | First |
| ABE 306 | Land Surveying and Geographic Information System | 2 | C | 15 | 45 | Second |
| ABE 307 | Biosystems Engineering | 2 | C | 30 | — | First |
| ABE 308 | Rural Infrastructural Engineering | 2 | E | 30 | — | Second |
| GET 399 | SIWES II | 4 | C | 12 weeks | — | First (code); GPA scheduling: Second Semester, 400 Level |

### 400 Level — 10 units

| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| ABE 401 | Instrumentation and Measurement in Agricultural and Biosystems Engineering | 2 | C | 15 | 45 | First |
| GET 402 | Engineering Project I | 2 | C | 90 | — | Second |
| GET 404 | Engineering Valuation and Costing | 2 | C | 30 | — | Second |
| GET 499 | SIWES III | 4 | C | — | 12 weeks | First (code); GPA scheduling: Second Semester, 400 Level |

### Separate SIWES and Engineering Valuation schedule — 13* units

| Course code | Source title | Units | Status | Duration | Source scheduling note |
|---|---|---:|:---:|---|---|
| GET 299 | SIWES I | 3 | C | 9 weeks | Credited in Second Semester of 400 Level |
| GET 399 | SIWES II | 4 | C | 12 weeks | Credited in Second Semester of 400 Level |
| GET 499 | SIWES III | 4 | C | 12 weeks | Credited in Second Semester of 400 Level |
| GET 404 | Engineering Valuation | 2 | C | 6 weeks | Credited in Second Semester of 400 Level |
| **Total** | | **13*** | | | **Not added to CCMAS credit units** |

### 500 Level — 19 units

| Course code | Exact source title | Units | Status | LH | PH | Derived semester |
|---|---|---:|:---:|---:|---:|---|
| GET 501 | Engineering Project Management | 3 | C | 45 | — | First |
| GET 502 | Engineering Law | 2 | C | 30 | — | Second |
| ABE 501 | Environmental and Social Impact Analysis | 2 | C | 30 | — | First |
| ABE 502 | Aquaculture and Agroponics Engineering | 2 | C | 30 | — | Second |
| ABE 503 | Livestock Production Engineering | 2 | C | 30 | — | Third-digit parity: First |
| ABE 504 | Greenhouse Technology | 2 | C | 30 | — | Second |
| ABE 505 | Drone and Robot Technology in Agriculture | 2 | C | 15 | 45 | First |
| ABE 599 | Final Year Project | 4 | C | — | 180 | First |

## Source-derived programme profile

The NUC describes Agricultural and Biosystems Engineering as applying engineering knowledge to agricultural production and the handling and processing of biological materials for food, feed, fibre and fuel. Its six major areas are:

1. Farm power and machinery engineering.
2. Soil and water resources engineering.
3. Crop processing, storage and agro-industrial engineering.
4. Farm structures, rural electrification and environmental control engineering.
5. Forestry and wood products engineering.
6. Food process engineering.

The programme overview highlights biological systems, process instrumentation and control, agricultural robots and drones, irrigation and drainage, machine development, renewable energy and food process systems. The source also names AI, machine learning, greenhouse technology, aquaculture, agroponics and livestock production as areas represented in the curriculum.

## Extraction notes and validation flags

- The source table's ABE 102 title is printed as **“Introduction to Agricultural and Biosystem Engineering”** (singular “Biosystem”). The overview elsewhere uses “Agricultural and Biosystems Engineering”. Preserve the table title in the verbatim course-title field; any normalised display title must be separate.
- The source global table reports 105 CCMAS units and 13* additional SIWES/Engineering Valuation units. Do not add the 13* to the 105-unit CCMAS total.
- The source 300-level table prints ABE 303; under the standard code-parity rule its final digit 3 classifies it as First Semester. This is a Clariva-derived classification, not a semester printed by NUC.
- The source displays GET 499 practical duration in a wrapped cell (“12 weeks”); preserve the duration rather than treating it as a practical-hour count.
- Course contents and learning outcomes appear from printed page 81 onward and require a separate structured extraction pass. This file does not claim those records have been captured.
- Source pages for global structure and course rows: printed pp.79–81 (PDF pp.78–80).
