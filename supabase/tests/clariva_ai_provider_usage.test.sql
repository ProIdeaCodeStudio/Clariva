begin;

insert into auth.users (id)
values ('20000000-0000-4000-8000-000000000001')
on conflict (id) do nothing;

select set_config('request.jwt.claim.sub', '20000000-0000-4000-8000-000000000001', true);

select public.record_clariva_ai_usage(
  'groq', 'qwen/qwen3.8-27b', 1200, 900, 2100, 0, true, 200, 430, null
);

do $$
declare
  v_count integer;
  v_provider text;
  v_total_tokens integer;
begin
  select count(*), max(provider), max(total_tokens)
  into v_count, v_provider, v_total_tokens
  from private.clariva_ai_usage_events
  where user_id = auth.uid();

  if v_count <> 1 or v_provider <> 'groq' or v_total_tokens <> 2100 then
    raise exception 'provider usage telemetry was not recorded correctly';
  end if;

  if has_table_privilege('authenticated', 'private.clariva_ai_usage_events', 'select') then
    raise exception 'authenticated users must not read provider telemetry directly';
  end if;

  if has_function_privilege('anon', 'public.record_clariva_ai_usage(text,text,integer,integer,integer,numeric,boolean,integer,integer,text)', 'execute') then
    raise exception 'anonymous users must not execute the telemetry RPC';
  end if;
end
$$;

rollback;
