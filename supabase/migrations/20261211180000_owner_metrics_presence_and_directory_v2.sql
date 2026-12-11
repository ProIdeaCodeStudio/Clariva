-- Owner analytics, presence and complete account-directory RPC contract.
-- This migration is versioned only; it has NOT been applied to production.

create table if not exists private.clariva_activity_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  event_type text not null check (event_type in (
    'dashboard_open','resource_view','resource_download','offline_save',
    'cbt_attempt_started','cbt_attempt_submitted','search_performed',
    'share_link_created','notification_opened'
  )),
  occurred_at timestamptz not null default now(),
  idempotency_key uuid not null,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  constraint clariva_activity_events_metadata_object check (jsonb_typeof(metadata) = 'object'),
  constraint clariva_activity_events_metadata_size check (octet_length(metadata::text) <= 1024),
  constraint clariva_activity_events_idempotency unique (user_id, idempotency_key)
);

create index if not exists clariva_activity_events_occurred_idx
  on private.clariva_activity_events (occurred_at, event_type);
create index if not exists clariva_activity_events_user_occurred_idx
  on private.clariva_activity_events (user_id, occurred_at desc);

alter table private.clariva_activity_events enable row level security;
revoke all on private.clariva_activity_events from public, anon, authenticated;

create table if not exists private.clariva_user_presence (
  user_id uuid not null references auth.users(id) on delete cascade,
  session_id uuid not null,
  last_seen_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '15 minutes'),
  primary key (user_id, session_id),
  constraint clariva_user_presence_expiry check (expires_at > last_seen_at)
);

create index if not exists clariva_user_presence_expiry_idx
  on private.clariva_user_presence (expires_at);
alter table private.clariva_user_presence enable row level security;
revoke all on private.clariva_user_presence from public, anon, authenticated;

create or replace function private.is_verified_clariva_owner()
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public, auth
as $function$
  select exists (
    select 1 from public.students s
    where s.user_id = (select auth.uid())
      and s."Verified" is true
      and lower(coalesce(s."Role", '')) = 'owner'
      and s.password_reset_required is not true
  );
$function$;
revoke all on function private.is_verified_clariva_owner() from public, anon, authenticated;

create or replace function public.clariva_record_activity(p_event_type text, p_idempotency_key uuid, p_metadata jsonb default '{}'::jsonb)
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, private, auth
as $function$
declare
  v_user_id uuid := auth.uid();
begin
  if v_user_id is null then raise exception 'Authentication required' using errcode='28000'; end if;
  if p_event_type not in (
    'dashboard_open','resource_view','resource_download','offline_save',
    'cbt_attempt_started','cbt_attempt_submitted','search_performed',
    'share_link_created','notification_opened'
  ) then raise exception 'Unsupported activity event' using errcode='22023'; end if;
  if p_idempotency_key is null then raise exception 'Idempotency key required' using errcode='22023'; end if;
  if p_metadata is null or jsonb_typeof(p_metadata) <> 'object' or octet_length(p_metadata::text) > 1024 then
    raise exception 'Invalid event metadata' using errcode='22023';
  end if;
  -- Metadata is deliberately restricted to non-content identifiers.
  if exists (select 1 from jsonb_object_keys(p_metadata) as keys(key) where key not in ('resource_id','course_code','level','source')) then
    raise exception 'Unsupported metadata field' using errcode='22023';
  end if;
  insert into private.clariva_activity_events(user_id,event_type,idempotency_key,metadata)
  values(v_user_id,p_event_type,p_idempotency_key,p_metadata)
  on conflict (user_id,idempotency_key) do nothing;
  return found;
end;
$function$;
revoke all on function public.clariva_record_activity(text,uuid,jsonb) from public, anon;
grant execute on function public.clariva_record_activity(text,uuid,jsonb) to authenticated;

create or replace function public.clariva_presence_heartbeat(p_session_id uuid)
returns timestamptz
language plpgsql
security definer
set search_path = pg_catalog, private, auth
as $function$
declare v_user_id uuid := auth.uid(); v_now timestamptz := clock_timestamp();
begin
  if v_user_id is null then raise exception 'Authentication required' using errcode='28000'; end if;
  if p_session_id is null then raise exception 'Session identifier required' using errcode='22023'; end if;
  delete from private.clariva_user_presence where expires_at <= v_now;
  insert into private.clariva_user_presence(user_id,session_id,last_seen_at,expires_at)
  values(v_user_id,p_session_id,v_now,v_now + interval '15 minutes')
  on conflict (user_id,session_id) do update
    set last_seen_at=excluded.last_seen_at, expires_at=excluded.expires_at;
  return v_now;
end;
$function$;
revoke all on function public.clariva_presence_heartbeat(uuid) from public, anon;
grant execute on function public.clariva_presence_heartbeat(uuid) to authenticated;

create or replace function private.owner_list_accounts_directory_v2()
returns table(
  user_id uuid, full_name text, role text, verified boolean,
  has_course_rep_appointment boolean, level text, department text,
  created_at timestamptz, last_login_at timestamptz
)
language plpgsql
security definer
set search_path = pg_catalog, public, private, auth
as $function$
begin
  if not private.is_verified_clariva_owner() then
    raise exception 'Verified owner access required' using errcode='42501';
  end if;
  return query
  select
    s.user_id,
    coalesce(s."Name",''),
    lower(coalesce(s."Role",'student')),
    coalesce(s."Verified",false),
    exists (
      select 1 from public.course_rep_appointments a
      where a.student_user_id=s.user_id and a.revoked_at is null
        and (a.start_year*12+a.start_month) <=
            (extract(year from current_date)::integer*12+extract(month from current_date)::integer)
        and (a.end_year*12+a.end_month) >=
            (extract(year from current_date)::integer*12+extract(month from current_date)::integer)
    ),
    s."Level",
    s.department,
    s.created_at,
    (select max(ds.last_dashboard_login_at) from private.clariva_dashboard_sessions ds where ds.user_id=s.user_id)
  from public.students s
  order by lower(coalesce(s."Name",'')), s.created_at desc;
end;
$function$;
revoke all on function private.owner_list_accounts_directory_v2() from public, anon, authenticated;

create or replace function public.owner_list_accounts_directory_v2()
returns table(
  user_id uuid, full_name text, role text, verified boolean,
  has_course_rep_appointment boolean, level text, department text,
  created_at timestamptz, last_login_at timestamptz
)
language sql
security definer
set search_path = pg_catalog, public, private
as $function$
  select * from private.owner_list_accounts_directory_v2();
$function$;
revoke all on function public.owner_list_accounts_directory_v2() from public, anon;
grant execute on function public.owner_list_accounts_directory_v2() to authenticated;

create or replace function public.owner_metrics_daily(p_start_date date, p_end_date date)
returns table(day date, signups bigint, active_users bigint, engagements bigint, event_breakdown jsonb, online_users bigint)
language plpgsql
security definer
set search_path = pg_catalog, public, private
as $function$
begin
  if not private.is_verified_clariva_owner() then raise exception 'Verified owner access required' using errcode='42501'; end if;
  if p_start_date is null or p_end_date is null or p_end_date < p_start_date
     or p_end_date > current_date or p_start_date < p_end_date -  interval '13 months' then
    raise exception 'Invalid date range (maximum 13 months, through today)' using errcode='22023';
  end if;
  return query
  with days as (
    select g::date d from generate_series(p_start_date::timestamp,p_end_date::timestamp,interval '1 day') g
  ), events as (
    select (e.occurred_at at time zone 'Africa/Lagos')::date d,
      count(*)::bigint n, count(distinct e.user_id)::bigint users
    from private.clariva_activity_events e
    where e.occurred_at >= (p_start_date::timestamp at time zone 'Africa/Lagos')
      and e.occurred_at < ((p_end_date+1)::timestamp at time zone 'Africa/Lagos')
    group by 1
  ), breakdown as (
    select e.local_day as d,
      jsonb_object_agg(e.event_type,e.n) event_types
    from (
      select (occurred_at at time zone 'Africa/Lagos')::date local_day,
        event_type,count(*)::bigint n
      from private.clariva_activity_events
      where occurred_at >= (p_start_date::timestamp at time zone 'Africa/Lagos')
        and occurred_at < ((p_end_date+1)::timestamp at time zone 'Africa/Lagos')
      group by 1,2
    ) e
    group by e.local_day
  ), signups as (
    select (s.created_at at time zone 'Africa/Lagos')::date d,count(*)::bigint n
    from public.students s
    where s.created_at >= (p_start_date::timestamp at time zone 'Africa/Lagos')
      and s.created_at < ((p_end_date+1)::timestamp at time zone 'Africa/Lagos')
    group by 1
  ), presence as (
    select (p.last_seen_at at time zone 'Africa/Lagos')::date d,count(distinct p.user_id)::bigint n
    from private.clariva_user_presence p
    where p.expires_at > now()
      and p.last_seen_at >= (p_start_date::timestamp at time zone 'Africa/Lagos')
      and p.last_seen_at < ((p_end_date+1)::timestamp at time zone 'Africa/Lagos')
    group by 1
  )
  select days.d,coalesce(signups.n,0),coalesce(events.users,0),coalesce(events.n,0),
    coalesce(breakdown.event_types,'{}'::jsonb),coalesce(presence.n,0)
  from days left join signups on signups.d=days.d
    left join events on events.d=days.d
    left join breakdown on breakdown.d=days.d
    left join presence on presence.d=days.d
  order by days.d;
end;
$function$;
revoke all on function public.owner_metrics_daily(date,date) from public, anon;
grant execute on function public.owner_metrics_daily(date,date) to authenticated;

create or replace function public.owner_metrics_user_daily(p_user_id uuid, p_start_date date, p_end_date date)
returns table(day date, engagements bigint, event_breakdown jsonb, active boolean)
language plpgsql
security definer
set search_path = pg_catalog, public, private
as $function$
begin
  if not private.is_verified_clariva_owner() then raise exception 'Verified owner access required' using errcode='42501'; end if;
  if p_user_id is null or p_start_date is null or p_end_date is null or p_end_date < p_start_date
     or p_end_date > current_date or p_start_date < p_end_date - interval '13 months' then
    raise exception 'Invalid user or date range' using errcode='22023';
  end if;
  return query
  with days as (
    select g::date d from generate_series(p_start_date::timestamp,p_end_date::timestamp,interval '1 day') g
  ), per_type as (
    select (occurred_at at time zone 'Africa/Lagos')::date d,event_type,count(*)::bigint n
    from private.clariva_activity_events
    where user_id=p_user_id
      and occurred_at >= (p_start_date::timestamp at time zone 'Africa/Lagos')
      and occurred_at < ((p_end_date+1)::timestamp at time zone 'Africa/Lagos')
    group by 1,2
  ), daily as (
    select d,sum(n)::bigint total,jsonb_object_agg(event_type,n) breakdown
    from per_type group by d
  )
  select days.d,coalesce(daily.total,0),coalesce(daily.breakdown,'{}'::jsonb),coalesce(daily.total,0)>0
  from days left join daily on daily.d=days.d order by days.d;
end;
$function$;
revoke all on function public.owner_metrics_user_daily(uuid,date,date) from public, anon;
grant execute on function public.owner_metrics_user_daily(uuid,date,date) to authenticated;

-- One-time opaque tokens let a closed service worker mark its own notification read.
create table if not exists public.clariva_notification_action_tokens (
  token_hash text primary key,
  notification_id uuid not null references public.notifications(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  expires_at timestamptz not null,
  used_at timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists clariva_notification_action_tokens_expiry_idx
  on public.clariva_notification_action_tokens(expires_at);
alter table public.clariva_notification_action_tokens enable row level security;
revoke all on public.clariva_notification_action_tokens from public, anon, authenticated;
grant all on public.clariva_notification_action_tokens to service_role;
