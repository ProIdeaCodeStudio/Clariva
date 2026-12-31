-- Scheduled announcements: separate authoring from recipient delivery.
alter table public.announcements
  add column if not exists status text not null default 'published',
  add column if not exists scheduled_for timestamptz,
  add column if not exists updated_at timestamptz not null default now();

alter table public.announcements alter column published_at drop not null;

update public.announcements
   set status = 'published'
 where status is distinct from 'published';

alter table public.announcements
  add constraint announcements_status_check
  check (status in ('draft','scheduled','published','cancelled'));

alter table public.announcements
  add constraint announcements_schedule_check
  check ((status = 'scheduled' and scheduled_for is not null) or status <> 'scheduled');

create index if not exists announcements_due_idx
  on public.announcements (scheduled_for)
  where status = 'scheduled';

create or replace function public.admin_save_announcement(
  p_title text,
  p_message text,
  p_audience_type text,
  p_audience_value text default null,
  p_destination text default './',
  p_status text default 'draft',
  p_scheduled_for timestamptz default null,
  p_announcement_id uuid default null
) returns uuid
language plpgsql security definer set search_path = ''
as $function$
declare v_id uuid;
begin
  if auth.uid() is null or not private.is_clariva_admin_or_owner() then
    raise exception 'Administrator access required.' using errcode='42501';
  end if;
  if length(btrim(coalesce(p_title,''))) not between 1 and 100
     or length(btrim(coalesce(p_message,''))) not between 1 and 500 then
    raise exception 'Provide a title and message within the allowed length.' using errcode='22023';
  end if;
  if p_status is null or p_status not in ('draft','scheduled') then
    raise exception 'Choose draft or scheduled.' using errcode='22023';
  end if;
  if p_status='scheduled' and (p_scheduled_for is null or p_scheduled_for <= now()) then
    raise exception 'Choose a future publication date and time.' using errcode='22023';
  end if;
  if p_destination is null or position(chr(92) in p_destination)>0
     or (p_destination like '/%' and left(p_destination,2)='//')
     or not (p_destination like '/%' or p_destination like './%') then
    raise exception 'Announcement destination must remain within Clariva.' using errcode='22023';
  end if;
  if p_audience_type is null or p_audience_type not in ('all','role','level')
     or (p_audience_type='all' and p_audience_value is not null)
     or (p_audience_type='role' and (p_audience_value is null or p_audience_value not in ('student','admin','owner')))
     or (p_audience_type='level' and (p_audience_value is null or p_audience_value not in ('100','200','300','400','500'))) then
    raise exception 'The selected audience is invalid.' using errcode='22023';
  end if;
  if p_announcement_id is null then
    insert into public.announcements(title,message,destination,audience_type,audience_value,published_by,published_at,status,scheduled_for)
    values(btrim(p_title),btrim(p_message),p_destination,p_audience_type,p_audience_value,auth.uid(),null,p_status,p_scheduled_for)
    returning id into v_id;
  else
    update public.announcements
       set title=btrim(p_title),message=btrim(p_message),destination=p_destination,
           audience_type=p_audience_type,audience_value=p_audience_value,
           status=p_status,scheduled_for=p_scheduled_for,updated_at=now()
     where id=p_announcement_id and published_by=auth.uid()
       and status in ('draft','scheduled')
    returning id into v_id;
    if v_id is null then raise exception 'Only your draft or scheduled announcements can be edited.' using errcode='42501'; end if;
  end if;
  return v_id;
end;
$function$;

create or replace function public.admin_cancel_scheduled_announcement(p_announcement_id uuid)
returns boolean language plpgsql security definer set search_path=''
as $function$
begin
  if auth.uid() is null or not private.is_clariva_admin_or_owner() then
    raise exception 'Administrator access required.' using errcode='42501';
  end if;
  update public.announcements set status='cancelled',updated_at=now()
   where id=p_announcement_id and status in ('draft','scheduled');
  return found;
end;
$function$;

create or replace function private.publish_due_clariva_announcements()
returns integer language plpgsql security definer set search_path=''
as $function$
declare v_count integer := 0; a public.announcements%rowtype; v_recipients integer;
begin
  for a in
    select * from public.announcements
     where status='scheduled' and scheduled_for <= now()
     order by scheduled_for
     for update skip locked
  loop
    insert into public.announcement_recipients(announcement_id,user_id)
    select a.id,s.user_id from public.students s
     where s.user_id is not null and s."Verified" is true
       and (a.audience_type='all'
         or (a.audience_type='role' and lower(coalesce(s."Role",''))=a.audience_value)
         or (a.audience_type='level' and lower(coalesce(s."Role",''))='student' and s."Level"=a.audience_value))
    on conflict do nothing;
    get diagnostics v_recipients = row_count;
    insert into public.notifications(user_id,event_type,title,message,destination,announcement_id,metadata)
    select ar.user_id,'announcement',a.title,a.message,a.destination,a.id,jsonb_build_object('announcement_id',a.id)
      from public.announcement_recipients ar
     where ar.announcement_id=a.id
       and not exists (select 1 from public.notifications n where n.announcement_id=a.id and n.user_id=ar.user_id);
    update public.announcements set status='published',published_at=now(),
      recipient_count=(select count(*) from public.announcement_recipients where announcement_id=a.id),
      updated_at=now()
     where id=a.id;
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$function$;

revoke all on function public.admin_save_announcement(text,text,text,text,text,text,timestamptz,uuid) from public,anon;
revoke all on function public.admin_cancel_scheduled_announcement(uuid) from public,anon;
revoke all on function private.publish_due_clariva_announcements() from public,anon,authenticated;
grant execute on function public.admin_save_announcement(text,text,text,text,text,text,timestamptz,uuid) to authenticated;
grant execute on function public.admin_cancel_scheduled_announcement(uuid) to authenticated;

do $schedule$
begin
  if not exists(select 1 from cron.job where jobname='clariva-publish-scheduled-announcements') then
    perform cron.schedule('clariva-publish-scheduled-announcements','* * * * *',
      'select private.publish_due_clariva_announcements();');
  end if;
end;
$schedule$;

-- Preserve chronological history and include scheduled announcement notifications
-- in the existing generic push-dispatch queue.
alter table public.announcements add column if not exists created_at timestamptz not null default now();

drop index if exists public.notifications_push_pending_idx;
create index notifications_push_pending_idx
  on public.notifications (created_at)
  where push_sent_at is null
    and event_type in ('new_registration','resource_uploaded','resource_deleted','platform','announcement');

create or replace function public.claim_clariva_push_notifications(p_limit integer default 200)
returns table(notification_id uuid,user_id uuid,title text,message text,destination text)
language plpgsql security definer set search_path=''
as $function$
begin
  if coalesce((select auth.jwt()->>'role'),'') <> 'service_role' then
    raise exception 'Service role required.' using errcode='42501';
  end if;
  return query
  with candidates as (
    select n.id from public.notifications n
     where n.event_type in ('new_registration','resource_uploaded','resource_deleted','platform','announcement')
       and n.push_sent_at is null
       and (n.push_attempted_at is null or n.push_attempted_at < now()-interval '15 minutes')
     order by n.created_at asc for update skip locked
     limit greatest(1,least(coalesce(p_limit,200),500))
  ), claimed as (
    update public.notifications n set push_attempted_at=now()
      from candidates c where n.id=c.id
      returning n.id,n.user_id,n.title,n.message,n.destination
  )
  select c.id,c.user_id,c.title,c.message,c.destination from claimed c;
end;
$function$;
revoke all on function public.claim_clariva_push_notifications(integer) from public,anon,authenticated;
grant execute on function public.claim_clariva_push_notifications(integer) to service_role;
