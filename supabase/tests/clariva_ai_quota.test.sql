begin;

insert into auth.users (id)
select ('10000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid
from generate_series(1, 6) as n
on conflict (id) do nothing;

do $$
declare
  v_user_number integer;
  v_request_number integer;
  v_user_id uuid;
  v_allowed boolean;
begin
  -- The first account receives twenty successful requests, then is blocked.
  perform set_config('request.jwt.claim.sub', '10000000-0000-4000-8000-000000000001', true);
  for v_request_number in 1..20 loop
    select allowed into v_allowed from public.consume_clariva_ai_quota();
    if not v_allowed then
      raise exception 'one of the first twenty requests should have been allowed';
    end if;
  end loop;

  select allowed into v_allowed from public.consume_clariva_ai_quota();
  if v_allowed then
    raise exception 'the twenty-first request for one account should be blocked';
  end if;

  -- Four additional accounts use the remaining 80 requests in the shared daily pool.
  for v_user_number in 2..5 loop
    v_user_id := ('10000000-0000-4000-8000-' || lpad(v_user_number::text, 12, '0'))::uuid;
    perform set_config('request.jwt.claim.sub', v_user_id::text, true);
    for v_request_number in 1..20 loop
      select allowed into v_allowed from public.consume_clariva_ai_quota();
      if not v_allowed then
        raise exception 'account % request % should have been allowed', v_user_number, v_request_number;
      end if;
    end loop;
  end loop;

  -- The 101st request is rejected by the shared Clariva-wide daily cap.
  perform set_config('request.jwt.claim.sub', '10000000-0000-4000-8000-000000000006', true);
  select allowed into v_allowed from public.consume_clariva_ai_quota();
  if v_allowed then
    raise exception 'the 101st Clariva-wide request should be blocked';
  end if;
end
$$;

rollback;
