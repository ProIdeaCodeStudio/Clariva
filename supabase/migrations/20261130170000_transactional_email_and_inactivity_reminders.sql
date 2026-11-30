-- Transactional email outbox and meaningful-activity reminders.
-- Provider delivery remains dormant until RESEND_API_KEY and dispatch secrets are configured.

create table if not exists private.clariva_email_preferences (
  user_id uuid primary key references auth.users(id) on delete cascade,
  inactivity_reminders_enabled boolean not null default false,
  updated_at timestamptz not null default now()
);

create table if not exists private.clariva_meaningful_activity (
  user_id uuid primary key references auth.users(id) on delete cascade,
  last_activity_at timestamptz not null,
  last_activity_type text not null default 'resource_view',
  updated_at timestamptz not null default now()
);

create table if not exists public.clariva_email_outbox (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  recipient_email text not null,
  event_type text not null check (event_type in ('welcome', 'inactivity_48h')),
  idempotency_key text not null unique,
  subject text not null,
  html text not null,
  status text not null default 'pending' check (status in ('pending','processing','sent','failed')),
  attempts integer not null default 0,
  next_attempt_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  attempted_at timestamptz,
  sent_at timestamptz,
  last_error text
);

create index if not exists clariva_email_outbox_pending_idx
  on public.clariva_email_outbox(next_attempt_at, created_at)
  where status in ('pending','failed');
create index if not exists clariva_meaningful_activity_last_idx
  on private.clariva_meaningful_activity(last_activity_at);

revoke all on private.clariva_email_preferences, private.clariva_meaningful_activity from public, anon, authenticated;
grant all on private.clariva_email_preferences, private.clariva_meaningful_activity to service_role;
alter table public.clariva_email_outbox enable row level security;
revoke all on public.clariva_email_outbox from public, anon, authenticated;
grant all on public.clariva_email_outbox to service_role;

create or replace function public.set_clariva_inactivity_email_preference(p_enabled boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if (select auth.uid()) is null then
    raise exception 'Authentication required.' using errcode = '42501';
  end if;
  insert into private.clariva_email_preferences(user_id, inactivity_reminders_enabled, updated_at)
  values ((select auth.uid()), coalesce(p_enabled, false), pg_catalog.now())
  on conflict (user_id) do update
    set inactivity_reminders_enabled = excluded.inactivity_reminders_enabled,
        updated_at = excluded.updated_at;
end;
$function$;
revoke all on function public.set_clariva_inactivity_email_preference(boolean) from public, anon;
grant execute on function public.set_clariva_inactivity_email_preference(boolean) to authenticated;

create or replace function public.get_clariva_inactivity_email_preference()
returns boolean
language sql
stable
security definer
set search_path = ''
as $function$
  select coalesce(
    (select p.inactivity_reminders_enabled
     from private.clariva_email_preferences p
     where p.user_id = (select auth.uid())),
    false
  );
$function$;
revoke all on function public.get_clariva_inactivity_email_preference() from public, anon;
grant execute on function public.get_clariva_inactivity_email_preference() to authenticated;

create or replace function private.track_clariva_meaningful_resource_activity()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
  insert into private.clariva_meaningful_activity(user_id, last_activity_at, last_activity_type, updated_at)
  values (new.user_id, new.viewed_at, 'resource_view', pg_catalog.now())
  on conflict (user_id) do update
    set last_activity_at = greatest(private.clariva_meaningful_activity.last_activity_at, excluded.last_activity_at),
        last_activity_type = case
          when excluded.last_activity_at >= private.clariva_meaningful_activity.last_activity_at
          then excluded.last_activity_type
          else private.clariva_meaningful_activity.last_activity_type
        end,
        updated_at = pg_catalog.now();
  return new;
end;
$function$;
revoke all on function private.track_clariva_meaningful_resource_activity() from public, anon, authenticated;

drop trigger if exists clariva_track_meaningful_resource_activity on private.resource_views;
create trigger clariva_track_meaningful_resource_activity
after insert on private.resource_views
for each row execute function private.track_clariva_meaningful_resource_activity();

-- Seed the activity clock from historical resource views; no existing data is discarded.
insert into private.clariva_meaningful_activity(user_id, last_activity_at, last_activity_type)
select user_id, max(viewed_at), 'resource_view'
from private.resource_views
group by user_id
on conflict (user_id) do update
  set last_activity_at = greatest(private.clariva_meaningful_activity.last_activity_at, excluded.last_activity_at);

create or replace function private.enqueue_clariva_welcome_email(p_user_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_email text;
  v_name text;
begin
  select u.email, coalesce(nullif(s."Name", ''), 'there')
    into v_email, v_name
  from auth.users u
  left join public.students s on s.user_id = u.id
  where u.id = p_user_id
    and u.email_confirmed_at is not null
    and coalesce(u.email, '') <> '';

  if v_email is null then return; end if;

  insert into public.clariva_email_outbox(user_id, recipient_email, event_type, idempotency_key, subject, html)
  values (
    p_user_id, v_email, 'welcome', 'welcome:' || p_user_id::text,
    'Welcome to Clariva',
    '<!doctype html><html><body style="font-family:Arial,sans-serif;color:#111008"><h1>Welcome to Clariva</h1><p>Hello ' ||
    pg_catalog.replace(pg_catalog.replace(pg_catalog.replace(v_name, '&', '&amp;'), '<', '&lt;'), '>', '&gt;') ||
    ',</p><p>Your Clariva account is ready. Explore your learning resources and make the most of your study time.</p><p>From Confusion to Confidence.</p><p>— The Clariva Team</p></body></html>'
  ) on conflict (idempotency_key) do nothing;
end;
$function$;
revoke all on function private.enqueue_clariva_welcome_email(uuid) from public, anon, authenticated;

create or replace function private.enqueue_clariva_welcome_email_on_confirmation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if new.email_confirmed_at is not null
     and (tg_op = 'INSERT' or (tg_op = 'UPDATE' and old.email_confirmed_at is null)) then
    perform private.enqueue_clariva_welcome_email(new.id);
  end if;
  return new;
end;
$function$;
revoke all on function private.enqueue_clariva_welcome_email_on_confirmation() from public, anon, authenticated;

drop trigger if exists clariva_welcome_email_on_auth_confirmation on auth.users;
create trigger clariva_welcome_email_on_auth_confirmation
after insert or update on auth.users
for each row execute function private.enqueue_clariva_welcome_email_on_confirmation();

create or replace function private.enqueue_clariva_inactivity_email_reminders()
returns integer
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_count integer := 0;
begin
  insert into public.clariva_email_outbox(user_id, recipient_email, event_type, idempotency_key, subject, html)
  select
    a.user_id,
    u.email,
    'inactivity_48h',
    'inactivity_48h:' || a.user_id::text || ':' || pg_catalog.to_char(a.last_activity_at at time zone 'UTC', 'YYYYMMDDHH24MISS.US'),
    'Your Clariva learning space is ready when you are',
    '<!doctype html><html><body style="font-family:Arial,sans-serif;color:#111008"><h1>Continue learning with Clariva</h1><p>It has been a little while since your last learning activity. Your resources are still available whenever you are ready to continue.</p><p><a href="https://proideacodestudio.github.io/Clariva/">Open Clariva</a></p><p>— The Clariva Team</p><p style="font-size:12px;color:#666">You can turn off inactivity reminder emails in your Clariva email preferences.</p></body></html>'
  from private.clariva_meaningful_activity a
  join auth.users u on u.id = a.user_id
  join public.students s on s.user_id = a.user_id
  left join private.clariva_email_preferences p on p.user_id = a.user_id
  where a.last_activity_at <= pg_catalog.now() - interval '48 hours'
    and u.email_confirmed_at is not null
    and coalesce(u.email, '') <> ''
    and s."Verified" is true
    and lower(coalesce(s."Role", '')) = 'student'
    and coalesce(p.inactivity_reminders_enabled, false) is true
    and not exists (
      select 1 from private.clariva_meaningful_activity newer
      where newer.user_id = a.user_id and newer.last_activity_at > a.last_activity_at
    )
    and not exists (
      select 1 from public.clariva_email_outbox sent
      where sent.user_id = a.user_id
        and sent.event_type = 'inactivity_48h'
        and sent.idempotency_key = 'inactivity_48h:' || a.user_id::text || ':' || pg_catalog.to_char(a.last_activity_at at time zone 'UTC', 'YYYYMMDDHH24MISS.US')
    )
  on conflict (idempotency_key) do nothing;

  get diagnostics v_count = row_count;
  return v_count;
end;
$function$;
revoke all on function private.enqueue_clariva_inactivity_email_reminders() from public, anon, authenticated;

-- Internal dispatch uses a Vault-held shared secret; without both Vault values this is a no-op.
create or replace function private.request_clariva_email_dispatch()
returns void
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_project_url text;
  v_dispatch_secret text;
begin
  select decrypted_secret into v_project_url from vault.decrypted_secrets where name = 'clariva_project_url' limit 1;
  select decrypted_secret into v_dispatch_secret from vault.decrypted_secrets where name = 'clariva_email_dispatch_secret' limit 1;
  if coalesce(v_project_url, '') = '' or coalesce(v_dispatch_secret, '') = '' then return; end if;

  perform net.http_post(
    url := pg_catalog.rtrim(v_project_url, '/') || '/functions/v1/clariva-email',
    body := '{"action":"dispatch_pending"}'::jsonb,
    headers := pg_catalog.jsonb_build_object('Content-Type','application/json','x-clariva-email-secret',v_dispatch_secret),
    timeout_milliseconds := 10000
  );
end;
$function$;
revoke all on function private.request_clariva_email_dispatch() from public, anon, authenticated;

do $schedule$
begin
  if not exists (select 1 from cron.job where jobname = 'clariva-inactivity-email-enqueue') then
    perform cron.schedule('clariva-inactivity-email-enqueue', '*/15 * * * *',
      'select private.enqueue_clariva_inactivity_email_reminders();');
  end if;
  if not exists (select 1 from cron.job where jobname = 'clariva-email-dispatch') then
    perform cron.schedule('clariva-email-dispatch', '*/5 * * * *',
      'select private.request_clariva_email_dispatch();');
  end if;
end;
$schedule$;

-- Welcome messages are dispatched by the same periodic worker.
-- Reminder delivery stays opt-in by default until the user-facing preference control is released.
