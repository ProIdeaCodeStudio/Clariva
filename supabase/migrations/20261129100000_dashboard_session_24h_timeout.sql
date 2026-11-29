-- Track the last successful dashboard visit per Supabase Auth session.
-- A separate row per auth session allows users to remain signed in on multiple devices.
create table if not exists private.clariva_dashboard_sessions (
  user_id uuid not null references auth.users(id) on delete cascade,
  session_id uuid not null,
  last_dashboard_login_at timestamptz not null default now(),
  primary key (user_id, session_id)
);

alter table private.clariva_dashboard_sessions enable row level security;
revoke all on table private.clariva_dashboard_sessions from public, anon, authenticated;

-- Give already-active sessions a one-time grace window from deployment.
insert into private.clariva_dashboard_sessions (user_id, session_id, last_dashboard_login_at)
select user_id, id, now()
from auth.sessions
on conflict (user_id, session_id) do nothing;

create or replace function private.record_clariva_dashboard_session()
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public, private, auth
as $$
declare
  v_user_id uuid := (select auth.uid());
  v_session_id uuid := nullif((select auth.jwt() ->> 'session_id'), '')::uuid;
  v_recorded boolean := false;
begin
  if v_user_id is null or v_session_id is null then
    return false;
  end if;

  if not exists (
    select 1
    from public.students s
    where s.user_id = v_user_id
      and s."Verified" is true
      and s.password_reset_required is false
      and lower(coalesce(s."Role", '')) in ('student', 'admin', 'owner')
  ) then
    return false;
  end if;

  insert into private.clariva_dashboard_sessions (
    user_id, session_id, last_dashboard_login_at
  )
  values (v_user_id, v_session_id, clock_timestamp())
  on conflict (user_id, session_id) do update
    set last_dashboard_login_at = excluded.last_dashboard_login_at
    where private.clariva_dashboard_sessions.last_dashboard_login_at >=
      clock_timestamp() - interval '24 hours'
  returning true into v_recorded;

  return coalesce(v_recorded, false);
end;
$$;

revoke all on function private.record_clariva_dashboard_session() from public, anon;
grant execute on function private.record_clariva_dashboard_session() to authenticated;

create or replace function public.record_clariva_dashboard_session()
returns boolean
language sql
security invoker
set search_path = pg_catalog, public, private
as $$
  select private.record_clariva_dashboard_session();
$$;

revoke all on function public.record_clariva_dashboard_session() from public, anon;
grant execute on function public.record_clariva_dashboard_session() to authenticated;

-- Report the most recent dashboard visit (not merely the last password sign-in)
-- in the Owner account directory.
create or replace function private.owner_list_accounts_with_last_login()
returns table (
  user_id uuid,
  full_name text,
  email text,
  role text,
  verified boolean,
  level text,
  created_at timestamptz,
  last_login_at timestamptz
)
language plpgsql
security definer
set search_path = pg_catalog, public, private, auth
as $$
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
  select s.user_id, s."Name", s."E-mail", s."Role",
         s."Verified", s."Level", s.created_at,
         (select max(ds.last_dashboard_login_at)
          from private.clariva_dashboard_sessions ds
          where ds.user_id = s.user_id)
  from public.students s
  order by 8 desc nulls last, s.created_at desc;
end;
$$;

revoke all on function private.owner_list_accounts_with_last_login() from public, anon;
grant execute on function private.owner_list_accounts_with_last_login() to authenticated;
