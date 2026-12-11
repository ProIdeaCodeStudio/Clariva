# CBT question validation and publication gates

## Purpose
Clariva question publication is gated so that a structurally valid question is not automatically treated as mathematically correct.

## Automated structural checks
The private validator checks:
- question stem is present and meaningful;
- exactly four options are supplied;
- every option has a unique, non-empty ID and display text;
- a meaningful explanation exists;
- level, semester, course code and difficulty are valid;
- provenance is explicitly `AI_GENERATED`;
- a private answer key exists and matches one of the option IDs;
- normalized duplicate stems are not already present for the same course and level.

Results are recorded in `private.learning_question_validation`. The audit ledger is not directly readable by browser roles.

## Mathematical review gate
SQL structural validation cannot prove that a derivation, numerical answer or explanation is mathematically correct. Each question therefore remains unpublished until an authorized Clariva administrator or owner records a mathematical review with a substantive note. Any change to the stem, options, explanation, course metadata, difficulty, provenance or answer key changes a stored content fingerprint and invalidates the prior mathematical review, even if the numeric content-version field was not incremented.

## Publication
The publication RPC re-runs structural validation and requires:
1. structural status = passed for the current content version;
2. mathematical review status = verified;
3. private answer key still exists.

It then changes `review_status` to `published`. The student-facing question query remains unchanged and continues to exclude drafts.

## Current limitation
This migration adds validation gates; it does not create a question-generation provider or populate the MTS 201 bank. AI-generated question content must be independently checked before the math-review gate is recorded.
