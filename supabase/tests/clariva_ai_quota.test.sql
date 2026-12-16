begin;

insert into auth.users (id) values
  ('10000000-0000-4000-8000-000000000001'),
  ('10000000-0000-4000-8000-000000000002')
on conflict (id) do nothing;

select set_config('request.jwt.claim.sub', '10000000-0000-4000-8000-000000000001', true);

select public.assert_true(
  (select allowed from public.consume_clariva_ai_quota()),
  'first request should be allowed'
);
select public.assert_true(
  (select allowed from public.consume_clariva_ai_quota()),
  'second request should be allowed'
);
select public.assert_true(
  not (select allowed from public.consume_clariva_ai_quota()),
  'third request for the same user should be blocked'
);

select set_config('request.jwt.claim.sub', '10000000-0000-4000-8000-000000000002', true);
select public.assert_true(
  (select allowed from public.consume_clariva_ai_quota()),
  'another user should be allowed while the global limit has room'
);
select public.assert_true(
  not (select allowed from public.consume_clariva_ai_quota()),
  'the account-wide daily limit should block further requests'
);

rollback;
