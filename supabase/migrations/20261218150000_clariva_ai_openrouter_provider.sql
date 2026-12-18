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
