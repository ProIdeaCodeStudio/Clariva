-- Daily, account-wide and per-user limits for the Clariva AI assistant.
create table if not exists private.clariva_ai_usage_daily (
  usage_date date not null,
  scope_key text not null,
  request_count integer not null default 0 check (request_count >= 0),
  updated_at timestamptz not null default now(),
  primary key (usage_date, scope_key)
);

revoke all on table private.clariva_ai_usage_daily from public, anon, authenticated;

create or replace function public.consume_clariva_ai_quota(
  p_user_daily_limit integer default 5,
  p_global_daily_limit integer default 25
)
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
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  if p_user_daily_limit < 1 or p_global_daily_limit < 1 then
    raise exception 'Invalid quota limits' using errcode = '22023';
  end if;

  v_user_scope := 'user:' || v_user_id::text;

  -- Serialise quota updates for the current Clariva AI daily bucket.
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

  if v_user_count >= p_user_daily_limit or v_global_count >= p_global_daily_limit then
    return query select
      false,
      greatest(0, p_user_daily_limit - v_user_count),
      greatest(0, p_global_daily_limit - v_global_count);
    return;
  end if;

  update private.clariva_ai_usage_daily
  set request_count = request_count + 1, updated_at = now()
  where usage_date = v_day and scope_key in ('global', v_user_scope);

  return query select
    true,
    greatest(0, p_user_daily_limit - v_user_count - 1),
    greatest(0, p_global_daily_limit - v_global_count - 1);
end;
$$;

revoke all on function public.consume_clariva_ai_quota(integer, integer) from public, anon;
grant execute on function public.consume_clariva_ai_quota(integer, integer) to authenticated;
