-- Durable extraction job and attempt ledger.
-- This migration intentionally does not deploy a worker or schedule processing.
-- First release queues text-PDF resources only; other formats remain unchanged.

create table if not exists public.learning_resource_processing_jobs (
  id uuid primary key default gen_random_uuid(),
  resource_id uuid not null references public."Resources"(id) on delete cascade,
  job_type text not null default 'extract' check (job_type in ('extract','reextract')),
  source_version_key text not null,
  status text not null default 'queued'
    check (status in ('queued','processing','completed','failed')),
  attempts integer not null default 0 check (attempts >= 0),
  max_attempts integer not null default 4 check (max_attempts between 1 and 10),
  available_at timestamptz not null default now(),
  locked_at timestamptz,
  lease_expires_at timestamptz,
  lease_token uuid,
  completed_at timestamptz,
  failure_code text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint learning_resource_processing_jobs_source_unique
    unique (resource_id, job_type, source_version_key),
  constraint learning_resource_processing_jobs_lease_consistency
    check (
      (status = 'processing' and lease_token is not null and lease_expires_at is not null)
      or
      (status <> 'processing' and lease_token is null and lease_expires_at is null)
    ),
  constraint learning_resource_processing_jobs_completion_consistency
    check ((status = 'completed' and completed_at is not null) or status <> 'completed')
);

create index if not exists learning_resource_processing_jobs_due_idx
  on public.learning_resource_processing_jobs (available_at, created_at)
  where status = 'queued';

create index if not exists learning_resource_processing_jobs_expired_lease_idx
  on public.learning_resource_processing_jobs (lease_expires_at)
  where status = 'processing';

create index if not exists learning_resource_processing_jobs_resource_idx
  on public.learning_resource_processing_jobs (resource_id, created_at desc);

create table if not exists public.learning_resource_processing_attempts (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.learning_resource_processing_jobs(id) on delete cascade,
  attempt_number integer not null check (attempt_number > 0),
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  outcome text check (outcome in ('succeeded','retryable_failure','terminal_failure')),
  failure_code text,
  created_at timestamptz not null default now(),
  constraint learning_resource_processing_attempts_job_attempt_unique
    unique (job_id, attempt_number),
  constraint learning_resource_processing_attempts_finish_consistency
    check (
      (finished_at is null and outcome is null)
      or
      (finished_at is not null and outcome is not null)
    )
);

create index if not exists learning_resource_processing_attempts_job_idx
  on public.learning_resource_processing_attempts (job_id, attempt_number desc);

alter table public.learning_resource_processing_jobs enable row level security;
alter table public.learning_resource_processing_attempts enable row level security;

-- These operational records are service-side only. Owner reporting will be exposed
-- through a separately audited SECURITY DEFINER RPC, not direct table access.
revoke all on table public.learning_resource_processing_jobs
  from public, anon, authenticated;
revoke all on table public.learning_resource_processing_attempts
  from public, anon, authenticated;

create or replace function private.enqueue_learning_resource_extraction()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_source_version_key text;
begin
  -- Keep the first extraction release intentionally scoped to PDF files.
  if new.file_url is null or length(trim(new.file_url)) = 0
     or lower(coalesce(new.file_name, '')) not like '%.pdf' then
    return new;
  end if;

  -- This is an enqueue identity, not a cryptographic content hash.
  -- The worker must calculate and persist the verified object SHA-256.
  v_source_version_key := md5(concat_ws(
    '|',
    new.id::text,
    coalesce(new.file_url, ''),
    coalesce(new.file_size::text, ''),
    coalesce(new.updated_at::text, '')
  ));

  insert into public.learning_resource_processing_jobs (
    resource_id, job_type, source_version_key
  )
  values (new.id, 'extract', v_source_version_key)
  on conflict (resource_id, job_type, source_version_key) do nothing;

  return new;
end;
$function$;

revoke all on function private.enqueue_learning_resource_extraction() from public, anon, authenticated;

drop trigger if exists clariva_enqueue_learning_resource_extraction on public."Resources";
create trigger clariva_enqueue_learning_resource_extraction
  after insert on public."Resources"
  for each row
  execute function private.enqueue_learning_resource_extraction();

comment on table public.learning_resource_processing_jobs is
  'Private operational ledger for asynchronous Clariva resource extraction. Access only through trusted server functions.';
comment on table public.learning_resource_processing_attempts is
  'Per-attempt audit history for Clariva resource extraction jobs. Raw errors and document content are prohibited.';
