# Clariva Learning Hub — Foundation Release Notes

**Branch:** `feature/learning-hub-foundation`  
**Status:** Implementation foundation; not merged or deployed.  
**Scope:** Student Learning Hub, secure single-answer MCQ practice, quick quizzes, and personal flashcard decks.

## Included

- Student-only navigation entry from the Undergraduate Resource Library.
- A separate Learning Hub page, preserving the existing Resource Library and offline PDF workflow.
- CBT and quiz session setup with course, topic, academic level, question count, and optional timer.
- Server-side question selection from approved items only.
- Correct-answer keys stored in the private schema and not returned by the question query before submission.
- Server-side scoring and post-submission explanations.
- Per-user flashcard decks and cards protected by row-level security.
- A student can practise only their current level or earlier levels; the database does not assume a particular curriculum applies to every institution.

## Not yet included

- No question-bank dataset is currently ready for production import. The CCMAS branch contains programme/course-structure research and extraction records, not a verified set of exam questions.
- No admin/reviewer interface for authoring, approving, importing or retiring questions yet.
- No AI provider is configured. The AI assistant panel is a clearly marked placeholder until provider, cost and server-side secret handling are decided.
- Flashcards currently support creation, reveal, shuffle and review-count tracking; spaced-repetition scheduling, card editing and deletion are follow-up work.
- Offline flashcard sync is not yet implemented. The existing offline Resource Library remains unchanged.

## Question provenance and review policy

Question provenance must be retained as one of:
- `NUC_ALIGNED_ORIGINAL`
- `LECTURER_AUTHORED`
- `INSTITUTION_CONTRIBUTED`
- `VERIFIED_PAST_QUESTION`
- `EXTERNAL_LICENSED`

AI-generated questions must be labelled as AI-generated, remain drafts until academic review, and must never be described as verified past questions. Student submissions and unverified source material must not be published as authoritative.

## Curriculum handling

The national CCMAS catalogue is a reference framework, not a university's full local curriculum. NUC describes the 70% core / 30% university-flexibility arrangement. Keep national course records separate from institution-specific offerings and preserve curriculum versions. Store level and semester as source-confirmed or explicitly derived metadata; do not assume all universities use identical semester placements.

The Engineering and Technology CCMAS source includes course structures across 100–500 Levels. Therefore the implementation must not assume that CCMAS is limited to 100–200 Level or that 300+ levels are outside the curriculum. Programme-specific and institution-specific verification is still required.

## Database security notes

- Public question rows do not contain the correct answer key.
- Correct option identifiers are stored in `private.learning_question_keys`.
- Session creation and scoring are performed by authenticated RPCs that check the caller's identity and verified Clariva profile.
- Attempts and responses are readable only by their owner.
- Flashcard decks and cards are owner-scoped through RLS.
- Question publication is restricted to records with `review_status = 'approved'`.

## Release gates

Before merging/deploying:
1. Review the migration and run it in a controlled environment.
2. Add an approved-question import/review path.
3. Add automated tests for session ownership, answer-key confidentiality, expiry, scoring, RLS and flashcard isolation.
4. Connect an AI provider only after the owner selects the provider and confirms acceptable usage/cost.
5. Test the Learning Hub on mobile and desktop, including low-network behaviour.
