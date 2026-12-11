-- Centrally curated Learning Hub content and publication compatibility.
-- Student-created legacy flashcard tables are intentionally retained untouched.

create table if not exists public.learning_content_decks (
  id uuid primary key default gen_random_uuid(),
  level smallint not null check (level in (100,200,300,400,500)),
  semester smallint check (semester in (1,2)),
  department text,
  course_code text not null,
  course_title text,
  topic text,
  title text not null check (length(btrim(title)) between 1 and 160),
  description text,
  provenance_class text not null default 'AI_GENERATED'
    check (provenance_class in ('AI_GENERATED','CURRICULUM_DERIVED','LECTURER_AUTHORED','VERIFIED_SOURCE')),
  source_resource_ids uuid[] not null default '{}',
  curriculum_framework text,
  curriculum_version text,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists learning_content_decks_published_level_idx
  on public.learning_content_decks(level,semester,course_code) where is_published;

create table if not exists public.learning_content_cards (
  id uuid primary key default gen_random_uuid(),
  deck_id uuid not null references public.learning_content_decks(id) on delete cascade,
  front text not null check (length(btrim(front)) between 1 and 2000),
  back text not null check (length(btrim(back)) between 1 and 4000),
  position integer not null default 0 check (position >= 0),
  source_resource_id uuid references public."Resources"(id) on delete set null,
  source_page_start integer,
  source_page_end integer,
  provenance_class text not null default 'AI_GENERATED'
    check (provenance_class in ('AI_GENERATED','CURRICULUM_DERIVED','LECTURER_AUTHORED','VERIFIED_SOURCE')),
  generation_model text,
  content_version integer not null default 1 check (content_version > 0),
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint learning_content_cards_page_range check (
    (source_page_start is null and source_page_end is null)
    or (source_page_start > 0 and source_page_end >= source_page_start)
  )
);
create index if not exists learning_content_cards_deck_position_idx
  on public.learning_content_cards(deck_id,position) where is_published;

create table if not exists public.learning_card_progress (
  user_id uuid not null references auth.users(id) on delete cascade,
  card_id uuid not null references public.learning_content_cards(id) on delete cascade,
  review_count integer not null default 0 check (review_count >= 0),
  last_reviewed_at timestamptz,
  confidence_rating smallint check (confidence_rating between 1 and 5),
  primary key(user_id,card_id)
);

alter table public.learning_content_decks enable row level security;
alter table public.learning_content_cards enable row level security;
alter table public.learning_card_progress enable row level security;

revoke all on public.learning_content_decks, public.learning_content_cards, public.learning_card_progress from public, anon;
revoke all on public.learning_content_decks, public.learning_content_cards from authenticated;
grant select on public.learning_content_decks, public.learning_content_cards to authenticated;
grant select,insert,update on public.learning_card_progress to authenticated;

drop policy if exists "Verified learners read published learning decks" on public.learning_content_decks;
create policy "Verified learners read published learning decks"
on public.learning_content_decks for select to authenticated
using (
  is_published is true and exists (
    select 1 from public.students s
    where s.user_id = (select auth.uid())
      and s."Verified" is true
      and s.password_reset_required is false
      and (
        lower(coalesce(s."Role",'')) in ('admin','owner')
        or level <= nullif(regexp_replace(coalesce(s."Level",''),'[^0-9]','','g'),'')::smallint
      )
  )
);

drop policy if exists "Verified learners read published learning cards" on public.learning_content_cards;
create policy "Verified learners read published learning cards"
on public.learning_content_cards for select to authenticated
using (
  is_published is true and exists (
    select 1
    from public.learning_content_decks d
    join public.students s on s.user_id=(select auth.uid())
    where d.id=learning_content_cards.deck_id
      and d.is_published is true
      and s."Verified" is true
      and s.password_reset_required is false
      and (
        lower(coalesce(s."Role",'')) in ('admin','owner')
        or d.level <= nullif(regexp_replace(coalesce(s."Level",''),'[^0-9]','','g'),'')::smallint
      )
  )
);

drop policy if exists "Learners manage own learning card progress" on public.learning_card_progress;
create policy "Learners manage own learning card progress"
on public.learning_card_progress for all to authenticated
using (user_id=(select auth.uid()))
with check (
  user_id=(select auth.uid())
  and exists (
    select 1 from public.learning_content_cards c
    join public.learning_content_decks d on d.id=c.deck_id
    where c.id=learning_card_progress.card_id
      and c.is_published is true and d.is_published is true
  )
);

alter table public.learning_questions
  add column if not exists source_resource_id uuid references public."Resources"(id) on delete set null,
  add column if not exists source_page_start integer,
  add column if not exists source_page_end integer,
  add column if not exists generation_model text,
  add column if not exists generated_at timestamptz,
  add column if not exists content_version integer not null default 1;

alter table public.learning_questions
  drop constraint if exists learning_questions_provenance_class_check;
alter table public.learning_questions
  add constraint learning_questions_provenance_class_check
  check (provenance_class in (
    'NUC_ALIGNED_ORIGINAL','LECTURER_AUTHORED','INSTITUTION_CONTRIBUTED',
    'VERIFIED_PAST_QUESTION','EXTERNAL_LICENSED','AI_GENERATED'
  ));

alter table public.learning_questions
  drop constraint if exists learning_questions_review_status_check;
alter table public.learning_questions
  add constraint learning_questions_review_status_check
  check (review_status in ('draft','submitted','approved','rejected','retired','superseded','published','quarantined'));

alter table public.learning_questions
  add constraint learning_questions_source_page_range
  check (
    (source_page_start is null and source_page_end is null)
    or (source_page_start > 0 and source_page_end >= source_page_start)
  );

drop policy if exists "Published questions are visible to signed-in learners" on public.learning_questions;
create policy "Published questions are visible to signed-in learners"
on public.learning_questions for select to authenticated
using (
  review_status in ('approved','published')
  and exists (
    select 1 from public.students s
    where s.user_id=(select auth.uid())
      and s."Verified" is true
      and s.password_reset_required is false
      and (
        lower(coalesce(s."Role",'')) in ('admin','owner')
        or learning_questions.level <= nullif(regexp_replace(coalesce(s."Level",''),'[^0-9]','','g'),'')::smallint
      )
  )
);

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

  select lower(s."Role"),
    case when lower(s."Role") in ('admin','owner') then p_level
      else nullif(regexp_replace(coalesce(s."Level",''),'[^0-9]','','g'),'')::smallint end
    into v_role,v_level
  from public.students s
  where s.user_id=v_user_id and s."Verified" is true and s.password_reset_required is false;

  if v_role is null then raise exception 'A verified Clariva account with a completed password setup is required.'; end if;
  if v_role='student' and (v_level is null or p_level>v_level) then
    raise exception 'You can only practise your current or an earlier academic level.';
  end if;
  if v_role not in ('student','admin','owner') then raise exception 'This account cannot access the Learning Hub.'; end if;

  select array_agg(q.id order by random()) into v_question_ids
  from (
    select q.id from public.learning_questions q
    where q.review_status in ('approved','published')
      and q.level=p_level
      and (p_department is null or q.department=p_department)
      and (p_course_code is null or upper(q.course_code)=upper(p_course_code))
      and (p_topic is null or lower(q.topic)=lower(p_topic))
    order by random() limit p_question_count
  ) q;

  if coalesce(cardinality(v_question_ids),0)=0 then
    raise exception 'There are no published questions for this selection yet.';
  end if;

  insert into public.learning_attempts(
    user_id,mode,level,department,course_code,topic,question_ids,question_count,duration_seconds,maximum_score
  ) values (
    v_user_id,p_mode,p_level,p_department,p_course_code,p_topic,
    v_question_ids,cardinality(v_question_ids),p_duration_seconds,cardinality(v_question_ids)
  ) returning id into v_attempt_id;

  select jsonb_agg(jsonb_build_object(
    'id',q.id,'course_code',q.course_code,'course_title',q.course_title,
    'topic',q.topic,'stem',q.stem,'options',q.options,'difficulty',q.difficulty
  ) order by array_position(v_question_ids,q.id))
  into v_questions
  from public.learning_questions q where q.id=any(v_question_ids);

  return jsonb_build_object(
    'attempt_id',v_attempt_id,'mode',p_mode,
    'question_count',cardinality(v_question_ids),
    'duration_seconds',p_duration_seconds,'questions',v_questions
  );
end;
$function$;

revoke all on function private.start_learning_session(text,smallint,text,text,text,integer,integer) from public,anon;
grant execute on function private.start_learning_session(text,smallint,text,text,text,integer,integer) to authenticated;

comment on table public.learning_content_decks is 'Centrally curated course flashcard decks; students have read-only access to published, level-authorized content.';
comment on table public.learning_content_cards is 'Centrally curated flashcards; students have read-only access to published cards.';
comment on table public.learning_card_progress is 'Per-user flashcard review progress; each authenticated learner can manage only their own rows.';
