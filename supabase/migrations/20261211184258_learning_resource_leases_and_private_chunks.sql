-- Atomic extraction leases and private full-text document storage.
create table if not exists public.learning_resource_documents (
  id uuid primary key default gen_random_uuid(),
  resource_id uuid not null references public."Resources"(id) on delete cascade,
  source_version_key text not null,
  source_file_path text not null,
  source_file_name text,
  source_file_size bigint,
  content_sha256 text,
  parser_name text,
  parser_version text,
  processing_status text not null default 'queued'
    check (processing_status in ('queued','processing','completed','needs_ocr','failed')),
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
create index if not exists learning_resource_documents_resource_idx
  on public.learning_resource_documents(resource_id,updated_at desc);

create table if not exists public.learning_resource_chunks (
  id uuid primary key default gen_random_uuid(),
  document_id uuid not null references public.learning_resource_documents(id) on delete cascade,
  resource_id uuid not null references public."Resources"(id) on delete cascade,
  course_code text,
  course_title text,
  department text,
  level smallint,
  semester smallint,
  topic text,
  page_start integer,
  page_end integer,
  chunk_index integer not null check(chunk_index>=0),
  content text not null,
  search_vector tsvector generated always as (to_tsvector('english',coalesce(content,''))) stored,
  content_sha256 text not null,
  created_at timestamptz not null default now(),
  unique(document_id,chunk_index),
  check((page_start is null and page_end is null) or (page_start>0 and page_end>=page_start))
);
create index if not exists learning_resource_chunks_search_idx
  on public.learning_resource_chunks using gin(search_vector);
create index if not exists learning_resource_chunks_course_idx
  on public.learning_resource_chunks(level,course_code,topic);

alter table public.learning_resource_documents enable row level security;
alter table public.learning_resource_chunks enable row level security;
revoke all on public.learning_resource_documents,public.learning_resource_chunks from public,anon,authenticated;

create or replace function public.claim_learning_resource_processing_jobs(p_batch_size integer default 3)
returns table(
  job_id uuid, resource_id uuid, lease_token uuid, attempt_number integer,
  source_version_key text, file_url text, file_name text, file_size bigint,
  resource_title text, course_code text, course_title text, department text,
  level smallint, semester smallint
)
language plpgsql
security definer
set search_path = pg_catalog, public
as $function$
begin
  if p_batch_size is null or p_batch_size<1 or p_batch_size>5 then
    raise exception 'Batch size must be between 1 and 5.' using errcode='22023';
  end if;

  update public.learning_resource_processing_attempts a
    set finished_at=clock_timestamp(),outcome='terminal_failure',failure_code='lease_expired'
  from public.learning_resource_processing_jobs j
  where a.job_id=j.id and a.finished_at is null
    and j.status='processing' and j.lease_expires_at<=clock_timestamp()
    and j.attempts>=j.max_attempts;

  update public.learning_resource_processing_jobs j
    set status='failed',lease_token=null,lease_expires_at=null,locked_at=null,
        failure_code='lease_expired',updated_at=clock_timestamp()
  where j.status='processing' and j.lease_expires_at<=clock_timestamp()
    and j.attempts>=j.max_attempts;

  return query
  with candidates as (
    select j.id
    from public.learning_resource_processing_jobs j
    where j.attempts<j.max_attempts
      and (
        (j.status='queued' and j.available_at<=clock_timestamp())
        or (j.status='processing' and j.lease_expires_at<=clock_timestamp())
      )
    order by j.available_at,j.created_at
    for update skip locked
    limit p_batch_size
  ), close_expired as (
    update public.learning_resource_processing_attempts a
      set finished_at=clock_timestamp(),outcome='retryable_failure',failure_code='lease_expired'
    where a.job_id in (select id from candidates) and a.finished_at is null
    returning a.id
  ), claimed as (
    update public.learning_resource_processing_jobs j
      set status='processing',
          attempts=j.attempts+1,
          locked_at=clock_timestamp(),
          lease_expires_at=clock_timestamp()+interval '15 minutes',
          lease_token=gen_random_uuid(),
          failure_code=null,
          updated_at=clock_timestamp()
    from candidates c
    where j.id=c.id
    returning j.*
  ), attempts as (
    insert into public.learning_resource_processing_attempts(job_id,attempt_number)
    select c.id,c.attempts from claimed c
    returning job_id
  )
  select c.id,c.resource_id,c.lease_token,c.attempts,c.source_version_key,
         r.file_url,r.file_name,r.file_size,r.title,r.course_code,r.course_title,
         r.department,r.level,r.semester
  from claimed c
  join attempts a on a.job_id=c.id
  join public."Resources" r on r.id=c.resource_id;
end;
$function$;

create or replace function public.finish_learning_resource_processing_job(
  p_job_id uuid,p_lease_token uuid,p_succeeded boolean,p_failure_code text default null
)
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public
as $function$
declare
  v_job public.learning_resource_processing_jobs%rowtype;
  v_now timestamptz:=clock_timestamp();
  v_outcome text;
  v_next_status text;
  v_delay interval;
begin
  if p_job_id is null or p_lease_token is null or p_succeeded is null then
    raise exception 'Job, lease and outcome are required.' using errcode='22023';
  end if;
  if p_failure_code is not null and p_failure_code !~ '^[a-z0-9_]{1,48}$' then
    raise exception 'Failure code must be a safe machine-readable identifier.' using errcode='22023';
  end if;

  select * into v_job
  from public.learning_resource_processing_jobs
  where id=p_job_id and status='processing' and lease_token=p_lease_token
  for update;
  if not found then return false; end if;

  if p_succeeded then
    v_next_status:='completed';v_outcome:='succeeded';v_delay:=interval '0';
  elsif v_job.attempts>=v_job.max_attempts then
    v_next_status:='failed';v_outcome:='terminal_failure';v_delay:=interval '0';
  else
    v_next_status:='queued';v_outcome:='retryable_failure';
    v_delay:=make_interval(secs=>least(3600,(60 * power(2,greatest(0,v_job.attempts-1)))::integer));
  end if;

  update public.learning_resource_processing_attempts
    set finished_at=v_now,outcome=v_outcome,failure_code=case when p_succeeded then null else coalesce(p_failure_code,'processing_failed') end
  where job_id=v_job.id and attempt_number=v_job.attempts and finished_at is null;

  update public.learning_resource_processing_jobs
    set status=v_next_status,
        available_at=case when v_next_status='queued' then v_now+v_delay else available_at end,
        completed_at=case when v_next_status='completed' then v_now else null end,
        failure_code=case when p_succeeded then null else coalesce(p_failure_code,'processing_failed') end,
        locked_at=null,lease_expires_at=null,lease_token=null,updated_at=v_now
  where id=v_job.id;

  return true;
end;
$function$;

revoke all on function public.claim_learning_resource_processing_jobs(integer) from public,anon,authenticated;
revoke all on function public.finish_learning_resource_processing_job(uuid,uuid,boolean,text) from public,anon,authenticated;
grant execute on function public.claim_learning_resource_processing_jobs(integer) to service_role;
grant execute on function public.finish_learning_resource_processing_job(uuid,uuid,boolean,text) to service_role;

comment on table public.learning_resource_documents is 'Private extracted-document metadata; only trusted server-side processing can read or write it.';
comment on table public.learning_resource_chunks is 'Private page-aware extracted text and full-text search index; never directly exposed to browser clients.';
