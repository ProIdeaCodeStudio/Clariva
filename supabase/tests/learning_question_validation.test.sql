insert into auth.users(id) values
 ('11111111-1111-4111-8111-111111111111'),
 ('22222222-2222-4222-8222-222222222222');

insert into public.students(user_id,"Role","Verified",password_reset_required) values
 ('11111111-1111-4111-8111-111111111111','admin',true,false),
 ('22222222-2222-4222-8222-222222222222','student',true,false);

insert into public.learning_questions
 (id,level,semester,course_code,course_title,topic,stem,options,explanation,difficulty,provenance_class,content_version)
values
 ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',100,1,'MTH101','Mathematics I','Laplace transforms',
  'Compute the Laplace transform of a constant function.',
  '[{"id":"A","text":"s"},{"id":"B","text":"1/s"},{"id":"C","text":"s squared"},{"id":"D","text":"zero"}]'::jsonb,
  'The transform of a constant one is one divided by s for positive s.', 'medium','AI_GENERATED',1),
 ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',100,1,'GET201','Engineering Mathematics','Differentiation',
  'Find the derivative of x squared at x equals three.',
  '[{"id":"A","text":"3"},{"id":"B","text":"6"},{"id":"C","text":"9"},{"id":"D","text":"12"}]'::jsonb,
  'Differentiate x squared to obtain two x, then substitute x equals three.', 'medium','AI_GENERATED',1),
 ('cccccccc-cccc-4ccc-8ccc-cccccccccccc',100,1,'MTH102','Mathematics II','Linear equations',
  'Solve the linear equation two x plus four equals ten.',
  '[{"id":"A","text":"2"},{"id":"B","text":"3"},{"id":"C","text":"4"},{"id":"D","text":"5"}]'::jsonb,
  'Subtract four from both sides and divide the result by two.', 'easy','AI_GENERATED',1),
 ('dddddddd-dddd-4ddd-8ddd-dddddddddddd',100,1,'MTH103','Mathematics III','Integration',
  'Find the numerical result of an integral with no answer key.',
  '[{"id":"A","text":"2"},{"id":"B","text":"3"},{"id":"C","text":"4"},{"id":"D","text":"5"}]'::jsonb,
  'This explanation is long enough for the structural validator.', 'medium','AI_GENERATED',1),
 ('eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee',100,1,'MTH104','Mathematics IV','Options',
  'Select the correct numerical result for this two-option test.',
  '[{"id":"A","text":"2"},{"id":"B","text":"3"}]'::jsonb,
  'This explanation is long enough for the structural validator.', 'medium','AI_GENERATED',1),
 ('99999999-9999-4999-8999-999999999999',100,1,'MTH105','Mathematics V','Coordinate geometry',
  'Determine the slope of a straight line through two points.',
  '[{"id":"A","text":"rise over run"},{"id":"B","text":"run over rise"},{"id":"C","text":"product"},{"id":"D","text":"sum"}]'::jsonb,
  'The slope is the change in y divided by the change in x.', 'medium','AI_GENERATED',1),
 ('88888888-8888-4888-8888-888888888888',100,1,'EEE101','Electrical Engineering','Basic circuits',
  'Identify the relationship between voltage current and resistance.',
  '[{"id":"A","text":"V equals IR"},{"id":"B","text":"V equals I plus R"},{"id":"C","text":"V equals R over I"},{"id":"D","text":"V equals I minus R"}]'::jsonb,
  'Ohms law states that voltage equals current multiplied by resistance.', 'medium','LECTURER_AUTHORED',1);

insert into public.learning_questions
 (id,level,semester,course_code,course_title,topic,stem,options,explanation,difficulty,provenance_class,content_version)
values
 ('77777777-7777-4777-8777-777777777777',100,1,'MTH100','Foundations of Mathematics','Algebra',
  'Solve x plus two equals five.',
  '[{"id":"A","text":"2"},{"id":"B","text":"3"},{"id":"C","text":"4"},{"id":"D","text":"5"}]'::jsonb,
  'Subtract two from both sides to obtain x equals three.', 'easy','LECTURER_AUTHORED',1);
update public.learning_questions set review_status='published'
where id='77777777-7777-4777-8777-777777777777';
insert into private.learning_question_keys(question_id,correct_option_id) values
 ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa','B'),
 ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb','B'),
 ('cccccccc-cccc-4ccc-8ccc-cccccccccccc','B'),
 ('eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee','A'),
 ('99999999-9999-4999-8999-999999999999','A');
insert into private.learning_question_keys(question_id,correct_option_id)
values ('77777777-7777-4777-8777-777777777777','B');

-- Non-admin authenticated users must not validate content.
select set_config('request.jwt.claim.sub','22222222-2222-4222-8222-222222222222',false);
set role authenticated;
do $$
declare denied boolean := false;
begin
  begin
    perform public.validate_learning_question('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa');
  exception when others then
    denied := sqlerrm like 'Only a verified Clariva administrator or owner%';
  end;
  if not denied then raise exception 'Non-admin validation was not denied'; end if;
end
$$;
reset role;

-- Verified admin: structural validation, mathematical verification and publication.
select set_config('request.jwt.claim.sub','11111111-1111-4111-8111-111111111111',false);
set role authenticated;
select public.assert_true(
  (public.validate_learning_question('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa')->>'structural_status')='passed',
  'valid question should pass structural validation'
);
select public.record_learning_question_math_review(
 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa','verified',
 'Checked the transform using the standard integral definition.'
);
select public.publish_learning_question('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa');
select public.record_learning_question_math_review(
 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa','rejected',
 'Rejected after a later independent mathematical recheck.'
);
reset role;
select public.assert_true(
 (select mathematical_review_status='rejected' from private.learning_question_validation where question_id='aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'),
 'verified-to-rejected transition must remain rejected'
);
select public.assert_true(
 (select review_status='rejected' from public.learning_questions where id='aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'),
 'rejected review must withdraw the question'
);

-- Publish a second question, then confirm that an answer-key update invalidates review and publication.
select set_config('request.jwt.claim.sub','11111111-1111-4111-8111-111111111111',false);
set role authenticated;
select public.validate_learning_question('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb');
select public.record_learning_question_math_review(
 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb','verified',
 'Checked the derivative and substituted the stated value.'
);
select public.publish_learning_question('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb');
reset role;
update private.learning_question_keys
set correct_option_id='C'
where question_id='bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
select public.assert_true(
 (select review_status='draft' from public.learning_questions where id='bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'),
 'answer-key update must withdraw a published AI question'
);
select public.assert_true(
 (select mathematical_review_status='pending' and structural_status='pending' and verified_by is null
  from private.learning_question_validation where question_id='bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'),
 'answer-key update must invalidate both review gates'
);

-- Revalidate, verify and publish; then edit the question text. Publication must be withdrawn and revalidation must reject stale review.
select set_config('request.jwt.claim.sub','11111111-1111-4111-8111-111111111111',false);
set role authenticated;
select public.validate_learning_question('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb');
select public.record_learning_question_math_review(
 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb','verified',
 'Rechecked the revised answer key and calculation.'
);
select public.publish_learning_question('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb');
reset role;
update public.learning_questions
set stem='Find the derivative of x cubed at x equals three.'
where id='bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
select public.assert_true(
 (select review_status='draft' from public.learning_questions where id='bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'),
 'editing published AI content must withdraw it to draft'
);
select public.assert_true(
 (select structural_status='pending' and mathematical_review_status='pending' and verified_by is null
  from private.learning_question_validation where question_id='bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'),
 'content edit must reset both review gates in the same transaction'
);
select set_config('request.jwt.claim.sub','11111111-1111-4111-8111-111111111111',false);
set role authenticated;
do $$
declare refused boolean := false;
begin
  begin
    perform public.publish_learning_question('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb');
  exception when others then
    refused := sqlerrm like 'Mathematical review must be verified%';
  end;
  if not refused then raise exception 'Publication with stale mathematical review was not refused'; end if;
end
$$;
reset role;
select public.assert_true(
 (select mathematical_review_status='pending' from private.learning_question_validation where question_id='bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'),
 'content edit must invalidate mathematical review before publication'
);

-- Add the duplicate only after the original question has passed its own review path.
insert into public.learning_questions
 (id,level,semester,course_code,course_title,topic,stem,options,explanation,difficulty,provenance_class,content_version)
values
 ('ffffffff-ffff-4fff-8fff-ffffffffffff',100,1,'GET201','Engineering Mathematics','Differentiation',
  '  FIND   THE derivative of x cubed at x equals three. ',
  '[{"id":"A","text":"3"},{"id":"B","text":"6"},{"id":"C","text":"9"},{"id":"D","text":"12"}]'::jsonb,
  'Differentiate x cubed to obtain three x squared, then substitute x equals three.', 'medium','AI_GENERATED',1);
insert into private.learning_question_keys(question_id,correct_option_id)
values ('ffffffff-ffff-4fff-8fff-ffffffffffff','B');

-- A normalized exact duplicate in the same course/level must fail.
select set_config('request.jwt.claim.sub','11111111-1111-4111-8111-111111111111',false);
set role authenticated;
select public.assert_true(
 (public.validate_learning_question('ffffffff-ffff-4fff-8fff-ffffffffffff')->>'structural_status')='failed',
 'normalized duplicate stem should fail'
);
select public.assert_true(
 (public.validate_learning_question('dddddddd-dddd-4ddd-8ddd-dddddddddddd')->>'structural_status')='failed',
 'missing private answer key should fail'
);
select public.assert_true(
 (public.validate_learning_question('eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee')->>'structural_status')='failed',
 'question with two options should fail'
);
reset role;

-- Deleting a private answer key must withdraw an already-published AI question.
select set_config('request.jwt.claim.sub','11111111-1111-4111-8111-111111111111',false);
set role authenticated;
select public.validate_learning_question('99999999-9999-4999-8999-999999999999');
select public.record_learning_question_math_review(
 '99999999-9999-4999-8999-999999999999','verified',
 'Verified the coordinate geometry calculation.'
);
select public.publish_learning_question('99999999-9999-4999-8999-999999999999');
reset role;
delete from private.learning_question_keys
where question_id='99999999-9999-4999-8999-999999999999';
select public.assert_true(
 (select review_status='draft' from public.learning_questions where id='99999999-9999-4999-8999-999999999999'),
 'answer-key deletion must withdraw a published AI question'
);

-- Deleting the reviewer must invalidate verification and withdraw a published question.
select set_config('request.jwt.claim.sub','11111111-1111-4111-8111-111111111111',false);
set role authenticated;
select public.validate_learning_question('cccccccc-cccc-4ccc-8ccc-cccccccccccc');
select public.record_learning_question_math_review(
 'cccccccc-cccc-4ccc-8ccc-cccccccccccc','verified',
 'Verified the rearrangement and final solution.'
);
select public.publish_learning_question('cccccccc-cccc-4ccc-8ccc-cccccccccccc');
reset role;
delete from auth.users where id='11111111-1111-4111-8111-111111111111';
select public.assert_true(
 (select review_status='draft' from public.learning_questions where id='cccccccc-cccc-4ccc-8ccc-cccccccccccc'),
 'reviewer deletion must withdraw published AI question'
);
select public.assert_true(
 (select mathematical_review_status='pending' and verified_by is null and verified_at is null
  from private.learning_question_validation where question_id='cccccccc-cccc-4ccc-8ccc-cccccccccccc'),
 'reviewer deletion must reset mathematical review'
);

-- A transition from a legacy non-AI provenance into AI_GENERATED must not bypass review gates.
update public.learning_questions
set review_status='approved'
where id='88888888-8888-4888-8888-888888888888';
update public.learning_questions
set provenance_class='AI_GENERATED',review_status='published'
where id='88888888-8888-4888-8888-888888888888';
select public.assert_true(
 (select review_status='draft' from public.learning_questions where id='88888888-8888-4888-8888-888888888888'),
 'transition into AI_GENERATED must prevent direct publication'
);
update public.learning_questions
set review_status='quarantined'
where id='88888888-8888-4888-8888-888888888888';

-- Browser roles must not directly read private answer keys or the validation ledger.
select public.assert_true(
 not has_table_privilege('authenticated','private.learning_question_keys','SELECT'),
 'authenticated must not read private answer keys'
);
select public.assert_true(
 not has_table_privilege('authenticated','private.learning_question_validation','SELECT'),
 'authenticated must not read validation ledger'
);
select public.assert_true(
 not has_function_privilege('authenticated','private.invalidate_learning_question_key_change()','EXECUTE'),
 'authenticated must not execute trigger function'
);


-- AI-generated draft questions are student-usable without human review.
-- Rejected content remains excluded, and the private answer key remains inaccessible.
select set_config('request.jwt.claim.sub','22222222-2222-4222-8222-222222222222',false);
set role authenticated;
select public.assert_true(
  (select count(*)=1 from public.learning_questions
   where id='bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'),
  'verified student can read an eligible AI-generated draft question'
);
select public.assert_true(
  (select count(*)=1 from public.learning_questions
   where id='77777777-7777-4777-8777-777777777777'),
  'verified student can still read a published legacy question'
);
select public.assert_true(
  (select count(*)=0 from public.learning_questions
   where id='aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'),
  'verified student cannot read rejected AI-generated content'
);
select public.assert_true(
  (select count(*)=0 from public.learning_questions
   where id='88888888-8888-4888-8888-888888888888'),
  'verified student cannot read quarantined AI-generated content'
);
select public.assert_true(
  not has_table_privilege('authenticated','private.learning_question_keys','SELECT'),
  'no-review access must not expose private answer keys'
);
reset role;
select public.assert_true(
  position('provenance_class' in pg_get_functiondef(
    'private.start_learning_session(text,smallint,text,text,text,integer,integer)'::regprocedure
  )) > 0,
  'session selection function must include the AI-generated access path'
);
select public.assert_true(
  position('provenance_class' in substring(
    pg_get_functiondef('private.start_learning_session(text,smallint,text,text,text,integer,integer)'::regprocedure)
    from position('jsonb_build_object' in pg_get_functiondef('private.start_learning_session(text,smallint,text,text,text,integer,integer)'::regprocedure))
  )) > 0,
  'session response must return provenance for per-question AI labelling'
);

select 'learning-question-validation tests passed' as result;


-- Both practice modes share the approved 40/45/50/60 question-count choices.
-- The database derives CBT duration and keeps Quick Quiz untimed.
do $count_check$
declare v_message text;
begin
  perform set_config('request.jwt.claim.sub','11111111-1111-4111-8111-111111111111',true);
  begin
    perform private.start_learning_session('cbt',100::smallint,null,'MTH100',null,20,null);
    raise exception 'Expected CBT to reject a 20-question request.';
  exception when others then
    get stacked diagnostics v_message = message_text;
    if v_message not like 'Practice sessions support 40, 45, 50 or 60 questions.%' then raise; end if;
  end;
  begin
    perform private.start_learning_session('quiz',100::smallint,null,'MTH100',null,100,null);
    raise exception 'Expected Quick Quiz to reject a 100-question request.';
  exception when others then
    get stacked diagnostics v_message = message_text;
    if v_message not like 'Practice sessions support 40, 45, 50 or 60 questions.%' then raise; end if;
  end;
end $count_check$;
