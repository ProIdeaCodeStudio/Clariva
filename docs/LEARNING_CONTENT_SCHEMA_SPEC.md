# Learning Content Schema and Access-Control Specification

This specification accompanies the Phase A Learning Hub refactor. It is not a production migration and must not be applied directly.

## Existing production facts

- `public."Resources".id` is UUID; `file_url` is the object path in private Storage bucket `clariva-resources`.
- That bucket is private, has a 50 MiB file limit, and accepts PDF, DOCX, DOC and PowerPoint formats.
- Resource visibility is already governed by academic-level, verification and scoped course-representative RLS policies.
- `learning_questions.review_status` currently permits draft, submitted, approved, rejected, retired and superseded. The student SELECT policy and `private.start_learning_session` currently expose only approved questions.
- Existing `flashcard_decks` and `flashcards` are student-owned. The Learning Hub currently writes to those tables. Both tables were empty when checked in production.

## New shared-content tables

### 1. Resource processing

Create `public.learning_resource_documents`:
- id UUID primary key;
- resource_id UUID NOT NULL unique FK to `public."Resources"(id)` ON DELETE CASCADE;
- processing_status text CHECK in queued, processing, completed, needs_ocr, failed;
- source_file_path, source_file_name, source_file_size;
- content_sha256, parser_name, parser_version;
- page_count, extracted_character_count;
- failure_code (safe machine-readable value only);
- queued_at, processing_started_at, processed_at, created_at, updated_at.

Create `public.learning_resource_chunks`:
- id UUID primary key;
- document_id UUID FK to learning_resource_documents ON DELETE CASCADE;
- resource_id UUID FK to Resources ON DELETE CASCADE;
- course_code, course_title, department, level, semester;
- topic, page_start, page_end, chunk_index;
- content text NOT NULL;
- search_vector tsvector generated from content using an English text-search configuration (confirm language strategy before final DDL);
- content_sha256, created_at.
- Unique key on (document_id, chunk_index); GIN index on search_vector; indexes on (level, course_code, topic).

Create `public.learning_resource_processing_jobs`:
- id UUID primary key;
- resource_id UUID FK to Resources ON DELETE CASCADE;
- job_type text (extract, reextract, ocr);
- status text (queued, processing, completed, failed);
- attempts integer default 0; available_at; locked_at; completed_at; failure_code; created_at; updated_at.
- Idempotency key over resource_id, job_type and current source version/hash. Retry with bounded attempts and backoff.

#### Upload-to-queue contract

The current administrator upload flow in `AdminDashboard.js` uses resumable TUS Storage upload, then inserts the metadata row into `public."Resources"`. The successful `Resources` insert is therefore the authoritative ingestion boundary; the browser must not be trusted to supply extracted text or to call a privileged worker with an arbitrary Storage path.

Recommended implementation:
1. Add a narrowly scoped database trigger on `public."Resources"` that inserts an idempotent `extract` job for the new resource ID. Keep the trigger limited to queue metadata; it must not parse files, call external services or perform long-running work.
2. A scheduled/dispatch worker claims queued jobs in small batches using a database-side atomic claim operation with a lease. It then independently reads the resource row and verifies the private Storage object exists, file size/type and metadata before downloading it.
3. The worker updates job/document status, extracts and stores page-aware chunks, and records a safe failure code. A failed extraction must not delete the original Storage object or invalidate the already-saved resource record.
4. Reprocessing is explicit and idempotent. A changed file path, file size or content hash creates a new source version; stale chunks are retired/replaced without duplicating the current version.
5. Upload completion and extraction completion are separate statuses in the admin UI. The upload succeeds when the original file and resource metadata are saved, even if processing is still queued or later fails.

Do not make the browser invoke a service-role endpoint. The trigger should only enqueue; a worker owns all privileged processing. If the queue insert cannot be made reliably transactional, use a durable outbox/reconciliation job that periodically finds resource rows without a corresponding processing record rather than making upload success depend on an external network call.

#### Initial parser scope

The current Storage bucket accepts PDF, DOC, DOCX, PPT and PPTX. The first extraction worker should explicitly support and test text-based PDFs. Do not silently pass unsupported Word/PowerPoint formats to a PDF parser. Add pinned, server-side parsers for DOCX/PPTX in a separate tested step; legacy DOC/PPT files need a documented conversion or unsupported-format path. Scanned PDFs should be marked `needs_ocr`, not reported as successfully indexed with empty text. OCR remains a separate bounded worker.

### 2. Centrally managed flashcards

Create `public.learning_content_decks`:
- id UUID primary key;
- level smallint CHECK 100,200,300,400,500;
- semester smallint CHECK 1,2;
- department, course_code, course_title, topic;
- title, description;
- provenance_class (AI_GENERATED, CURRICULUM_DERIVED, LECTURER_AUTHORED, VERIFIED_SOURCE);
- source_resource_ids UUID[] default empty;
- curriculum_framework and curriculum_version;
- is_published boolean default false;
- created_at, updated_at.

Create `public.learning_content_cards`:
- id UUID primary key;
- deck_id UUID FK to learning_content_decks ON DELETE CASCADE;
- front text, back text, position integer;
- source_resource_id UUID nullable FK to Resources;
- source_page_start/end;
- provenance_class, generation_model, content_version;
- is_published boolean default false;
- created_at, updated_at.

Create `public.learning_card_progress`:
- user_id UUID FK auth.users ON DELETE CASCADE;
- card_id UUID FK learning_content_cards ON DELETE CASCADE;
- review_count integer default 0;
- last_reviewed_at timestamptz;
- confidence_rating smallint nullable (1–5);
- primary key (user_id, card_id).

Students receive SELECT access only to published decks/cards within their confirmed academic-level access. Students may insert/update their own progress only. No student INSERT/UPDATE/DELETE grants or policies on shared decks/cards. Content creation is service-side only.

### 3. Question publication and provenance

Alter the existing `learning_questions` table:
- extend the existing provenance constraint to include `AI_GENERATED` (the column already exists; preserve all current values).
- add `source_resource_id` FK to Resources, nullable; (not currently present in the production question schema).
- add `source_page_start`, `source_page_end`;
- add `generation_model`, `generated_at`, `content_version`;
- extend review_status constraint to include `published` and `quarantined` while preserving all six existing values (`draft`, `submitted`, `approved`, `rejected`, `retired`, `superseded`).

Update the learner SELECT policy and private.start_learning_session to allow both legacy `approved` questions and automatically validated `published` questions. New AI-generated questions use `published` only after automated validation. The status name must not imply human review. Keep the private answer-key table and submission RPC unchanged in its security model.

### 4. Automated quality reports

Create `public.learning_content_reports`:
- id UUID primary key;
- user_id UUID FK auth.users ON DELETE CASCADE;
- item_type text (question, flashcard);
- item_id UUID;
- reason_code text;
- details text with strict length limit;
- status text (received, triaged, resolved);
- created_at.
- Unique or rate-limited reporting strategy to prevent spam.

A server-side rule may quarantine an item when it crosses a carefully chosen report/contradiction threshold. Reports alone should not automatically suppress content after one unverified report.

## Processing and publication security

- The original resource remains in private `clariva-resources` Storage.
- Processing workers use a server-side secret/service role only; never place it in browser code.
- Before reading bytes, the worker verifies resource metadata, object path, content type, size and resource scope.
- Students cannot invoke a privileged arbitrary-resource extraction endpoint. Upload completion should enqueue a resource ID, then a worker independently verifies that resource and current metadata.
- Retrieval must enforce the same academic-level and visibility constraints as the resource library before returning chunks.
- Derived text is private; it is not a public mirror of the source PDF.
- Use deterministic PDF text extraction first. Mark scanned/image-only PDFs `needs_ocr`; OCR is a separate worker and bounded resource expense.
- Use Postgres full-text search for the initial zero-budget retrieval path. Do not require embeddings or a paid model for extraction and indexing.
- Never make extracted text, generated answer keys, or unpublished candidates available through broad authenticated SELECT policies.

## Frontend contract in Phase A

- Learning Hub reads `learning_content_decks`, `learning_content_cards`, and `learning_card_progress`.
- The client may read published shared decks/cards but may only upsert the signed-in student's own progress.
- The student-facing create-deck and create-card controls are removed.
- CBT lists both `approved` legacy questions and `published` automatically validated questions. Database RLS and the session RPC must be updated in the matching schema migration before this frontend change is deployed.
- Until the migration and content tables exist, the feature branch is intentionally not production-ready and must not be merged or deployed.

## Migration implementation gate

Before writing/applying the actual migration:
1. Generate it using the installed Supabase CLI workflow (`supabase migration new`) and confirm migration ordering.
2. Re-read current RLS policies, constraints, functions and dependencies.
3. Add policies and grants with least privilege; avoid broad `authenticated` write policies.
4. Preserve existing attempt snapshots and answer-key isolation.
5. Run Supabase security/performance advisors and test as anon, verified student, unverified student, admin/owner and scoped course representative.
6. Back up or confirm existing legacy flashcard tables remain empty before any retirement. Do not drop them in the first migration.


## Phase A migration implementation (2026-12-11)

Migration `20261211170000_centrally_curated_learning_content.sql` has been added to the Phase A branch. It creates the shared deck/card/progress tables, enables RLS, grants students read-only access to published content within their academic level, and limits progress writes to the signed-in user's own records. It extends question provenance and publication statuses, adds source/version metadata, and updates the session RPC and learner question policy to support automatically validated `published` questions alongside legacy `approved` questions. The existing student-owned `flashcard_decks` and `flashcards` tables are retained without destructive changes.

This migration was applied to the production Supabase project on 11 December 2026. Post-application checks confirmed all three tables exist, RLS is enabled, anonymous SELECT is denied, shared content has no authenticated INSERT grant, and the question provenance/status constraints include the new values. Runtime testing with actual student/admin sessions and CBT answer-key isolation remains outstanding.
