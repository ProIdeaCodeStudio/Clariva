create extension if not exists pgcrypto;

do $$
begin
  if not exists (select 1 from pg_roles where rolname='anon') then create role anon nologin; end if;
  if not exists (select 1 from pg_roles where rolname='authenticated') then create role authenticated nologin; end if;
  if not exists (select 1 from pg_roles where rolname='service_role') then create role service_role nologin; end if;
end
$$;

create schema auth;
create schema private;

create table auth.users (
  id uuid primary key
);

create or replace function auth.uid()
returns uuid
language sql
stable
as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;

create table public.students (
  user_id uuid primary key references auth.users(id) on delete cascade,
  "Role" text,
  "Verified" boolean,
  "Level" text default '100 Level',
  password_reset_required boolean
);

create or replace function private.is_clariva_admin_or_owner()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.students s
    where s.user_id = auth.uid()
      and s."Verified" is true
      and s.password_reset_required is not true
      and lower(coalesce(s."Role", '')) in ('admin', 'owner')
  )
$$;

grant usage on schema auth, private to authenticated;
grant execute on function auth.uid() to public;
grant execute on function private.is_clariva_admin_or_owner() to authenticated;

grant select on public.students to authenticated;

create table public.learning_questions (
  id uuid primary key default gen_random_uuid(),
  department text,
  level smallint not null check (level in (100,200,300,400,500)),
  semester smallint check (semester in (1,2)),
  course_code text not null,
  course_title text,
  topic text,
  stem text not null,
  options jsonb not null
    check (jsonb_typeof(options)='array' and jsonb_array_length(options) between 2 and 6),
  explanation text,
  difficulty text not null default 'medium'
    check (difficulty in ('easy','medium','hard')),
  provenance_class text not null
    check (provenance_class in ('NUC_ALIGNED_ORIGINAL','LECTURER_AUTHORED','INSTITUTION_CONTRIBUTED','VERIFIED_PAST_QUESTION','EXTERNAL_LICENSED','AI_GENERATED')),
  source_reference text,
  curriculum_framework text,
  curriculum_version text,
  review_status text not null default 'draft'
    check (review_status in ('draft','submitted','approved','rejected','retired','superseded','published','quarantined')),
  created_by uuid references auth.users(id) on delete set null,
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  version integer not null default 1 check (version > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  source_resource_id uuid,
  source_page_start integer,
  source_page_end integer,
  generation_model text,
  generated_at timestamptz,
  content_version integer not null default 1,
  constraint learning_questions_source_page_range check (
    (source_page_start is null and source_page_end is null)
    or (source_page_start > 0 and source_page_end >= source_page_start)
  )
);

alter table public.learning_questions enable row level security;
revoke all on public.learning_questions from public, anon;
grant select on public.learning_questions to authenticated;

create table private.learning_question_keys (
  question_id uuid primary key references public.learning_questions(id) on delete cascade,
  correct_option_id text not null
);
alter table private.learning_question_keys enable row level security;
revoke all on private.learning_question_keys from public, anon, authenticated;

create or replace function public.assert_true(p_condition boolean, p_message text)
returns void
language plpgsql
as $$
begin
  if p_condition is distinct from true then
    raise exception 'ASSERTION FAILED: %', p_message;
  end if;
end
$$;
