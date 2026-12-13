-- Narrow owner-only reporting over the private extraction job ledger.
create or replace function private.is_verified_clariva_owner()
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public, auth
as $function$
  select exists (
    select 1 from public.students s
    where s.user_id=(select auth.uid())
      and s."Verified" is true
      and lower(coalesce(s."Role",''))='owner'
      and s.password_reset_required is false
  );
$function$;
revoke all on function private.is_verified_clariva_owner() from public,anon,authenticated;

create or replace function public.owner_learning_extraction_overview()
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, private
as $function$
declare
  v_result jsonb;
begin
  if not private.is_verified_clariva_owner() then
    raise exception 'Verified owner access required' using errcode='42501';
  end if;

  select jsonb_build_object(
    'completed_total',count(*) filter (where j.status='completed'),
    'completed_first_attempt',count(*) filter (where j.status='completed' and j.attempts=1),
    'completed_after_retry',count(*) filter (where j.status='completed' and j.attempts>1),
    'failed_after_retries',count(*) filter (where j.status='failed' and j.attempts>=j.max_attempts),
    'queued_or_processing',count(*) filter (where j.status in ('queued','processing')),
    'recent_activity',coalesce((
      select jsonb_agg(jsonb_build_object(
        'resource_title',coalesce(r.title,r.file_name,'Untitled resource'),
        'file_name',r.file_name,
        'processing_status',j2.status,
        'attempt_count',j2.attempts,
        'updated_at',j2.updated_at,
        'created_at',j2.created_at,
        'processed_at',j2.completed_at
      ) order by j2.updated_at desc)
      from (
        select * from public.learning_resource_processing_jobs
        order by updated_at desc limit 20
      ) j2
      join public."Resources" r on r.id=j2.resource_id
    ),'[]'::jsonb)
  ) into v_result
  from public.learning_resource_processing_jobs j;

  return coalesce(v_result,'{}'::jsonb);
end;
$function$;

revoke all on function public.owner_learning_extraction_overview() from public,anon;
grant execute on function public.owner_learning_extraction_overview() to authenticated;

comment on function public.owner_learning_extraction_overview() is
  'Returns aggregate extraction outcomes and limited recent resource metadata to verified Clariva owners only; never returns extracted text or Storage paths.';
