-- Keep the exposed academic-details RPC as SECURITY INVOKER.
-- The narrowly scoped SECURITY DEFINER implementation lives in the private schema.
create or replace function private.update_my_academic_details(
  p_level text,
  p_start_month smallint,
  p_start_year smallint,
  p_expected_completion_month smallint,
  p_expected_completion_year smallint
)
returns timestamptz
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user_id uuid := (select auth.uid());
  v_role text;
  v_old_level text;
  v_old_start_month smallint;
  v_old_start_year smallint;
  v_old_completion_month smallint;
  v_old_completion_year smallint;
  v_old_confirmed_at timestamptz;
  v_changed_at timestamptz := pg_catalog.now();
begin
  if v_user_id is null then
    raise exception 'Authentication required.' using errcode = '42501';
  end if;

  if public.password_reset_enforcement_enabled()
     and exists (
       select 1 from public.students s
       where s.user_id = v_user_id
         and s.password_reset_required is true
     ) then
    raise exception 'Complete your required password reset before changing your academic details.' using errcode = '42501';
  end if;

  if p_level is null or p_level not in ('100', '200', '300', '400', '500') then
    raise exception 'Select a valid academic level.' using errcode = '22023';
  end if;
  if p_start_month is null or p_expected_completion_month is null
     or p_start_year is null or p_expected_completion_year is null
     or p_start_month not between 1 and 12 or p_expected_completion_month not between 1 and 12
     or p_start_year not between 2000 and 2200 or p_expected_completion_year not between 2000 and 2200 then
    raise exception 'Enter valid start and expected completion month/year values.' using errcode = '22023';
  end if;
  if row(p_start_year, p_start_month) > row(p_expected_completion_year, p_expected_completion_month) then
    raise exception 'Expected completion cannot be earlier than the level start date.' using errcode = '22023';
  end if;

  select lower(coalesce(s."Role", '')), s."Level"::text,
         s.academic_level_started_month, s.academic_level_started_year,
         s.expected_level_completion_month, s.expected_level_completion_year,
         s.academic_level_confirmed_at
    into v_role, v_old_level, v_old_start_month, v_old_start_year,
         v_old_completion_month, v_old_completion_year, v_old_confirmed_at
    from public.students s
   where s.user_id = v_user_id
   for update;

  if not found or v_role not in ('student', 'admin', 'owner') then
    raise exception 'Your Clariva account profile could not be found.' using errcode = 'P0002';
  end if;
  if v_role = 'student' and v_old_confirmed_at is null then
    raise exception 'Complete your initial academic profile confirmation before editing these details.' using errcode = '23505';
  end if;

  if v_old_level is distinct from p_level
     or v_old_start_month is distinct from p_start_month
     or v_old_start_year is distinct from p_start_year
     or v_old_completion_month is distinct from p_expected_completion_month
     or v_old_completion_year is distinct from p_expected_completion_year then

    -- The existing BEFORE UPDATE trigger resets confirmation/timeline and revokes
    -- all unrevoked course-representative appointments when the academic level changes.
    update public.students s
       set "Level" = p_level
     where s.user_id = v_user_id
       and s."Level" is distinct from p_level;

    update public.students s
       set academic_level_started_month = p_start_month,
           academic_level_started_year = p_start_year,
           expected_level_completion_month = p_expected_completion_month,
           expected_level_completion_year = p_expected_completion_year,
           academic_level_confirmed_at = case
             when v_role = 'student' then v_changed_at
             else v_old_confirmed_at
           end
     where s.user_id = v_user_id;

    insert into private.academic_level_change_log (
      user_id, changed_by, previous_level, new_level,
      previous_start_month, previous_start_year,
      previous_completion_month, previous_completion_year,
      new_start_month, new_start_year, new_completion_month, new_completion_year,
      changed_at
    ) values (
      v_user_id, v_user_id, v_old_level, p_level,
      v_old_start_month, v_old_start_year,
      v_old_completion_month, v_old_completion_year,
      p_start_month, p_start_year, p_expected_completion_month, p_expected_completion_year,
      v_changed_at
    );
  end if;

  return v_changed_at;
end;
$function$;

revoke all on function private.update_my_academic_details(text, smallint, smallint, smallint, smallint) from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.update_my_academic_details(text, smallint, smallint, smallint, smallint) to authenticated;

create or replace function public.update_my_academic_details(
  p_level text,
  p_start_month smallint,
  p_start_year smallint,
  p_expected_completion_month smallint,
  p_expected_completion_year smallint
)
returns timestamptz
language sql
security invoker
set search_path = pg_catalog, public, private
as $function$
  select private.update_my_academic_details(
    p_level, p_start_month, p_start_year,
    p_expected_completion_month, p_expected_completion_year
  );
$function$;

revoke all on function public.update_my_academic_details(text, smallint, smallint, smallint, smallint) from public, anon;
grant execute on function public.update_my_academic_details(text, smallint, smallint, smallint, smallint) to authenticated;
