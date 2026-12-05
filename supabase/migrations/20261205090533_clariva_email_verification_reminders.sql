-- Clariva email verification reminders.
-- Existing accounts are excluded by the activation timestamp. Only student accounts
-- created after activation can receive the two scheduled reminders.

create table if not exists private.clariva_email_reminder_settings (
  id boolean primary key default true check (id),
  activated_at timestamptz not null default now()
);

insert into private.clariva_email_reminder_settings (id)
values (true)
on conflict (id) do nothing;

create table if not exists private.clariva_email_verification_reminder_attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  reminder_number smallint not null check (reminder_number in (1, 2)),
  status text not null default 'claimed' check (status in ('claimed', 'sent', 'failed')),
  attempted_at timestamptz not null default now(),
  completed_at timestamptz,
  error_message text,
  constraint clariva_email_reminder_user_stage_unique unique (user_id, reminder_number)
);

alter table private.clariva_email_verification_reminder_attempts enable row level security;

create or replace function public.claim_clariva_email_verification_reminders()
returns table (attempt_id uuid, user_id uuid, email text, reminder_number smallint)
language sql
security definer
set search_path = ''
as $function$
  with eligible as (
    select u.id as candidate_user_id, 1::smallint as candidate_reminder_number
    from auth.users u
    join public.students s on s.user_id = u.id
    cross join private.clariva_email_reminder_settings cfg
    where cfg.id = true and u.email is not null and u.email_confirmed_at is null
      and u.created_at >= cfg.activated_at
      and lower(coalesce(s."Role", 'student')) = 'student'
      and u.created_at <= now() - interval '24 hours'
      and not exists (
        select 1 from private.clariva_email_verification_reminder_attempts a
        where a.user_id = u.id and a.reminder_number = 1
      )
    union all
    select u.id, 2::smallint
    from auth.users u
    join public.students s on s.user_id = u.id
    cross join private.clariva_email_reminder_settings cfg
    where cfg.id = true and u.email is not null and u.email_confirmed_at is null
      and u.created_at >= cfg.activated_at
      and lower(coalesce(s."Role", 'student')) = 'student'
      and u.created_at <= now() - interval '48 hours'
      and exists (
        select 1 from private.clariva_email_verification_reminder_attempts a
        where a.user_id = u.id and a.reminder_number = 1 and a.status = 'sent'
      )
      and not exists (
        select 1 from private.clariva_email_verification_reminder_attempts a
        where a.user_id = u.id and a.reminder_number = 2
      )
  ),
  inserted as (
    insert into private.clariva_email_verification_reminder_attempts (user_id, reminder_number)
    select e.candidate_user_id, e.candidate_reminder_number
    from eligible e
    on conflict on constraint clariva_email_reminder_user_stage_unique do nothing
    returning id as inserted_attempt_id,
              user_id as inserted_user_id,
              reminder_number as inserted_reminder_number
  )
  select i.inserted_attempt_id, i.inserted_user_id, u.email::text, i.inserted_reminder_number
  from inserted i
  join auth.users u on u.id = i.inserted_user_id
  where u.email_confirmed_at is null;
$function$;

create or replace function public.finish_clariva_email_verification_reminder(
  p_attempt_id uuid,
  p_status text,
  p_error_message text default null
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if p_status not in ('sent', 'failed') then
    raise exception 'Invalid reminder status';
  end if;

  update private.clariva_email_verification_reminder_attempts
  set status = p_status,
      completed_at = now(),
      error_message = case
        when p_status = 'failed' then left(coalesce(p_error_message, 'Delivery failed'), 1000)
        else null
      end
  where id = p_attempt_id and status = 'claimed';

  return found;
end;
$function$;

revoke all on table private.clariva_email_reminder_settings from public, anon, authenticated;
revoke all on table private.clariva_email_verification_reminder_attempts from public, anon, authenticated;
revoke all on function public.claim_clariva_email_verification_reminders() from public, anon, authenticated;
revoke all on function public.finish_clariva_email_verification_reminder(uuid, text, text) from public, anon, authenticated;
grant execute on function public.claim_clariva_email_verification_reminders() to service_role;
grant execute on function public.finish_clariva_email_verification_reminder(uuid, text, text) to service_role;
