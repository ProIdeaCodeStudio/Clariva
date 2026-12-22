-- Atomic finalization for the Clariva PDF extraction worker.
-- These RPCs are service-role only; browser roles never receive extracted content.

create or replace function public.complete_learning_resource_extraction(
  p_job_id uuid,
  p_lease_token uuid,
  p_document jsonb,
  p_chunks jsonb
)
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public
as $function$
declare
  v_job public.learning_resource_processing_jobs%rowtype;
  v_resource public."Resources"%rowtype;
  v_document_id uuid;
  v_now timestamptz := clock_timestamp();
  v_chunk_count integer;
begin
  if p_job_id is null or p_lease_token is null
     or jsonb_typeof(p_document) <> 'object'
     or jsonb_typeof(p_chunks) <> 'array' then
    raise exception 'Invalid extraction completion payload.' using errcode='22023';
  end if;

  select * into v_job
  from public.learning_resource_processing_jobs
  where id = p_job_id and status = 'processing' and lease_token = p_lease_token
  for update;
  if not found then return false; end if;

  select * into v_resource from public."Resources" where id = v_job.resource_id;
  if not found then
    raise exception 'Source resource no longer exists.' using errcode='P0002';
  end if;

  if p_document->>'source_file_path' is distinct from v_resource.file_url then
    raise exception 'Source path changed during extraction.' using errcode='22023';
  end if;

  if p_document->>'source_version_key' is not null
     and p_document->>'source_version_key' <> v_job.source_version_key then
    raise exception 'Source version mismatch.' using errcode='22023';
  end if;
  if coalesce(p_document->>'content_sha256','') !~ '^[0-9a-f]{64}$'
     or coalesce(p_document->>'parser_name','') <> 'pdfjs-dist'
     or coalesce(p_document->>'parser_version','') <> '4.10.38'
     or coalesce((p_document->>'page_count')::integer,0) < 1
     or coalesce((p_document->>'extracted_character_count')::bigint,0) < 1
     or coalesce((p_document->>'source_file_size')::bigint,0) < 1
     or coalesce((p_document->>'source_file_size')::bigint,0) > 52428800 then
    raise exception 'Extraction metadata is invalid.' using errcode='22023';
  end if;

  v_chunk_count := jsonb_array_length(p_chunks);
  if v_chunk_count < 1 or v_chunk_count > 500 then
    raise exception 'Chunk count is outside the permitted range.' using errcode='22023';
  end if;
  if exists (
    select 1 from jsonb_to_recordset(p_chunks) as c(
      chunk_index integer, content text, page_start integer, page_end integer, content_sha256 text
    )
    where c.chunk_index is null or c.chunk_index < 0
       or c.content is null or length(btrim(c.content)) = 0 or length(c.content) > 6000
       or c.page_start is null or c.page_start < 1
       or c.page_end is null or c.page_end < c.page_start
       or c.page_end > coalesce((p_document->>'page_count')::integer,0)
       or coalesce(c.content_sha256,'') !~ '^[0-9a-f]{64}$'
  ) then
    raise exception 'One or more extracted chunks are invalid.' using errcode='22023';
  end if;
  if (select count(distinct c.chunk_index) from jsonb_to_recordset(p_chunks) as c(
      chunk_index integer, content text, page_start integer, page_end integer, content_sha256 text
    )) <> v_chunk_count then
    raise exception 'Chunk indexes must be unique.' using errcode='22023';
  end if;

  insert into public.learning_resource_documents(
    resource_id,source_version_key,source_file_path,source_file_name,source_file_size,
    content_sha256,parser_name,parser_version,processing_status,page_count,
    extracted_character_count,queued_at,processing_started_at,processed_at,updated_at
  ) values (
    v_job.resource_id,v_job.source_version_key,v_resource.file_url,
    nullif(p_document->>'source_file_name',''),
    (p_document->>'source_file_size')::bigint,
    p_document->>'content_sha256',p_document->>'parser_name',p_document->>'parser_version',
    'processing',(p_document->>'page_count')::integer,
    (p_document->>'extracted_character_count')::bigint,v_job.created_at,v_job.locked_at,null,v_now
  )
  on conflict(resource_id,source_version_key) do update set
    source_file_path=excluded.source_file_path,
    source_file_name=excluded.source_file_name,
    source_file_size=excluded.source_file_size,
    content_sha256=excluded.content_sha256,
    parser_name=excluded.parser_name,
    parser_version=excluded.parser_version,
    processing_status='processing',
    page_count=excluded.page_count,
    extracted_character_count=excluded.extracted_character_count,
    processing_started_at=v_job.locked_at,
    processed_at=null,
    failure_code=null,
    updated_at=v_now
  returning id into v_document_id;

  delete from public.learning_resource_chunks where document_id=v_document_id;

  insert into public.learning_resource_chunks(
    document_id,resource_id,course_code,course_title,department,level,semester,
    page_start,page_end,chunk_index,content,content_sha256
  )
  select v_document_id,v_job.resource_id,v_resource.course_code,v_resource.course_title,
         v_resource.department,v_resource.level,v_resource.semester,
         c.page_start,c.page_end,c.chunk_index,c.content,c.content_sha256
  from jsonb_to_recordset(p_chunks) as c(
    chunk_index integer, content text, page_start integer, page_end integer, content_sha256 text
  )
  order by c.chunk_index;

  update public.learning_resource_documents
    set processing_status='completed',processed_at=v_now,updated_at=v_now
  where id=v_document_id;

  update public.learning_resource_processing_attempts
    set finished_at=v_now,outcome='succeeded',failure_code=null
  where job_id=v_job.id and attempt_number=v_job.attempts and finished_at is null;

  update public.learning_resource_processing_jobs
    set status='completed',completed_at=v_now,failure_code=null,
        locked_at=null,lease_expires_at=null,lease_token=null,updated_at=v_now
  where id=v_job.id;

  return true;
end;
$function$;

create or replace function public.fail_learning_resource_extraction(
  p_job_id uuid,
  p_lease_token uuid,
  p_failure_code text,
  p_retryable boolean,
  p_document_status text,
  p_document jsonb
)
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public
as $function$
declare
  v_job public.learning_resource_processing_jobs%rowtype;
  v_resource public."Resources"%rowtype;
  v_now timestamptz := clock_timestamp();
  v_next_status text;
  v_outcome text;
  v_document_status text;
  v_delay interval := interval '0';
begin
  if p_job_id is null or p_lease_token is null or p_retryable is null
     or p_failure_code !~ '^[a-z0-9_]{1,48}$'
     or p_document_status is null
     or p_document_status not in ('failed','needs_ocr')
     or jsonb_typeof(p_document) <> 'object' then
    raise exception 'Invalid extraction failure payload.' using errcode='22023';
  end if;

  select * into v_job
  from public.learning_resource_processing_jobs
  where id=p_job_id and status='processing' and lease_token=p_lease_token
  for update;
  if not found then return false; end if;

  select * into v_resource from public."Resources" where id=v_job.resource_id;
  if not found then
    raise exception 'Source resource no longer exists.' using errcode='P0002';
  end if;
  if p_document->>'source_file_path' is distinct from v_resource.file_url then
    raise exception 'Source path changed during extraction.' using errcode='22023';
  end if;

  if p_retryable and v_job.attempts < v_job.max_attempts then
    v_next_status := 'queued';
    v_outcome := 'retryable_failure';
    v_document_status := 'queued';
    v_delay := make_interval(secs=>least(3600,(60 * power(2,greatest(0,v_job.attempts-1)))::integer));
  else
    v_next_status := 'failed';
    v_outcome := 'terminal_failure';
    v_document_status := p_document_status;
  end if;

  insert into public.learning_resource_documents(
    resource_id,source_version_key,source_file_path,source_file_name,source_file_size,
    content_sha256,parser_name,parser_version,processing_status,page_count,
    extracted_character_count,queued_at,processing_started_at,processed_at,
    failure_code,updated_at
  ) values (
    v_job.resource_id,v_job.source_version_key,v_resource.file_url,
    nullif(p_document->>'source_file_name',''),
    nullif(p_document->>'source_file_size','')::bigint,
    nullif(p_document->>'content_sha256',''),
    nullif(p_document->>'parser_name',''),nullif(p_document->>'parser_version',''),
    v_document_status,nullif(p_document->>'page_count','')::integer,
    nullif(p_document->>'extracted_character_count','')::bigint,
    v_job.created_at,v_job.locked_at,null,p_failure_code,v_now
  )
  on conflict(resource_id,source_version_key) do update set
    source_file_path=excluded.source_file_path,
    source_file_name=excluded.source_file_name,
    source_file_size=excluded.source_file_size,
    content_sha256=coalesce(excluded.content_sha256,public.learning_resource_documents.content_sha256),
    parser_name=coalesce(excluded.parser_name,public.learning_resource_documents.parser_name),
    parser_version=coalesce(excluded.parser_version,public.learning_resource_documents.parser_version),
    processing_status=excluded.processing_status,
    page_count=coalesce(excluded.page_count,public.learning_resource_documents.page_count),
    extracted_character_count=coalesce(excluded.extracted_character_count,public.learning_resource_documents.extracted_character_count),
    processed_at=null,failure_code=excluded.failure_code,updated_at=v_now;

  update public.learning_resource_processing_attempts
    set finished_at=v_now,outcome=v_outcome,failure_code=p_failure_code
  where job_id=v_job.id and attempt_number=v_job.attempts and finished_at is null;

  update public.learning_resource_processing_jobs
    set status=v_next_status,available_at=case when v_next_status='queued' then v_now+v_delay else available_at end,
        completed_at=null,failure_code=p_failure_code,locked_at=null,
        lease_expires_at=null,lease_token=null,updated_at=v_now
  where id=v_job.id;

  return true;
end;
$function$;

revoke all on function public.complete_learning_resource_extraction(uuid,uuid,jsonb,jsonb) from public,anon,authenticated;
revoke all on function public.fail_learning_resource_extraction(uuid,uuid,text,boolean,text,jsonb) from public,anon,authenticated;
grant execute on function public.complete_learning_resource_extraction(uuid,uuid,jsonb,jsonb) to service_role;
grant execute on function public.fail_learning_resource_extraction(uuid,uuid,text,boolean,text,jsonb) to service_role;

comment on function public.complete_learning_resource_extraction(uuid,uuid,jsonb,jsonb) is
  'Atomically commits page-aware extracted chunks and completes the currently leased resource job; service_role only.';
comment on function public.fail_learning_resource_extraction(uuid,uuid,text,boolean,text,jsonb) is
  'Records a safe extraction failure and retry state under the current lease; service_role only.';

  ) then
    raise exception 'One or more extracted chunks are invalid.' using errcode='22023';
  end if;
  if (select count(distinct c.chunk_index) from jsonb_to_recordset(p_chunks) as c(
      chunk_index integer, content text, page_start integer, page_end integer, content_sha256 text
    )) <> v_chunk_count then
    raise exception 'Chunk indexes must be unique.' using errcode='22023';
  end if;

  insert into public.learning_resource_documents(
    resource_id,source_version_key,source_file_path,source_file_name,source_file_size,
    content_sha256,parser_name,parser_version,processing_status,page_count,
    extracted_character_count,queued_at,processing_started_at,processed_at,updated_at
  ) values (
    v_job.resource_id,v_job.source_version_key,v_resource.file_url,
    nullif(p_document->>'source_file_name',''),
    (p_document->>'source_file_size')::bigint,
    p_document->>'content_sha256',p_document->>'parser_name',p_document->>'parser_version',
    'processing',(p_document->>'page_count')::integer,
    (p_document->>'extracted_character_count')::bigint,v_job.created_at,v_job.locked_at,null,v_now
  )
  on conflict(resource_id,source_version_key) do update set
    source_file_path=excluded.source_file_path,
    source_file_name=excluded.source_file_name,
    source_file_size=excluded.source_file_size,
    content_sha256=excluded.content_sha256,
    parser_name=excluded.parser_name,
    parser_version=excluded.parser_version,
    processing_status='processing',
    page_count=excluded.page_count,
    extracted_character_count=excluded.extracted_character_count,
    processing_started_at=v_job.locked_at,
    processed_at=null,
    failure_code=null,
    updated_at=v_now
  returning id into v_document_id;

  delete from public.learning_resource_chunks where document_id=v_document_id;

  insert into public.learning_resource_chunks(
    document_id,resource_id,course_code,course_title,department,level,semester,
    page_start,page_end,chunk_index,content,content_sha256
  )
  select v_document_id,v_job.resource_id,v_resource.course_code,v_resource.course_title,
         v_resource.department,v_resource.level,v_resource.semester,
         c.page_start,c.page_end,c.chunk_index,c.content,c.content_sha256
  from jsonb_to_recordset(p_chunks) as c(
    chunk_index integer, content text, page_start integer, page_end integer, content_sha256 text
  )
  order by c.chunk_index;

  update public.learning_resource_documents
    set processing_status='completed',processed_at=v_now,updated_at=v_now
  where id=v_document_id;

  update public.learning_resource_processing_attempts
    set finished_at=v_now,outcome='succeeded',failure_code=null
  where job_id=v_job.id and attempt_number=v_job.attempts and finished_at is null;

  update public.learning_resource_processing_jobs
    set status='completed',completed_at=v_now,failure_code=null,
        locked_at=null,lease_expires_at=null,lease_token=null,updated_at=v_now
  where id=v_job.id;

  return true;
end;
$function$;

create or replace function public.fail_learning_resource_extraction(
  p_job_id uuid,
  p_lease_token uuid,
  p_failure_code text,
  p_retryable boolean,
  p_document_status text,
  p_document jsonb
)
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public
as $function$
declare
  v_job public.learning_resource_processing_jobs%rowtype;
  v_resource public."Resources"%rowtype;
  v_now timestamptz := clock_timestamp();
  v_next_status text;
  v_outcome text;
  v_document_status text;
  v_delay interval := interval '0';
begin
  if p_job_id is null or p_lease_token is null or p_retryable is null
     or p_failure_code !~ '^[a-z0-9_]{1,48}$'
     or p_document_status not in ('failed','needs_ocr')
     or jsonb_typeof(p_document) <> 'object' then
    raise exception 'Invalid extraction failure payload.' using errcode='22023';
  end if;

  select * into v_job
  from public.learning_resource_processing_jobs
  where id=p_job_id and status='processing' and lease_token=p_lease_token
  for update;
  if not found then return false; end if;

  select * into v_resource from public."Resources" where id=v_job.resource_id;
  if not found then
    raise exception 'Source resource no longer exists.' using errcode='P0002';
  end if;
  if p_document->>'source_file_path' is distinct from v_resource.file_url then
    raise exception 'Source path changed during extraction.' using errcode='22023';
  end if;

  if p_retryable and v_job.attempts < v_job.max_attempts then
    v_next_status := 'queued';
    v_outcome := 'retryable_failure';
    v_document_status := 'queued';
    v_delay := make_interval(secs=>least(3600,(60 * power(2,greatest(0,v_job.attempts-1)))::integer));
  else
    v_next_status := 'failed';
    v_outcome := 'terminal_failure';
    v_document_status := p_document_status;
  end if;

  insert into public.learning_resource_documents(
    resource_id,source_version_key,source_file_path,source_file_name,source_file_size,
    content_sha256,parser_name,parser_version,processing_status,page_count,
    extracted_character_count,queued_at,processing_started_at,processed_at,
    failure_code,updated_at
  ) values (
    v_job.resource_id,v_job.source_version_key,v_resource.file_url,
    nullif(p_document->>'source_file_name',''),
    nullif(p_document->>'source_file_size','')::bigint,
    nullif(p_document->>'content_sha256',''),
    nullif(p_document->>'parser_name',''),nullif(p_document->>'parser_version',''),
    v_document_status,nullif(p_document->>'page_count','')::integer,
    nullif(p_document->>'extracted_character_count','')::bigint,
    v_job.created_at,v_job.locked_at,null,p_failure_code,v_now
  )
  on conflict(resource_id,source_version_key) do update set
    source_file_path=excluded.source_file_path,
    source_file_name=excluded.source_file_name,
    source_file_size=excluded.source_file_size,
    content_sha256=coalesce(excluded.content_sha256,public.learning_resource_documents.content_sha256),
    parser_name=coalesce(excluded.parser_name,public.learning_resource_documents.parser_name),
    parser_version=coalesce(excluded.parser_version,public.learning_resource_documents.parser_version),
    processing_status=excluded.processing_status,
    page_count=coalesce(excluded.page_count,public.learning_resource_documents.page_count),
    extracted_character_count=coalesce(excluded.extracted_character_count,public.learning_resource_documents.extracted_character_count),
    processed_at=null,failure_code=excluded.failure_code,updated_at=v_now;

  update public.learning_resource_processing_attempts
    set finished_at=v_now,outcome=v_outcome,failure_code=p_failure_code
  where job_id=v_job.id and attempt_number=v_job.attempts and finished_at is null;

  update public.learning_resource_processing_jobs
    set status=v_next_status,available_at=case when v_next_status='queued' then v_now+v_delay else available_at end,
        completed_at=null,failure_code=p_failure_code,locked_at=null,
        lease_expires_at=null,lease_token=null,updated_at=v_now
  where id=v_job.id;

  return true;
end;
$function$;

revoke all on function public.complete_learning_resource_extraction(uuid,uuid,jsonb,jsonb) from public,anon,authenticated;
revoke all on function public.fail_learning_resource_extraction(uuid,uuid,text,boolean,text,jsonb) from public,anon,authenticated;
grant execute on function public.complete_learning_resource_extraction(uuid,uuid,jsonb,jsonb) to service_role;
grant execute on function public.fail_learning_resource_extraction(uuid,uuid,text,boolean,text,jsonb) to service_role;

comment on function public.complete_learning_resource_extraction(uuid,uuid,jsonb,jsonb) is
  'Atomically commits page-aware extracted chunks and completes the currently leased resource job; service_role only.';
comment on function public.fail_learning_resource_extraction(uuid,uuid,text,boolean,text,jsonb) is
  'Records a safe extraction failure and retry state under the current lease; service_role only.';
