# Learning Content Schema and Access-Control Specification

This is the reference specification for the Phase A Learning Hub and extraction work. It is not itself a production migration. Several schema components described below have since been deployed; the dated production snapshots near the end of this document distinguish design-time facts from the current rollout state.

## Existing production facts

- `public."Resources".id` is UUID; `file_url` is the object path in private Storage bucket `clariva-resources`.
- That bucket is private, has a 50 MiB file limit, and accepts PDF, DOCX, DOC and PowerPoint formats.
- Resource visibility is already governed by academic-level, verification and scoped course-representative RLS policies.
- `learning_questions.review_status` includes `draft`, `submitted`, `approved`, `rejected`, `retired`, `superseded`, `published` and `quarantined`. The learner SELECT policy and student-facing session RPC allow legacy `approved` and centrally published `published` questions, while preserving verification and academic-level checks.
- Existing `flashcard_decks` and `flashcards` are student-owned. The Learning Hub currently writes to those tables. Both legacy tables were empty when checked in production. Centrally curated decks/cards and per-user progress tables were added by the 11 December 2026 production migration.

## Shared-content and resource-processing tables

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
- attempts integer default 0; max_attempts integer; available_at timestamptz; locked_at timestamptz; lease_expires_at timestamptz; lease_token UUID; completed_at timestamptz; failure_code text; created_at; updated_at.
- Unique idempotency key over resource_id, job_type and source_version_key (a stable key for the current source version/hash). Retry with bounded attempts and backoff. A claim RPC must atomically lock/lease jobs and create the attempt row; completion/failure writes must match the current lease token.

Create `public.learning_resource_processing_attempts`:
- id UUID primary key; job_id UUID FK to processing_jobs ON DELETE CASCADE;
- attempt_number integer NOT NULL; started_at, finished_at;
- outcome text constrained to succeeded, retryable_failure, terminal_failure;
- failure_code text containing a safe machine-readable category only;
- unique(job_id, attempt_number).
- Do not store raw stack traces, document text, access tokens or provider secrets in attempt records.

#### Upload-to-queue contract

The current administrator upload flow in `AdminDashboard.js` uses resumable TUS Storage upload, then inserts the metadata row into `public."Resources"`. The successful `Resources` insert is therefore the authoritative ingestion boundary; the browser must not be trusted to supply extracted text or to call a privileged worker with an arbitrary Storage path.

Recommended implementation:
1. Add a narrowly scoped database trigger on `public."Resources"` that inserts an idempotent `extract` job for the new resource ID. Keep the trigger limited to queue metadata; it must not parse files, call external services or perform long-running work.
2. A scheduled/dispatch worker claims queued jobs in small batches using a database-side atomic claim operation with a lease. It then independently reads the resource row and verifies the private Storage object exists, file size/type and metadata before downloading it.
3. The worker updates job/document status, extracts and stores page-aware chunks, and records a safe failure code. A failed extraction must not delete the original Storage object or invalidate the already-saved resource record.
4. Reprocessing is explicit and idempotent. A changed file path, file size or content hash creates a new source version; stale chunks are retired/replaced without duplicating the current version.
5. Upload completion and extraction completion are separate statuses in the admin UI. The upload succeeds when the original file and resource metadata are saved, even if processing is still queued or later fails.

Do not make the browser invoke a service-role endpoint. The trigger should only enqueue; a worker owns all privileged processing. If the queue insert cannot be made reliably transactional, use a durable outbox/reconciliation job that periodically finds resource rows without a corresponding processing record rather than making upload success depend on an external network call.

#### Owner-only extraction reporting contract

Extraction status is an internal operational metric. It must not appear in the upload queue, upload success messages, student interfaces, administrator interfaces or course-representative interfaces. Only the platform owner receives the dedicated Extraction Overview page.

Record attempts at the individual processing-job level, not just the latest document status. Each attempt needs a start time, end time, outcome and safe failure code. A job should preserve the total attempt count and final outcome so the owner can distinguish:

- **Completed first attempt:** extraction completed successfully with one attempt.
- **Recovered after retry:** extraction ultimately completed successfully after one or more failed attempts.
- **Failed after retries:** the configured retry limit was reached without successful extraction.
- **Queued / processing:** work has not reached a terminal outcome.

The overview should show total completed, first-attempt completions, recovered completions, failed-after-retries and queued/processing counts, plus a bounded recent-activity list with resource title, final status, attempt count and last-updated time. Do not expose extracted text, object paths, signed URLs, stack traces or provider secrets in this page.

Implement an owner-only `private.owner_learning_extraction_overview()` (or an equivalently protected RPC) that aggregates counts server-side and returns a limited recent-activity list. It must verify the caller's owner role inside the function, use a fixed search path, avoid exposing the underlying job/document tables directly to authenticated users, and return aggregate metadata only. The client-side `OwnerDashboard.js` calls the RPC only after the existing `clarivaPageReady` owner route guard resolves. UI visibility is not an authorization boundary; the RPC must independently reject non-owners.

A retry is not a separate completed extraction. Count each resource/job once in the terminal categories: first-pass success or recovered success or exhausted failure. Keep the raw attempt count separately for operational diagnosis. A reprocessing job for a new source version is a new job and must not rewrite historical outcomes for the previous version.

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
- The shared-content and extraction schema foundations are now present in production. This does not mean the extraction worker or new AI-question validation flow is complete: the extraction worker is not deployed, and PR #125's validation migration remains unmerged pending runtime tests.

## Original migration implementation gate (historical)

Before writing/applying the actual migration:
1. Generate it using the installed Supabase CLI workflow (`supabase migration new`) and confirm migration ordering.
2. Re-read current RLS policies, constraints, functions and dependencies.
3. Add policies and grants with least privilege; avoid broad `authenticated` write policies.
4. Preserve existing attempt snapshots and answer-key isolation.
5. Run Supabase security/performance advisors and test as anon, verified student, unverified student, admin/owner and scoped course representative.
6. Back up or confirm existing legacy flashcard tables remain empty before any retirement. Do not drop them in the first migration.


## Production inspection notes — 9 December 2026

These findings were read from the connected production database. They are reference facts, not changes applied to production.

### Resource ingestion boundary

- `public."Resources"` currently has three non-internal triggers: `clariva_notify_resource_uploaded` (AFTER INSERT), `clariva_notify_resource_deleted` (AFTER DELETE), and `protect_course_rep_resource_updates` (BEFORE UPDATE).
- Add extraction enqueueing as a separate, narrowly scoped AFTER INSERT trigger. Do not replace or edit the existing notification trigger.
- The resource table already stores the UUID, object path, filename, size, MIME-independent academic metadata, uploader and visibility fields needed for a worker to look up the source. The worker must still re-read and validate these values; never trust a caller-supplied path.
- The current production database has no `learning_resource_documents`, `learning_resource_chunks`, `learning_resource_processing_jobs` or `learning_resource_processing_attempts` tables.

### Existing owner authorization contract

- The production owner directory is `public.students`; the canonical role values are stored in `"Role"`, with `"Verified"` indicating verification.
- The existing `private.is_clariva_admin_or_owner()` helper checks the signed-in user via `auth.uid()`, requires `"Verified" IS TRUE`, rejects accounts with `password_reset_required = true`, and allows only admin/owner roles.
- The extraction overview must be stricter: verify `"Role" = 'owner'` (not admin), require verification, and enforce the password-reset gate. Perform this check inside the private RPC itself. Do not rely on the dashboard route guard or a caller-provided user ID.
- The existing `private.owner_activity_overview()` is SECURITY DEFINER and checks the owner role in its body. It is a useful local pattern, but its configured search path is broader than the empty search path used by several newer private functions. The new RPC should use an empty/fixed search path and fully qualified object references.

### CBT access policy (updated 13 December 2026)

- Verified learners may use approved legacy questions and eligible AI-generated practice questions without a separate human-review approval step.
- Retired, superseded and rejected content remains excluded from student practice.
- Existing verified-account, completed-password-setup, role and academic-level restrictions remain in force.
- Student-facing question content does not include the correct-answer key. Scoring and answer explanations remain part of the established post-submission workflow.
- The CBT interface must show a persistent notice that some questions or answers may be wrong, including AI-generated content.
- Internal database structures, privileged function definitions, access-control expressions and production operating procedures are intentionally maintained outside viewer-facing documentation. Contact the platform owner for privileged operational information.

### Queue and scheduler decision

- Production currently has `pg_cron` and `pg_net`; `pgmq` was not present at inspection.
- Do not assume Supabase Queues is ready or silently enable an extension as part of a feature migration. First compare enabling `pgmq` (and its operational setup) against the already-specified transactional job table plus atomic database claim RPC.
- For the first Clariva implementation, retain the explicit `learning_resource_processing_jobs` and `learning_resource_processing_attempts` as the durable business/audit records regardless of transport. If using a custom job table, claim jobs in one atomic database function with row locking/lease expiry; never implement claim as a client-side SELECT followed by UPDATE.
- Use `pg_cron` + `pg_net` only after the Edge Function endpoint, Vault-held invocation credentials and schedule have been reviewed. The worker must be idempotent because scheduled invocations can overlap or be retried.

### Reminder-settings security finding

- `private.clariva_email_reminder_settings` has RLS disabled and is flagged by the Supabase security advisor.
- Direct table grants to `anon` and `authenticated` were not found during inspection. The SECURITY DEFINER function `public.claim_clariva_email_verification_reminders()` reads this settings row using its owner privileges, so a policy-free RLS enablement is expected to preserve that server-side read when the function owner bypasses RLS.
- Do not make this unrelated change inside the learning-content migration. Track it as a separate security remediation: verify the function owner and grants, then enable RLS with no client policies if the owner/bypass assumptions are confirmed, and test the reminder claim flow before/after. Do not expose the settings table to client roles.

### Parser and runtime scope

- Keep the first extraction worker PDF-only and text-based. Record parser name/version, source hash and character/page counts. Treat image-only/scanned PDFs as `needs_ocr`; do not classify empty extraction as success.
- Process small bounded batches and cap per-file bytes, page count, extracted characters and execution time. A failed parse must leave the original resource untouched.
- Do not deploy a worker until a reproducible repository migration and local/isolated test path exist. The connected environment currently exposes Supabase database inspection and Edge Function listing, but no verified local CLI/Docker workflow; therefore no migration or production DDL has been applied as part of this work.


### Initial migration staging record — 9 December 2026 (historical)

The first repository migration was originally staged at `supabase/migrations/20261209130000_resource_extraction_job_ledger.sql` on the owner-extraction feature branch. Its repository filename is now `20261211183750_resource_extraction_job_ledger.sql`, matching the version recorded in production after PR #128. The SQL file content was preserved byte-for-byte.

It creates the durable job and attempt ledgers, indexes due jobs and expired leases, enables RLS, revokes direct client-role access, and adds a separate `AFTER INSERT` enqueue trigger for PDF resources. The existing resource-upload notification trigger is not replaced or modified.

Important boundaries:
- This migration creates the queue ledger only. It does not claim jobs, parse documents, create chunks, schedule a worker, or expose the owner RPC.
- The source-version key is an idempotent enqueue fingerprint from resource identity/path/size/update time; it is not a content hash. The worker must calculate the verified SHA-256 after downloading the object.
- Only resources with a non-empty `file_url` and a `.pdf` filename are queued in this first stage. Other accepted formats remain unaffected.
- Historical snapshot as of the initial 9 December draft: the migration had been committed to a feature branch but was not yet applied. It was subsequently deployed to production on 11 December 2026; see the production rollout section below.


## Extraction queue production rollout (2026-12-11)

The following production migration versions are recorded in `supabase_migrations.schema_migrations`:
- `20261211183750` (`resource_extraction_job_ledger`): durable job/attempt ledger and separate AFTER INSERT enqueue trigger for PDF resources.
- `20261211183752` (`owner_learning_extraction_overview`): owner-only aggregate reporting RPC.
- `20261211184258` (`learning_resource_leases_and_private_chunks`): document/chunk storage, full-text index, atomic service-role job claim with leases, and lease-token-checked completion/retry handling.

The six repository migration filenames now match these production version identifiers after PR #128; their SQL contents were preserved byte-for-byte. The connected environment still has no local Supabase CLI, so a full `supabase migration list` check has not been run. Before any future `db push`, run that command locally and confirm the entire local/remote history is aligned.

Post-application read-only verification confirms RLS is enabled on all job, attempt, document and chunk tables in the `public` schema; `anon` and `authenticated` have no direct table grants; `service_role` has operational table privileges; and only `service_role` can execute the claim/finish RPCs. The owner overview RPC is executable by authenticated callers but checks verified owner role and password-reset state internally.

**Current state (13 December 2026):** no PDF extraction Edge Function or scheduled invocation has been deployed. Production currently has zero extraction jobs, attempts, documents and chunks. A read-only count found 26 existing `Resources` rows with a `.pdf` filename and non-empty `file_url`; these predate the `AFTER INSERT` enqueue trigger and have not been backfilled. The queue foundation is live, but no PDF extraction has run. Do not report the extraction pipeline as operational yet. Do not enqueue the historical resources until the worker is ready and the bounded backfill/reconciliation path has been tested.


## Current centrally curated learning-content rollout — 13 December 2026

The centrally curated content migration is recorded in production as version `20261211183545` (`centrally_curated_learning_content`). The repository filename is now `20261211183545_centrally_curated_learning_content.sql`, matching the production version after PR #128; the SQL contents were unchanged. Production includes the shared-content decks/cards and learner progress foundation. The existing CBT question bank remains empty. The separate AI-question validation migration was merged in [PR #136](https://github.com/ProIdeaCodeStudio/Clariva/pull/136) and applied to production as version `20261213203544`; its PostgreSQL 16 regression suite passed. No questions have been imported or published.
