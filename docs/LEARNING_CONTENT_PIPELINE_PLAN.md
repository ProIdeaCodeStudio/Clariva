# Clariva Learning Content Pipeline

Status: Architecture proposal only. No production schema changes or AI provider calls are included.

## Product decisions

- PDF extraction happens automatically inside Clariva after an authorised resource upload.
- CBT questions and flashcards are centrally generated from course materials and curriculum context. Students review them; they do not create shared decks or cards.
- Generated items become available automatically after deterministic validation. They are labelled AI-generated and retain source references. They are never described as verified past questions or official NUC questions without evidence.
- No human reviewer is assumed. Automated checks, student issue reports, automatic quarantine and correction/versioning are required.
- Build the learning-content pipeline first. AI chat/provider integration follows after provider terms, privacy and zero-cost feasibility are resolved.
- Existing resource access and offline functionality must not regress.

## Verified production baseline — 9 December 2026

- public.Resources contains 26 resource records with course metadata and Storage URL/name fields.
- public.learning_questions, public.learning_attempts and public.learning_attempt_responses exist. The production question bank was previously verified empty.
- public.flashcard_decks and public.flashcards exist and are user-owned. Both were verified to contain zero rows.
- The current LearningHub.js loads decks filtered by user_id and implements student deck/card creation forms.
- The CBT client currently loads questions only when review_status is approved.
- The AI Study Assistant is a disabled placeholder. No dedicated assistant Edge Function is deployed.
- Existing Edge Functions include clariva-email-reminders, clariva-push and verify-group-code.

## Target architecture

### A. Automatic resource ingestion

1. An authorised administrator/course representative uploads a supported PDF through Clariva.
2. After Storage upload and Resources metadata write succeed, Clariva enqueues a processing job. A database row alone is not proof that PDF bytes are accessible.
3. A server-side worker validates the resource ID, permissions, file type, size and Storage object path.
4. Extract text and page boundaries. Record status: queued, processing, completed, needs_ocr or failed; also record parser version, page count, timestamps and safe failure code.
5. Chunk text by page and semantic section, preserving resource ID, page range, course code, level, semester and document version.
6. Deduplicate by resource/version and content hash. Replacements invalidate/rebuild affected chunks without duplication.
7. Add retry handling and administrator-visible processing status. Extraction failure must not break upload or document viewing.

Start with text-based PDFs using a pinned, tested parser in a server-side Supabase Edge Function or compatible worker. Scanned/image-only PDFs are marked needs_ocr. Add OCR as a separate bounded worker after text extraction is reliable; do not block page load or upload on heavyweight OCR.

### B. Course knowledge store

Create private, RLS-protected storage for processing jobs, extracted document metadata, page-aware text chunks, optional vector embeddings/model versions, and course/topic mappings with curriculum references.

The original Clariva resource remains canonical. Extracted text and embeddings are rebuildable indexes. Never copy private source documents into public buckets.

Search must enforce academic-level and resource-access rules before returning chunks. Vector similarity must never bypass permissions. Every result includes source title and page references.

### C. CBT question pipeline

- Generate structured candidates from retrieved course chunks and applicable CCMAS course content/learning outcomes.
- Store source resource/page range, course/topic, curriculum framework/version, generator/model version, provenance class and AI-generated disclosure.
- Automatically validate: one correct option for single-answer MCQs; valid option count and unique IDs; non-empty stem, answer and explanation; answer key matches an option; duplicate/near-duplicate detection; source support for answer/explanation; valid difficulty/topic metadata; reject unsupported facts and missing provenance.
- Automatically publish only candidates passing all gates. Quarantine failures for regeneration.
- Add a student Report this question action. Repeated reports or detected contradictions automatically hide/quarantine content pending regeneration.
- Preserve attempt snapshots so corrections do not rewrite historical results.
- Keep verified past questions and AI-generated questions as separate provenance classes.

### D. Centrally managed flashcards

Replace student-owned creation with centrally curated decks/cards scoped by level, semester, course and topic. Cards retain source resource/page references and AI-generated provenance. Students can review, shuffle, bookmark and track personal review progress. Student review state is separate from shared content.

Remove create-deck and create-card UI and block student insert/update/delete access to shared content. Existing production deck/card tables are empty, but migrations must re-check dependencies and preserve a safe data migration path if rows appear before rollout.

### E. AI Study Assistant — later phase

A server-side clariva-study-assistant function authenticates the user, validates the request, resolves academic access, retrieves authorised chunks and calls the selected provider. Provider credentials stay in server-side secrets. Never expose provider keys or service-role credentials in browser JavaScript.

Return answer text with source citations (resource title, page range, course). If no Clariva source supports an answer, say so and label any general-knowledge explanation as supplementary. Add input/output limits, per-user quotas, rate limiting, timeouts, abuse controls and usage monitoring. Do not send student identifiers/profile data or unrelated personal information to a model. Add age-appropriate disclosures, content controls, reporting and escalation before enabling assistant access to minors.

## Provider and zero-budget assessment

The learning-content foundation must not depend on a paid AI provider. PDF extraction, page-aware chunking, course mapping, question/flashcard schemas, deterministic validation and student review tracking can be built first.

Provider research as of 9 December 2026:
- Google Gemini API/AI Studio advertises a free tier, but current additional terms require API users to be 18+ and restrict API clients directed to or likely accessed by under-18s. Not suitable for Clariva's student audience under current terms.
- GroqCloud has free developer usage in some configurations, but its Cloud Services Agreement requires the account user to be 18+. It is not an option for the under-18 project owner to create an account.
- Cloudflare Workers AI documents a 10,000-Neuron daily free allocation on Workers Free and zero-data-retention handling for Workers AI content. Account eligibility and applicable subscription terms must be checked by an eligible account owner before use; the free allocation is not a production capacity guarantee.
- OpenAI API supports applications serving minors subject to additional safeguards and applicable consent requirements, but is usage-billed rather than a dependable zero-cost production tier. No API account, key or billing setup is assumed.

Do not bypass age requirements or provider restrictions. Before connecting a model, the actual account owner must meet provider terms and the provider must permit the intended Clariva audience and data handling. Until then, build the model-independent learning pipeline and keep provider credentials out of the client.

## Implementation phases

### Phase A — Product and schema refactor
- Review Learning Hub SQL functions, RLS policies, resource upload paths and Storage bucket configuration.
- Design private document/chunk/job tables and shared course-deck/card tables.
- Replace user-owned flashcard creation UI with centrally supplied decks and student review state.
- Update CBT labels to distinguish AI-generated practice from verified past questions.
- Preserve CBT session/scoring RPCs and offline resource flows.

### Phase B — Automatic extraction and backfill
- Implement upload-triggered processing and retry-safe jobs.
- Process existing resource records in controlled batches with file-size and rate limits.
- Validate page references, duplicate detection, permissions and failure recovery.
- Add administrator processing status and retry controls.

### Phase C — Automated content generation
- Add a provider-independent generation job contract and schema.
- Once a compliant model provider is available, generate question and flashcard candidates from stored chunks plus CCMAS outcomes.
- Apply deterministic validation and automatic publication; quarantine failures.
- Seed initial course banks progressively, starting with courses with usable source materials and verified curriculum mapping.

### Phase D — AI Study Assistant
- Complete provider, legal and privacy review and account-owner setup.
- Deploy server-side assistant and retrieval endpoint.
- Test source grounding, access control, rate limits, safety and usage ceilings before release.

## Acceptance criteria

- Uploading a PDF triggers extraction automatically without an external manual step.
- Resource upload still succeeds if extraction is queued or fails.
- Text PDFs produce page-aware chunks; scanned PDFs are clearly marked for OCR.
- Students retrieve only course content they are entitled to access.
- Students cannot create shared decks/cards.
- Centrally generated flashcards and CBT questions become available by course/topic after automated checks.
- Every generated item is labelled AI-generated and retains traceable provenance.
- Student reports can quarantine problematic content without deleting attempt history.
- Resource library, offline saves, PWA navigation and CBT scoring continue to work.
- No provider key or privileged Supabase key is exposed in frontend assets.
- No paid provider is called while the zero-budget constraint remains.
