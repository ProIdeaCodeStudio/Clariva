# Engineering and Technology CCMAS — Extraction Validation Log

**Authority:** National Universities Commission (NUC), *Engineering and Technology CCMAS*  
**Official source:** https://www.nuc.edu.ng/wp-content/uploads/2026/03/Engineering-Technology-CCMAS-2023-FINAL.pdf  
**Working branch:** `feature/ccmas-catalogue-extraction`  
**Purpose:** Record second-pass checks of existing course-structure extractions against the official PDF text layer. This is not a claim that all source glyphs have been checked against page images.

## Validation standard

For each programme, compare the extraction against the official global course structure and detailed level tables. Check course code, source title, units, compulsory/elective status, lecture/practical hours, level subtotals, core total, and separate SIWES/Engineering Valuation notes. Retain the source's spelling and anomalies in verbatim fields; add a separate reviewed/corrected display value only after human verification. Mark source-text ambiguities for page-image inspection. A programme is not marked fully validated until all five level tables and relevant footnotes have been checked.

## Batch 1 — targeted second-pass checks

| Programme | Source section | Checks completed in this pass | Result / outstanding work |
|---|---|---|---|
| Computer Engineering | Printed pp.273–275; PDF pp.272–274 | Re-opened the global course structure and detailed 100- and 200-level tables. Confirmed global totals 100: 19, 200: 29, 300: 32, 400: 15, 500: 23; CCMAS core total 105; separate 13* SIWES/valuation units. Confirmed 100-level rows GST 111, GST 112, MTH 101/102, PHY 101/103/107/108, GET 101/102, CPE 102; and 200-level rows GST 211/212, GET 201/202/203/204/207/209/210/211, GET 299. | Existing extraction's global totals and visible 100-/200-level transcription agree with the PDF text layer. Continue checking 300–500-level rows and inspect ambiguous status glyphs before marking fully validated. |
| Mechatronics Engineering | Printed pp.776–778; PDF pp.775–777 | Re-opened global structure and detailed 100–300-level rows plus the 400-/500-level and SIWES footnote block. Confirmed global totals 25, 36, 28, 18, 11; core total 105; separate 13* SIWES/valuation units. Confirmed source prints `PYH 108` (not PHY) and prints `GET 203` as 3 units; source row for `GET 204` has 45 lecture hours and no practical-hours value in the extracted text. | Existing extraction largely follows the source text layer. Preserve `PYH 108` verbatim and flag for page-image inspection. Do not silently normalise apparent source anomalies. Continue checking the remaining row details and image-level glyphs. |
| Systems Engineering | Printed pp.1197–1199; PDF pp.1196–1198 | Re-opened global structure and detailed 100-level table, plus 500-level rows and the SIWES/valuation footnote. Confirmed global totals 25, 33, 30, 15, 15; CCMAS core total 105; separate 13* SIWES/valuation units. Confirmed 500-level rows include GET 501/502 and SSG 518/531/532/560. | Existing extraction's global totals and visible 100-/500-level entries agree with the PDF text layer. Continue checking 200–400-level rows and inspect any text-layer ambiguity before marking fully validated. |

## Batch 2 — new source extraction

### Agricultural and Biosystems Engineering

- Created [Agricultural and Biosystems Engineering Programme Extraction](AGRICULTURAL_AND_BIOSYSTEMS_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global structure printed pp.79–81 (PDF pp.78–80).
- Transcribed all five level tables, course codes, source titles, units, compulsory/elective status, lecture/practical hours and the separate SIWES/Engineering Valuation block.
- Confirmed level totals 100 = 25; 200 = 30; 300 = 34; 400 = 10; 500 = 19; core CCMAS total = 105; separate SIWES/valuation total = 13*.
- Preserved the source title “Introduction to Agricultural and Biosystem Engineering” for ABE 102, distinct from the programme's “Biosystems” spelling elsewhere.
- Derived semester labels are explicitly marked as Clariva classifications, not NUC-published semester labels. SIWES/valuation scheduling is retained as a separate 400-Level Second-Semester GPA note.
- Remaining work: page-image review of status glyphs and extraction of detailed course contents and learning outcomes from the subsequent programme pages.

### Automotive Engineering

- Created [Automotive Engineering Programme Extraction](AUTOMOTIVE_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global structure printed pp.122–124 (PDF pp.121–123).
- Transcribed all five level tables, course codes, titles, units, compulsory/elective status, lecture/practical hours, and the separate SIWES/Engineering Valuation block.
- Confirmed level totals 100 = 27; 200 = 33; 300 = 29; 400 = 18; 500 = 11; core CCMAS total = 105; separate SIWES/valuation total = 13*.
- Preserved source wording inconsistencies in the GET 299/GET 399 SIWES course titles as verbatim source values, rather than silently normalising them.
- Remaining work: page-image review of table glyphs and extraction of detailed course contents and learning outcomes from the subsequent programme pages.

### Biomedical Engineering

- Created [Biomedical Engineering Programme Extraction](BIOMEDICAL_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global structure printed pp.159–161 (PDF pp.158–160).
- Transcribed all five level tables, course codes, titles, units, compulsory/elective status, lecture/practical hours and the separate SIWES/Engineering Valuation block.
- Confirmed level totals 100 = 25; 200 = 29; 300 = 28; 400 = 16; 500 = 20; core CCMAS total = 105; separate SIWES/valuation total = 13*.
- Preserved apparent source inconsistencies including “Human Genetic I”, “Machine Language”, and the differing SIWES labels between level tables and the separate SIWES schedule.
- Remaining work: page-image review of table glyphs and extraction of detailed course contents and learning outcomes from the subsequent programme pages.

### Chemical Engineering

- Created [Chemical Engineering Programme Extraction](CHEMICAL_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global course structure printed pp.201–203 (PDF pp.200–202).
- Transcribed the global structure, five detailed level groupings, course codes/titles/units/status/contact hours, separate SIWES/Engineering Valuation schedule, and the TCH 555 two-semester recommendation.
- Confirmed source global year totals 25, 32, 29, 19 and 13, with a printed core total of 105 and separate 13* SIWES/valuation units.
- Flagged a source arithmetic mismatch: the displayed global year rows do not reconcile with the source's printed column totals for Basic Science, General Engineering and Chemical Engineering.
- Flagged a source heading/layout anomaly: the detailed 400-Level course list appears after the SIWES schedule beneath an extracted “100 Level” heading, although its 19-unit total matches Year 4 in the global structure.
- Preserved GET 404 and GET 499 in both their course-table and separate scheduling representations, with explicit anti-double-counting notes.
- Remaining work: inspect page images for the global table and detailed 400-Level section; validate all rows/status/hour cells and extract course contents and learning outcomes.

### Civil Engineering

- Created [Civil Engineering Programme Extraction](CIVIL_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global structure printed pp.235–237 (PDF pp.234–236).
- Transcribed all five detailed level groupings, source codes/titles/units/status/contact-hour fields, the global structure, and separate SIWES/Engineering Valuation schedule.
- Preserved the source's printed level totals (25, 33, 33, 11, 14) and grand total (105) while flagging the arithmetic mismatch: the level totals sum to 116 including 13* SIWES; the printed column totals sum to 118.
- Flagged CEE 307 status as ambiguous in the PDF text layer (rendered as “2”), GET 306 contact hours as unclear, and CEE 101 practical-hours value as unclear.
- Preserved source title capitalisation for “Civil Engineering materials”.
- Remaining work: page-image review of the global structure and flagged cells, complete row-by-row validation, and extraction of course contents and learning outcomes.

### Environmental Engineering

- Created [Environmental Engineering Programme Extraction](ENVIRONMENTAL_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global and detailed course tables printed pp.421–423 (PDF pp.420–422).
- Transcribed all five level groupings, the source course codes/titles/units/status/contact hours, and the separate SIWES/Engineering Valuation schedule.
- Detailed level totals 25, 36, 37, 11 and 9 sum to 118 including the separate 13* schedule; excluding 13* yields the 105 core units stated by the source.
- Preserved source row order, including GET 207 appearing after GET 211 in the text layer, and flagged global-table column alignment for page-image verification.
- Remaining work: image-level table verification and structured extraction of course contents and learning outcomes.

### Food Science and Technology

- Created [Food Science and Technology Programme Extraction](FOOD_SCIENCE_AND_TECHNOLOGY_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global and detailed course tables printed pp.502–503 (PDF pp.501–502).
- Transcribed all five level groupings, codes/titles/units/status/contact-hour values, and the separate SIWES/Engineering Valuation schedule.
- Preserved the source's global year totals (25, 31, 30, 13, 17) and printed 105-unit total, flagging the arithmetic mismatch (year totals sum to 116).
- Preserved source anomalies including FST 333's title/unit value, FST 511's unclear PH cell, and the repeated code in the FST 512 title.
- The source section is headed B.Sc. Food Science and Technology but its award requirements also name B.Sc. Food Engineering; a separate programme-scope review is required before assigning a distinct curriculum identity.
- Remaining work: page-image checks, course contents/outcomes, and review of the separate Food Engineering section.

### Food Engineering

- Created [Food Engineering Programme Extraction](FOOD_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global and detailed course tables printed pp.457–460 (PDF pp.456–459).
- Transcribed all five level groupings, source codes/titles/units/status/contact hours, and the separate SIWES/Engineering Valuation schedule.
- Preserved nonstandard source values: GET 301 status “R”, PHY 107 2 units, GET 101 LH 30, CHM 101 PH 45, and the combined MEE 402/FDE 4011 code label.
- Preserved the source's starred elective notation for FDE 201 and its explicit exclusion from CCMAS units.
- Flagged the degree designation and overlap with the Food Science and Technology section for programme identity review.
- Remaining work: page-image checks, arithmetic reconciliation, and course contents/outcomes.

### Information and Communication Engineering

- Created [Information and Communication Engineering Programme Extraction](INFORMATION_AND_COMMUNICATION_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global and detailed course tables printed pp.541–543 (PDF pp.540–542).
- Transcribed all five level groupings, course codes/titles/units/status/contact hours, and the separate SIWES/Engineering Valuation schedule.
- Preserved ICE 417 as an elective, the source title “Signal and System”, and the combined 400-Level total/status text-layer artefact.
- Confirmed the source global level totals (19, 33, 36, 15, 15) sum to 118 including 13* SIWES/valuation units; subtracting 13* yields the 105 core units stated by NUC.
- Remaining work: page-image validation and course contents/learning outcomes extraction.

### Industrial and Production Engineering

- Created [Industrial and Production Engineering Programme Extraction](INDUSTRIAL_AND_PRODUCTION_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global course structure and detailed five-level tables printed pp.578–580 (PDF pp.577–579); programme overview begins printed p.575.
- Transcribed all five level groupings, course codes/titles/units/status/contact-hour fields and the separate SIWES/Engineering Valuation schedule.
- Source level totals are 23, 30, 32, 20 and 13; the printed CCMAS core total is 105. The 13* SIWES/valuation units are separately identified and explicitly excluded from CCMAS units.
- Preserved IPE 471 as an elective and the source's distinct GET 404 Engineering Valuation course-table and schedule entries without double-counting.
- Flagged text-layer omissions/uncertainties in GET 101, GET 305 and several practical-hour cells; no missing values were inferred.
- Remaining work: inspect page images, validate all row cells and extract the programme's detailed course contents and learning outcomes.

### Marine and Offshore Engineering

- Created [Marine and Offshore Engineering Programme Extraction](MARINE_AND_OFFSHORE_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, printed pp.616–620 (PDF pp.615–619).
- Transcribed common 100–300-Level tables and the three separate 400–500-Level options: Marine Power Plants, Naval Architecture and Ship Building, and Offshore and Subsea Engineering.
- Preserved the source's 105 CCMAS core total and separate 13* SIWES/Engineering Valuation schedule; the latter is explicitly excluded from CCMAS credits.
- Preserved MAR 201 as elective, source text-layer spellings in GST 212/MAR 203, and the distinct option-specific course sets.
- Flagged missing/unclear contact-hour cells and the source's printed 400-Level total of 08 for each option for page-image/source review; no values were silently reconciled.
- Remaining work: page-image validation and structured extraction of detailed course contents and learning outcomes.

## Source-level cautions

1. A PDF text-layer match is not equivalent to a page-image glyph check. Status symbols, superscripts, merged cells, and line wraps may be misread by OCR/text extraction.
2. Source table arithmetic and footnotes must be preserved as published. Any apparent inconsistency is recorded for review, not silently repaired.
3. NUC CCMAS tables group rows by level; Clariva's course-code semester parity is a separate derived field and must not be represented as a semester explicitly stated by NUC.
4. The NUC global table's 105 core units and 13* SIWES/valuation scheduling block must remain distinct to prevent double-counting.
5. Programme-specific course contents and learning outcomes remain a separate extraction phase after course-structure transcription.

## Next validation sequence

1. Finish row-by-row checks for Computer, Mechatronics and Systems Engineering, including page-image review of flagged glyphs.
2. Complete Automotive Engineering and the remaining Engineering and Technology programme course tables; capture contents/outcomes as a separate pass.
3. Continue through the remaining 29 Engineering and Technology programmes.
4. Apply the same source-first extraction and validation process to the other 16 CCMAS discipline documents.
5. Only after all relevant source records are checked should a seed dataset or production import be prepared.


### Materials and Metallurgical Engineering

- Created [Materials and Metallurgical Engineering Programme Extraction](MATERIALS_AND_METALLURGICAL_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global course structure printed pp.659–660 (PDF pp.658–659); programme overview begins printed p.656.
- Transcribed all five level tables, source course codes/titles/units/status/contact hours and the separate SIWES/Engineering Valuation schedule.
- Source global level totals are 25, 29, 31, 16 and 17; the printed CCMAS core total is 105, with 13* SIWES/valuation units separately excluded.
- Preserved source wording such as “Fundamental of Fluid Mechanic” (GET 205), “Engineering Materials: Structure and properties” (MME 305), and the trailing comma in GST 111 title.
- Flagged GET 402 and GET 404 practical-hour cells as not legible in the text layer; no values inferred.
- Remaining work: page-image verification of all rows/status/hour cells and structured extraction of the programme's course contents and learning outcomes.


### Mineral Processing and Chemical Metallurgical Engineering

- Created [Mineral Processing and Chemical Metallurgical Engineering Programme Extraction](MINERAL_PROCESSING_AND_CHEMICAL_METALLURGICAL_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global structure and course tables printed pp.696–698 (PDF pp.695–697); programme overview begins printed p.692.
- Transcribed global totals and 100–300-Level rows, 400-Level rows, separate SIWES/Engineering Valuation schedule and 500-Level rows.
- Preserved the source's R status for GET 201 and GET 205, 2-unit GET 306, 1-unit MPE 301 practical course, and E* status for MPE 409 and MPE 411.
- Flagged the MPE 413 row as text-layer misaligned; its unit value and row alignment have not been inferred.
- Preserved the source's printed 400-Level total and separate 13* SIWES/valuation schedule without attempting an arithmetic correction.
- Remaining work: page-image validation of all tables, particularly MPE 413 and starred electives, and structured extraction of all course contents and learning outcomes.


### Mechanical Engineering

- Created [Mechanical Engineering Programme Extraction](MECHANICAL_ENGINEERING_PROGRAMME_EXTRACTION.md) from the NUC PDF, global course structure printed p.636 and detailed tables printed pp.636–637.
- Transcribed the five source level groupings, course codes/titles/units/status/contact hours, and the separate SIWES schedule.
- Source global totals are 26, 33, 23, 10 and 13, with 105 CCMAS core units and a separate 15-unit SIWES schedule.
- Preserved GET 302 and MEE 306 as electives and the source's explicit note that SIWES units are credited in Second Semester of 400 Level.
- Remaining work: verify all rows against page images and extract programme-specific course contents and learning outcomes.

### Metallurgical Engineering

- Created [Metallurgical Engineering Programme Extraction](METALLURGICAL_ENGINEERING_PROGRAMME_EXTRACTION.md) from the NUC PDF, global structure printed p.814 and detailed tables printed pp.814–816.
- Transcribed the five source level groupings, course codes/titles/units/status/contact hours and separate SIWES/Engineering Valuation schedule.
- Source global level totals are 25, 30, 29, 21 and 13; printed CCMAS core total is 105 and separate schedule total is 13*.
- Preserved the inconsistency between the global footnote's “15 SIWES units and 2 units of Engineering Valuation” and the detailed schedule total of 13* (11 SIWES + 2 valuation).
- Flagged ambiguous GET 402/GET 404 contact-hour alignment for page-image verification; no values inferred.
- Remaining work: verify all table glyphs/hours against page images and extract course contents and learning outcomes.


## CCMAS extraction batch — six additional programme files

### Materials Engineering
- Created [Materials Engineering Programme Extraction](MATERIALS_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global structure printed p.859 and detailed tables printed pp.859–860.
- Transcribed all five level tables, source course codes/titles/units/status/contact-hour fields and the separate SIWES/Engineering Valuation schedule.
- Preserved the source's 105-unit CCMAS core and separate 13* schedule; flagged GET 402 and several contact-hour cells where the text layer did not preserve column alignment.
- Preserved the source's B.Sc. wording in the programme overview and B.Eng. heading in the course section pending award-title review.

### Mining Engineering
- Created [Mining Engineering Programme Extraction](MINING_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global structure printed p.893 and detailed tables printed pp.893–894.
- Transcribed all five levels, source titles/codes/units/status/contact hours and separate SIWES/Engineering Valuation schedule.
- Preserved MNE 104 as elective, GET 402 as elective, and source naming of GET 399 SIWES II / MNE 320.
- Flagged 400-Level contact-hour column alignment for image review.

### Natural Gas Engineering
- Created [Natural Gas Engineering Programme Extraction](NATURAL_GAS_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global structure printed p.935 and detailed tables printed pp.934–937.
- Transcribed all five level tables, source titles/codes/units/status/contact hours and separate SIWES/Engineering Valuation schedule.
- Preserved the source's GNG and PNG course-code prefixes and GNG 511 as an elective.
- Flagged text-layer contact-hour cell alignment for page-image validation.

### Nuclear Engineering
- Created [Nuclear Engineering Programme Extraction](NUCLEAR_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global structure printed pp.971–972 and detailed tables printed pp.971–974.
- Transcribed all five levels, source course codes/titles/units/status/contact-hour fields and separate SIWES/Engineering Valuation schedule.
- Preserved source totals of 105 core units and 13* separate SIWES/valuation units.
- Flagged line-broken contact-hour cells for image-level review; no blank text-layer values were treated as zero.

### Petrochemical Engineering
- Created [Petrochemical Engineering Programme Extraction](PETROCHEMICAL_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global structure printed p.1007 and detailed tables printed pp.1007–1010.
- Transcribed all five levels and separate SIWES/Engineering Valuation schedule.
- Preserved elective/other status markers including PCE 305, PCE 306, PCE 411, PCE 413, and GET 502 status R.
- Flagged PCE 506's text-layer unit value (“3” followed by a separate “5”) for page-image review rather than silently resolving it.

### Petroleum and Gas Engineering
- Created [Petroleum and Gas Engineering Programme Extraction](PETROLEUM_AND_GAS_ENGINEERING_PROGRAMME_EXTRACTION.md) from the official NUC PDF, global structure printed p.1047 and detailed tables printed pp.1046–1048.
- Transcribed the five source level structures, separate SIWES/Engineering Valuation schedule, and all visible course rows.
- Preserved source 400-Level table order/layout anomaly: SIWES schedule appears before a second unlabelled 400-Level course table.
- Preserved 105 core units and separate 13* SIWES/valuation schedule; flagged page-image validation.

**Batch note:** These are text-layer transcriptions, not fully page-image-validated records. Detailed course contents and learning outcomes remain a separate extraction phase.


## Final six Engineering and Technology programme course-structure transcriptions

These six files complete the programme course-structure transcription inventory (34/34). They are text-layer transcriptions, not page-image-validated records. Course contents and learning outcomes remain a distinct extraction phase.

### Petroleum Engineering
- Created [Petroleum Engineering Programme Extraction](PETROLEUM_ENGINEERING_PROGRAMME_EXTRACTION.md), using printed pp.1085–1087 (programme overview starts p.1082).
- Transcribed the global five-level structure (27, 36, 34, 10, 11; core total 105; separate 13* SIWES/valuation schedule) and visible course tables.
- Flagged GET 301 appearing within the printed 200-Level list, the GET 201 PH text-layer glyph, and the 400-Level course-table/course-content relationship for source-image review.

### Railway Engineering
- Created [Railway Engineering Programme Extraction](RAILWAY_ENGINEERING_PROGRAMME_EXTRACTION.md), using printed pp.1123–1124 (overview starts p.1118).
- Transcribed the five-level structure (25, 34, 31, 8, 11; core total 105) and separate experiential SIWES schedule.
- Preserved source statement that SIWES is experiential and not added to CCMAS units. Flagged printed 400-Level total (4) against listed rows and 500-Level total against listed elective rows; no arithmetic correction applied.

### Structural Engineering
- Created [Structural Engineering Programme Extraction](STRUCTURAL_ENGINEERING_PROGRAMME_EXTRACTION.md), using printed pp.1162–1163 (overview starts p.1158).
- Transcribed all five level structures (25, 35, 28, 16, 11; core total 105) and separate 13* SIWES/valuation schedule.
- Preserved blank/uncertain practical-hour cells and flagged them for page-image review.

### Telecommunications Engineering
- Created [Telecommunications Engineering Programme Extraction](TELECOMMUNICATIONS_ENGINEERING_PROGRAMME_EXTRACTION.md), using printed pp.1232–1233 (overview starts p.1229).
- Transcribed the five-level structure (27, 30, 34, 18, 9; core total 105) and separate 13* SIWES/valuation schedule.
- Flagged the 500-Level listed course rows (including TEE 503 marked E) against the printed 9-unit total; retain source values pending image verification.

### Water Resources Engineering
- Created [Water Resources Engineering Programme Extraction](WATER_RESOURCES_ENGINEERING_PROGRAMME_EXTRACTION.md), using printed pp.1269–1271 (overview starts p.1266).
- Transcribed the five-level structure (25, 24, 29, 17, 23; core total 105) and separate 13* SIWES/valuation schedule.
- Preserved source code labels GST 211 and GST 321. Flagged 500-Level listed rows against the printed 23-unit total.

### Wood Products Engineering
- Created [Wood Products Engineering Programme Extraction](WOOD_PRODUCTS_ENGINEERING_PROGRAMME_EXTRACTION.md), using printed pp.1301–1303 (overview starts p.1299).
- Transcribed the five-level structure (28, 33, 27, 19, 11; core total 105) and separate 13* SIWES/valuation schedule.
- Preserved the 300-Level GET 399 SIWES III label as printed and flagged for page-image review.

**Batch completion note:** The six files are committed to `feature/ccmas-catalogue-extraction`. No production database writes, migrations, merges, or deployments were performed. The index now records 34/34 programme course-structure transcriptions; image-level validation and detailed course contents/learning outcomes remain pending.


## Text-layer validation pass — final six programme files

**Scope limitation:** The official PDF text layer was reopened and compared against the six extraction files. The PDF page-image screenshot service did not return the requested page images in this session, so none of these checks is represented as image-level validation.

### Petroleum Engineering
- Rechecked the global structure and visible 100–500-Level tables against the official PDF text layer (printed pp.1085–1087; text lines 48317–48446).
- Confirmed global year totals 27, 36, 34, 10 and 11; core total 105; separate SIWES/Engineering Valuation schedule 13*.
- Confirmed GET 301 is printed inside the 200-Level course list. It must remain in the source grouping even though its code-derived level differs.
- Corrected the extraction's description of the later 400-Level entries: GET 402, GET 404, PEE 401, PEE 405 and GET 399 appear under the subsequent “Course Contents and Learning Outcomes” table, whose printed total is 8; this is not a complete separate global 400-Level table.
- Recorded a source discrepancy: programme graduation requirements say 15 SIWES units, while the global footnote specifies 11 SIWES plus 2 Engineering Valuation units (13*).

### Railway Engineering
- Rechecked the global structure and visible 100–500-Level course tables against the official PDF text layer (printed pp.1123–1124; text lines 50052–50161).
- Confirmed global totals 25, 34, 31, 8 and 11; core total 105; separate SIWES/valuation schedule 13*.
- Corrected omitted 200-Level rows GET 203 and GET 208.
- Corrected the 300-Level GST/ENT titles to match the source: GST 312 is Venture Creation; ENT 312 is Peace and Conflict Resolution.
- Reconciled apparent totals using source status: 400-Level GET 402 and GET 404 are electives, so the compulsory RAE courses account for the printed 4 units. At 500 Level, RAE 501/502/503 are electives; the compulsory GET 501, GET 502 and RAE 599 total 11 units.

### Structural Engineering
- Rechecked global and detailed 100–500-Level tables against the official PDF text layer (printed pp.1162–1163; text lines 51817–51937).
- Confirmed global totals 25, 35, 31, 16 and 11; core total 105; separate SIWES/valuation schedule 13*.
- Confirmed the 200-Level total includes the 3-unit GET 299 SIWES row, and the source prints the detailed 300-Level total as 28. Blank practical-hour cells remain unresolved rather than treated as zero.

### Telecommunications Engineering
- Rechecked global and detailed 100–500-Level tables against the official PDF text layer (printed pp.1232–1233; text lines 54853–54966).
- Confirmed global totals 27, 30, 34, 18 and 9; core total 105; separate SIWES/valuation schedule 13*.
- Corrected the apparent 500-Level mismatch: TEE 503 is marked E, and excluding this elective leaves the printed 9 compulsory units.

### Water Resources Engineering
- Rechecked global and detailed 100–500-Level tables against the official PDF text layer (printed pp.1269–1271; text lines 56480–56626).
- Confirmed global totals 25, 24, 29, 17 and 23; core total 105; separate SIWES/valuation schedule 13*.
- Confirmed source codes GST 211 (100 Level) and GST 321 (300 Level), preserving them verbatim.
- Corrected the apparent 500-Level mismatch: WRE 506 is marked E, and excluding this elective leaves the printed 23 compulsory units.

### Wood Products Engineering
- Rechecked global and detailed 100–500-Level tables against the official PDF text layer (printed pp.1301–1303; text lines 57958–58095).
- Confirmed global totals 28, 33, 27, 19 and 11; core total 105; separate SIWES/valuation schedule 13*.
- Confirmed GET 399 is printed as “SIWES III” in the 300-Level table; preserve this source label and flag for later image review.
- Confirmed WPE 411 is marked E and the compulsory 400-Level course units reconcile to the printed total of 19.

**Result:** Text-layer validation and corrections have now been recorded for all six recently added programme files. This does not complete page-image verification or course-content/learning-outcome extraction.


## Text-layer validation pass — Materials, Metallurgical and Mining programme group

**Scope limitation:** These checks compare extraction files with the official NUC PDF text layer. They are not page-image verification.

### Materials and Metallurgical Engineering
- Rechecked the global table and detailed 100–500-Level rows against printed pp.659–660 (official PDF text lines 29330–29469).
- Confirmed global totals 25, 29, 31, 16 and 17; 105 core units; separate 13* SIWES/Engineering Valuation schedule.
- Confirmed GET 205 is printed “Fundamental of Fluid Mechanic”; MME 305 is printed “Engineering Materials: Structure and properties”; GST 111 includes a trailing comma in the title.
- Confirmed the MME 413 row is present as a 2-unit compulsory course in the current official text layer; its status and hour fields appear aligned in the extracted text. Existing extraction should retain this source value while keeping image validation pending.

### Mineral Processing and Chemical Metallurgical Engineering
- Rechecked the global table and visible 100–500-Level rows against printed pp.696–698 (official PDF text lines 31001–31161).
- Confirmed global totals 25, 27, 29, 11 and 13; 105 core units; separate 13* SIWES/Engineering Valuation schedule.
- Confirmed GET 201 and GET 205 use R (Required); GET 306 is 2 units; MPE 301 is 1 unit with PH 45; MPE 409 and MPE 411 are E*.
- MPE 413 remains text-layer misaligned across the row and footnote block; its unit/status/hour mapping remains unresolved. The extraction appropriately retains the ambiguity rather than assigning a guessed value.

### Mechanical Engineering
- Reopened the current official NUC PDF and discovered that the earlier extraction file referenced a different, older PDF URL and page numbering. Its previous course structure (26/33/23/10/13) did not match the current official Engineering and Technology CCMAS.
- Replaced that extraction with a transcription from the current official PDF, printed pp.738–740 (official PDF text lines 32784–32920).
- Current global totals are 27, 33, 27, 19 and 13; CCMAS core total 105; separate global footnote 13* SIWES/Engineering Valuation.
- Corrected the 100-Level MEE 101 to 2 units; the 300-Level GET 302 and MEE 306 statuses to C; and captured the current 400-/500-Level course rows.
- Flagged the current source's difference between global 400-Level total 19 and detailed course-table printed total 18, plus the text-layer row-order split around MEE 404–407. The source graduation-requirements SIWES statement also says 15 units, while the global footnote states 11 SIWES + 2 Engineering Valuation (13*).

### Metallurgical Engineering
- Rechecked global and detailed 100–500-Level tables against printed pp.814–816 (official PDF text lines 36169–36284).
- Confirmed global totals 25, 30, 29, 21 and 13; 105 core units; separate 13* schedule.
- Confirmed MTE 307 is an elective; MTE 415 is a 1-unit laboratory course with PH 45; and the detailed separate schedule totals 13*.
- Preserved the global footnote's “15 SIWES units and 2 units of Engineering Valuation” wording against the separate schedule's 13* total.

### Materials Engineering
- Rechecked the global and detailed 100–500-Level tables against printed pp.859–860 (official PDF text lines 38178–38291).
- Confirmed global totals 25, 36, 30, 12 and 15; 105 core units; separate 13* schedule.
- Confirmed GET 203 is printed as 3 units, GET 204 as 2 units, MSE 405 is elective, and the source programme overview describes a B.Sc. award while the course section heading says B.Eng.
- Retained blank/unclear text-layer practical-hour cells without inference.

### Mining Engineering
- Rechecked global and detailed 100–500-Level tables against printed pp.893–895 (official PDF text lines 39798–399xx).
- Confirmed global totals 25, 30, 32, 12 and 19; 105 core units; separate 13* SIWES/Engineering Valuation schedule.
- Confirmed MNE 104 and GET 402 are marked E, and the source prints “GET 399 SIWES II / MNE 320” in the 300-Level table.
- Retained the 400-Level contact-hour ambiguity without inference.

**Result:** Text-layer checks completed for this six-programme group. The Mechanical Engineering file was corrected to use the current official source. Page-image verification remains outstanding for all six.


## Text-layer validation pass — Computer, Mechatronics and Systems Engineering

**Scope limitation:** Reopened the current official NUC PDF and compared the complete global structures and all five level tables with the three extraction files. This is text-layer validation only; page-image glyph verification remains outstanding.

### Computer Engineering
- Rechecked printed pp.273–275 (PDF pp.272–274; official PDF text lines 12127–12257).
- Confirmed global level totals 19, 29, 32, 15 and 23; CCMAS core total 105; separate 13* SIWES/Engineering Valuation schedule.
- Compared the 100-, 200-, 300-, 400- and 500-Level course rows, titles, units, status markers and available LH/PH values. The extraction agrees with the current PDF text layer.
- Confirmed GET 402, CPE 411 and CPE 413 are marked E; the other listed programme courses retain the source's C status.
- Retained the ambiguous non-Latin-looking status glyph on GET 201 as a page-image verification flag rather than treating the text-layer character as conclusive.
- No course-row omissions or unit-value corrections were required in this pass.

### Mechatronics Engineering
- Rechecked printed pp.776–778 (PDF pp.775–777; official PDF text lines 34494–34606).
- Confirmed global level totals 25, 36, 28, 18 and 11; CCMAS core total 105; separate 13* SIWES/Engineering Valuation schedule.
- Compared all five level tables and separate scheduling block. Course codes, titles, units, statuses and visible LH/PH values in the extraction agree with the current text layer.
- Preserved the source's PYH 108 code, GET 203 3-unit value, GET 204 45 lecture hours, and the 500-Level MCE 501 elective marker.
- Confirmed the detailed 400-Level table prints 18 units and the 500-Level table prints 11; no arithmetic reconciliation was applied beyond the source's own totals.

### Systems Engineering
- Rechecked printed pp.1197–1199 (PDF pp.1196–1198; official PDF text lines 53371–53484).
- Confirmed global level totals 25, 33, 30, 15 and 15; CCMAS core total 105; separate 13* SIWES/Engineering Valuation schedule.
- Compared all five level tables, course codes/titles/units/status and visible LH/PH values. The extraction agrees with the current PDF text layer.
- Preserved source wording anomalies in GET 305 (Data Analytics.) and GET 307 (Artificial Intellegence), and the trailing hyphen in the printed SSG 531- code. These are source-faithful values, not corrected display values.
- Confirmed SSG 433 is marked E; other listed courses in the five level tables retain the source's C status.

**Result:** The three programmes now have complete row-by-row text-layer checks across all five levels and their SIWES/valuation notes. This closes the previously partial text-layer pass for Computer, Mechatronics and Systems Engineering. It does not constitute page-image verification. No production database writes, migrations, merges or deployments were performed.


## Text-layer validation pass — Agricultural and Biosystems, Automotive and Biomedical Engineering

**Scope limitation:** Compared the three extraction files against the corresponding global course-structure tables, all five level tables and separate SIWES/Engineering Valuation blocks in the current official NUC PDF. This is text-layer validation; page-image verification remains outstanding.

### Agricultural and Biosystems Engineering
- Rechecked printed pp.79–81 (PDF pp.78–80; official PDF text lines 3442–3572).
- Confirmed global level totals 25, 30, 34, 10 and 19; 105 core CCMAS units; separate 13* SIWES/Engineering Valuation units.
- Compared all five level tables, course codes, titles, units, status and visible LH/PH values. The extraction agrees with the source text layer.
- Confirmed the source prints ABE 102 as “Introduction to Agricultural and Biosystem Engineering” (singular), and GET 211 as 3 units, C, LH 45. Both are preserved correctly.
- Confirmed ABE 308 is E and that GET 299/399/499 plus GET 404 are separately scheduled in Second Semester of 400 Level for GPA purposes.
- No course-row correction required in this pass.

### Automotive Engineering
- Rechecked printed pp.122–124 (PDF pp.121–123; official PDF text lines 5454–5565).
- Confirmed global level totals 27, 33, 29, 18 and 11; 105 core CCMAS units; separate 13* SIWES/Engineering Valuation units.
- Compared all five level tables, course codes, titles, units, status and visible LH/PH values. The extraction agrees with the source text layer.
- Confirmed the source itself labels GET 399 “SIWES I: Students Work Experience Scheme” in the 300-Level table, despite its separate SIWES schedule identifying GET 399 as SIWES II. The extraction preserves both source contexts and flags the discrepancy.
- Confirmed TAE 505 is marked E; no course-row correction required in this pass.

### Biomedical Engineering
- Rechecked printed pp.159–161 (PDF pp.158–160; official PDF text lines 7073–7190).
- Confirmed global level totals 25, 29, 28, 16 and 20; 105 core CCMAS units; separate 13* SIWES/Engineering Valuation units.
- Compared all five level tables, course codes, titles, units, status and visible LH/PH values. The extraction agrees with the source text layer.
- Confirmed the source table prints “Human Genetic I” for BME 215 and “Machine Language” in the GET 307 title. These strings are correctly preserved in the extraction; do not editorially replace them with more familiar terminology.
- Confirmed BME 481 is marked E and that GET 399/GET 499 labels differ between level tables and the separate SIWES schedule. The extraction preserves and flags this source inconsistency.
- No course-row correction required in this pass.

**Result:** These three programme extractions pass the current text-layer comparison for global structures, all five level tables and SIWES/valuation scheduling. This does not constitute page-image verification or validation of the detailed course contents and learning outcomes. No production database writes, migrations, merges or deployments were performed.


## Text-layer validation pass — Chemical, Civil and Environmental Engineering

**Scope limitation:** Compared the global structures, all five level tables and separate SIWES/Engineering Valuation blocks with the current official NUC PDF text layer. This does not include page-image verification; source alignment and ambiguous glyphs remain explicitly flagged.

### Chemical Engineering
- Rechecked the global structure and detailed course tables at printed pp.201–203 (PDF pp.200–202; official PDF text lines 8912–9032).
- Confirmed detailed level totals 25, 32, 29, 19 and 13; global source row values and printed column totals are retained separately because the source's column arithmetic does not reconcile.
- Compared course codes, titles, units, statuses and visible contact-hour values. The extraction agrees with the source text layer, including the source's unusual “GET 204 Students Workshop Experience” title and 90 lecture hours.
- Preserved “ENT 312 Venture and Creation”, GET 307 at 2 units, TCH 301's split “TUT 15” practical-hours notation, and the source's blank/unclear contact-hour cells rather than normalising them.
- The 400-Level course table is displaced after the SIWES block and the extracted text labels it “100 Level”; the extraction records this as a source heading/layout anomaly. TCH 406 is marked E.
- The source recommends that TCH 555 be taught over both semesters of the final year; retained in the extraction.

### Civil Engineering
- Rechecked printed pp.235–237 (PDF pp.234–236; official PDF text lines 10451–10572).
- Confirmed source global totals 25, 33, 33, 11 and 14, with printed grand total 105 and 13* SIWES block. The extraction preserves the source arithmetic inconsistency: level totals sum to 116 including 13*; subtracting 13* gives 103, not 105. Printed column totals also do not reconcile.
- Compared all five detailed level tables. Corrected CEE 304 from 3 units to the source's 2 units; source row is “Civil Engineering materials”, status E, LH 30, PH 45.
- Preserved CEE 303 as E, and CEE 307's ambiguous text-layer status glyph (the text layer places “2” in the status position). GET 306 contact-hour cells remain unclear in the text layer. CEE 101 has LH 15 with no clear PH value.
- The extraction otherwise matches the source rows and retains the source's separate SIWES/valuation schedule.

### Environmental Engineering
- Rechecked printed pp.421–423 (PDF pp.420–422; official PDF text lines 18782–18919).
- Confirmed detailed level totals 25, 36, 37, 11 and 9; 105 core CCMAS units and a separate 13* SIWES/Engineering Valuation schedule.
- Compared all five level tables, codes, titles, units, statuses and visible LH/PH values. The extraction agrees with the source text layer.
- Preserved the source's GET 207 row appearing after GET 211 in the 200-Level table; CEE 305 is E in the Environmental programme table, and CEE 304 is shown as a 2-unit compulsory course here (distinct from Civil Engineering's CEE 304 entry).
- The global 400-Level row has incomplete/ambiguous column alignment in the text layer; the extraction retains a flag rather than inventing a value placement. The separate 13* SIWES/valuation block is scheduled for Second Semester of 400 Level.

**Result:** These three programme files have completed text-layer comparisons of the global structure, detailed level tables and SIWES/valuation schedules. The Civil CEE 304 unit value was corrected against the source. Chemical global-table arithmetic/heading placement, Civil global arithmetic/status/hour ambiguities, and Environmental global column alignment remain source-validation flags. Course contents and learning outcomes remain a separate extraction phase. No production database writes, migrations, merges or deployments were performed.


## Text-layer validation pass — Food Engineering, Food Science and Technology, Information and Communication Engineering, and Industrial and Production Engineering

**Scope limitation:** Compared the global course structures, detailed level tables and separate SIWES/valuation blocks against the current official NUC PDF text layer. Page-image validation remains outstanding.

### Food Engineering
- Rechecked printed pp.457–459 (PDF pp.456–458; official PDF text lines 20405–20428 and adjacent detailed tables).
- Confirmed global totals 25, 27, 33, 18 and 15; printed CCMAS total 105 and separate 13* SIWES/Engineering Valuation units.
- Compared the detailed course rows and retained the source-specific values and anomalies already documented in the extraction: GET 101 LH 30; CHM 101 LH blank/PH 45; CHM 108 LH 30; PHY 107 at 2 units; GET 301 status R; FDE 201 E*; FDE 306 and FDE 423 E; combined MEE 402/FDE 4011 code label; and the 400-Level table's displaced placement/heading.
- The source states GET 299/399/499 and GET 404 are additional SIWES/valuation schedule units credited in Second Semester of 400 Level, not added to the CCMAS core total.
- The extraction preserves the programme heading/degree-designation ambiguity rather than merging it with the Food Science and Technology record.

### Food Science and Technology
- Rechecked printed pp.502–504 (PDF pp.501–503; official PDF text lines 22326–22473).
- Confirmed detailed level totals 25, 31, 30, 13 and 17; printed CCMAS total 105, with 11* SIWES units in the source's total row. The extraction correctly retains the source's displayed level-total discrepancy (116 across the five year rows) rather than silently adjusting it.
- Compared all five level tables, course codes, titles, units, statuses and visible LH/PH values. The extraction agrees with the source text layer, including FST 333 “Food Process Engineering 1” (1-unit elective), FST 511's unclear PH cell, the repeated FST 512 code in its title, and FST 102's lowercase “technology”.
- Confirmed the source graduation statement awards B.Sc. Food Science and Technology or Food Engineering, while the separate Food Engineering programme section also has its own B.Sc. Food Engineering CCMAS structure. Keep the source sections distinct pending institutional interpretation.
- The source SIWES block and course tables overlap; do not double-count.

### Information and Communication Engineering
- Rechecked printed pp.541–543 (PDF pp.540–542; official PDF text lines 24114–24243).
- Confirmed global level totals 19, 33, 36, 15 and 15; 105 core CCMAS units; separate 13-unit SIWES/Engineering Valuation schedule.
- Compared all five level tables and their codes, titles, units, statuses and visible LH/PH values. The extraction agrees with the source text layer.
- Preserved source-specific title “Signal and System”, the source's 400-Level trailing “C” after “Total 15” as a table/OCR ambiguity, and the unclear GST 112 practical-hours cell. ICE 417 is marked E.
- The source separately schedules the 13* block in Second Semester of 400 Level for GPA computation.

### Industrial and Production Engineering
- Rechecked printed pp.578–580 (PDF pp.577–579; official PDF text lines 25747–25843 and associated later course-content status heading).
- Confirmed global level totals 23, 30, 32, 20 and 13; 105 core CCMAS units; separate 13* SIWES/Engineering Valuation units.
- Compared all five level tables and visible codes, titles, units, statuses and contact-hour values. The extraction agrees with the global and detailed table text layer.
- Preserved the source's malformed “ourse Title” header and unclear practical-hour cells rather than filling them from other programmes.
- Added two source conflicts: GET 399 is printed as 4 Weeks in the 300-Level table but 12 weeks in the separate SIWES schedule; IPE 461 is marked C in the global course table but its later course-content heading states “3 Units E: LH 45”. IPE 471 is marked E in the detailed table.
- These conflicts require page-image and/or NUC clarification; neither has been silently resolved.

**Result:** All four remaining programme files in this batch have been compared against the current NUC text layer. Together with the six files validated in the preceding passes, this completes text-layer checking for all ten programmes in this batch. It does not constitute page-image verification or extraction of the full course contents and learning outcomes. No production database writes, migrations, merges or deployments were performed.


## Text-layer validation pass — Electrical Engineering

- Rechecked the programme global structure and all five level tables at printed pp.312–314 (PDF pp.311–313; official NUC PDF text lines 13899–14020).
- Confirmed global level totals 24, 35, 36, 12 and 11; category totals GST/ENT 12, Basic Science 15, GET 47 and programme 31; 105 core CCMAS units; separate 13* SIWES/Engineering Valuation schedule.
- Compared all course rows, codes, titles, units, statuses and visible LH/PH values. The extraction agrees with the current text layer.
- Preserved source order, including TEL 421, TEL 423, TEL 401 and TEL 402 in the 400-Level table and TEL 502, TEL 507 and TEL 503 in the 500-Level table.
- Corrected the extraction's GET 306 title to preserve the source spelling “Renewable Energy Systems and Technologiy”. This is retained as a verbatim source string, not treated as the correct technical spelling.
- Retained the unclear TEL 100 practical-hours cell as not stated. The source's SIWES/valuation schedule explicitly places GET 299, GET 399, GET 499 and GET 404 in Second Semester of 400 Level for GPA computation; this is distinct from code-derived classification.

**Result:** Electrical Engineering's global structure and all five detailed level tables have passed text-layer comparison. Page-image verification and course contents/learning outcomes remain outstanding. No production database writes, migrations, merges or deployments were performed.
