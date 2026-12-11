# CCMAS Batch 01 — Ten-Programme Validation Summary

**Working branch:** `feature/ccmas-course-content-outcomes-batch-01`  
**Base branch:** `feature/ccmas-catalogue-extraction`  
**Authority:** National Universities Commission (NUC)  
**Primary source:** [Engineering and Technology CCMAS PDF](https://www.nuc.edu.ng/wp-content/uploads/2026/03/Engineering-Technology-CCMAS-2023-FINAL.pdf)

## Programme coverage

The ten programme-specific structure files were reopened from the base branch and their programme-prefixed course codes were compared against `PROGRAMME_COURSE_CONTENTS_OUTCOMES_BATCH_01.md`.

| Programme | Prefix | Programme-specific course codes in structure | Code represented in batch document |
|---|---:|---:|---:|
| Aerospace Engineering | AAE | 15 | 15 |
| Agricultural and Biosystems Engineering | ABE | 16 | 16 |
| Automotive Engineering | TAE | 9 | 9 |
| Biomedical Engineering | BME | 19 | 19 |
| Chemical Engineering | TCH | 18 | 18 |
| Civil Engineering | CEE | 10 | 10 |
| Computer Engineering | CPE | 14 | 14 |
| Electrical Engineering | TEL | 14 | 14 |
| Electronic Engineering | ELE | 15 | 15 |
| Electrical and Electronic Engineering | EEE | 10 | 10 |
| **Total** |  | **140** | **140** |

**Interpretation:** 140/140 programme-specific course codes have an entry or an explicit source-status note in the working extraction. This is a code-coverage result only. It does **not** mean all 140 course records have fully transcribed learning outcomes and contents.

## Working documents

1. `PROGRAMME_COURSE_CONTENTS_OUTCOMES_BATCH_01.md` — programme-specific course records, source discrepancies, partial records and restricted-scope notes.
2. `SHARED_COURSE_CONTENTS_OUTCOMES_BATCH_01.md` — shared-course working catalogue with 41 numbered entries representing 38 distinct course codes; three repeated code headings remain for source reconciliation. Occurrence counts are recorded for the listed shared-course candidates.
3. The existing programme structure files remain on the base branch and have not been modified.

## Validation status

| Validation area | Status | Notes |
|---|---|---|
| Ten programme identities | Complete for this batch | Distinguishes Electrical, Electronic and Electrical and Electronic Engineering as separate programmes |
| Programme-specific course-code coverage | Complete as an inventory check | 140/140 codes represented in the working extraction |
| Programme-specific learning outcomes and contents | In progress | Additional source-text rechecks completed for EEE 204, BME 334, TEL 401, BME 521 and the combined EEE 593/594 final-year project. AAE 506 and TAE 555 remain table-confirmed project records without a matching detailed block located. TEL 402 retains its 60-versus-45 PH discrepancy. |
| Shared-course catalogue | Partial | 41 numbered entries representing 38 distinct course codes; three repeated code headings remain; additional shared codes remain |
| Programme-to-shared-course mapping | In progress | Occurrence counts recorded for the ten shared-course records; full mapping for every common course remains |
| Source page-image verification | Blocked/not complete | The official NUC PDF text layer is accessible and has been rechecked, but its rendered-page screenshot endpoint still returns an inaccessible-source error. No page-image verification is claimed. Text-layer checks do not substitute for rendered-page checks. |
| Source discrepancies | Logged | Course-code, title, credit-unit, contact-hour and duplicate-block conflicts are retained rather than silently resolved |
| Production import | Not started | No production data or database schema changes made |

## Known outstanding detailed records

The working course-content document explicitly marks these source details as pending or incomplete:
- AAE 506: 4-unit compulsory Engineering Project II, PH 180, is confirmed in the Aerospace Engineering 500-Level table (printed p.40); targeted search did not locate a dedicated detailed outcome/content block, so it remains a table-confirmed project record without inferred content. AAE 405/407 operational content is scope-limited and not reproduced.
- TAE 555 is confirmed as a 4-unit compulsory project with 180 practical hours in the 500-Level table (printed p.123); no dedicated TAE 555 outcome/content block was located in the inspected course-content section, so it remains a table-only project record.
- TEL 402 outcomes and contents have now been extracted from printed p.339. Its practical hours differ between the global course table (60 PH) and detailed course heading (45 PH); retain this discrepancy pending rendered-page review.
- BME 214 outcomes and contents have been captured from printed pp.175–176. BME 334 contents have now been completed from printed pp.182–183, and BME 521 contents from printed pp.187–188. Other Biomedical Engineering records still require targeted completeness checks.
- EEE 204 Electrical Engineering Materials (printed p.403), TEL 401 Advanced Renewable Energy Systems (printed pp.339–340), and the combined EEE 593/594 final-year project (printed p.413) now have source-derived learning outcomes and contents. GET 501 Engineering Project Management and GET 502 Engineering Law remain consolidated in the shared catalogue. Additional shared courses and complete programme-to-shared-course mapping remain outstanding.

## Required before Batch 01 can be called academically complete

1. Finish all pending and partial course-content/outcome passages, including course entries currently marked pending or restricted-scope. Treat TAE 555 as a table-only project record unless a dedicated source outcome block is identified.
2. Extract the remaining shared courses once and map their occurrence to each of the ten programme structures.
3. Check every programme-specific course row against the detailed course-content section, retaining exceptions and source anomalies.
4. Retry page-image verification through a supported PDF/image workflow; do not mark it complete until rendered pages are actually inspected.
5. Reconcile course title, code, credit-unit, lecture-hour and practical-hour discrepancies only after image verification.
6. Have the completed extraction reviewed before any import into Clariva's production catalogue or use as a source for CBT generation.

## Scope and release boundary

This branch contains documentation/extraction work only. It has not been merged to `main`, deployed, imported into production or used to generate CBT questions. AI-generated question content must remain clearly labelled as AI-generated and subject to academic review before approval.


## Latest verification result
A targeted recheck of the NUC source located the detailed TEL 402 learning outcomes and course contents on printed p.339 and confirmed a global-table versus detailed-heading practical-hour discrepancy (60 versus 45 PH). TAE 555 is confirmed in the Automotive Engineering 500-Level table as a 4-unit compulsory project with 180 practical hours; no dedicated TAE 555 course-content block was located in the inspected course-content section.\n\nThe ten programme structure files were reopened and their programme-prefix course-code rows were re-counted. The total is **140 programme-specific course codes**. Every one of those 140 codes is represented in the working programme-content document by a course record or an explicit pending/restricted-source note. The shared-course catalogue now contains **41 numbered entries representing 38 distinct course codes**; three repeated code headings remain a documentation-reconciliation item. GET 501 and GET 502 are now fully extracted and their later duplicate placeholders have been consolidated. Neither figure is equivalent to complete course-content transcription.


## Latest targeted extraction update

The official NUC text layer was reopened for a targeted review. BME 214 (General Biochemistry I) learning outcomes and course contents are now captured from printed pp.175–176. AAE 506 is confirmed as Engineering Project II (4 units, compulsory, PH 180) in the Aerospace Engineering 500-Level table on printed p.40; a targeted search did not locate a separate detailed AAE 506 course block, so its outcomes and contents remain unreported rather than inferred. This updates the course-document status but does not change the 140/140 code-inventory figure or the incomplete page-image verification status.


## Latest shared-course extraction update

The official NUC source was reopened at printed pp.63–64. GET 501 Engineering Project Management (3 units, compulsory, LH 45) and GET 502 Engineering Law (2 units, compulsory, LH 30) both have detailed learning-outcome and course-content blocks. These details are now recorded in the original shared-course entries; the duplicate pending entries have been removed. The shared catalogue has moved from 43 numbered headings to 41 while retaining 38 distinct course codes. Page-image verification remains incomplete.


## Additional text-layer verification — 11 December 2026

The official NUC PDF text layer was reopened and the following previously incomplete records were completed in the programme-specific working document:
- EEE 204 — Electrical Engineering Materials: detailed course heading and contents located on printed p.403; global-table placement is printed p.390.
- BME 334 — Biomedical Instrumentation: detailed contents located on printed pp.182–183.
- TEL 401 — Advanced Renewable Energy Systems: detailed contents located on printed pp.339–340.
- BME 521 — Biomedical Engineering Design: detailed contents located on printed pp.187–188.
- EEE 593/594 — the detailed section groups the two table entries into a combined six-unit final-year project on printed p.413; the global table lists two separate three-unit entries on printed p.391.

The NUC text layer still does not provide a dedicated detailed course block for AAE 506 or TAE 555 in the inspected sections; these remain table-confirmed project records without invented outcomes or contents. Page-image verification remains blocked, so discrepancies and metadata are not marked visually reconciled.
