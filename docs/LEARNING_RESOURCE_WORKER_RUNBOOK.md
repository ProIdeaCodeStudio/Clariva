# Clariva Resource Extraction Worker — Implementation Runbook

**Status:** database queue/schema foundation deployed on 11 December 2026; PDF extraction worker and scheduler are not deployed.  
**Scope:** planned first release handles text-based PDF extraction only.  
**Related:** `LEARNING_CONTENT_SCHEMA_SPEC.md`, PR #122.

## 1. Release boundaries

The resource library remains usable independently of extraction. The original PDF stays in the private `clariva-resources` bucket. Extraction is asynchronous and must never block a successful resource upload.

The first release does not include OCR, embeddings, DOC/DOCX/PPT/PPTX parsing, AI question generation, or student-facing extraction status. Those are separate stages.

## 2. Trigger and enqueue

- Use a separate `AFTER INSERT` trigger on `public."Resources"`; preserve the existing upload-notification trigger.
- Trigger body only inserts one idempotent job containing the resource UUID and source-version identity. It must not download, parse, call HTTP, or contact an AI provider.
- Source-version identity should be derived server-side from stable resource metadata and, once available, the verified object content hash. A changed source creates a new processing job.
- Add a reconciliation query/job that finds eligible resources without a current extraction job. This protects against historical rows and any future trigger interruption.
- Do not enqueue a second job on ordinary metadata edits. Re-extraction must be explicit or tied to a changed source version.

## 3. Job state machine

Allowed job states:

| State | Meaning | Next states |
|---|---|---|
| `queued` | Waiting for worker | `processing` |
| `processing` | Held by a worker lease | `completed`, `queued`, `failed` |
| `completed` | Current source version extracted and indexed | terminal |
| `failed` | Retry limit exhausted or non-retryable source failure | terminal |

A stale `processing` lease becomes claimable again after its lease expiry. A worker must not assume that a previous invocation stopped just because its lease expired; it must use a per-claim token/lease generation and verify ownership before committing results.

### Atomic claim contract

Implement a private database function that:

1. Selects a bounded number of due `queued` jobs, plus `processing` jobs whose lease expired.
2. Uses row locking with `SKIP LOCKED` so concurrent workers cannot claim the same live job.
3. Changes each selected job to `processing`, increments the attempt counter, sets `locked_at`, `lease_expires_at`, and a fresh unguessable lease token.
4. Inserts the corresponding `learning_resource_processing_attempts` row in the same transaction.
5. Returns only the job UUID, resource UUID and lease token to the trusted worker.

The worker must include the lease token in every completion/failure update. Updates with an expired or superseded token affect zero rows and must not overwrite a newer worker's result.

Never implement claiming as a browser/worker SELECT followed by a separate UPDATE.

## 4. Retry policy

- Distinguish retryable infrastructure failures (temporary Storage/network errors, transient parser runtime failures) from terminal source failures (unsupported format, invalid object path, corrupt/unreadable PDF, source missing after verification).
- Use bounded exponential backoff with jitter. Keep the attempt limit configurable in one server-side constant.
- Every attempt gets exactly one final outcome: `succeeded`, `retryable_failure`, or `terminal_failure`.
- A retryable failure below the attempt limit returns the job to `queued` with a future `available_at`. At the limit, it becomes `failed`.
- A terminal source failure becomes `failed` immediately; do not waste retries on a known unsupported file.
- A successful retry after earlier failures sets job `completed`; the owner metric classifies it as recovered-after-retry, not a new separate completed job.
- Record only safe failure categories, not exception messages or stack traces.

## 5. Worker validation and parsing

Before downloading bytes, the worker re-reads `public."Resources"` using the trusted service credential and verifies:

- The resource still exists.
- `file_url` is a non-empty object path in the expected private bucket; reject absolute URLs, path traversal, unexpected bucket prefixes and malformed paths.
- The stored filename, extension, size and actual Storage object metadata are consistent.
- The actual byte count does not exceed the configured limit (the current bucket cap is 50 MiB).
- The actual content is a PDF; do not trust the filename or browser MIME type alone.

For the first parser:
- Pin the parser dependency/version.
- Extract text page-by-page and retain page numbers.
- Bound PDF pages, per-page text, total extracted characters, memory and wall-clock time.
- Detect image-only/scanned PDFs. If there is no meaningful text, set document status to `needs_ocr` and do not mark it completed.
- Normalize text without removing meaningful symbols, equations or engineering notation.
- Chunk by page/paragraph with deterministic overlap and stable chunk indexes.
- Store a SHA-256 hash for the source and each normalized chunk.
- Use full-text search initially; do not require embeddings or paid AI for this stage.

## 6. Commit and idempotency

The worker should parse into memory or temporary bounded state, then persist in a transaction-like sequence guarded by the current lease token:

1. Verify the job lease token is still current.
2. Upsert the document metadata for the source version.
3. Replace only chunks belonging to that document/source version; never append duplicate chunks on retry.
4. Mark the attempt successful and the job completed.
5. Update the document processing status and timestamps.

If the worker loses its lease before commit, it must discard its output. If persistence partially fails, the job remains retryable and the next attempt must converge to one complete chunk set. The original resource row and Storage object are never deleted by extraction cleanup.

## 7. Owner-only reporting contract

The private owner RPC returns only:
- completed total;
- completed first attempt;
- completed after retry;
- failed after retries;
- queued/processing;
- a small bounded recent list with resource title, safe status, attempt count and last-updated timestamp.

It must verify the authenticated user is a verified owner and has no outstanding mandatory password reset. The RPC must not accept a user ID argument. It must use an empty/fixed search path, fully qualify relations and revoke default PUBLIC execution before granting execution only to `authenticated`.

Do not expose the jobs, attempts, document or chunk tables through direct client grants. Do not return source object paths, signed URLs, extracted content, provider responses, raw errors or secrets.

Count a job once in its final category. Keep attempt rows as the diagnostic history. A later reprocessing job for a new source version is a separate job and does not rewrite the previous job's terminal outcome.

## 8. Scheduling and transport

Production has `pg_cron` and `pg_net`; `pgmq` was not present at the last inspection. The first implementation should therefore use the explicit job table and atomic claim function unless a deliberate extension decision is made later.

After the Edge Function is deployed and tested:
- store its URL and invocation credential in Vault;
- schedule a bounded worker invocation through `pg_cron`/`pg_net`;
- ensure invocations are authenticated server-to-server;
- keep the worker safe under overlapping invocations;
- record operational metrics without logging document text or secrets.

Do not create a production schedule before the function, secrets, lease behavior and retry semantics have passed tests.

## 9. Required tests before release

- New resource insert creates exactly one job and preserves the existing notification trigger.
- Duplicate enqueue/reconciliation does not create duplicate current-version jobs.
- Two concurrent workers cannot own the same active lease.
- Expired leases can be reclaimed; old lease tokens cannot overwrite the new owner.
- Successful first attempt, recovered success, exhausted retry and immediate terminal failure produce the correct owner counters.
- Reprocessing a changed source version preserves old job history and does not duplicate current chunks.
- Missing, oversized, malformed, unsupported and image-only files do not become false successes.
- Resource deletion does not leave orphaned chunks/jobs, while a parser failure never deletes the resource.
- Unverified student, verified student, admin and course rep cannot invoke owner reporting; verified owner can.
- No client role can directly read processing jobs, attempts, extracted text or chunks.
- CBT continues to use only approved questions until the coordinated `published` migration is released.

## 10. Current implementation blockers

- The queue/schema foundation is deployed through PR #122. Production migrations recorded on 11 December 2026: `20261211183750_resource_extraction_job_ledger`, `20261211183752_owner_learning_extraction_overview`, and `20261211184258_learning_resource_leases_and_private_chunks`. The repository migration filenames now match these exact production version identifiers after PR #128; the SQL file contents were unchanged. A local Supabase CLI is not available in this environment, so the full CLI history check remains outstanding. Before any future `supabase db push`, run `supabase migration list` locally and confirm the complete local/remote histories match.
- Production tables currently reside in the `public` schema (`learning_resource_processing_jobs`, `learning_resource_processing_attempts`, `learning_resource_documents`, `learning_resource_chunks`) with RLS enabled. Read-only production inspection confirms no direct `anon` or `authenticated` table grants; `service_role` has the operational table privileges. Treat these as service-only operational records even though the schema name is `public`.
- Production currently has zero extraction jobs, zero attempts, zero extracted documents and zero chunks. A read-only count found 26 existing `Resources` rows with a `.pdf` filename and a non-empty `file_url`; these are pre-existing resources, not evidence of completed extraction. The enqueue trigger is `AFTER INSERT` only, so it does not backfill those 26 existing rows. Do not bulk-enqueue them until the worker has passed its source-validation, parsing, lease, retry and idempotency tests. Add a bounded, idempotent reconciliation/backfill step as part of the worker rollout plan.
- Production has no deployed PDF extraction Edge Function. The active Edge Function list contains `clariva-push`, `verify-group-code`, `clariva-email-reminders` and `document-share`; no extraction worker is present.
- The current `pg_cron` schedule contains featured-resource expiry, push dispatch and email-verification reminders. There is no extraction-worker schedule.
- No `pgmq` extension was installed at the last inspection; do not assume it.
- The deployed claim RPC accepts batches of 1–5 jobs, issues a 15-minute lease and increments attempts; the job table defaults to four maximum attempts. The finish RPC uses deterministic exponential retry delays (60 seconds, doubling per attempt, capped at one hour); it does not currently add jitter. Decide whether jitter is needed before worker launch and update the RPC plus tests if so.
- The worker and scheduler remain a separate implementation/release. Use a no-cost local/test path where available; do not create a paid Supabase branch. Do not schedule or deploy a worker until source validation, bounded parsing, lease-token handling, retries, idempotent chunk replacement, service-only access and acceptance tests have been verified.
- AI provider selection is not part of PDF extraction. Do not send student/resource content to a model until provider age terms, privacy, data handling, costs and minors-audience eligibility are resolved.
