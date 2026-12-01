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

## Batch 2 — new source extraction begun

### Agricultural and Biosystems Engineering

- Programme section begins at printed page 75; global course structure is printed page 79 (PDF page 78).
- The source global table reports level totals: 100 = 25; 200 = 30; 300 = 34; 400 = 10; 500 = 19; core CCMAS total = 105.
- The same table lists 13* SIWES/Engineering Valuation units and explicitly says they are not added to CCMAS credit units.
- 100-level rows transcribed from the source text layer include GST 111, GST 112, CHM 101/102/107/108, MTH 101/102, PHY 101/103/107/108, GET 101/102 and ABE 102. The source title is printed as “Introduction to Agricultural and Biosystem Engineering” (singular “Biosystem” in this row).
- The source overview describes the programme as spanning farm power and machinery; soil and water resources; crop processing, storage and agro-industrial engineering; farm structures, rural electrification and environmental control; forestry and wood products; and food process engineering.
- Full level tables and all course metadata still need transcription and verification. Do not treat this as a completed extraction.

### Automotive Engineering

- Global course structure is printed page 122 (PDF page 121).
- The source text layer reports level totals: 100 = 27; 200 = 33; 300 = 29; 400 = 18; 500 = 11; core CCMAS total = 105; separate SIWES/Engineering Valuation = 13*.
- The visible source rows include 100-level GST 111/112, CHM 101/102/107/108, MTH 101/102/103, PHY 101/103/107/108, GET 101/102 and TAE 102. The 200-level table begins with ENT 211, GST 212 and GET 201/202/204/205/206/208/209/210/211 and GET 299.
- Full level tables and footnotes still need transcription and verification. Do not treat this as a completed extraction.

## Source-level cautions

1. A PDF text-layer match is not equivalent to a page-image glyph check. Status symbols, superscripts, merged cells, and line wraps may be misread by OCR/text extraction.
2. Source table arithmetic and footnotes must be preserved as published. Any apparent inconsistency is recorded for review, not silently repaired.
3. NUC CCMAS tables group rows by level; Clariva's course-code semester parity is a separate derived field and must not be represented as a semester explicitly stated by NUC.
4. The NUC global table's 105 core units and 13* SIWES/valuation scheduling block must remain distinct to prevent double-counting.
5. Programme-specific course contents and learning outcomes remain a separate extraction phase after course-structure transcription.

## Next validation sequence

1. Finish row-by-row checks for Computer, Mechatronics and Systems Engineering, including page-image review of flagged glyphs.
2. Complete Agricultural and Biosystems Engineering and Automotive Engineering course tables and update the programme index only after verification.
3. Continue through the remaining 29 Engineering and Technology programmes.
4. Apply the same source-first extraction and validation process to the other 16 CCMAS discipline documents.
5. Only after all relevant source records are checked should a seed dataset or production import be prepared.
