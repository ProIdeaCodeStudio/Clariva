-- Allow verified Clariva administrators and owners to permanently delete announcements.
-- Remove the corresponding in-app notification rows before deleting the announcement.
create or replace function public.admin_delete_announcement(p_announcement_id uuid)
returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if auth.uid() is null or not private.is_clariva_admin_or_owner() then
    raise exception 'Administrator access required.' using errcode='42501';
  end if;

  if not exists (
    select 1 from public.announcements where id = p_announcement_id
  ) then
    return false;
  end if;

  delete from public.notifications
   where announcement_id = p_announcement_id;

  delete from public.announcements
   where id = p_announcement_id;

  return found;
end;
$function$;

revoke all on function public.admin_delete_announcement(uuid) from public, anon;
grant execute on function public.admin_delete_announcement(uuid) to authenticated;
