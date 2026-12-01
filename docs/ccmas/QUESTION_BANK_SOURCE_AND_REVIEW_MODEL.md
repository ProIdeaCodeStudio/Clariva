# Clariva Question Bank — Source, Provenance and Review Model

**Status:** Proposed design only. No production schema or database changes are authorised by this document.  
**Related work:** CCMAS course catalogue, course contents, course learning outcomes and CBT module.

## 1. Purpose

Define a trustworthy question-bank model that supports original practice questions, lecturer-authored assessment items, institution-contributed questions and verified past examination questions without confusing their provenance.

The question bank links to Clariva's academic catalogue. A question may exist independently of a resource upload, but it must be attached to a known course before it is eligible for course-specific practice or assessment.

## 2. Question provenance classes

Every question must have exactly one primary provenance class.

| Class | Meaning | Publication rule |
|---|---|---|
| NUC_ALIGNED_ORIGINAL | Newly authored practice item mapped to a NUC CCMAS course, topic and learning outcome | Draft until reviewed and approved |
| LECTURER_AUTHORED | Item authored by a lecturer or institution-authorised academic | Draft until approved under the institution workflow |
| INSTITUTION_CONTRIBUTED | Item submitted by an authorised institution user, course rep or student | Pending review; never automatically official |
| VERIFIED_PAST_QUESTION | Question transcribed from an identifiable past examination paper with provenance and verification | Publish only after source and transcription checks |
| EXTERNAL_LICENSED | Item imported from a source whose reuse permission/licence has been checked | Publish only after rights and academic review |

A question generated from a CCMAS learning outcome is an original practice question. It is not a past examination question and must not be labelled as one.

## 3. Academic linkage

Each question should support links to:
- National CCMAS discipline and programme.
- National CCMAS course record and curriculum version.
- Institution-specific course offering, where applicable.
- Academic level and semester as separate catalogue-derived or institution-confirmed fields.
- Topic/subtopic.
- One or more course learning outcomes.
- Optional programme outcome mapping.

Do not assume that a national course is offered by every university. Institution-specific mappings must be explicit. Preserve national course identity separately from local course codes and titles.

## 4. Question record

Recommended logical fields:

| Field | Purpose |
|---|---|
| id | Stable question identifier |
| course_id | Canonical course link |
| institution_offering_id | Optional local course offering |
| topic_id | Topic link |
| learning_outcome_ids | One or more outcome links |
| question_type | Initially SINGLE_BEST_ANSWER_MCQ |
| stem | Question prompt |
| options | Ordered answer options with stable IDs |
| correct_option_id | Correct option; not exposed before submission |
| explanation | Rationale for the answer |
| difficulty | Controlled scale: easy, medium, hard |
| provenance_class | One of the source classes above |
| source_reference | Document, paper, URL or submission reference |
| source_page_or_question_no | Location in source, where applicable |
| author_id | Original author or submitting account |
| reviewer_id | Reviewer who approved/rejected the item |
| review_status | Draft, pending, approved, rejected, retired |
| review_notes | Audit feedback and correction rationale |
| version | Revision number |
| timestamps | Creation, update and approval times |

For MCQs, options should have stable IDs rather than relying on option letters. This permits safe shuffling without changing the answer key.

## 5. Review workflow

1. Draft: authoring or import is in progress.
2. Submitted: item is ready for review.
3. Academic review: verify correctness, clarity, level, difficulty, explanation and alignment to the linked learning outcome.
4. Source/rights review: required for past-paper and external-source material.
5. Approved: eligible for approved practice sets and assessments, subject to permissions.
6. Rejected: retained for audit with a reason; not served to students.
7. Retired: no longer used in new assessments, but retained for historical attempt integrity.

AI-generated content must always enter as Draft or Submitted. AI must not approve its own output.

## 6. Roles and permissions

- Owner: manages platform-wide configuration and audit visibility; is not automatically the academic approver for every institution.
- Institution administrator: manages institution-specific question-bank access and appoints authorised academic reviewers where the institution workflow permits.
- Lecturer/academic reviewer: authors, reviews or approves questions within assigned institution, department and course scope.
- Course representative: may submit questions or source material if enabled; appointment does not automatically grant authoring, review or approval privileges.
- Student: may submit contributions if enabled; cannot approve or publish questions.
- Platform moderator: handles provenance, abuse, duplicate and rights issues; academic correctness still requires an appropriately scoped academic reviewer.

Permissions must be scoped to institution, department, programme and course. Do not infer authority from a generic sub-admin role alone.

## 7. CBT use

The CBT module should consume only approved questions eligible for the relevant assessment. An assessment should snapshot the question version, options, answer key, explanation and scoring configuration used at the time it was taken.

Recommended initial question type: single-best-answer MCQ.

Recommended assessment controls include question count, duration, marks, randomisation, attempt limit, availability window, negative marking (off by default), and result/explanation visibility. These settings belong to an assessment, not to the question itself.

Student attempts must preserve historical question versions even if a question is later edited, retired or removed from future use.

## 8. Duplicate detection and quality controls

Before approval, check for:
- Exact duplicate stems and option sets.
- Near-duplicate wording with the same underlying answer.
- Conflicting answer keys across versions.
- Missing or multiple correct options in a single-answer item.
- Unsupported claims or content outside the linked course scope.
- Learning-outcome mismatch.
- Incorrect units, notation, diagrams or numerical tolerances.
- Ambiguous wording, accidental clues and implausible distractors.

Duplicate detection can recommend a match; it must not automatically merge records or erase provenance.

## 9. Copyright and past-question handling

A user upload is not automatic proof of permission to redistribute the material. Store source ownership/permission notes and restrict publication when rights are unclear. Where reuse rights are not established, use the document for private review or create independently authored practice questions from permitted learning outcomes instead of republishing copied questions.

Do not reproduce entire protected examination papers or large question sets without appropriate permission. Keep source references and attribution where required by the applicable licence.

## 10. Recommended phased rollout

### Phase A — foundation
- Finalise the course/topic/outcome catalogue.
- Implement question provenance, versioning and review statuses.
- Support single-best-answer MCQs.
- Provide a scoped reviewer workflow.

### Phase B — original practice bank
- Draft original questions against extracted CCMAS course contents and learning outcomes.
- Generate answer explanations and difficulty labels.
- Require academic review before publication.
- Start with a small pilot set for selected courses and inspect quality before scaling.

### Phase C — institution and past-question intake
- Allow authorised uploads/submissions.
- Capture institution, course, exam session, source page/question number and permission/provenance.
- Add transcription verification and academic approval.

### Phase D — CBT
- Assemble approved questions into assessments.
- Snapshot versions and assessment settings.
- Preserve attempt records and reporting.

## 11. Non-negotiable safeguards

1. No AI-generated item is automatically approved.
2. No student-submitted item is automatically labelled an official or verified past question.
3. No unverified question is served as an authoritative answer-key item.
4. Course code alone is not a globally unique course identity.
5. Institution-specific course mappings must not overwrite the national CCMAS record.
6. Course representatives do not automatically receive question approval privileges.
7. Question edits must not alter historical assessment attempts.
8. No production database migration or write is authorised by this design document.

## 12. Source basis

The NUC Engineering and Technology CCMAS states that the framework contains programme/course learning outcomes and course contents, and that 70% of each programme is core while universities retain 30% flexibility. These are appropriate inputs for curriculum-aligned original practice questions, but they are not a supplied bank of past examination questions. Keep the source document linked to each extracted course and outcome.
