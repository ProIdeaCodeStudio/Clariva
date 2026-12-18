-- Private provider-level usage telemetry for Clariva AI.
-- Store token counts and operational metadata only; never store prompts or answers.
create table if not exists private.clariva_ai_usage_events (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  provider text not null check (provider in ('groq', 'cloudflare')),
  model text not null check (length(model) between 1 and 160),
  prompt_tokens integer not null default 0 check (prompt_tokens >= 0),
  completion_tokens integer not null default 0 check (completion_tokens >= 0),
  total_tokens integer not null default 0 check (total_tokens >= 0),
  estimated_neurons numeric(14,3) not null default 0 check (estimated_neurons >= 0),
  success boolean not null,
  http_status smallint,
  latency_ms integer not null default 0 check (latency_ms >= 0),
  error_code text,
  created_at timestamptz not null default now()
);

create index if not exists clariva_ai_usage_events_created_at_idx
  on private.clariva_ai_usage_events (created_at desc);
create index if not exists clariva_ai_usage_events_provider_created_at_idx
  on private.clariva_ai_usage_events (provider, created_at desc);
create index if not exists clariva_ai_usage_events_user_created_at_idx
  on private.clariva_ai_usage_events (user_id, created_at desc);

alter table private.clariva_ai_usage_events enable row level security;
revoke all on table private.clariva_ai_usage_events from public, anon, authenticated;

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
  if p_provider not in ('groq', 'cloudflare') then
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

revoke all on function public.record_clariva_ai_usage(uuid, text, text, integer, integer, integer, numeric, boolean, integer, integer, text) from public, anon, authenticated;
grant execute on function public.record_clariva_ai_usage(uuid, text, text, integer, integer, integer, numeric, boolean, integer, integer, text) to service_role;
