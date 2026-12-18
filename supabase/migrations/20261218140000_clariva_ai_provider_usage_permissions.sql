-- Enforce server-only access to the Clariva AI telemetry writer.
revoke all on function public.record_clariva_ai_usage(
  uuid, text, text, integer, integer, integer, numeric, boolean, integer, integer, text
) from public, anon, authenticated;

grant execute on function public.record_clariva_ai_usage(
  uuid, text, text, integer, integer, integer, numeric, boolean, integer, integer, text
) to service_role;
