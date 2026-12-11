# CCMAS Batch 02 — Environmental Engineering Course-Content Validation

**Working branch:** `feature/ccmas-course-content-outcomes-batch-02`  
**Base:** `feature/ccmas-catalogue-extraction`  
**Authority:** National Universities Commission (NUC)  
**Source:** [Engineering and Technology CCMAS PDF](https://www.nuc.edu.ng/wp-content/uploads/2026/03/Engineering-Technology-CCMAS-2023-FINAL.pdf)  
**Source span:** Environmental Engineering course contents and learning outcomes, printed pp.430–447.

## Batch coverage

Ten course records have been structured:

| Course code | Course title | Source units | Status | Printed source pages |
|---|---|---:|---|---:|
| EVE 101 | Environmental Engineering Fundamentals | 2 | C | 430 |
| EVE 202 | Environmental Engineering Chemistry | 2 | C | 436 |
| EVE 203 | Environmental Engineering Microbiology | 2 | C | 436 |
| CEE 301 | Fluid Mechanics | 3 | C | 443–444 |
| CEE 303 | Engineering Geology | 2 | C | 444 |
| CEE 304 | Civil Engineering Materials | 2 | C | 445 |
| CEE 305 | Soil Mechanics I | 2 | E | 445–446 |
| EVE 301 | Principles of Engineering Survey | 2 | C | 445 |
| EVE 302 | Risk Assessment | 2 | C | 445 |
| EVE 401 | Fundamentals of GIS and Remote Sensing | 3 | C | 446–447 |

The programme-specific course structures are already documented in the corresponding programme extraction file. This batch adds structured learning-outcome and course-content summaries; it does not replace the verbatim source table.

## Validation notes

- CEE 303, CEE 304 and CEE 305 have programme-scoped differences between the Environmental Engineering section and the Civil Engineering section. The Environmental Engineering values are retained for this batch.
- The source's separate SIWES/Engineering Valuation scheduling block is not treated as additional core course content.
- Text-layer rechecks confirm the ten detailed records and programme-table metadata. Rendered-page verification is still pending because the official PDF page-image endpoint is inaccessible through the available viewer.
- No production import, database migration, deployment or CBT question generation has occurred.
- The records are not verified past examination questions. Future AI-assisted practice questions must be labelled as AI-generated and reviewed before approval.

## Merge gate

Keep this batch in draft until page-image checks and the programme-scoped course metadata reconciliation are complete.


## Additional source-text recheck — 11 December 2026

The official NUC PDF text layer was reopened for the detailed Environmental Engineering section (printed pp.430–447). All ten course headings and their detailed metadata are present. One additional discrepancy has been recorded:
- **EVE 401 — Fundamentals of GIS and Remote Sensing:** the Environmental Engineering 400-Level course table (printed p.423) lists 3 units, compulsory, LH 40, PH 45; the detailed course heading (printed p.446) lists 3 units, compulsory, LH 30, PH 45. The working course record now preserves both values.

The programme-scoped differences for CEE 303, CEE 304 and CEE 305 remain recorded. The text layer supports the current structured summaries, but no rendered-page check is claimed. This batch remains in draft pending visual source verification and reconciliation of the listed metadata discrepancies.
