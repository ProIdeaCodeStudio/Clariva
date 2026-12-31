-- Fix deletion token FK and support administrator-only announcement test audience.
alter table public.announcements drop constraint if exists announcements_audience_type_check;
alter table public.announcements add constraint announcements_audience_type_check
  check (audience_type in ('all','role','level','self'));
alter table public.announcements drop constraint if exists announcement_audience_value;
alter table public.announcements add constraint announcement_audience_value check (
  (audience_type='all' and audience_value is null)
  or (audience_type='role' and audience_value in ('student','admin','owner'))
  or (audience_type='level' and audience_value in ('100','200','300','400','500'))
  or (audience_type='self' and audience_value is not null and audience_value ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}create or replace function public.admin_delete_announcement(p_announcement_id uuid)
returns boolean language plpgsql security definer set search_path=''
as $function$
begin
  if auth.uid() is null or not private.is_clariva_admin_or_owner() then
    raise exception 'Administrator access required.' using errcode='42501';
  end if;
  if not exists(select 1 from public.announcements where id=p_announcement_id) then return false; end if;
  delete from public.clariva_notification_action_tokens
   where notification_id in (select id from public.notifications where announcement_id=p_announcement_id);
  delete from public.notifications where announcement_id=p_announcement_id;
  delete from public.announcements where id=p_announcement_id;
  return found;
end;
$function$;

create or replace function public.admin_save_announcement(
  p_title text,p_message text,p_audience_type text,p_audience_value text default null,
  p_destination text default './',p_status text default 'draft',
  p_scheduled_for timestamptz default null,p_announcement_id uuid default null
) returns uuid language plpgsql security definer set search_path=''
as $function$
declare v_id uuid; v_audience_value text;
begin
  if auth.uid() is null or not private.is_clariva_admin_or_owner() then raise exception 'Administrator access required.' using errcode='42501'; end if;
  if length(btrim(coalesce(p_title,''))) not between 1 and 100 or length(btrim(coalesce(p_message,''))) not between 1 and 500 then
    raise exception 'Provide a title and message within the allowed length.' using errcode='22023'; end if;
  if p_status is null or p_status not in ('draft','scheduled') then raise exception 'Choose draft or scheduled.' using errcode='22023'; end if;
  if p_status='scheduled' and (p_scheduled_for is null or p_scheduled_for<=now()) then raise exception 'Choose a future publication date and time.' using errcode='22023'; end if;
  if p_destination is null or position(chr(92) in p_destination)>0 or (p_destination like '/%' and left(p_destination,2)='//')
    or not (p_destination like '/%' or p_destination like './%') then raise exception 'Announcement destination must remain within Clariva.' using errcode='22023'; end if;
  if p_audience_type is null or p_audience_type not in ('all','role','level','self')
    or (p_audience_type='all' and p_audience_value is not null)
    or (p_audience_type='role' and (p_audience_value is null or p_audience_value not in ('student','admin','owner')))
    or (p_audience_type='level' and (p_audience_value is null or p_audience_value not in ('100','200','300','400','500')))
    or (p_audience_type='self' and p_audience_value is not null) then raise exception 'The selected audience is invalid.' using errcode='22023'; end if;
  v_audience_value:=case when p_audience_type='self' then auth.uid()::text else p_audience_value end;
  if p_announcement_id is null then
    insert into public.announcements(title,message,destination,audience_type,audience_value,published_by,published_at,status,scheduled_for)
    values(btrim(p_title),btrim(p_message),p_destination,p_audience_type,v_audience_value,auth.uid(),null,p_status,p_scheduled_for) returning id into v_id;
  else
    update public.announcements set title=btrim(p_title),message=btrim(p_message),destination=p_destination,
      audience_type=p_audience_type,audience_value=v_audience_value,status=p_status,scheduled_for=p_scheduled_for,updated_at=now()
      where id=p_announcement_id and published_by=auth.uid() and status in ('draft','scheduled') returning id into v_id;
    if v_id is null then raise exception 'Only your draft or scheduled announcements can be edited.' using errcode='42501'; end if;
  end if;
  return v_id;
end;
$function$;

create or replace function private.publish_due_clariva_announcements()
returns integer language plpgsql security definer set search_path=''
as $function$
declare v_count integer:=0; a public.announcements%rowtype;
begin
  for a in select * from public.announcements where status='scheduled' and scheduled_for<=now() order by scheduled_for for update skip locked
  loop
    insert into public.announcement_recipients(announcement_id,user_id)
    select a.id,s.user_id from public.students s where s.user_id is not null and s."Verified" is true
      and (a.audience_type='all'
        or (a.audience_type='role' and lower(coalesce(s."Role",''))=a.audience_value)
        or (a.audience_type='level' and lower(coalesce(s."Role",''))='student' and s."Level"=a.audience_value)
        or (a.audience_type='self' and s.user_id::text=a.audience_value))
    on conflict do nothing;
    insert into public.notifications(user_id,event_type,title,message,destination,announcement_id,metadata)
    select ar.user_id,'announcement',a.title,a.message,a.destination,a.id,jsonb_build_object('announcement_id',a.id)
      from public.announcement_recipients ar where ar.announcement_id=a.id
      and not exists(select 1 from public.notifications n where n.announcement_id=a.id and n.user_id=ar.user_id);
    update public.announcements set status='published',published_at=now(),
      recipient_count=(select count(*) from public.announcement_recipients where announcement_id=a.id),updated_at=now()
      where id=a.id;
    v_count:=v_count+1;
  end loop;
  return v_count;
end;
$function$;
)
);
create or replace function public.admin_delete_announcement(p_announcement_id uuid)
returns boolean language plpgsql security definer set search_path=''
as $function$
begin
  if auth.uid() is null or not private.is_clariva_admin_or_owner() then
    raise exception 'Administrator access required.' using errcode='42501';
  end if;
  if not exists(select 1 from public.announcements where id=p_announcement_id) then return false; end if;
  delete from public.clariva_notification_action_tokens
   where notification_id in (select id from public.notifications where announcement_id=p_announcement_id);
  delete from public.notifications where announcement_id=p_announcement_id;
  delete from public.announcements where id=p_announcement_id;
  return found;
end;
$function$;

create or replace function public.admin_save_announcement(
  p_title text,p_message text,p_audience_type text,p_audience_value text default null,
  p_destination text default './',p_status text default 'draft',
  p_scheduled_for timestamptz default null,p_announcement_id uuid default null
) returns uuid language plpgsql security definer set search_path=''
as $function$
declare v_id uuid; v_audience_value text;
begin
  if auth.uid() is null or not private.is_clariva_admin_or_owner() then raise exception 'Administrator access required.' using errcode='42501'; end if;
  if length(btrim(coalesce(p_title,''))) not between 1 and 100 or length(btrim(coalesce(p_message,''))) not between 1 and 500 then
    raise exception 'Provide a title and message within the allowed length.' using errcode='22023'; end if;
  if p_status is null or p_status not in ('draft','scheduled') then raise exception 'Choose draft or scheduled.' using errcode='22023'; end if;
  if p_status='scheduled' and (p_scheduled_for is null or p_scheduled_for<=now()) then raise exception 'Choose a future publication date and time.' using errcode='22023'; end if;
  if p_destination is null or position(chr(92) in p_destination)>0 or (p_destination like '/%' and left(p_destination,2)='//')
    or not (p_destination like '/%' or p_destination like './%') then raise exception 'Announcement destination must remain within Clariva.' using errcode='22023'; end if;
  if p_audience_type is null or p_audience_type not in ('all','role','level','self')
    or (p_audience_type='all' and p_audience_value is not null)
    or (p_audience_type='role' and (p_audience_value is null or p_audience_value not in ('student','admin','owner')))
    or (p_audience_type='level' and (p_audience_value is null or p_audience_value not in ('100','200','300','400','500')))
    or (p_audience_type='self' and p_audience_value is not null) then raise exception 'The selected audience is invalid.' using errcode='22023'; end if;
  v_audience_value:=case when p_audience_type='self' then auth.uid()::text else p_audience_value end;
  if p_announcement_id is null then
    insert into public.announcements(title,message,destination,audience_type,audience_value,published_by,published_at,status,scheduled_for)
    values(btrim(p_title),btrim(p_message),p_destination,p_audience_type,v_audience_value,auth.uid(),null,p_status,p_scheduled_for) returning id into v_id;
  else
    update public.announcements set title=btrim(p_title),message=btrim(p_message),destination=p_destination,
      audience_type=p_audience_type,audience_value=v_audience_value,status=p_status,scheduled_for=p_scheduled_for,updated_at=now()
      where id=p_announcement_id and published_by=auth.uid() and status in ('draft','scheduled') returning id into v_id;
    if v_id is null then raise exception 'Only your draft or scheduled announcements can be edited.' using errcode='42501'; end if;
  end if;
  return v_id;
end;
$function$;

create or replace function private.publish_due_clariva_announcements()
returns integer language plpgsql security definer set search_path=''
as $function$
declare v_count integer:=0; a public.announcements%rowtype;
begin
  for a in select * from public.announcements where status='scheduled' and scheduled_for<=now() order by scheduled_for for update skip locked
  loop
    insert into public.announcement_recipients(announcement_id,user_id)
    select a.id,s.user_id from public.students s where s.user_id is not null and s."Verified" is true
      and (a.audience_type='all'
        or (a.audience_type='role' and lower(coalesce(s."Role",''))=a.audience_value)
        or (a.audience_type='level' and lower(coalesce(s."Role",''))='student' and s."Level"=a.audience_value)
        or (a.audience_type='self' and s.user_id::text=a.audience_value))
    on conflict do nothing;
    insert into public.notifications(user_id,event_type,title,message,destination,announcement_id,metadata)
    select ar.user_id,'announcement',a.title,a.message,a.destination,a.id,jsonb_build_object('announcement_id',a.id)
      from public.announcement_recipients ar where ar.announcement_id=a.id
      and not exists(select 1 from public.notifications n where n.announcement_id=a.id and n.user_id=ar.user_id);
    update public.announcements set status='published',published_at=now(),
      recipient_count=(select count(*) from public.announcement_recipients where announcement_id=a.id),updated_at=now()
      where id=a.id;
    v_count:=v_count+1;
  end loop;
  return v_count;
end;
$function$;
