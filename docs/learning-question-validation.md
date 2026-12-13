# CBT question validation and publication gates

**Production status (13 December 2026):** migration file `supabase/migrations/20261213203544_learning_question_validation_gates.sql` matches the production version `20261213203544` (`learning_question_validation_gates`). Read-back confirms the private ledger, public RPC wrappers and three invalidation/reviewer triggers exist. The PostgreSQL 16 regression suite passed in GitHub Actions. Production has no CBT questions or validation-ledger rows yet; the MTS 201 pilot remains a draft and has not been imported or published.

## Purpose

Clariva separates automated content-shape checks from human mathematical review. Passing structural validation does **not** establish that a question, answer or explanation is mathematically correct.

This workflow applies to centrally curated CBT questions in `public.learning_questions`. It does not replace the existing CBT attempt, answer-key or student-access workflow.

## Existing workflow preserved

- Questions remain in the existing `public.learning_questions` table.
- Correct answers remain in `private.learning_question_keys`; browser roles receive no direct access to that table.
- Student-facing CBT continues to use the existing `start_learning_session` and `submit_learning_session` RPCs.
- Only questions whose `review_status` is `approved` or `published` are eligible for a new session, subject to the existing verified-account and academic-level checks.
- The new validation ledger is private and does not alter existing attempts, responses, flashcards or historical records.
- No question content is imported or published by this migration.

## Automated structural validation

The private validator checks:

- a meaningful question stem;
- exactly four options;
- a unique, non-empty option ID and display text for every option;
- a meaningful explanation;
- valid academic level, semester, course code and difficulty;
- `AI_GENERATED` provenance for this ingestion path;
- a private answer key that matches one of the option IDs;
- an exact normalized duplicate stem is not already present for the same course and level.

The duplicate check normalizes case and repeated whitespace. It detects normalized exact duplicates; it is **not** a semantic or AI-based near-duplicate detector.

Results are recorded in `private.learning_question_validation`. The ledger has RLS enabled and no direct browser-role table privileges.

## Mathematical review

SQL cannot prove a derivation or numerical answer. Each question must therefore pass structural validation and receive a separate mathematical review from a verified Clariva administrator or owner.

A verified review requires a substantive note of at least 20 characters. A rejected review also requires a note.

The content fingerprint includes the question text, options, explanation, private answer key, department, course code/title/topic, curriculum metadata, source references/page range, provenance, generation metadata and content version. A change to any included field invalidates the previous mathematical review, even if the numeric content version was not incremented. A database trigger resets the validation ledger to `pending` in the same transaction as any AI-generated question content/metadata edit, including a transition from legacy provenance into `AI_GENERATED`; if the question was submitted, approved, published or rejected, it is returned to `draft`. This immediate reset prevents a later failed publication attempt from rolling back the invalidation. A separate trigger on the private answer-key table invalidates structural and mathematical review and withdraws an already-approved/published AI-generated question to `draft` when its correct option is changed or its key is deleted. This prevents edited, unreviewed content from remaining available to new student CBT sessions. Existing non-AI question workflows are not affected by these AI-specific invalidation triggers.

If a reviewer account is deleted, its foreign-key action clears the reviewer identity and a narrowly scoped, fixed-search-path trigger automatically returns the mathematical review to `pending`. If the affected AI-generated question was already published, the same trigger withdraws it to `draft`. The trigger function is not directly executable by browser roles. This avoids both a stranded verified record and a deletion failure caused by the review-consistency constraint. The question must be reviewed again before publication. Recording a rejected mathematical review also moves an already-approved or published AI-generated question to `rejected`.

## RPC contract

Browser code should call the public RPC wrappers through the existing Supabase client. Authorization is enforced again inside the private security-definer functions; a hidden dashboard route or caller-supplied user ID is not treated as authorization.

1. `validate_learning_question(p_question_id)` — run structural validation and return its status/errors.
2. `record_learning_question_math_review(p_question_id, p_status, p_verification_note)` — record `verified` or `rejected` after structural validation passes.
3. `publish_learning_question(p_question_id)` — revalidate the current content and publish only if structural status passes, the current fingerprint has a verified mathematical review, and the private answer key exists.

The public wrappers are `SECURITY INVOKER`; the private functions perform the privileged work and independently check the signed-in user's verified admin/owner role. Only authenticated users receive execute permission, and the private ledger remains inaccessible directly.

## Publication and CBT compatibility

Publication changes the existing question row's `review_status` to `published` and records the reviewer and review timestamp in the existing review fields. The existing CBT session RPC already selects `approved` and `published` questions, so the new state is compatible with the current session flow.

The publication function re-runs validation immediately before changing status. If content changed after review, the fingerprint mismatch resets mathematical review to `pending` and publication is refused.

## MTS 201 pilot batch 01

`docs/mts201-cbt-batch-01.md` contains ten original draft questions. Their answer calculations have been manually checked, but the batch is not yet imported into the question bank and has not passed the database validation workflow.

The batch currently covers introductory Laplace transforms, bisection and Newton–Raphson. It does not constitute full MTS 201 coverage; interpolation, Z-transforms and Fourier topics remain for subsequent batches after source alignment.

## Operational and release safeguards

- The migration passed the PostgreSQL 16 regression suite in the disposable GitHub Actions database (run [#49160372121](https://github.com/ProIdeaCodeStudio/Clariva/actions/runs/49160372121)). A read-only production preflight confirmed the relevant columns/constraints, admin/owner authorization helper, private answer-key table protections and absence of conflicting triggers. The migration was then applied to production as version `20261213203544` and its tables, RPCs and triggers were read back successfully. No paid Supabase development branch was created.
- Do not import or publish the MTS 201 batch until each question has passed structural validation and a separate mathematical review.
- Do not merge or publish questions merely because structural validation passes.
- Do not expose the private answer-key table or validation ledger to browser roles.
- Test verified-admin/owner access, non-admin denial, missing/mismatched answer keys, invalid options, duplicate stems, metadata edits after review (including immediate ledger reset before any later RPC), transition from legacy provenance into `AI_GENERATED`, answer-key update/deletion after review (including withdrawal of published AI questions), automatic withdrawal of edited published AI questions, a verified-to-rejected transition (which must remain `rejected` rather than being reset to `pending`), reviewer deletion/withdrawal, publication refusal and successful CBT session creation after publication.
- The database gates are live; the owner-facing question review interface and end-to-end student CBT question flow still need application-level integration and acceptance testing before any question is published.

## Current limitation

This migration supplies the database validation and publication gates. It does not yet add a question-generation provider, bulk-import the MTS 201 batch or provide a complete owner-dashboard review interface. The public RPC contract is available for that interface to be connected without changing the existing CBT session/submission contract.
