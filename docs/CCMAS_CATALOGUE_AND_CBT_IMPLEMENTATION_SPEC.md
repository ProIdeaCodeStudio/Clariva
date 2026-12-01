# Clariva Academic Catalogue and CBT — Implementation Specification

**Status:** Design specification; not a production migration or import dataset  
**Working branch:** `feature/ccmas-catalogue-extraction`  
**Scope:** National CCMAS reference catalogue, institution-specific curriculum overlays, Resource Library integration, and CBT question/assessment integration.

## 1. Product decision

Clariva will maintain one shared academic identity layer used by the Resource Library and CBT. The catalogue is independent of uploaded files and question-bank entries: a course exists even when no learning resources or practice questions have been contributed.

The national NUC CCMAS catalogue is a baseline reference, not a universal timetable or proof that every institution offers every listed programme/course. NUC describes the CCMAS as a 70% core curriculum with 30% institutional flexibility. Therefore:

- NUC source records must remain intact and traceable.
- Institution-specific offerings are separate records linked to the relevant national programme/course where a valid mapping exists.
- Local semester, course code, title, credit units, prerequisites and availability must not be inferred from a national table that does not state them.
- An institution may offer a programme that is not yet imported; the catalogue must support locally verified programmes and curriculum versions without falsely presenting them as NUC CCMAS records.

## 2. Academic hierarchy

Recommended navigation hierarchy:

`Country → Regulatory framework → Institution → Faculty/School → Department → Programme → Curriculum version → Level → Semester → Course → Topic → Learning outcome`

The national catalogue and institutional hierarchy are related but not identical:

- **National reference path:** NUC → CCMAS discipline → CCMAS programme → source curriculum version → level → course.
- **Institutional path:** Institution → faculty/school → department → local programme → approved local curriculum version → level → semester → local course offering.
- **Mapping path:** local programme/course → national CCMAS programme/course (optional, reviewable, many-to-many where justified).

Do not require an institution to be selected before a student can browse the national CCMAS index. Conversely, do not imply a national course is currently registered or offered at a selected institution without an institutional offering record.

## 3. Core entities

| Entity | Purpose | Key fields |
|---|---|---|
| `regulatory_bodies` | Identifies NUC and other relevant authorities | id, name, country_code, website |
| `curriculum_frameworks` | Versioned national frameworks | id, regulator_id, name, version_label, effective_from, effective_to, source_url, licence, attribution |
| `source_documents` | Provenance for each original PDF/document | id, framework_id, discipline_id, title, source_url, file_checksum, page_count, publication_label, retrieved_at |
| `disciplines` | National CCMAS discipline taxonomy | id, framework_id, name, source_document_id |
| `national_programmes` | Programme identity as represented in a CCMAS document | id, discipline_id, award_title, programme_title, source_page_start, source_page_end, extraction_status |
| `national_courses` | Course rows as represented in a specific programme and source version | id, national_programme_id, source_document_id, source_page, course_code, exact_title, normalized_title, level, credit_units, course_status, lecture_hours, practical_hours, fieldwork_or_weeks, semester_nullable, notes, extraction_confidence, review_status |
| `course_topics` | Structured topic/syllabus units | id, national_course_id, title, sequence_no, source_page |
| `learning_outcomes` | Course/programme/framework outcomes | id, scope_type, scope_id, outcome_text, sequence_no, source_page |
| `course_prerequisites` | Explicit course dependencies | id, course_id, prerequisite_course_id, source_text |
| `institutions` | Nigerian universities and other supported institutions | id, name, institution_type, location, official_domain, status |
| `faculties` | Institution-specific faculty/school | id, institution_id, name |
| `departments` | Institution-specific department | id, faculty_id, name |
| `institution_programmes` | Local programme identity | id, institution_id, department_id, award_title, programme_name, accreditation_status, status |
| `institution_curricula` | Versioned local curriculum | id, institution_programme_id, version_label, academic_session, approved_at, effective_from, effective_to, source_document_id, status |
| `local_course_offerings` | Local course placement and details | id, institution_curriculum_id, national_course_id_nullable, local_code, local_title, level, semester, credit_units, status, source_page, verification_status |
| `course_equivalences` | Reviewed links between distinct course identities | id, from_course_id, to_course_id, mapping_type, rationale, reviewed_by, reviewed_at |
| `resources` | Existing Resource Library content, linked to academic context | retain current resource fields; add/maintain nullable academic offering/course/topic references as appropriate |
| `question_bank_items` | Reusable CBT questions | id, course/offering context, topic_id, outcome_id, question_type, stem, answer_key/marking_data, explanation, difficulty, marks, provenance, author_id, reviewer_id, version, publication_status |
| `assessments` | Configured practice tests/exams | id, title, scope, duration, question_count, randomisation_settings, scoring_settings, availability, attempt_policy, result_visibility, status |
| `assessment_items` | Assessment-to-question mapping and ordering | id, assessment_id, question_id, marks_override, sequence_no |
| `assessment_attempts` | Immutable attempt record | id, assessment_id, user_id, started_at, submitted_at, status, score, maximum_score, duration_seconds, curriculum_snapshot |
| `attempt_responses` | Per-question response snapshot | id, attempt_id, question_snapshot, selected_response, awarded_marks, feedback_snapshot |

Names are logical design names, not a claim that these tables already exist in Supabase. Before implementation, compare with the live schema and reuse existing tables/columns where possible. Avoid duplicate user, resource, course or role tables.

## 4. Identity, uniqueness and versioning

### National course identity

A course code alone is not a globally unique identifier. A safe source identity includes at least:

- source document and framework version;
- CCMAS discipline;
- national programme;
- course code exactly as printed;
- programme/source occurrence.

A source-specific course occurrence should be preserved even if another programme uses the same code or title. If the same course appears in several programmes, an optional canonical/equivalence layer may connect them after review; it must not erase the original occurrences.

### Local course identity

A local course is an offering in a particular institution curriculum. Store local code/title/units/semester independently from the national source record. A local course can map to a national course, map to more than one reference record with an explicit rationale, or remain unmapped pending review.

### Curriculum changes

Never overwrite an old curriculum in place. Create a new version with effective dates and status. Preserve old course offerings and old question/attempt context so that a student's historical attempt remains interpretable after a curriculum update.

## 5. Source extraction and data quality

Every imported source row must carry:

- source document identifier and URL;
- exact source page (printed page and PDF page index when both are available);
- exact source text for code/title and relevant labels;
- extraction method (direct text, table extraction, OCR, manual transcription);
- confidence and review status;
- reviewer and review timestamp when reviewed;
- licence/attribution context.

Recommended review states: `discovered`, `extracted_unverified`, `needs_review`, `verified`, `rejected`, `superseded`.

Do not turn a failed parse into an empty course list. Do not silently repair source typos. Record a source discrepancy and, if needed, a separate normalized display value.

Level and semester may be derived from a standard three-digit course-code numeric component using the product-owner rule: first digit 1–5 maps to 100–500 Level; final digit odd maps to First Semester and even maps to Second Semester. Store these as derived values with rule provenance, not as verbatim source facts. Validate the derived level against the source table's level. Explicit source/institution scheduling rules take precedence and must be stored as exceptions/overrides rather than silently discarded. Nonstandard or unparseable codes remain unclassified pending review. See [Course-Code Level and Semester Rule](ccmas/COURSE_CODE_LEVEL_AND_SEMESTER_RULE.md).

## 6. Student catalogue experience

### Browse without institution selection

Students can browse the national CCMAS directory by discipline, programme, level and course. The UI should label it clearly as the national reference curriculum.

### Institution-aware browsing

After selecting an institution and programme, show verified local offerings first. Where a local offering maps to a national CCMAS course, show the relationship and source provenance. Where no local offering data exists, clearly state that local semester/registration details have not been verified.

### Course page

A course page should provide:
- exact course code and title in the selected curriculum context;
- credit units and compulsory/elective classification where supplied;
- level and verified semester placement if available;
- course description, topics and learning outcomes where extracted;
- source citation/provenance;
- available Resource Library materials;
- available practice questions and assessments;
- clear empty states when resources or questions are not yet available.

The existence of a catalogue course must not imply that Clariva already has learning materials or questions for it.

## 7. Resource Library integration

The Resource Library remains its own feature. It should reference the shared academic identity layer rather than maintain an unrelated course taxonomy.

For an uploaded resource, retain the existing batch rules and metadata requirements. Where practical, link it to a verified local course offering. If the user only has a national course reference and has not selected an institution, allow a national-reference association without claiming a local semester placement.

Do not automatically change all dashboards or every resource record when adding catalogue functionality. Scope UI and permissions to the Student Library, Admin resource management, Owner oversight, and other relevant surfaces independently.

## 8. CBT question bank and assessment model

### Initial supported question type

Start with single-answer multiple-choice questions. Keep the data model extensible for other formats later, but do not expose unsupported question types in the UI.

Each question should include:
- question stem and optional media;
- course, topic and learning-outcome association;
- options with stable option identifiers;
- correct answer or marking data;
- explanation/feedback;
- difficulty and marks;
- provenance/source and copyright status;
- author, reviewer, version and publication status.

Question publication states should distinguish draft, submitted for review, approved, published, rejected, archived and superseded. A question should not become available to students merely because it has been saved.

### Practice flow

Student chooses the academic context (institution if applicable, programme, level, semester if verified, course, and optionally topic), then selects an available practice set or generated practice session. The engine must only draw questions from the selected and permitted context.

Support timed and untimed practice, question navigation, answer changes before submission, review/summary before submission, clear submission state, result breakdown and explanations where configured. Preserve progress safely across refreshes or temporary connectivity loss where the existing application architecture supports it.

### Assessment configuration

Make the following settings explicit and independently configurable:
- question count and duration;
- scoring and marks per question;
- random question and option order;
- attempt limits and retake policy;
- negative marking (default off unless deliberately configured);
- opening/closing availability;
- immediate or delayed result visibility;
- answer/explanation visibility;
- practice versus formal assessment mode.

Do not assume that practice mode and a formal examination have identical policies.

### Performance analytics

Show results at course and topic level only where the question metadata supports that breakdown. Use attempted-question data, not unsupported assumptions, to calculate performance. Recommendations should be based on weakly performing topics with adequate sample sizes; label limited evidence rather than presenting a small sample as a reliable diagnosis.

## 9. Permissions and governance

- Students: browse, access resources, attempt permitted practice/assessments, view their own results.
- Resource administrators: manage resource records within their assigned scope.
- Question authors: create/edit their own draft questions within assigned courses.
- Question reviewers: review and approve within assigned scope; preserve reviewer identity.
- Assessment administrators: configure and publish assessments within assigned scope.
- Owner: oversee catalogue coverage and platform-level governance, subject to the existing owner permission model.

Course Rep appointment does not automatically grant question authoring, review, approval, or assessment administration. Do not create a new base role merely to represent a course-rep appointment. Use explicit scoped permissions and preserve current role boundaries.

## 10. Import pipeline and validation gates

Recommended sequence:

1. Register source document, checksum, publication label, licence and retrieval date.
2. Extract discipline and programme inventory.
3. Extract each programme's course structure.
4. Extract course description, contents/topics, learning outcomes and prerequisites as distinct records.
5. Preserve page references and extraction method.
6. Run structural validation: required fields, valid level, numeric units/hours where applicable, no invalid references.
7. Run duplicate detection without automatic destructive merging.
8. Compare course totals and level totals against source tables where supplied.
9. Human-review OCR, ambiguous tables, low-confidence rows and discrepancies.
10. Export a reviewable seed file and validation report.
11. Obtain product-owner approval before production import.
12. Import in a controlled, idempotent operation with a rollback plan.
13. Verify counts, references and sample records after import.

Do not import partially extracted or unverified records into the student-facing production catalogue as though they are complete.

## 11. Acceptance criteria

The catalogue/CBT foundation is ready for implementation review only when:

- all 17 NUC discipline documents have source records and explicit extraction status;
- every programme in each source has an inventory entry;
- all source course tables intended for import are transcribed and page-traceable;
- course contents, topics and learning outcomes are stored separately where present;
- every extracted row has a confidence/review state;
- source-specific duplicates are preserved and canonical links are reviewable;
- course-code-derived level/semester values carry rule provenance and pass validation; explicit scheduling exceptions are retained;
- local institution offerings are separate from national CCMAS records;
- historical curriculum versions and attempts remain stable;
- empty resource/question states work correctly;
- permissions are scoped by dashboard and function;
- a validation report and sample audit are complete;
- product owner approves the seed dataset before production import.

## 12. Explicitly outside the current extraction task

- Automatically asserting that every CCMAS programme is offered by every Nigerian university.
- Inventing university semester allocations.
- Creating questions by converting every syllabus sentence into an exam question.
- Publishing unreviewed or AI-generated questions as authoritative.
- Replacing institution-approved curricula with the national reference catalogue.
- Making production database changes before the source dataset and migration plan pass review.

## 13. Primary references

- NUC CCMAS portal: https://www.nuc.edu.ng/ccmas/
- NUC CCMAS sample programme submission form: https://www.nuc.edu.ng/ccmas-sample-courses/
- NUC announcement describing 17 disciplines, 238 programmes, and the 70/30 curriculum arrangement: https://www.nuc.edu.ng/ccmas-unveiled-nuc-diamond-jubilee-celebrations/
- Engineering and Technology CCMAS PDF: https://www.nuc.edu.ng/wp-content/uploads/2026/03/Engineering-Technology-CCMAS-2023-FINAL.pdf

The NUC portal and documents must be checked again before a production import because document links, versions and programme coverage can change.
