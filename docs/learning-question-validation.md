# Clariva CBT question quality and access policy

**Policy status (13 December 2026):** Clariva does not require a separate human mathematical review or owner approval before an eligible AI-generated practice question can appear in student CBT. This replaces the earlier review-gated publication plan.

## Student experience

- Eligible AI-generated questions are available for practice once they are present in the question bank.
- AI-generated questions must remain clearly identified as AI-generated; they must never be described as official NUC questions or verified past questions.
- The CBT interface displays a persistent accuracy notice: some questions or answers may contain errors. Students should confirm important information against course materials and lecturer guidance.
- Existing approved legacy questions remain available.
- Retired, superseded, rejected and quarantined content is excluded from student practice.
- Existing verified-account, password-setup and academic-level access rules continue to apply.

## Scoring and answer confidentiality

Clariva continues to keep correct-answer data out of the student-facing question content. Students receive question stems and options during a session; scoring and answer explanations are returned only after submission through the established session workflow. The no-review policy does not change this boundary.

Do not place correct-option identifiers, private answer data, service credentials, privileged database details or operational secrets in browser code, public documentation, issue comments or sample exports.

## Quality expectations

The accuracy notice is a disclosure, not a substitute for quality work. Generated questions should still be checked during preparation for:
- clear wording and a single defensible best answer;
- consistency between the question, options, answer key and explanation;
- correct course, level, semester and topic attribution;
- appropriate alignment with the cited curriculum or learning material;
- duplicate or near-duplicate content.

These checks improve quality but are not a student-access approval gate. If a question is later found to be misleading or materially incorrect, it should be withdrawn or corrected through the controlled content-maintenance process.

## Operational boundaries

The question bank, answer-key handling, privileged content-maintenance operations and security configuration are platform-controlled. This document intentionally describes the product contract rather than publishing internal database layouts, privileged function definitions, access tokens, service credentials or step-by-step production procedures.

For question-bank imports, privileged changes, security incidents or access to internal operating procedures, contact the Clariva platform owner. Do not infer or recreate privileged access from the student interface or this document.

## Release and test status

The earlier validation migration remains present as historical infrastructure. Its mathematical-review state is no longer a prerequisite for student access to eligible AI-generated questions. The updated access policy must be deployed together with the student-facing notice and tested against:
- a verified student accessing their current or an earlier level;
- an unverified or password-reset-required account being denied;
- an AI-generated draft question being available when otherwise eligible;
- rejected, retired and superseded questions remaining unavailable;
- legacy approved questions continuing to work;
- correct-answer data remaining unavailable before submission;
- scoring, explanations and existing attempt ownership remaining unchanged.

The MTS 201 pilot batch remains a draft source batch until its content is imported through the controlled content process. No production question count or import completion is implied by this policy document.
