-- Clariva course-representative uniqueness, self-appointment, searchable candidates,
-- distinct student-verification notifications, and course-rep dashboard access.

create extension if not exists btree_gist with schema extensions;
set search_path = public, extensions;

-- Appointments may be renewed after their term, but overlapping terms are not allowed:
-- one person cannot represent multiple courses simultaneously, and a course cannot
-- have multiple representatives simultaneously.
alter table public.course_rep_appointments
  add constraint course_rep_one_active_assignment_per_user
  exclude using gist (
    student_user_id with =,
    (daterange(
      make_date(start_year, start_month, 1),
      (make_date(end_year, end_month, 1) + interval '1 month')::date,
      '[)'
    )) with &&
  ) where (revoked_at is null);

alter table public.course_rep_appointments
  add constraint course_rep_one_active_rep_per_course
  exclude using gist (
    scope_level with =,
    (lower(btrim(scope_department))) with =,
    (upper(btrim(scope_course_code))) with =,
    (daterange(
      make_date(start_year, start_month, 1),
      (make_date(end_year, end_month, 1) + interval '1 month')::date,
      '[)'
    )) with &&
  ) where (revoked_at is null);

-- Every appointment must identify a specific course. Existing appointment history
-- is retained; new appointments cannot use the old department-wide wildcard.
alter table public.course_rep_appointments
  drop constraint if exists course_rep_scope_text;
alter table public.course_rep_appointments
  add constraint course_rep_scope_text check (
    length(btrim(scope_department)) between 1 and 160
    and length(btrim(coalesce(scope_course_code, ''))) between 1 and 40
  );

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

  if p_student_user_id = (select auth.uid()) and v_role in ('admin', 'owner') then
    -- The signed-in administrator/owner may appoint their own account to test
    -- the actual course-representative dashboard without changing their role.
    null;
  elsif v_role = 'student' and v_level = p_scope_level::text then
    null;
  else
    raise exception 'Select a student at the chosen academic level, or appoint your own administrator/owner account.' using errcode = '22023';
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

drop function if exists public.admin_list_course_rep_candidates(text);
drop function if exists private.admin_list_course_rep_candidates_internal(text);

create function private.admin_list_course_rep_candidates_internal(p_search text default null)
returns table (
  user_id uuid,
  display_name text,
  academic_level text,
  email_address text,
  is_self boolean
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
    raise exception 'Complete your required password reset before managing course-representative appointments.' using errcode = '42501';
  end if;

  v_tokens := case
    when nullif(btrim(coalesce(p_search, '')), '') is null then array[]::text[]
    else regexp_split_to_array(lower(btrim(p_search)), '\s+')
  end;

  return query
  select s.user_id,
         coalesce(nullif(s."Name", ''), 'Clariva member')::text,
         s."Level"::text,
         coalesce(s."E-mail", '')::text,
         (s.user_id = (select auth.uid()) and lower(coalesce(s."Role", '')) in ('admin','owner'))
  from public.students s
  where s.user_id is not null
    and (
      (lower(coalesce(s."Role", '')) = 'student' and s."Level" in ('100','200','300','400','500'))
      or (s.user_id = (select auth.uid()) and lower(coalesce(s."Role", '')) in ('admin','owner'))
    )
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
  order by (s.user_id = (select auth.uid())) desc, s."Name" nulls last
  limit 100;
end;
$function$;

drop function if exists public.admin_list_course_rep_candidates(text);
create function public.admin_list_course_rep_candidates(p_search text default null)
returns table (
  user_id uuid,
  display_name text,
  academic_level text,
  email_address text,
  is_self boolean
)
language sql
security invoker
set search_path = ''
as $function$
  select * from private.admin_list_course_rep_candidates_internal(p_search);
$function$;

revoke all on function private.admin_list_course_rep_candidates_internal(text) from public, anon;
grant execute on function private.admin_list_course_rep_candidates_internal(text) to authenticated;
revoke all on function public.admin_list_course_rep_candidates(text) from public, anon;
grant execute on function public.admin_list_course_rep_candidates(text) to authenticated;

create or replace function private.notify_course_rep_appointed()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
  insert into public.notifications (
    user_id, event_type, title, message, destination, metadata
  )
  values (
    new.student_user_id,
    'course_rep_appointed',
    'Course representative appointment',
    'You have been appointed as a course representative for ' ||
      new.scope_course_code || ' — ' || new.scope_department ||
      ' at ' || new.scope_level::text || ' Level.',
    './AdminDashboard.html?openNotifications=1',
    jsonb_build_object(
      'appointment_id', new.id,
      'scope_level', new.scope_level,
      'scope_department', new.scope_department,
      'scope_course_code', new.scope_course_code,
      'start_month', new.start_month,
      'start_year', new.start_year,
      'end_month', new.end_month,
      'end_year', new.end_year
    )
  );
  return new;
end;
$function$;

drop trigger if exists clariva_notify_course_rep_appointed on public.course_rep_appointments;
create trigger clariva_notify_course_rep_appointed
after insert on public.course_rep_appointments
for each row execute function private.notify_course_rep_appointed();
revoke all on function private.notify_course_rep_appointed() from public, anon, authenticated;

create or replace function public.get_active_course_rep_scope()
returns table (scope_level smallint, scope_department text, scope_course_code text)
language sql stable security definer
set search_path = ''
as $function$
  select a.scope_level, a.scope_department, a.scope_course_code
  from public.course_rep_appointments a
  where a.student_user_id = (select auth.uid())
    and a.revoked_at is null
    and make_date(a.start_year, a.start_month, 1) <= (now() at time zone 'Africa/Lagos')::date
    and (now() at time zone 'Africa/Lagos')::date < (make_date(a.end_year, a.end_month, 1) + interval '1 month')::date
  order by a.created_at desc
  limit 1;
$function$;
revoke all on function public.get_active_course_rep_scope() from public, anon;
grant execute on function public.get_active_course_rep_scope() to authenticated;

-- A privileged owner/admin can use the same appointed-rep dashboard while retaining
-- their original account role. Student accounts remain level-bound.
create or replace function private.has_active_course_rep_permission(
  p_level smallint, p_department text, p_course_code text, p_permission text
)
returns boolean
language sql stable security definer
set search_path = ''
as $function$
  select exists (
    select 1
    from public.course_rep_appointments a
    join public.students s on s.user_id = a.student_user_id
    where a.student_user_id = (select auth.uid())
      and a.revoked_at is null
      and make_date(a.start_year, a.start_month, 1) <= (now() at time zone 'Africa/Lagos')::date
      and (now() at time zone 'Africa/Lagos')::date < (make_date(a.end_year, a.end_month, 1) + interval '1 month')::date
      and a.scope_level = p_level
      and lower(btrim(a.scope_department)) = lower(btrim(coalesce(p_department, '')))
      and upper(btrim(a.scope_course_code)) = upper(btrim(coalesce(p_course_code, '')))
      and p_permission = any(a.permissions)
      and (
        lower(coalesce(s."Role", '')) in ('admin','owner')
        or (lower(coalesce(s."Role", '')) = 'student' and s."Level" = a.scope_level::text)
      )
  );
$function$;

create or replace function public.is_active_course_rep()
returns boolean
language sql stable security definer
set search_path = ''
as $function$
  select exists (
    select 1
    from public.course_rep_appointments a
    join public.students s on s.user_id = a.student_user_id
    where a.student_user_id = (select auth.uid())
      and a.revoked_at is null
      and cardinality(a.permissions) > 0
      and make_date(a.start_year, a.start_month, 1) <= (now() at time zone 'Africa/Lagos')::date
      and (now() at time zone 'Africa/Lagos')::date < (make_date(a.end_year, a.end_month, 1) + interval '1 month')::date
      and (
        lower(coalesce(s."Role", '')) in ('admin','owner')
        or (lower(coalesce(s."Role", '')) = 'student' and s."Level" = a.scope_level::text)
      )
  );
$function$;

create or replace function public.get_active_course_rep_permissions()
returns text[]
language sql stable security definer
set search_path = ''
as $function$
  select coalesce(array(
    select distinct unnest(a.permissions)
    from public.course_rep_appointments a
    join public.students s on s.user_id = a.student_user_id
    where a.student_user_id = (select auth.uid())
      and a.revoked_at is null
      and make_date(a.start_year, a.start_month, 1) <= (now() at time zone 'Africa/Lagos')::date
      and (now() at time zone 'Africa/Lagos')::date < (make_date(a.end_year, a.end_month, 1) + interval '1 month')::date
      and (
        lower(coalesce(s."Role", '')) in ('admin','owner')
        or (lower(coalesce(s."Role", '')) = 'student' and s."Level" = a.scope_level::text)
      )
  ), '{}'::text[]);
$function$;

create or replace function public.course_rep_list_resources()
returns setof public."Resources"
language plpgsql stable security definer
set search_path = ''
as $function$
begin
  if auth.uid() is null then
    raise exception 'Authentication required.' using errcode = '42501';
  end if;
  if public.password_reset_enforcement_enabled()
     and exists (select 1 from public.students s where s.user_id = (select auth.uid()) and s.password_reset_required is true) then
    raise exception 'Complete your required password reset before using course-representative permissions.' using errcode = '42501';
  end if;
  if not public.is_active_course_rep() then
    raise exception 'An active course-representative appointment is required.' using errcode = '42501';
  end if;
  return query
  select r.*
  from public."Resources" r
  where exists (
    select 1
    from public.course_rep_appointments a
    join public.students s on s.user_id = a.student_user_id
    where a.student_user_id = (select auth.uid())
      and a.revoked_at is null
      and make_date(a.start_year, a.start_month, 1) <= (now() at time zone 'Africa/Lagos')::date
      and (now() at time zone 'Africa/Lagos')::date < (make_date(a.end_year, a.end_month, 1) + interval '1 month')::date
      and a.scope_level = r.level
      and lower(btrim(a.scope_department)) = lower(btrim(coalesce(r.department, '')))
      and upper(btrim(a.scope_course_code)) = upper(btrim(coalesce(r.course_code, '')))
      and (
        lower(coalesce(s."Role", '')) in ('admin','owner')
        or (lower(coalesce(s."Role", '')) = 'student' and s."Level" = a.scope_level::text)
      )
      and (a.permissions && array['resource_upload', 'resource_update']::text[])
  );
end;
$function$;

revoke all on function public.course_rep_list_resources() from public, anon;
grant execute on function public.course_rep_list_resources() to authenticated;
revoke all on function public.is_active_course_rep() from public, anon;
grant execute on function public.is_active_course_rep() to authenticated;
revoke all on function public.get_active_course_rep_permissions() from public, anon;
grant execute on function public.get_active_course_rep_permissions() to authenticated;
revoke all on function private.has_active_course_rep_permission(smallint,text,text,text) from public, anon;
grant execute on function private.has_active_course_rep_permission(smallint,text,text,text) to authenticated, service_role;

create or replace function public.claim_clariva_push_notifications(p_limit integer default 200)
returns table (
  notification_id uuid,
  user_id uuid,
  title text,
  message text,
  destination text
)
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if coalesce((select auth.jwt() ->> 'role'), '') <> 'service_role' then
    raise exception 'Service role required.' using errcode = '42501';
  end if;
  return query
  with candidates as (
    select n.id
    from public.notifications n
    where n.event_type in (
      'new_registration','student_verified','resource_uploaded',
      'resource_deleted','platform','course_rep_appointed'
    )
      and n.push_sent_at is null
      and (n.push_attempted_at is null or n.push_attempted_at < now() - interval '15 minutes')
    order by n.created_at asc
    for update skip locked
    limit greatest(1, least(coalesce(p_limit, 200), 500))
  ),
  claimed as (
    update public.notifications n
       set push_attempted_at = now()
      from candidates c
     where n.id = c.id
    returning n.id, n.user_id, n.title, n.message, n.destination
  )
  select c.id, c.user_id, c.title, c.message, c.destination
  from claimed c;
end;
$function$;
revoke all on function public.claim_clariva_push_notifications(integer) from public, anon, authenticated;
grant execute on function public.claim_clariva_push_notifications(integer) to service_role;

-- Distinguish an unverified registration from later successful verification.
alter table public.notifications drop constraint if exists notifications_event_type;
alter table public.notifications add constraint notifications_event_type check (
  event_type in ('new_registration','student_verified','resource_uploaded','resource_deleted','announcement','platform','course_rep_appointed')
);

create or replace function private.notify_new_student_registration()
returns trigger
language plpgsql security definer set search_path = ''
as $function$
begin
  if lower(coalesce(new."Role", '')) = 'student' then
    perform private.notify_clariva_admins(
      'new_registration',
      'New student account — unverified',
      coalesce(nullif(new."Name", ''), 'A new student') || ' has created an account. Email verification is still pending.',
      jsonb_build_object('student_user_id', new.user_id, 'level', new."Level", 'verified', false)
    );
  end if;
  return new;
end;
$function$;

create or replace function private.notify_student_verified()
returns trigger
language plpgsql security definer set search_path = ''
as $function$
begin
  if lower(coalesce(new."Role", '')) = 'student'
     and old."Verified" is distinct from true
     and new."Verified" is true then
    perform private.notify_clariva_admins(
      'student_verified',
      'Student account verified',
      coalesce(nullif(new."Name", ''), 'A student') || ' has completed email verification.',
      jsonb_build_object('student_user_id', new.user_id, 'level', new."Level", 'verified', true)
    );
  end if;
  return new;
end;
$function$;

drop trigger if exists clariva_notify_student_verified on public.students;
create trigger clariva_notify_student_verified
after update of "Verified" on public.students
for each row execute function private.notify_student_verified();

revoke all on function private.notify_student_verified() from public, anon, authenticated;
revoke all on function private.notify_new_student_registration() from public, anon, authenticated;
