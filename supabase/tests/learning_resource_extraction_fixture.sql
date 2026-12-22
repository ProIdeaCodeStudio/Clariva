create extension if not exists pgcrypto;
do $$
begin
  if not exists (select 1 from pg_roles where rolname='anon') then create role anon nologin; end if;
  if not exists (select 1 from pg_roles where rolname='authenticated') then create role authenticated nologin; end if;
  if not exists (select 1 from pg_roles where rolname='service_role') then create role service_role nologin bypassrls; end if;
end $$;

create table public."Resources" (
  id uuid primary key,
  file_url text,
  file_name text,
  file_size bigint,
  title text,
  course_code text,
  course_title text,
  department text,
  level smallint,
  semester smallint
);
create table public.learning_resource_processing_jobs (
  id uuid primary key default gen_random_uuid(),
  resource_id uuid not null references public."Resources"(id) on delete cascade,
  job_type text not null default 'extract',
  source_version_key text not null,
  status text not null default 'queued',
  attempts integer not null default 0,
  max_attempts integer not null default 4,
  available_at timestamptz not null default now(),
  locked_at timestamptz,
  lease_expires_at timestamptz,
  lease_token uuid,
  completed_at timestamptz,
  failure_code text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.learning_resource_processing_attempts (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.learning_resource_processing_jobs(id) on delete cascade,
  attempt_number integer not null,
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  outcome text,
  failure_code text
);
create table public.learning_resource_documents (
  id uuid primary key default gen_random_uuid(),
  resource_id uuid not null references public."Resources"(id) on delete cascade,
  source_version_key text not null,
  source_file_path text not null,
  source_file_name text,
  source_file_size bigint,
  content_sha256 text,
  parser_name text,
  parser_version text,
  processing_status text not null default 'queued',
  page_count integer,
  extracted_character_count bigint,
  failure_code text,
  queued_at timestamptz not null default now(),
  processing_started_at timestamptz,
  processed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(resource_id,source_version_key)
);
create table public.learning_resource_chunks (
  id uuid primary key default gen_random_uuid(),
  document_id uuid not null references public.learning_resource_documents(id) on delete cascade,
  resource_id uuid not null references public."Resources"(id) on delete cascade,
  course_code text,
  course_title text,
  department text,
  level smallint,
  semester smallint,
  page_start integer,
  page_end integer,
  chunk_index integer not null,
  content text not null,
  content_sha256 text not null,
  unique(document_id,chunk_index)
);
