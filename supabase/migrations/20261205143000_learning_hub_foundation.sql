-- Clariva Learning Hub foundation: secure MCQ practice and personal flashcards.
-- Question answer keys stay in the private schema and are never returned before submission.

create table if not exists public.learning_questions (
  id uuid primary key default gen_random_uuid(),
  department text,
  level smallint not null check (level in (100,200,300,400,500)),
  semester smallint check (semester in (1,2)),
  course_code text not null,
  course_title text,
  topic text,
  stem text not null,
  options jsonb not null,
  explanation text,
  difficulty text not null default 'medium' check (difficulty in ('easy','medium','hard')),
  provenance_class text not null check (provenance_class in (
    'NUC_ALIGNED_ORIGINAL','LECTURER_AUTHORED','INSTITUTION_CONTRIBUTED',
    'VERIFIED_PAST_QUESTION','EXTERNAL_LICENSED'
  )),
  source_reference text,
  curriculum_framework text,
  curriculum_version text,
  review_status text not null default 'draft' check (review_status in (
    'draft','submitted','approved','rejected','retired','superseded'
  )),
  created_by uuid references auth.users(id) on delete set null,
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  version integer not null default 1 check (version > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint learning_questions_options_array check (
    jsonb_typeof(options) = 'array'
    and jsonb_array_length(options) between 2 and 6
  )
);

create index if not exists learning_questions_practice_lookup
  on public.learning_questions (level, department, course_code, topic)
  where review_status = 'approved';

create table if not exists private.learning_question_keys (
  question_id uuid primary key references public.learning_questions(id) on delete cascade,
  correct_option_id text not null
);

create table if not exists public.learning_attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  mode text not null check (mode in ('cbt','quiz')),
  level smallint not null check (level in (100,200,300,400,500)),
  department text,
  course_code text,
  topic text,
  question_ids uuid[] not null,
  question_count integer not null check (question_count > 0),
  duration_seconds integer check (duration_seconds is null or duration_seconds > 0),
  started_at timestamptz not null default now(),
  submitted_at timestamptz,
  status text not null default 'in_progress' check (status in ('in_progress','submitted','expired','abandoned')),
  score numeric(8,2),
  maximum_score numeric(8,2) not null default 0,
  constraint learning_attempts_question_ids_nonempty check (cardinality(question_ids) > 0)
);

create index if not exists learning_attempts_user_recent
  on public.learning_attempts(user_id, started_at desc);

create table if not exists public.learning_attempt_responses (
  id uuid primary key default gen_random_uuid(),
  attempt_id uuid not null references public.learning_attempts(id) on delete cascade,
  question_id uuid not null references public.learning_questions(id) on delete restrict,
  selected_option_id text,
  is_correct boolean not null,
  awarded_marks numeric(8,2) not null default 1,
  question_snapshot jsonb not null,
  created_at timestamptz not null default now(),
  unique (attempt_id, question_id)
);

create table if not exists public.flashcard_decks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (length(trim(title)) between 1 and 100),
  description text,
  course_code text,
  course_title text,
  is_archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.flashcards (
  id uuid primary key default gen_random_uuid(),
  deck_id uuid not null references public.flashcard_decks(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  front text not null check (length(trim(front)) between 1 and 2000),
  back text not null check (length(trim(back)) between 1 and 4000),
  position integer not null default 0,
  review_count integer not null default 0,
  last_reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists flashcards_deck_position on public.flashcards(deck_id, position);

alter table public.learning_questions enable row level security;
alter table public.learning_attempts enable row level security;
alter table public.learning_attempt_responses enable row level security;
alter table public.flashcard_decks enable row level security;
alter table public.flashcards enable row level security;
alter table private.learning_question_keys enable row level security;

drop policy if exists "Published questions are visible to signed-in learners" on public.learning_questions;
create policy "Published questions are visible to signed-in learners"
  on public.learning_questions for select to authenticated
  using (review_status = 'approved');

drop policy if exists "Learners read own attempts" on public.learning_attempts;
create policy "Learners read own attempts"
  on public.learning_attempts for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Learners read own attempt responses" on public.learning_attempt_responses;
create policy "Learners read own attempt responses"
  on public.learning_attempt_responses for select to authenticated
  using (exists (
    select 1 from public.learning_attempts a
    where a.id = attempt_id and a.user_id = (select auth.uid())
  ));

drop policy if exists "Learners manage own flashcard decks" on public.flashcard_decks;
create policy "Learners manage own flashcard decks"
  on public.flashcard_decks for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Learners manage own flashcards" on public.flashcards;
create policy "Learners manage own flashcards"
  on public.flashcards for all to authenticated
  using (
    (select auth.uid()) = user_id
    and exists (select 1 from public.flashcard_decks d where d.id = deck_id and d.user_id = (select auth.uid()))
  )
  with check (
    (select auth.uid()) = user_id
    and exists (select 1 from public.flashcard_decks d where d.id = deck_id and d.user_id = (select auth.uid()))
  );

revoke all on private.learning_question_keys from public, anon, authenticated;
grant select on public.learning_questions to authenticated;
grant select on public.learning_attempts to authenticated;
grant select on public.learning_attempt_responses to authenticated;
grant select, insert, update, delete on public.flashcard_decks to authenticated;
grant select, insert, update, delete on public.flashcards to authenticated;

create or replace function private.start_learning_session(
  p_mode text,
  p_level smallint,
  p_department text default null,
  p_course_code text default null,
  p_topic text default null,
  p_question_count integer default 10,
  p_duration_seconds integer default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user_id uuid := auth.uid();
  v_role text;
  v_level smallint;
  v_attempt_id uuid;
  v_question_ids uuid[];
  v_questions jsonb;
begin
  if v_user_id is null then raise exception 'Sign in is required.'; end if;
  if p_mode not in ('cbt','quiz') then raise exception 'Unsupported practice mode.'; end if;
  if p_level not in (100,200,300,400,500) then raise exception 'Invalid academic level.'; end if;
  if p_question_count < 1 or p_question_count > 100 then raise exception 'Question count must be between 1 and 100.'; end if;
  if p_duration_seconds is not null and (p_duration_seconds < 60 or p_duration_seconds > 14400) then
    raise exception 'Duration must be between 1 minute and 4 hours.';
  end if;

  select lower(s."Role"), case when lower(s."Role") in ('admin','owner') then p_level else nullif(regexp_replace(coalesce(s."Level",''),'[^0-9]','','g'),'')::smallint end
    into v_role, v_level
  from public.students s where s.user_id = v_user_id and s."Verified" = true;

  if v_role is null then raise exception 'A verified Clariva account is required.'; end if;
  if v_role = 'student' and p_level > v_level then raise exception 'You can only practise your current or an earlier academic level.'; end if;
  if v_role not in ('student','admin','owner') then raise exception 'This account cannot access the Learning Hub.'; end if;

  select array_agg(q.id order by random())
    into v_question_ids
  from (
    select q.id
    from public.learning_questions q
    where q.review_status = 'approved'
      and q.level = p_level
      and (p_department is null or q.department = p_department)
      and (p_course_code is null or upper(q.course_code) = upper(p_course_code))
      and (p_topic is null or lower(q.topic) = lower(p_topic))
    order by random()
    limit p_question_count
  ) q;

  if coalesce(cardinality(v_question_ids),0) = 0 then
    raise exception 'There are no approved questions for this selection yet.';
  end if;

  insert into public.learning_attempts (
    user_id, mode, level, department, course_code, topic,
    question_ids, question_count, duration_seconds, maximum_score
  ) values (
    v_user_id, p_mode, p_level, p_department, p_course_code, p_topic,
    v_question_ids, cardinality(v_question_ids), p_duration_seconds, cardinality(v_question_ids)
  ) returning id into v_attempt_id;

  select jsonb_agg(jsonb_build_object(
    'id', q.id,
    'course_code', q.course_code,
    'course_title', q.course_title,
    'topic', q.topic,
    'stem', q.stem,
    'options', q.options,
    'difficulty', q.difficulty
  ) order by array_position(v_question_ids,q.id))
  into v_questions
  from public.learning_questions q
  where q.id = any(v_question_ids);

  return jsonb_build_object(
    'attempt_id', v_attempt_id,
    'mode', p_mode,
    'question_count', cardinality(v_question_ids),
    'duration_seconds', p_duration_seconds,
    'questions', v_questions
  );
end;
$function$;

create or replace function private.submit_learning_session(
  p_attempt_id uuid,
  p_answers jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user_id uuid := auth.uid();
  v_attempt public.learning_attempts%rowtype;
  v_score numeric(8,2) := 0;
  v_total integer := 0;
  v_correct integer := 0;
  v_question record;
  v_selected text;
  v_key text;
  v_snapshot jsonb;
  v_results jsonb := '[]'::jsonb;
  v_expired boolean := false;
begin
  if v_user_id is null then raise exception 'Sign in is required.'; end if;
  if jsonb_typeof(p_answers) <> 'array' then raise exception 'Answers must be an array.'; end if;

  select * into v_attempt
  from public.learning_attempts
  where id = p_attempt_id and user_id = v_user_id
  for update;

  if not found then raise exception 'Practice attempt not found.'; end if;
  if v_attempt.status <> 'in_progress' then raise exception 'This attempt has already been submitted.'; end if;
  if v_attempt.duration_seconds is not null
     and now() > v_attempt.started_at + make_interval(secs => v_attempt.duration_seconds) then
    v_expired := true;
  end if;

  for v_question in
    select q.id,q.stem,q.options,q.explanation,k.correct_option_id
    from public.learning_questions q
    join private.learning_question_keys k on k.question_id=q.id
    where q.id = any(v_attempt.question_ids)
  loop
    v_total := v_total + 1;
    select a.value->>'selected_option_id' into v_selected
    from jsonb_array_elements(p_answers) a(value)
    where a.value->>'question_id' = v_question.id::text
    limit 1;

    v_key := v_question.correct_option_id;
    if v_selected = v_key then
      v_correct := v_correct + 1;
      v_score := v_score + 1;
    end if;

    v_snapshot := jsonb_build_object(
      'stem',v_question.stem,
      'options',v_question.options,
      'explanation',v_question.explanation,
      'correct_option_id',v_key
    );

    insert into public.learning_attempt_responses (
      attempt_id,question_id,selected_option_id,is_correct,awarded_marks,question_snapshot
    ) values (
      p_attempt_id,v_question.id,v_selected,v_selected=v_key,case when v_selected=v_key then 1 else 0 end,v_snapshot
    );

    v_results := v_results || jsonb_build_array(jsonb_build_object(
      'question_id',v_question.id,
      'selected_option_id',v_selected,
      'correct_option_id',v_key,
      'is_correct',v_selected=v_key,
      'explanation',v_question.explanation
    ));
  end loop;

  if v_total = 0 then raise exception 'The question set is no longer available.'; end if;

  update public.learning_attempts
  set status=case when v_expired then 'expired' else 'submitted' end,
      submitted_at=now(),score=v_score,maximum_score=v_total
  where id=p_attempt_id;

  return jsonb_build_object(
    'attempt_id',p_attempt_id,
    'expired',v_expired,
    'score',v_score,
    'maximum_score',v_total,
    'correct_count',v_correct,
    'question_count',v_total,
    'percentage',round((v_score / v_total) * 100,2),
    'results',v_results
  );
end;
$function$;

revoke all on function private.start_learning_session(text,smallint,text,text,text,integer,integer) from public, anon;
revoke all on function private.submit_learning_session(uuid,jsonb) from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.start_learning_session(text,smallint,text,text,text,integer,integer) to authenticated;
grant execute on function private.submit_learning_session(uuid,jsonb) to authenticated;

create or replace function public.start_learning_session(
  p_mode text,
  p_level smallint,
  p_department text default null,
  p_course_code text default null,
  p_topic text default null,
  p_question_count integer default 10,
  p_duration_seconds integer default null
)
returns jsonb
language sql
security invoker
set search_path = pg_catalog, public, private
as $function$
  select private.start_learning_session(
    p_mode, p_level, p_department, p_course_code, p_topic,
    p_question_count, p_duration_seconds
  );
$function$;

create or replace function public.submit_learning_session(
  p_attempt_id uuid,
  p_answers jsonb
)
returns jsonb
language sql
security invoker
set search_path = pg_catalog, public, private
as $function$
  select private.submit_learning_session(p_attempt_id, p_answers);
$function$;

revoke all on function public.start_learning_session(text,smallint,text,text,text,integer,integer) from public, anon;
revoke all on function public.submit_learning_session(uuid,jsonb) from public, anon;
grant execute on function public.start_learning_session(text,smallint,text,text,text,integer,integer) to authenticated;
grant execute on function public.submit_learning_session(uuid,jsonb) to authenticated;

