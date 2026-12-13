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


-- If a reviewer account is deleted, invalidate that review rather than leaving
-- a verified record with no reviewer identity or blocking account deletion.
create or replace function private.clear_deleted_learning_question_reviewer()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if old.verified_by is not null
     and new.verified_by is null
     and old.mathematical_review_status = 'verified'
     and new.mathematical_review_status = 'verified' then
    new.mathematical_review_status := 'pending';
    new.verification_note := null;
    new.verified_at := null;
    update public.learning_questions
    set review_status='draft',reviewed_by=null,reviewed_at=null,updated_at=now()
    where id=new.question_id
      and provenance_class='AI_GENERATED'
      and review_status='published';
  end if;
  return new;
end;
$function$;
revoke all on function private.clear_deleted_learning_question_reviewer() from public, anon, authenticated;

drop trigger if exists learning_question_validation_reviewer_deleted
  on private.learning_question_validation;
create trigger learning_question_validation_reviewer_deleted
before update of verified_by on private.learning_question_validation
for each row execute function private.clear_deleted_learning_question_reviewer();

-- Keep already-published AI-generated content out of student CBT if any
-- question meaning, answer, provenance or curriculum/source metadata changes.
-- Legacy non-AI question workflows are intentionally unaffected.
create or replace function private.draft_changed_ai_learning_question()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_content_changed boolean;
begin
  v_content_changed := (
    new.department is distinct from old.department
    or new.level is distinct from old.level
    or new.semester is distinct from old.semester
    or new.course_code is distinct from old.course_code
    or new.course_title is distinct from old.course_title
    or new.topic is distinct from old.topic
    or new.stem is distinct from old.stem
    or new.options is distinct from old.options
    or new.explanation is distinct from old.explanation
    or new.difficulty is distinct from old.difficulty
    or new.provenance_class is distinct from old.provenance_class
    or new.source_reference is distinct from old.source_reference
    or new.curriculum_framework is distinct from old.curriculum_framework
    or new.curriculum_version is distinct from old.curriculum_version
    or new.source_resource_id is distinct from old.source_resource_id
    or new.source_page_start is distinct from old.source_page_start
    or new.source_page_end is distinct from old.source_page_end
    or new.generation_model is distinct from old.generation_model
    or new.generated_at is distinct from old.generated_at
    or new.content_version is distinct from old.content_version
  );

  if (old.provenance_class = 'AI_GENERATED' or new.provenance_class = 'AI_GENERATED') and v_content_changed then
    -- Invalidate the ledger in the same transaction as the content edit.
    -- A later failed publication attempt must not roll this reset back.
    update private.learning_question_validation
    set structural_status='pending',
        structural_errors='[]'::jsonb,
        mathematical_review_status='pending',
        verification_note=null,
        verified_by=null,
        verified_at=null,
        validated_at=null,
        updated_at=now()
    where question_id=old.id;

    if old.review_status in ('submitted','approved','published','rejected') then
      new.review_status := 'draft';
      new.reviewed_by := null;
      new.reviewed_at := null;
    end if;
  end if;
  return new;
end;
$function$;
revoke all on function private.draft_changed_ai_learning_question() from public, anon, authenticated;

drop trigger if exists learning_questions_draft_changed_ai_content
  on public.learning_questions;
create trigger learning_questions_draft_changed_ai_content
before update of department, level, semester, course_code, course_title, topic,
  stem, options, explanation, difficulty, provenance_class, source_reference,
  curriculum_framework, curriculum_version, source_resource_id, source_page_start,
  source_page_end, generation_model, generated_at, content_version
on public.learning_questions
for each row execute function private.draft_changed_ai_learning_question();


-- A private answer-key change also changes the meaning of the question.
-- Invalidate prior structural/math review and withdraw published AI content.
create or replace function private.invalidate_learning_question_key_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_question_id uuid;
begin
  if tg_op = 'DELETE' then
    v_question_id := old.question_id;
  else
    if new.correct_option_id is not distinct from old.correct_option_id then
      return new;
    end if;
    v_question_id := new.question_id;
  end if;

  update private.learning_question_validation
  set structural_status='pending',
      structural_errors='[]'::jsonb,
      mathematical_review_status='pending',
      verification_note=null,
      verified_by=null,
      verified_at=null,
      validated_at=null,
      updated_at=now()
  where question_id=v_question_id;

  update public.learning_questions
  set review_status='draft',
      reviewed_by=null,
      reviewed_at=null,
      updated_at=now()
  where id=v_question_id
    and provenance_class='AI_GENERATED'
    and review_status in ('approved','published');

  if tg_op = 'DELETE' then return old; end if;
  return new;
end;
$function$;
revoke all on function private.invalidate_learning_question_key_change() from public, anon, authenticated;

drop trigger if exists learning_question_key_change_invalidates_review
  on private.learning_question_keys;
create trigger learning_question_key_change_invalidates_review
after update of correct_option_id or delete
on private.learning_question_keys
for each row execute function private.invalidate_learning_question_key_change();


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
      and upper(btrim(other.course_code)) = upper(btrim(v_q.course_code))
      and other.level = v_q.level
      and lower(regexp_replace(btrim(other.stem), '\s+', ' ', 'g')) =
          lower(regexp_replace(btrim(v_q.stem), '\s+', ' ', 'g'))
      and other.review_status not in ('retired','superseded','rejected')
  ) into v_duplicate;
  if v_duplicate then
    v_errors := v_errors || jsonb_build_array('An exact normalized duplicate stem already exists for this course and level.');
  end if;

  -- JSONB array serialization avoids delimiter ambiguity and covers all
  -- fields that can change question meaning, provenance or curriculum context.
  v_fingerprint := md5(jsonb_build_array(
    v_q.department,
    v_q.level,
    v_q.semester,
    v_q.course_code,
    v_q.course_title,
    v_q.topic,
    v_q.stem,
    v_q.options,
    v_q.explanation,
    v_q.difficulty,
    v_q.provenance_class,
    v_q.source_reference,
    v_q.curriculum_framework,
    v_q.curriculum_version,
    v_q.source_resource_id,
    v_q.source_page_start,
    v_q.source_page_end,
    v_q.generation_model,
    v_q.generated_at,
    v_q.content_version,
    v_key
  )::text);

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
  if p_status is null or p_status not in ('verified','rejected') then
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

  if p_status = 'rejected' then
    update public.learning_questions
    set review_status='rejected',reviewed_by=auth.uid(),reviewed_at=now(),updated_at=now()
    where id=p_question_id and review_status in ('approved','published');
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

-- Public RPC wrappers preserve the existing Supabase client convention:
-- browser code calls public RPCs; authorization remains inside the private functions.
create or replace function public.validate_learning_question(p_question_id uuid)
returns jsonb
language sql
security invoker
set search_path = pg_catalog, public, private
as $function$
  select private.validate_learning_question(p_question_id);
$function$;

create or replace function public.record_learning_question_math_review(
  p_question_id uuid,
  p_status text,
  p_verification_note text
)
returns jsonb
language sql
security invoker
set search_path = pg_catalog, public, private
as $function$
  select private.record_learning_question_math_review(
    p_question_id, p_status, p_verification_note
  );
$function$;

create or replace function public.publish_learning_question(p_question_id uuid)
returns jsonb
language sql
security invoker
set search_path = pg_catalog, public, private
as $function$
  select private.publish_learning_question(p_question_id);
$function$;

revoke all on function public.validate_learning_question(uuid) from public, anon;
revoke all on function public.record_learning_question_math_review(uuid,text,text) from public, anon;
revoke all on function public.publish_learning_question(uuid) from public, anon;
grant execute on function public.validate_learning_question(uuid) to authenticated;
grant execute on function public.record_learning_question_math_review(uuid,text,text) to authenticated;
grant execute on function public.publish_learning_question(uuid) to authenticated;
