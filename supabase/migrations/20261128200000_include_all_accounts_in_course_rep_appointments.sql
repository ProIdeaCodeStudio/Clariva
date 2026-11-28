-- Allow all linked Clariva accounts to be searched and appointed as course representatives.
-- Account roles are never modified by an appointment. Existing exclusion constraints
-- continue to prevent overlapping appointments for the same person or course.

drop function if exists public.admin_list_course_rep_candidates(text);
drop function if exists private.admin_list_course_rep_candidates_internal(text);

create function private.admin_list_course_rep_candidates_internal(
  p_search text default null
)
returns table (
  user_id uuid,
  display_name text,
  academic_level text,
  email_address text,
  is_self boolean,
  account_role text
)
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_tokens text[];
begin
  if auth.uid() is null or not private.is_clariva_admin_or_owner() then
    raise exception 'Administrator access required.' using errcode = '42501';
  end if;

  if public.password_reset_enforcement_enabled()
     and exists (
       select 1 from public.students s
       where s.user_id = (select auth.uid())
         and s.password_reset_required is true
     ) then
    raise exception 'Complete your required password reset before managing course-representative appointments.'
      using errcode = '42501';
  end if;

  v_tokens := case
    when nullif(btrim(coalesce(p_search, '')), '') is null then array[]::text[]
    else regexp_split_to_array(lower(btrim(p_search)), '[[:space:]]+')
  end;

  return query
  select
    s.user_id,
    coalesce(nullif(s."Name", ''), 'Clariva member')::text,
    s."Level"::text,
    coalesce(s."E-mail", '')::text,
    (s.user_id = (select auth.uid())),
    coalesce(nullif(lower(btrim(s."Role")), ''), 'unknown')::text
  from public.students s
  where s.user_id is not null
    and not exists (
      select 1
      from unnest(v_tokens) as token
      where token <> ''
        and not (
          lower(coalesce(s."Name", '')) like '%' || token || '%'
          or lower(coalesce(s."E-mail", '')) like '%' || token || '%'
          or lower(coalesce(s."Phone No.", '')) like '%' || token || '%'
        )
    )
  order by
    (s.user_id = (select auth.uid())) desc,
    s."Name" nulls last
  limit 100;
end;
$function$;

revoke all on function private.admin_list_course_rep_candidates_internal(text) from public, anon;
grant execute on function private.admin_list_course_rep_candidates_internal(text) to authenticated;

create function public.admin_list_course_rep_candidates(p_search text default null)
returns table (
  user_id uuid,
  display_name text,
  academic_level text,
  email_address text,
  is_self boolean,
  account_role text
)
language sql
set search_path = ''
as $function$
  select * from private.admin_list_course_rep_candidates_internal(p_search);
$function$;

revoke all on function public.admin_list_course_rep_candidates(text) from public, anon;
grant execute on function public.admin_list_course_rep_candidates(text) to authenticated;

create or replace function private.admin_create_course_rep_appointment_internal(
  p_student_user_id uuid,
  p_scope_level smallint,
  p_scope_department text,
  p_scope_course_code text,
  p_start_month smallint,
  p_start_year smallint,
  p_end_month smallint,
  p_end_year smallint,
  p_permissions text[]
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_appointment_id uuid;
  v_permissions text[] := coalesce(p_permissions, '{}'::text[]);
  v_course_code text := nullif(upper(btrim(coalesce(p_scope_course_code, ''))), '');
  v_role text;
  v_level text;
begin
  if auth.uid() is null or not private.is_clariva_admin_or_owner() then
    raise exception 'Administrator access required.' using errcode = '42501';
  end if;

  if public.password_reset_enforcement_enabled()
     and exists (
       select 1 from public.students s
       where s.user_id = (select auth.uid())
         and s.password_reset_required is true
     ) then
    raise exception 'Complete your required password reset before managing course-representative appointments.' using errcode = '42501';
  end if;

  if p_student_user_id is null then
    raise exception 'Select an account.' using errcode = '22023';
  end if;
  if p_scope_level is null or p_scope_level not in (100, 200, 300, 400, 500) then
    raise exception 'Select a valid academic level.' using errcode = '22023';
  end if;
  if length(btrim(coalesce(p_scope_department, ''))) not between 1 and 160 then
    raise exception 'Enter a department within the allowed length.' using errcode = '22023';
  end if;
  if v_course_code is null or length(v_course_code) > 40 then
    raise exception 'Enter the course code for this appointment.' using errcode = '22023';
  end if;
  if p_start_month is null or p_end_month is null
     or p_start_year is null or p_end_year is null
     or p_start_month not between 1 and 12
     or p_end_month not between 1 and 12
     or p_start_year not between 2020 and 2200
     or p_end_year not between 2020 and 2200
     or row(p_start_year, p_start_month) > row(p_end_year, p_end_month) then
    raise exception 'Choose a valid appointment term. The end month cannot be earlier than the start month.' using errcode = '22023';
  end if;
  if cardinality(v_permissions) = 0
     or not (v_permissions <@ array['resource_upload', 'resource_update']::text[]) then
    raise exception 'Select at least one valid appointment permission.' using errcode = '22023';
  end if;

  select lower(coalesce(s."Role", '')), s."Level"
    into v_role, v_level
  from public.students s
  where s.user_id = p_student_user_id;

  if not found then
    raise exception 'The selected account could not be found.' using errcode = '22023';
  end if;

  if v_role in ('admin', 'owner') then
    -- Admin/owner accounts can be appointed for scoped testing or delegation.
    -- Their existing account role and global permissions remain unchanged.
    null;
  elsif v_role = 'student' and v_level = p_scope_level::text then
    null;
  else
    raise exception 'Select an account with an eligible Clariva role and matching student academic level.' using errcode = '22023';
  end if;

  insert into public.course_rep_appointments (
    student_user_id, scope_level, scope_department, scope_course_code,
    start_month, start_year, end_month, end_year, permissions, appointed_by
  )
  values (
    p_student_user_id, p_scope_level, btrim(p_scope_department), v_course_code,
    p_start_month, p_start_year, p_end_month, p_end_year, v_permissions,
    (select auth.uid())
  )
  returning id into v_appointment_id;

  return v_appointment_id;
exception
  when exclusion_violation then
    raise exception 'This appointment conflicts with an existing appointment. A person can represent only one course at a time, and a course can have only one representative at a time.' using errcode = '23505';
end;
$function$;

notify pgrst, 'reload schema';
