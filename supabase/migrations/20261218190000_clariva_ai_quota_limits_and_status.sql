-- Raise Clariva AI daily safeguards and expose a read-only remaining-quota status.
-- Per verified account: 20 accepted requests/day.
-- Entire platform: 100 accepted requests/day.
-- Dates use Africa/Lagos, matching the existing quota bucket.

create or replace function public.consume_clariva_ai_quota()
returns table (
  allowed boolean,
  user_remaining integer,
  global_remaining integer
)
language plpgsql
security definer
set search_path = pg_catalog, public, private
as $$
declare
  v_user_id uuid := auth.uid();
  v_day date := (now() at time zone 'Africa/Lagos')::date;
  v_user_scope text;
  v_user_count integer;
  v_global_count integer;
  v_user_limit constant integer := 20;
  v_global_limit constant integer := 100;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  v_user_scope := 'user:' || v_user_id::text;
  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended('clariva-ai:' || v_day::text, 0)
  );

  insert into private.clariva_ai_usage_daily (usage_date, scope_key, request_count)
  values (v_day, 'global', 0), (v_day, v_user_scope, 0)
  on conflict (usage_date, scope_key) do nothing;

  select request_count into v_global_count
  from private.clariva_ai_usage_daily
  where usage_date = v_day and scope_key = 'global';

  select request_count into v_user_count
  from private.clariva_ai_usage_daily
  where usage_date = v_day and scope_key = v_user_scope;

  if v_user_count >= v_user_limit or v_global_count >= v_global_limit then
    return query select
      false,
      greatest(0, v_user_limit - v_user_count),
      greatest(0, v_global_limit - v_global_count);
    return;
  end if;

  update private.clariva_ai_usage_daily
  set request_count = request_count + 1, updated_at = now()
  where usage_date = v_day and scope_key in ('global', v_user_scope);

  return query select
    true,
    greatest(0, v_user_limit - v_user_count - 1),
    greatest(0, v_global_limit - v_global_count - 1);
end;
$$;

create or replace function public.get_clariva_ai_quota_status()
returns table (
  user_remaining integer,
  global_remaining integer
)
language plpgsql
security definer
set search_path = pg_catalog, public, private
as $$
declare
  v_user_id uuid := auth.uid();
  v_day date := (now() at time zone 'Africa/Lagos')::date;
  v_user_count integer := 0;
  v_global_count integer := 0;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  select coalesce(max(request_count) filter (where scope_key = 'global'), 0),
         coalesce(max(request_count) filter (where scope_key = 'user:' || v_user_id::text), 0)
    into v_global_count, v_user_count
  from private.clariva_ai_usage_daily
  where usage_date = v_day
    and scope_key in ('global', 'user:' || v_user_id::text);

  return query select greatest(0, 20 - v_user_count), greatest(0, 100 - v_global_count);
end;
$$;

revoke all on function public.consume_clariva_ai_quota() from public, anon;
grant execute on function public.consume_clariva_ai_quota() to authenticated;
revoke all on function public.get_clariva_ai_quota_status() from public, anon;
grant execute on function public.get_clariva_ai_quota_status() to authenticated;
