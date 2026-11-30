# CCMAS Catalogue Extraction Register

**Status:** Initial source inventory and extraction rules  
**Scope:** All 17 NUC CCMAS discipline documents  
**Source index:** https://www.nuc.edu.ng/ccmas/  
**Working branch:** feature/ccmas-catalogue-extraction

## Purpose

Build a reusable national academic catalogue from the NUC CCMAS documents. This catalogue is a discovery and reference layer for Clariva's Resource Library and CBT. It is not a substitute for a university's approved course registration form or institutional curriculum.

## Source register

All source documents below are linked from the NUC CCMAS page. Page counts are those returned by the PDF text viewer where available; they are not estimates of course counts.

| # | NUC discipline | Official source | PDF pages | Extraction status |
|---:|---|---|---:|---|
| 1 | Administration and Management | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Administration-and-Management.pdf | 614 | Opened; course-structure sections located |
| 2 | Agriculture | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Agriculture-2023.pdf | 434 | Opened; course-structure sections located |
| 3 | Allied Health Sciences | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Allied-Health-Sciences-2023.pdf | 770 | Opened; course-structure sections located |
| 4 | Architecture | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Architecture-CCMAS-2023-FINAL.pdf | 177 | Opened; course-structure sections located |
| 5 | Arts | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Arts-CCMAS-2023-FINAL.pdf | 667 | Opened; course tables found |
| 6 | Basic Medical Sciences | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Basic-Medical-Sciences-CCMAS-FINAL-December-26-2022.pdf | 79 | Opened; course-structure section located |
| 7 | Computing | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Computing-CCMAS-2023-FINAL.pdf | 228 | Opened; course-structure sections located |
| 8 | Communication and Media Studies | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Communication-and-Media-Studies-CCMAS-2023-FINAL.pdf | 266 | Opened; course-structure sections located |
| 9 | Education | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Education-CCMAS-2023-New.pdf | Not returned | NUC source identified; current PDF text service rejected the 10 MB file. Requires alternate extraction route |
| 10 | Engineering and Technology | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Engineering-Technology-CCMAS-2023-FINAL.pdf | 1,332 | Opened; EEE course structure and course contents inspected |
| 11 | Environmental Sciences | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Environmental-Sciences-CCMAS-2023-FINAL.pdf | 459 | Opened; course-structure sections located |
| 12 | Law | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Law-ALL.pdf | 89 | Opened; course-structure section located |
| 13 | Medicine and Dentistry | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Medicine-and-Dentistry-CCMAS-2023-FINAL.pdf | 275 | Opened; course-structure section located |
| 14 | Pharmacy and Pharmaceutical Sciences | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Pharmacy-and-Pharmaceutical-Sciences-CCMAS-2023-FINAL.pdf | 141 | Opened; course-structure section located |
| 15 | Sciences | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Sciences-CCMAS-2023-FINAL.pdf | 785 | Opened; course tables found |
| 16 | Social Sciences | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Social-Sciences-CCMAS-FINAL-2023-A.pdf | 341 | Opened; course-structure sections located |
| 17 | Veterinary Medicine | https://www.nuc.edu.ng/wp-content/uploads/2026/03/Veterinary-Medicine-CCMAS-2023-FINAL.pdf | 73 | Opened; course-structure section located |

## Extraction rules

1. Preserve the NUC source document, discipline, programme name, source page, and extraction version for each imported record.
2. Extract course code, exact course title, credit units, status (for example C/E), level, lecture hours (LH), and practical hours (PH) where supplied.
3. Do not infer semester where the CCMAS does not specify it. The EEE global course structure is level-based; its course tables do not assign first/second semester.
4. Preserve course status and delivery/contact-hour information; do not reduce the source to only code/title/units.
5. Keep national CCMAS course records distinct from university-specific course offerings and local course registration forms.
6. Do not merge records solely because course codes or titles match. Retain programme and source context; cross-programme equivalence requires an explicit mapping.
7. Preserve original spelling and wording in source fields. Normalised search fields may be added separately.
8. Keep course topics, course contents, learning outcomes, and assessment guidance as linked structured content where available. Do not treat all prose as question-bank material.
9. Mark extraction confidence and review status. OCR or ambiguous table rows must not silently become verified catalogue records.
10. Preserve document attribution and licence metadata. The NUC publication states CC BY-SA 3.0 IGO for text content; third-party material is excluded and may require separate permission.

## Initial EEE validation sample

The EEE section is in the Engineering and Technology CCMAS, under **B.Eng. Electrical and Electronic Engineering**. Its Global Course Structure lists levels and programme course groupings. The 200-level course table includes:

| Course code | Course title | Units | Status | LH | PH |
|---|---|---:|---|---:|---:|
| ENT 211 | Entrepreneurship and Innovation | 2 | C | 30 | - |
| GET 201 | Applied Electricity I | 3 | C | 45 | - |
| GET 203 | Engineering Graphics and Solid Modeling II | 2 | C | 15 | 45 |
| GET 204 | Students Workshop Practice | 2 | C | 15 | 45 |
| GET 205 | Fundamentals of Fluid Mechanics | 3 | C | 45 | - |
| GET 206 | Fundamentals of Thermodynamics | 3 | C | 45 | - |
| GET 207 | Applied Mechanics | 3 | C | 45 | - |
| GET 209 | Engineering Mathematics I | 3 | C | 45 | - |
| GET 210 | Engineering Mathematics II | 3 | C | 45 | - |
| GET 211 | Computing and Software Engineering | 3 | C | 30 | 45 |
| EEE 202 | Applied Electricity II | 3 | C | 30 | 45 |
| EEE 204 | Electrical Engineering Materials | 3 | C | 45 | - |
| GET 299 | SIWES I: Students Work Experience Scheme | 3 | C | 9 weeks | - |

**Important:** The user's FUTA image contains seven codes and units only. The CCMAS source supplies additional title, status and contact-hour fields. The source's 200-level table is a programme-level CCMAS reference, not proof that every university places every course in the same semester or offers it identically.

The user's image list and the CCMAS 200-level list overlap on seven courses. The image has 19 units across those seven records; this is not the full CCMAS 200-level course load.

## Extraction status and remaining work

This register is an initial source inventory, not a claim that every course row across all 17 documents has already been transcribed and independently validated.

Next extraction passes:
- enumerate every programme in each discipline document;
- extract all level-based course tables and retain the source page for every course row;
- extract programme/course learning outcomes and course contents as separate linked records;
- record optional, elective, compulsory, prerequisite, semester, and unit details only where explicitly stated;
- resolve Education PDF extraction through an alternate source route;
- run duplicate detection without deleting source-specific records;
- produce a reviewable import dataset and validation report before any production database changes.

## Licence and attribution

The NUC CCMAS publication states that its text content is available under the Creative Commons Attribution-ShareAlike 3.0 IGO licence (CC BY-SA 3.0 IGO). This licence does not automatically cover material not clearly identified as belonging to NUC. Retain attribution to the National Universities Commission and the source document/page; obtain separate permission where third-party content is included.
