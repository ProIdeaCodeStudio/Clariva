# Clariva CCMAS Catalogue — Completion Plan and Owner Handoff

**Working branch:** `feature/ccmas-catalogue-extraction`  
**Status:** Research and source extraction in progress  
**Production status:** No production database changes, merges to `main`, or deployments are authorised or performed by this work.

## 1. Target outcome

Deliver a reviewable, source-traceable national academic catalogue that can support Clariva's Resource Library and CBT across Nigerian universities and programmes.

The NUC CCMAS collection is a national curriculum baseline, not a definitive list of courses offered by every institution. NUC describes CCMAS as 70% core curriculum with 30% room for university-specific curriculum. The catalogue must therefore keep national curriculum records separate from verified institution-specific offerings.

Official NUC source index: https://www.nuc.edu.ng/ccmas/

## 2. Work that must be completed before import

### A. Source inventory and provenance
- Identify all 17 official discipline documents and record the exact source URL, document title/version, retrieval date, licence statement, and extraction status.
- Enumerate all programmes in each discipline, preserving the official programme and award names.
- Record printed page references and PDF page indices where available.
- Resolve the Education PDF extraction limitation through a reliable alternate extraction method.
- Check whether NUC has issued newer or programme-specific CCMAS updates that supersede the baseline documents.

### B. Curriculum transcription
For every programme and every level:
- Extract each course code and exact title.
- Capture credit units, compulsory/elective status, lecture hours, practical hours, prerequisites, and semester only when explicitly stated.
- Preserve programme-level totals and source footnotes.
- Capture programme learning outcomes, course learning outcomes, topics, course contents, and assessment guidance as separate linked data.
- Preserve source wording. Put any normalised search text in separate fields.
- Record page-level provenance, extraction confidence, and review status for every row.
- Never infer semester placement or treat a level-only table as semester-specific.

### C. Validation and reconciliation
- Reconcile extracted course counts and credit-unit totals against each programme's source tables.
- Independently review OCR/table extraction anomalies.
- Run duplicate detection but retain separate source records when the programme or curriculum context differs.
- Create explicit equivalence mappings only where evidence supports them.
- Maintain curriculum versions so historical attempts remain attached to the version under which they were taken.
- Confirm attribution and licence treatment, especially for content not clearly owned by NUC.

### D. Data and application design
- Finalise the academic hierarchy: country/regulator → institution → faculty/school → department → programme → curriculum version → level → semester (nullable where unknown) → course → topics/outcomes.
- Keep national CCMAS course definitions separate from university-specific course offerings.
- Keep catalogue records independent of uploaded resources and CBT questions. A course must exist even when no resources or questions have been uploaded.
- Define a reviewable import format with stable identifiers, source references, validation fields, and import diagnostics.
- Define role permissions for catalogue administration separately from Course Rep appointment permissions.
- Connect Resource Library and CBT to the shared catalogue without merging their module-specific workflows.

### E. Release readiness
- Produce a completeness report by discipline, programme, level, course rows, and learning-outcome/content coverage.
- Produce a data-quality report and sample review screens.
- Obtain owner approval of the source policy, catalogue behaviour, and initial data sample.
- Only then prepare a separate implementation plan for database schema, import, UI, and release.
- No production migration or deployment until explicitly approved.

## 3. What is already in place

- A working extraction branch: `feature/ccmas-catalogue-extraction`.
- Initial register of the 17 NUC CCMAS documents and extraction rules: [CCMAS Extraction Register](CCMAS_CATALOGUE_EXTRACTION_REGISTER.md).
- EEE five-level course-structure extraction: [EEE Programme Extraction](ccmas/EEE_PROGRAMME_EXTRACTION.md).
- Engineering and Technology programme/page index: [Engineering and Technology Programme Index](ccmas/ENGINEERING_TECHNOLOGY_PROGRAMME_INDEX.md).

These documents are partial research artefacts. They are not a complete national catalogue and are not import-ready.

## 4. Owner decisions and materials required

The owner does **not** need to transcribe the 17 CCMAS PDFs or prepare the database manually. The research, extraction, normalisation proposal, and validation pack can be prepared first.

Owner input is required at these gates:

1. **Policy approval:** Confirm that the NUC CCMAS is the national baseline, while institution-specific additions and semester placements are represented separately.
2. **Pilot institution review:** Supply or approve one institution's current approved course registration/curriculum documents for the pilot programme. This is needed to validate the local-offering layer against real institutional practice; CCMAS alone cannot establish a university's actual semester-by-semester offering.
3. **Academic validation:** Review the sample catalogue for the pilot programme and confirm that the wording and structure are understandable to students. A relevant lecturer/departmental source is preferable for academic validation.
4. **Product approval:** Approve the proposed student discovery flow, including what a student sees when a course has no resources or no practice questions.
5. **Release approval:** Explicitly approve any database migration, production import, merge to `main`, and deployment after the review pack is complete.

Do not send passwords, secret keys, or private account credentials for this work.

## 5. Proposed pilot

Use B.Eng. Electrical and Electronic Engineering as the first validation sample because its CCMAS course structure has already been transcribed and cross-checked against the user's seven-course reference image.

The pilot must still be compared with FUTA's current approved programme curriculum/course registration material before semester-specific FUTA offerings are asserted. The NUC EEE table alone is not enough to prove FUTA's current semester arrangement.

## 6. Completion criteria

The research phase is complete only when:
- all 17 discipline source documents are inventoried and accessible or explicitly marked with a documented limitation;
- every programme and course-structure table has been transcribed and checked;
- learning outcomes and course contents have defined coverage, with gaps disclosed;
- all rows have provenance and confidence/review status;
- programme/course totals reconcile with the source or discrepancies are documented;
- an import dataset passes structural and referential validation;
- the owner review pack and unresolved-decision list are ready.

The catalogue is not ready for production merely because the programme names or course codes have been collected.
