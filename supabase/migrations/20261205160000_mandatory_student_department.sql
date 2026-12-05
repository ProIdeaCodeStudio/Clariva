-- Require a verified department value for every Clariva profile.
-- Existing accounts are prompted on their next online dashboard visit; new accounts
-- provide it during registration and the auth trigger stores it in the profile.

alter table public.students
  add column if not exists department text;

alter table public.students
  drop constraint if exists students_department_length_check;

alter table public.students
  add constraint students_department_length_check
  check (department is null or char_length(pg_catalog.btrim(department)) between 2 and 120);

create or replace function private.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  profile_name text;
  profile_phone text;
  profile_level text;
  profile_department text;
begin
  profile_name := nullif(pg_catalog.btrim(coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name', '')), '');
  profile_phone := nullif(pg_catalog.btrim(coalesce(new.raw_user_meta_data ->> 'phone', '')), '');
  profile_level := case
    when new.raw_user_meta_data ->> 'level' in ('100', '200') then new.raw_user_meta_data ->> 'level'
    else null
  end;
  profile_department := nullif(pg_catalog.btrim(coalesce(new.raw_user_meta_data ->> 'department', '')), '');

  insert into public.students (
    user_id, "Name", "E-mail", "Phone No.", "Level", "Role", "Verified",
    academic_level_confirmed_at, department
  )
  values (
    new.id, profile_name, new.email, profile_phone, profile_level, 'student',
    new.email_confirmed_at is not null, null, profile_department
  )
  on conflict (user_id) do nothing;
  return new;
end;
$function$;

create or replace function private.update_my_department(p_department text)
returns text
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user_id uuid := (select auth.uid());
  v_department text := nullif(pg_catalog.btrim(coalesce(p_department, '')), '');
  v_role text;
begin
  if v_user_id is null then
    raise exception 'Authentication required.' using errcode = '42501';
  end if;

  if v_department is null or pg_catalog.char_length(v_department) not between 2 and 120 then
    raise exception 'Enter a department name between 2 and 120 characters.' using errcode = '22023';
  end if;

  select pg_catalog.lower(coalesce(s."Role", ''))
    into v_role
    from public.students s
   where s.user_id = v_user_id
   for update;

  if not found or v_role not in ('student', 'admin', 'owner') then
    raise exception 'Your Clariva account profile could not be found.' using errcode = 'P0002';
  end if;

  update public.students
     set department = v_department
   where user_id = v_user_id;

  return v_department;
end;
$function$;

revoke all on function private.update_my_department(text) from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.update_my_department(text) to authenticated;

create or replace function public.update_my_department(p_department text)
returns text
language sql
security invoker
set search_path = pg_catalog, public, private
as $function$
  select private.update_my_department(p_department);
$function$;

revoke all on function public.update_my_department(text) from public, anon;
grant execute on function public.update_my_department(text) to authenticated;
