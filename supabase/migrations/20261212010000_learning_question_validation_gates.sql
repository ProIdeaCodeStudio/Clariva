-- Controlled validation gates for centrally curated CBT questions.
-- Structural validation is automated; mathematical correctness remains an explicit review gate.

create table if not exists private.learning_question_validation (
  question_id uuid primary key references public.learning_questions(id) on delete cascade,
  content_version integer not null,
  content_fingerprint text not null,
  structural_status text not null default 'pending'
    check (structural_status in ('pending','passed','failed')),
  structural_errors jsonb not null default '[]'::jsonb
    check (jsonb_typeof(structural_errors) = 'array'),
  mathematical_review_status text not null default 'pending'
    check (mathematical_review_status in ('pending','verified','rejected')),
  verification_note text,
  verified_by uuid references auth.users(id) on delete set null,
  verified_at timestamptz,
  validated_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint learning_question_validation_review_consistency check (
    (mathematical_review_status = 'verified' and verified_by is not null and verified_at is not null
      and length(btrim(coalesce(verification_note,''))) >= 20)
    or mathematical_review_status <> 'verified'
  )
);

alter table private.learning_question_validation enable row level security;
revoke all on private.learning_question_validation from public, anon, authenticated;

create or replace function private.validate_learning_question(p_question_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_q public.learning_questions%rowtype;
  v_errors jsonb := '[]'::jsonb;
  v_option_count integer := 0;
  v_distinct_ids integer := 0;
  v_valid_texts integer := 0;
  v_key text;
  v_key_exists boolean := false;
  v_duplicate boolean := false;
  v_old_version integer;
  v_fingerprint text;
  v_old_fingerprint text;
begin
  if not private.is_clariva_admin_or_owner() then
    raise exception 'Only a verified Clariva administrator or owner can validate question content.';
  end if;

  select * into v_q
  from public.learning_questions
  where id = p_question_id
  for update;

  if not found then raise exception 'Question not found.'; end if;

  if length(btrim(coalesce(v_q.stem,''))) < 12 then
    v_errors := v_errors || jsonb_build_array('Question stem is missing or too short.');
  end if;

  if jsonb_typeof(v_q.options) <> 'array' then
    v_errors := v_errors || jsonb_build_array('Options must be a JSON array.');
  else
    select count(*),
      count(distinct nullif(btrim(coalesce(o.value->>'id',o.value->>'option_id','')),'')),
      count(*) filter (where length(btrim(coalesce(o.value->>'text',o.value->>'label',o.value->>'value',''))) > 0)
    into v_option_count,v_distinct_ids,v_valid_texts
    from jsonb_array_elements(v_q.options) as o(value);

    if v_option_count <> 4 then
      v_errors := v_errors || jsonb_build_array('Exactly four answer options are required.');
    end if;
    if v_distinct_ids <> v_option_count then
      v_errors := v_errors || jsonb_build_array('Every option must have a non-empty, unique id.');
    end if;
    if v_valid_texts <> v_option_count then
      v_errors := v_errors || jsonb_build_array('Every option must have non-empty display text.');
    end if;
  end if;

  if length(btrim(coalesce(v_q.explanation,''))) < 12 then
    v_errors := v_errors || jsonb_build_array('A meaningful explanation is required.');
  end if;
  if v_q.level not in (100,200,300,400,500) then
    v_errors := v_errors || jsonb_build_array('Academic level is invalid.');
  end if;
  if v_q.semester is null or v_q.semester not in (1,2) then
    v_errors := v_errors || jsonb_build_array('Semester is required and must be 1 or 2.');
  end if;
  if length(btrim(coalesce(v_q.course_code,''))) = 0 then
    v_errors := v_errors || jsonb_build_array('Course code is required.');
  end if;
  if v_q.difficulty not in ('easy','medium','hard') then
    v_errors := v_errors || jsonb_build_array('Difficulty must be easy, medium, or hard.');
  end if;
  if v_q.provenance_class <> 'AI_GENERATED' then
    v_errors := v_errors || jsonb_build_array('This ingestion path only accepts AI_GENERATED questions.');
  end if;

  select k.correct_option_id into v_key
  from private.learning_question_keys k
  where k.question_id = p_question_id;

  if v_key is null then
    v_errors := v_errors || jsonb_build_array('A private answer key is missing.');
  elsif jsonb_typeof(v_q.options) = 'array' then
    select exists (
      select 1 from jsonb_array_elements(v_q.options) o(value)
      where coalesce(o.value->>'id',o.value->>'option_id','') = v_key
    ) into v_key_exists;
    if not v_key_exists then
      v_errors := v_errors || jsonb_build_array('The private answer key does not match an option id.');
    end if;
  end if;

  select exists (
    select 1 from public.learning_questions other
    where other.id <> p_question_id
      and other.course_code = v_q.course_code
      and other.level = v_q.level
      and lower(regexp_replace(btrim(other.stem), '\s+', ' ', 'g')) =
          lower(regexp_replace(btrim(v_q.stem), '\s+', ' ', 'g'))
      and other.review_status not in ('retired','superseded','rejected')
  ) into v_duplicate;
  if v_duplicate then
    v_errors := v_errors || jsonb_build_array('A duplicate or near-identical normalized stem already exists for this course and level.');
  end if;

  v_fingerprint := md5(concat_ws('|',v_q.stem,v_q.options::text,v_q.explanation,
    v_q.course_code,v_q.level::text,v_q.semester::text,v_q.difficulty,v_q.provenance_class,v_key));

  select content_version,content_fingerprint into v_old_version,v_old_fingerprint
  from private.learning_question_validation
  where question_id = p_question_id;

  insert into private.learning_question_validation (
    question_id,content_version,content_fingerprint,structural_status,structural_errors,
    mathematical_review_status,verification_note,verified_by,verified_at,validated_at,updated_at
  ) values (
    p_question_id,v_q.content_version,v_fingerprint,
    case when jsonb_array_length(v_errors)=0 then 'passed' else 'failed' end,
    v_errors,
    case when v_old_version = v_q.content_version and v_old_fingerprint = v_fingerprint then
      coalesce((select mathematical_review_status from private.learning_question_validation where question_id=p_question_id),'pending')
    else 'pending' end,
    case when v_old_version = v_q.content_version and v_old_fingerprint = v_fingerprint then
      (select verification_note from private.learning_question_validation where question_id=p_question_id) else null end,
    case when v_old_version = v_q.content_version and v_old_fingerprint = v_fingerprint then
      (select verified_by from private.learning_question_validation where question_id=p_question_id) else null end,
    case when v_old_version = v_q.content_version and v_old_fingerprint = v_fingerprint then
      (select verified_at from private.learning_question_validation where question_id=p_question_id) else null end,
    now(),now()
  )
  on conflict (question_id) do update set
    content_version=excluded.content_version,
    content_fingerprint=excluded.content_fingerprint,
    structural_status=excluded.structural_status,
    structural_errors=excluded.structural_errors,
    mathematical_review_status=excluded.mathematical_review_status,
    verification_note=excluded.verification_note,
    verified_by=excluded.verified_by,
    verified_at=excluded.verified_at,
    validated_at=excluded.validated_at,
    updated_at=now();

  return jsonb_build_object(
    'question_id',p_question_id,
    'structural_status',case when jsonb_array_length(v_errors)=0 then 'passed' else 'failed' end,
    'errors',v_errors,
    'mathematical_review_status',case when v_old_version=v_q.content_version and v_old_fingerprint=v_fingerprint then
      coalesce((select mathematical_review_status from private.learning_question_validation where question_id=p_question_id),'pending')
      else 'pending' end
  );
end;
$function$;

create or replace function private.record_learning_question_math_review(
  p_question_id uuid,
  p_status text,
  p_verification_note text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_q public.learning_questions%rowtype;
begin
  if not private.is_clariva_admin_or_owner() then
    raise exception 'Only a verified Clariva administrator or owner can record a mathematical review.';
  end if;
  if p_status not in ('verified','rejected') then
    raise exception 'Review status must be verified or rejected.';
  end if;
  if length(btrim(coalesce(p_verification_note,''))) < 20 then
    raise exception 'A review note of at least 20 characters is required.';
  end if;

  select * into v_q from public.learning_questions where id=p_question_id for update;
  if not found then raise exception 'Question not found.'; end if;

  perform private.validate_learning_question(p_question_id);

  update private.learning_question_validation
  set mathematical_review_status=p_status,
      verification_note=btrim(p_verification_note),
      verified_by=case when p_status='verified' then auth.uid() else null end,
      verified_at=case when p_status='verified' then now() else null end,
      updated_at=now()
  where question_id=p_question_id
    and structural_status='passed'
    and content_version=v_q.content_version;

  if not found then
    raise exception 'Structural validation must pass before mathematical review can be recorded.';
  end if;

  return jsonb_build_object('question_id',p_question_id,'mathematical_review_status',p_status);
end;
$function$;

create or replace function private.publish_learning_question(p_question_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_q public.learning_questions%rowtype;
  v_v private.learning_question_validation%rowtype;
begin
  if not private.is_clariva_admin_or_owner() then
    raise exception 'Only a verified Clariva administrator or owner can publish question content.';
  end if;

  select * into v_q from public.learning_questions where id=p_question_id for update;
  if not found then raise exception 'Question not found.'; end if;

  perform private.validate_learning_question(p_question_id);
  select * into v_v from private.learning_question_validation where question_id=p_question_id;

  if v_v.structural_status <> 'passed' or v_v.content_version <> v_q.content_version then
    raise exception 'Structural validation has not passed for the current question version.';
  end if;
  if v_v.mathematical_review_status <> 'verified' then
    raise exception 'Mathematical review must be verified before publication.';
  end if;
  if not exists (select 1 from private.learning_question_keys where question_id=p_question_id) then
    raise exception 'Private answer key is missing.';
  end if;

  update public.learning_questions
  set review_status='published',reviewed_by=auth.uid(),reviewed_at=now(),updated_at=now()
  where id=p_question_id;

  return jsonb_build_object('question_id',p_question_id,'review_status','published');
end;
$function$;

revoke all on function private.validate_learning_question(uuid) from public,anon;
revoke all on function private.record_learning_question_math_review(uuid,text,text) from public,anon;
revoke all on function private.publish_learning_question(uuid) from public,anon;
grant execute on function private.validate_learning_question(uuid) to authenticated;
grant execute on function private.record_learning_question_math_review(uuid,text,text) to authenticated;
grant execute on function private.publish_learning_question(uuid) to authenticated;

comment on table private.learning_question_validation is
'Private validation ledger. Structural checks are automated; mathematical correctness requires an explicit review record before publication.';
