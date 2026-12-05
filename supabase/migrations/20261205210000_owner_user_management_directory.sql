-- Owner-only compact account directory and on-demand account detail view.
-- Course representative status is derived from a current, non-revoked appointment;
-- it is not an account role.

create or replace function private.owner_list_accounts_directory()
returns table (
  user_id uuid,
  full_name text,
  role text,
  verified boolean,
  has_course_rep_appointment boolean
)
language plpgsql
security definer
set search_path = pg_catalog, public, private, auth
as $function$
begin
  if not exists (
    select 1
    from public.students s
    where s.user_id = (select auth.uid())
      and s."Verified" is true
      and lower(coalesce(s."Role", '')) = 'owner'
  ) then
    raise exception 'Owner access required' using errcode = '42501';
  end if;

  return query
  select
    s.user_id,
    coalesce(s."Name", ''),
    lower(coalesce(s."Role", 'student')),
    coalesce(s."Verified", false),
    exists (
      select 1
      from public.course_rep_appointments a
      where a.student_user_id = s.user_id
        and a.revoked_at is null
        and (a.start_year * 12 + a.start_month) <=
            (extract(year from current_date)::integer * 12 + extract(month from current_date)::integer)
        and (a.end_year * 12 + a.end_month) >=
            (extract(year from current_date)::integer * 12 + extract(month from current_date)::integer)
    )
  from public.students s
  order by lower(coalesce(s."Name", '')), s.created_at desc;
end;
$function$;

create or replace function public.owner_list_accounts_directory()
returns table (
  user_id uuid,
  full_name text,
  role text,
  verified boolean,
  has_course_rep_appointment boolean
)
language sql
security invoker
set search_path = pg_catalog, public, private
as $function$
  select * from private.owner_list_accounts_directory();
$function$;

revoke all on function private.owner_list_accounts_directory() from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.owner_list_accounts_directory() to authenticated;
revoke all on function public.owner_list_accounts_directory() from public, anon;
grant execute on function public.owner_list_accounts_directory() to authenticated;

create or replace function private.owner_get_account_details(target_user_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, private, auth
as $function$
declare
  result jsonb;
begin
  if not exists (
    select 1
    from public.students owner_profile
    where owner_profile.user_id = (select auth.uid())
      and owner_profile."Verified" is true
      and lower(coalesce(owner_profile."Role", '')) = 'owner'
  ) then
    raise exception 'Owner access required' using errcode = '42501';
  end if;

  select jsonb_build_object(
    'user_id', s.user_id,
    'full_name', s."Name",
    'email', s."E-mail",
    'phone', s."Phone No.",
    'role', lower(coalesce(s."Role", 'student')),
    'verified', coalesce(s."Verified", false),
    'level', s."Level",
    'department', s.department,
    'created_at', s.created_at,
    'last_login_at', (
      select max(ds.last_dashboard_login_at)
      from private.clariva_dashboard_sessions ds
      where ds.user_id = s.user_id
    ),
    'last_auth_sign_in_at', au.last_sign_in_at,
    'academic_level_confirmed_at', s.academic_level_confirmed_at,
    'academic_level_started_month', s.academic_level_started_month,
    'academic_level_started_year', s.academic_level_started_year,
    'expected_level_completion_month', s.expected_level_completion_month,
    'expected_level_completion_year', s.expected_level_completion_year,
    'course_rep_appointments', coalesce((
      select jsonb_agg(jsonb_build_object(
        'level', a.scope_level,
        'department', a.scope_department,
        'course_code', a.scope_course_code,
        'start_month', a.start_month,
        'start_year', a.start_year,
        'end_month', a.end_month,
        'end_year', a.end_year,
        'created_at', a.created_at,
        'revoked_at', a.revoked_at,
        'revoke_reason', a.revoke_reason
      ) order by a.created_at desc)
      from public.course_rep_appointments a
      where a.student_user_id = s.user_id
    ), '[]'::jsonb)
  )
  into result
  from public.students s
  left join auth.users au on au.id = s.user_id
  where s.user_id = target_user_id;

  if result is null then
    raise exception 'Account not found' using errcode = 'P0002';
  end if;

  return result;
end;
$function$;

create or replace function public.owner_get_account_details(target_user_id uuid)
returns jsonb
language sql
security invoker
set search_path = pg_catalog, public, private
as $function$
  select private.owner_get_account_details(target_user_id);
$function$;

revoke all on function private.owner_get_account_details(uuid) from public, anon;
grant execute on function private.owner_get_account_details(uuid) to authenticated;
revoke all on function public.owner_get_account_details(uuid) from public, anon;
grant execute on function public.owner_get_account_details(uuid) to authenticated;
