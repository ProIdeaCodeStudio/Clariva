# Transactional email rollout

## Scope
- Welcome email is queued only after Supabase Auth confirms the address.
- 48-hour reminder eligibility is based on meaningful resource-view activity, not an open tab or login session.
- The first rollout tracks authenticated resource views in the Student Resource Library. Other meaningful activity types can be added after their actual product events are identified.
- Reminders are limited to verified student accounts with confirmed email addresses.
- One reminder is deduplicated per user and last-activity timestamp. A later resource view creates a new inactivity window.
- WhatsApp is intentionally out of scope.

## Required Supabase Edge Function secrets
- `RESEND_API_KEY`: Resend API key.
- `CLARIVA_FROM_EMAIL`: verified sender, e.g. a domain-address approved in Resend.
- `CLARIVA_EMAIL_DISPATCH_SECRET`: high-entropy shared secret; same value must be stored in Vault as `clariva_email_dispatch_secret`.
- Existing Vault secret `clariva_project_url` is reused.

The worker returns 503 and does not process the queue until Resend and sender secrets exist. The migration schedules dispatch every five minutes and eligibility checks every fifteen minutes; missing Vault secrets make the dispatch request a no-op. Configure the Edge Function secret and Vault dispatch secret before enabling dispatch.

## Operational notes
- `pg_cron`, `pg_net`, and `supabase_vault` are already installed in the production project; the new jobs are created by the migration.
- The email outbox is in the public schema with RLS enabled and no browser-role privileges or policies. Preferences and activity timestamps live in the private schema.
- Reminders are opt-in by default. Users can enable or disable them with `public.set_clariva_inactivity_email_preference(true|false)`; a student-only control is now included in the shared notification centre; delivery remains disabled until the migration and provider configuration are complete.
- Delivery is retried with bounded exponential backoff and stops after eight attempts.
- Provider failures never block signup or resource activity.
- Validate sender/domain, test one controlled recipient, inspect delivery logs, and only then enable production dispatch.
