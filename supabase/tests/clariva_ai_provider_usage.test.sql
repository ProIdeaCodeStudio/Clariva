begin;

insert into auth.users (id)
values ('20000000-0000-4000-8000-000000000001')
on conflict (id) do nothing;

select set_config('request.jwt.claims', '{"role":"service_role"}', true);

select public.record_clariva_ai_usage(
  '20000000-0000-4000-8000-000000000001',
  'groq', 'qwen/qwen3.8-27b', 1200, 900, 2100, 0, true, 200, 430, null
);

select public.record_clariva_ai_usage(
  '20000000-0000-4000-8000-000000000001',
  'openrouter', 'openrouter/free', 700, 500, 1200, 0, true, 200, 850, null
);

do $$
declare
  v_count integer;
  v_provider text;
  v_total_tokens integer;
  v_openrouter_count integer;
begin
  select count(*), max(provider) filter (where provider = 'groq'),
         max(total_tokens) filter (where provider = 'groq'),
         count(*) filter (where provider = 'openrouter')
  into v_count, v_provider, v_total_tokens, v_openrouter_count
  from private.clariva_ai_usage_events
  where user_id = '20000000-0000-4000-8000-000000000001';

  if v_count <> 2 or v_provider <> 'groq' or v_total_tokens <> 2100 or v_openrouter_count <> 1 then
    raise exception 'provider usage telemetry was not recorded correctly for Groq and OpenRouter';
  end if;

  if has_table_privilege('authenticated', 'private.clariva_ai_usage_events', 'select') then
    raise exception 'authenticated users must not read provider telemetry directly';
  end if;

  if has_function_privilege('anon', 'public.record_clariva_ai_usage(uuid,text,text,integer,integer,integer,numeric,boolean,integer,integer,text)', 'execute')
     or has_function_privilege('authenticated', 'public.record_clariva_ai_usage(uuid,text,text,integer,integer,integer,numeric,boolean,integer,integer,text)', 'execute') then
    raise exception 'only the service role may execute the telemetry RPC';
  end if;
end
$$;

select set_config('request.jwt.claim.sub', '20000000-0000-4000-8000-000000000001', true);
select set_config('request.jwt.claims', '{"role":"authenticated","sub":"20000000-0000-4000-8000-000000000001"}', true);

do $owner_check$
begin
  begin
    perform public.owner_clariva_ai_usage_overview(7);
    raise exception 'non-owner must not read AI provider monitoring';
  exception when insufficient_privilege then
    null;
  end;
end
$owner_check$;

insert into auth.users (id)
values ('20000000-0000-4000-8000-000000000002')
on conflict (id) do nothing;
insert into public.students (user_id, "Role", "Verified", password_reset_required)
values ('20000000-0000-4000-8000-000000000002', 'owner', true, false)
on conflict (user_id) do update
set "Role" = excluded."Role", "Verified" = excluded."Verified", password_reset_required = excluded.password_reset_required;

select set_config('request.jwt.claim.sub', '20000000-0000-4000-8000-000000000002', true);
select set_config('request.jwt.claims', '{"role":"authenticated","sub":"20000000-0000-4000-8000-000000000002"}', true);

do $owner_access$
declare
  v_summary jsonb;
begin
  select public.owner_clariva_ai_usage_overview(7) into v_summary;
  if v_summary ->> 'total_requests' <> '2' then
    raise exception 'verified owner should receive aggregate provider usage';
  end if;
  if v_summary ->> 'input_tokens' <> '1900' or v_summary ->> 'output_tokens' <> '1400' then
    raise exception 'verified owner should receive separate input and output token totals';
  end if;
  if v_summary ? 'user_id' then
    raise exception 'owner usage response must not expose user identifiers';
  end if;
  if jsonb_array_length(v_summary -> 'providers') < 2 then
    raise exception 'owner usage response should include provider/model aggregates';
  end if;
end
$owner_access$;

rollback;
