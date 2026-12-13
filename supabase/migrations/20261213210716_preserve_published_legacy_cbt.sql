-- Preserve access to both approved and published legacy questions while enabling eligible AI drafts.
-- Allow AI-generated practice questions to be used without a separate human review gate.
-- Keep the learner identity, verification, academic-level and private-answer-key boundaries intact.

drop policy if exists "Published questions are visible to signed-in learners"
  on public.learning_questions;
create policy "Published questions are visible to signed-in learners"
on public.learning_questions for select to authenticated
using (
  (
    review_status in ('approved','published')
    or (
      provenance_class = 'AI_GENERATED'
      and review_status not in ('retired','superseded','rejected','quarantined')
    )
  )
  and exists (
    select 1
    from public.students s
    where s.user_id = (select auth.uid())
      and s."Verified" is true
      and s.password_reset_required is false
      and (
        lower(coalesce(s."Role",'')) in ('admin','owner')
        or learning_questions.level <=
          nullif(regexp_replace(coalesce(s."Level",''),'[^0-9]','','g'),'')::smallint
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
    raise exception 'Duration must be between 1 minute and 4 hours.'; end if;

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
    where (
        q.review_status in ('approved','published')
        or (
          q.provenance_class = 'AI_GENERATED'
          and q.review_status not in ('retired','superseded','rejected','quarantined')
        )
      )
      and q.level=p_level
      and (p_department is null or q.department=p_department)
      and (p_course_code is null or upper(q.course_code)=upper(p_course_code))
      and (p_topic is null or lower(q.topic)=lower(p_topic))
    order by random() limit p_question_count
  ) q;

  if coalesce(cardinality(v_question_ids),0)=0 then
    raise exception 'There are no available questions for this selection yet.';
  end if;

  insert into public.learning_attempts(
    user_id,mode,level,department,course_code,topic,question_ids,question_count,duration_seconds,maximum_score
  ) values (
    v_user_id,p_mode,p_level,p_department,p_course_code,p_topic,
    v_question_ids,cardinality(v_question_ids),p_duration_seconds,cardinality(v_question_ids)
  ) returning id into v_attempt_id;

  select jsonb_agg(jsonb_build_object(
    'id',q.id,'course_code',q.course_code,'course_title',q.course_title,
    'topic',q.topic,'provenance_class',q.provenance_class,'stem',q.stem,'options',q.options,'difficulty',q.difficulty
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

comment on policy "Published questions are visible to signed-in learners"
on public.learning_questions is
'Verified learners may read approved legacy questions and non-retired AI-generated practice questions at or below their permitted academic level. Correct answers remain private.';
