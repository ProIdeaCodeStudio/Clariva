# Clariva Learning Hub — Foundation Release Notes

**Merged:** 5 December 2026 (`#100`).  
**Database:** Production migration applied successfully.  
**Frontend:** Merged to `main`; route/layout correction merged in PR #106; asset/cache refresh merged in PR #109 (app-shell v53). The later offline PDF-viewer correction merged in PR #115 (app-shell v55); deployment and fresh-launch device acceptance are not yet confirmed.  
**Scope:** Student Learning Hub, secure single-answer MCQ practice, quick quizzes, and personal flashcard decks.

## Included

- Student-only navigation entry from the Undergraduate Resource Library.
- A separate Learning Hub page, preserving the existing Resource Library and offline PDF workflow.
- CBT and quiz session setup with course, topic, academic level, question count, and optional timer.
- Server-side question selection from approved legacy items and eligible AI-generated practice questions, without a separate human-review gate.
- Correct-answer keys remain isolated from student-readable question content and are not returned before submission.
- Server-side scoring and post-submission explanations.
- Per-user flashcard decks and cards protected by row-level security.
- A student can practise only their current level or earlier levels; the database does not assume a particular curriculum applies to every institution.

## CCMAS extraction progress — 9 December 2026

Draft PR #114 records the first ten Engineering and Technology programme sections from the NUC CCMAS source. The working extract accounts for 140 programme-prefixed course codes and includes a shared-course catalogue with 41 numbered entries representing 38 distinct codes. Detailed content/outcome records include TEL 402, BME 214, GET 501 and GET 502. TAE 555 and AAE 506 are identified in programme tables, but dedicated detailed course blocks were not located in the inspected sections. Three repeated shared-course headings, GET 404 title variants, partial records and page-image verification remain open.

This is curriculum and learning-outcome extraction to inform later question authoring. It is not extraction of verified past examination questions. No production question import, AI question generation or publication has occurred. Draft PR #118 adds ten Environmental Engineering course records in a separate batch; rendered-page verification and programme-specific reconciliation remain outstanding. Keep both batches in draft until source reconciliation and verification are complete.

## Not yet included

- No question-bank dataset is currently ready for production import. The CCMAS branch contains programme/course-structure research and extraction records, not a verified set of exam questions.
- No admin/reviewer interface for authoring, approving, importing or retiring questions yet.
- No AI provider is configured. The AI assistant panel is a clearly marked placeholder until provider, cost and server-side secret handling are decided.
- Flashcards currently support creation, reveal, shuffle and review-count tracking; spaced-repetition scheduling, card editing and deletion are follow-up work.
- Offline flashcard sync is not yet implemented. The existing offline Resource Library remains unchanged.

## Route, layout and delivery correction — 5 December 2026

The first release exposed a shared-route issue: the Learning Hub was not registered as a protected dashboard destination, so the generic existing-session resume flow redirected users back to their role's main dashboard. PR #106 corrected the route handling and applied the same verified-session and role checks used by the protected dashboards. It also restored the shared centred container and horizontal padding and explicitly uses the Clariva typography tokens. PR #109 refreshed the script URLs and service-worker cache to v52 so installed clients can retrieve the corrected scripts.

Offline navigation continues to return users to the Resource Library; the Learning Hub itself is not an offline flashcard/CBT experience.

## Question provenance and labelling policy

Question provenance must be retained as one of:
- `NUC_ALIGNED_ORIGINAL`
- `LECTURER_AUTHORED`
- `INSTITUTION_CONTRIBUTED`
- `VERIFIED_PAST_QUESTION`
- `EXTERNAL_LICENSED`

AI-generated questions must be labelled as AI-generated and must never be described as official NUC questions or verified past questions. Student submissions and unverified source material must not be presented as authoritative.

## Curriculum handling

The national CCMAS catalogue is a reference framework, not a university's full local curriculum. NUC describes the 70% core / 30% university-flexibility arrangement. Keep national course records separate from institution-specific offerings and preserve curriculum versions. Store level and semester as source-confirmed or explicitly derived metadata; do not assume all universities use identical semester placements.

The Engineering and Technology CCMAS source includes course structures across 100–500 Levels. Therefore the implementation must not assume that CCMAS is limited to 100–200 Level or that 300+ levels are outside the curriculum. Programme-specific and institution-specific verification is still required.

## Database security notes

- Public question rows do not contain the correct answer key.
- Correct option identifiers are stored in `private.learning_question_keys`.
- Session creation and scoring are performed by authenticated RPCs that check the caller's identity and verified Clariva profile.
- Attempts and responses are readable only by their owner.
- Flashcard decks and cards are owner-scoped through RLS.
- Eligible AI-generated practice questions are available without manual approval; approved legacy questions remain supported. Retired, superseded, rejected and quarantined content is excluded.

## Release status and remaining gates

The foundation migration was applied to production on 5 December 2026. The no-review AI-question access policy and student-facing accuracy notice were deployed on 13 December 2026. Production currently contains no CBT question records; the policy change did not import or generate a question bank. As of 9 December, CCMAS course-content/outcome extraction is underway in draft PR #114; the extracted material has not been transformed into a CBT question bank.

Before treating CBT as ready for student use:
1. Establish the controlled question authoring/import process; a separate reviewer approval interface is not required.
2. Import only properly sourced material. AI-generated questions must be explicitly labelled, carry the CBT accuracy notice, and never be described as official NUC questions or verified past questions.
3. Add automated tests for session ownership, answer-key confidentiality, expiry, scoring, RLS and flashcard isolation.
4. Test the Learning Hub on mobile and desktop, including low-network behaviour and preservation of the existing offline Resource Library.
5. Revisit editing, deletion, spaced repetition and offline flashcard sync as separate follow-up features.

The AI assistant remains a placeholder. No provider or API key has been configured.
