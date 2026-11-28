-- Fix multi-word course-representative candidate search.
-- Split on POSIX whitespace so SQL string escaping cannot turn the regex
-- into a literal backslash sequence. Matching remains case-insensitive,
-- token-based, and independent of the order of name words.

create or replace function private.admin_list_course_rep_candidates_internal(
  p_search text default null
)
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
       select 1
       from public.students s
       where s.user_id = (select auth.uid())
         and s.password_reset_required is true
     ) then
    raise exception 'Complete your required password reset before managing course-representative appointments.'
      using errcode = '42501';
  end if;

  v_tokens := case
    when nullif(btrim(coalesce(p_search, '')), '') is null then array[]::text[]
    else regexp_split_to_array(lower(btrim(p_search)), '[[:space:]]+')
  end;

  return query
  select
    s.user_id,
    coalesce(nullif(s."Name", ''), 'Clariva member')::text,
    s."Level"::text,
    coalesce(s."E-mail", '')::text,
    (
      s.user_id = (select auth.uid())
      and lower(coalesce(s."Role", '')) in ('admin', 'owner')
    )
  from public.students s
  where s.user_id is not null
    and (
      (
        lower(coalesce(s."Role", '')) = 'student'
        and s."Level" in ('100', '200', '300', '400', '500')
      )
      or (
        s.user_id = (select auth.uid())
        and lower(coalesce(s."Role", '')) in ('admin', 'owner')
      )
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
  order by
    (s.user_id = (select auth.uid())) desc,
    s."Name" nulls last
  limit 100;
end;
$function$;

revoke all on function private.admin_list_course_rep_candidates_internal(text) from public, anon;
grant execute on function private.admin_list_course_rep_candidates_internal(text) to authenticated;
