-- Add OpenRouter as a server-side provider for the Clariva AI failover chain.
-- OpenRouter requests are restricted to free models and privacy-qualified endpoints.
alter table private.clariva_ai_usage_events
  drop constraint if exists clariva_ai_usage_events_provider_check;
alter table private.clariva_ai_usage_events
  add constraint clariva_ai_usage_events_provider_check
  check (provider in ('groq', 'cloudflare', 'openrouter'));

create or replace function public.record_clariva_ai_usage(
  p_user_id uuid,
  p_provider text,
  p_model text,
  p_prompt_tokens integer default 0,
  p_completion_tokens integer default 0,
  p_total_tokens integer default 0,
  p_estimated_neurons numeric default 0,
  p_success boolean default true,
  p_http_status integer default null,
  p_latency_ms integer default 0,
  p_error_code text default null
)
returns void
language plpgsql
security definer
set search_path = pg_catalog, public, private
as $$
begin
  if coalesce((nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'role'), '') <> 'service_role' then
    raise exception 'Service role required' using errcode = '42501';
  end if;
  if p_user_id is null then
    raise exception 'User id is required' using errcode = '22023';
  end if;
  if p_provider not in ('groq', 'cloudflare', 'openrouter') then
    raise exception 'Unsupported AI provider' using errcode = '22023';
  end if;
  if p_model is null or length(p_model) < 1 or length(p_model) > 160 then
    raise exception 'Invalid model identifier' using errcode = '22023';
  end if;
  if p_http_status is not null and (p_http_status < 100 or p_http_status > 599) then
    raise exception 'Invalid HTTP status' using errcode = '22023';
  end if;
  if coalesce(p_prompt_tokens, 0) < 0
     or coalesce(p_completion_tokens, 0) < 0
     or coalesce(p_total_tokens, 0) < 0
     or coalesce(p_estimated_neurons, 0) < 0
     or coalesce(p_latency_ms, 0) < 0 then
    raise exception 'Usage values cannot be negative' using errcode = '22023';
  end if;

  insert into private.clariva_ai_usage_events (
    user_id, provider, model, prompt_tokens, completion_tokens, total_tokens,
    estimated_neurons, success, http_status, latency_ms, error_code
  ) values (
    p_user_id, p_provider, p_model, coalesce(p_prompt_tokens, 0),
    coalesce(p_completion_tokens, 0), coalesce(p_total_tokens, 0),
    coalesce(p_estimated_neurons, 0), coalesce(p_success, true),
    p_http_status::smallint, coalesce(p_latency_ms, 0),
    left(nullif(p_error_code, ''), 64)
  );
end;
$$;

revoke all on function public.record_clariva_ai_usage(uuid, text, text, integer, integer, integer, numeric, boolean, integer, integer, text)
  from public, anon, authenticated;
grant execute on function public.record_clariva_ai_usage(uuid, text, text, integer, integer, integer, numeric, boolean, integer, integer, text)
  to service_role;


-- Recreate the narrow owner predicate here so this migration is self-contained in CI and production.
create or replace function private.is_verified_clariva_owner()
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public, auth
as $function$
  select exists (
    select 1 from public.students s
    where s.user_id = (select auth.uid())
      and s."Verified" is true
      and lower(coalesce(s."Role", '')) = 'owner'
      and s.password_reset_required is false
  );
$function$;
revoke all on function private.is_verified_clariva_owner() from public, anon, authenticated;

-- Owner-only, aggregate provider monitoring. No user IDs, prompts or completions are returned.
create or replace function public.owner_clariva_ai_usage_overview(p_days integer default 7)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, private
as $function$
declare
  v_days integer := greatest(1, least(coalesce(p_days, 7), 30));
  v_result jsonb;
begin
  if not private.is_verified_clariva_owner() then
    raise exception 'Verified owner access required' using errcode = '42501';
  end if;

  select jsonb_build_object(
    'window_days', v_days,
    'total_requests', count(*),
    'successful_requests', count(*) filter (where e.success is true),
    'failed_requests', count(*) filter (where e.success is false),
    'total_tokens', coalesce(sum(e.total_tokens), 0),
    'input_tokens', coalesce(sum(e.prompt_tokens), 0),
    'output_tokens', coalesce(sum(e.completion_tokens), 0),
    'estimated_cloudflare_neurons', coalesce(sum(e.estimated_neurons), 0),
    'providers', coalesce((
      select jsonb_agg(jsonb_build_object(
        'provider', p.provider,
        'model', p.model,
        'requests', p.requests,
        'successes', p.successes,
        'failures', p.failures,
        'total_tokens', p.total_tokens,
        'input_tokens', p.input_tokens,
        'output_tokens', p.output_tokens,
        'estimated_neurons', p.estimated_neurons,
        'average_latency_ms', p.average_latency_ms
      ) order by p.provider, p.model)
      from (
        select provider, model, count(*) as requests,
          count(*) filter (where success is true) as successes,
          count(*) filter (where success is false) as failures,
          coalesce(sum(total_tokens), 0) as total_tokens,
          coalesce(sum(prompt_tokens), 0) as input_tokens,
          coalesce(sum(completion_tokens), 0) as output_tokens,
          coalesce(sum(estimated_neurons), 0) as estimated_neurons,
          round(avg(latency_ms))::integer as average_latency_ms
        from private.clariva_ai_usage_events
        where created_at >= now() - make_interval(days => v_days)
        group by provider, model
      ) p
    ), '[]'::jsonb),
    'daily_usage', coalesce((
      select jsonb_agg(jsonb_build_object(
        'day', d.usage_day,
        'provider', d.provider,
        'requests', d.requests,
        'successes', d.successes,
        'failures', d.failures,
        'total_tokens', d.total_tokens,
        'input_tokens', d.input_tokens,
        'output_tokens', d.output_tokens,
        'estimated_neurons', d.estimated_neurons
      ) order by d.usage_day, d.provider)
      from (
        select date_trunc('day', created_at)::date as usage_day, provider,
          count(*) as requests,
          count(*) filter (where success is true) as successes,
          count(*) filter (where success is false) as failures,
          coalesce(sum(total_tokens), 0) as total_tokens,
          coalesce(sum(prompt_tokens), 0) as input_tokens,
          coalesce(sum(completion_tokens), 0) as output_tokens,
          coalesce(sum(estimated_neurons), 0) as estimated_neurons
        from private.clariva_ai_usage_events
        where created_at >= now() - make_interval(days => v_days)
        group by date_trunc('day', created_at)::date, provider
      ) d
    ), '[]'::jsonb),
    'recent_activity', coalesce((
      select jsonb_agg(jsonb_build_object(
        'provider', recent.provider,
        'model', recent.model,
        'success', recent.success,
        'http_status', recent.http_status,
        'total_tokens', recent.total_tokens,
        'prompt_tokens', recent.prompt_tokens,
        'completion_tokens', recent.completion_tokens,
        'estimated_neurons', recent.estimated_neurons,
        'latency_ms', recent.latency_ms,
        'error_code', recent.error_code,
        'created_at', recent.created_at
      ) order by recent.created_at desc)
      from (
        select provider, model, success, http_status, total_tokens,
          prompt_tokens, completion_tokens, estimated_neurons, latency_ms, error_code, created_at
        from private.clariva_ai_usage_events
        where created_at >= now() - make_interval(days => v_days)
        order by created_at desc
        limit 25
      ) recent
    ), '[]'::jsonb)
  ) into v_result
  from private.clariva_ai_usage_events e
  where e.created_at >= now() - make_interval(days => v_days);

  return coalesce(v_result, '{}'::jsonb);
end;
$function$;

revoke all on function public.owner_clariva_ai_usage_overview(integer) from public, anon;
grant execute on function public.owner_clariva_ai_usage_overview(integer) to authenticated;

comment on function public.owner_clariva_ai_usage_overview(integer) is
  'Returns aggregate provider/model usage, daily totals and limited recent request metadata to verified Clariva owners. Never returns user IDs, prompts or generated answers.';
