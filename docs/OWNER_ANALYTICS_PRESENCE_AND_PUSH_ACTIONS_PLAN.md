# Clariva owner analytics, presence and notification action plan

Status: implementation and production database/Edge Function rollout completed 11 December 2026. PR #123 contains the owner Metrics workspace, expanded owner directory RPC, private event and presence ledgers, dashboard-open instrumentation, heartbeat wiring, resource-view/offline-save instrumentation, and one-time background notification action flow. The migration is applied, clariva-push is deployed as version 13, PR #123 is merged, and the GitHub Pages deployment was subsequently verified. Production event recording is confirmed from 12 December 2026; see Section 9 for the observed event window.

## 1. Owner Metrics page

Add a distinct owner-only **Metrics** section and navigation item. Keep the existing Platform Overview section and its resource-view statistics. Platform Overview gains a daily active-user summary and trend; Metrics is the deeper analytics workspace.

### Date-range behaviour
- Owner can choose a start date and end date; reject invalid ranges and cap query windows to a documented maximum (initially 13 months).
- All daily grouping and date labels use `Africa/Lagos` so the charts align with the audience's local calendar.
- Show daily time-series graphs and numerical totals/averages for the selected period.
- Empty days must appear as zero rather than disappearing from the graph.
- Show the selected date range and the metric definition beside each chart.

### Core measures
- Sign-ups: count distinct account IDs by `students.created_at`.
- Daily active users (DAU): distinct signed-in users with at least one qualifying activity event that day. Presence heartbeats alone do not make a user a DAU.
- Engagements: count qualifying events, with separate event-type breakdowns so a burst of heartbeats cannot inflate engagement.
- Resource views: continue to use the existing `private.resource_views` source; do not count the denormalized `Resources.view_count` as daily activity.
- Additional useful counts: sessions started, resource downloads, offline saves, CBT attempts started/submitted, searches and share-link creation. Only instrument an event when the relevant action is actually implemented and has a reliable server/client event boundary.
- Show unique engaged users separately from total engagement events.

### Individual user activity
- Provide an owner-only user selector/search and a per-user daily activity graph for the same date range.
- Include a small numerical summary (active days, sessions, resource views, downloads/offline saves, CBT attempts where available).
- Keep the overall site graph available above or alongside the individual view, similar to an Android data-usage report with an aggregate view and a selected-app/user drill-down.
- Do not expose private content, document text, search terms, notification message bodies, IP addresses, device fingerprints or authentication secrets in the analytics UI.
- Individual analytics are owner-only and should be auditable; never accept a client-supplied user ID as proof of access.

### Event model and data quality
- Introduce a server-owned event ledger with immutable event ID, user ID, event type, event timestamp, source/session ID, and small allow-listed metadata.
- Use idempotency keys for events that can be retried. Avoid duplicate page-view events on reload/reconnect.
- Enforce event allow-lists and size limits. Never store arbitrary client JSON.
- Aggregate daily counts by distinct user and event type. Use existing resource-view rows as the historical source for resource-view charts, but do not fabricate historical page views or engagement data.
- New event coverage starts at the instrumented release date. Label the start date clearly; do not backfill unknown events.
- Keep raw events and daily rollups in non-public schemas or tables with RLS and no direct client read access. Expose narrowly scoped owner-only RPCs that verify the signed-in user against `public.students` (`Role='owner'`, `Verified=true`, and `password_reset_required IS NOT TRUE`). Do not rely on a hidden navigation item.
- Retention and deletion policy must be documented before deployment; aggregate totals may be retained longer than identifiable event rows.

## 2. Reliable daily active-user tracking and presence

Presence is a separate signal from analytics:
- Authenticated dashboard pages send a lightweight heartbeat while the page is visible and the session is active. Target a 60–90 second interval, send immediately on dashboard entry and on visibility restoration, and stop while hidden.
- Batch/avoid unnecessary network calls; tolerate intermittent connectivity and do not block page rendering or offline resource access.
- Store one current presence record per user/session (user ID, session ID, last_seen_at, expires_at). Use a server-side upsert/heartbeat RPC; never accept a user ID from the browser as the identity.
- Suggested states: **Online** when last seen within 2 minutes; **Recently active** within 15 minutes; **Offline** after 15 minutes; **Never active** when no dashboard session exists. These are presence indicators, not proof that a person is looking at the screen.
- Expire stale session records automatically. Multiple tabs/devices should not cause a user to appear offline while another session is active.
- DAU uses qualifying engagement events, not heartbeats. This prevents a page left open overnight from inflating engagement.
- Show the daily active-user count and trend on Platform Overview, alongside—not instead of—resource views. The Metrics page can show DAU and presence separately.

## 3. User Management filters

The new advanced controls are wired to `owner_list_accounts_directory_v2()` in this branch. Its versioned migration returns level, department, creation date and last dashboard login in addition to the existing directory fields. Until that migration is applied, the new RPC will not resolve and the directory will display its existing load error; no fallback to a reduced dataset is intended.

Required directory RPC fields:
- `level`, `department`, `created_at`
- `last_login_at` derived from `private.clariva_dashboard_sessions` (maximum `last_dashboard_login_at` per user)
- optionally a normalized activity state derived from the same authoritative last-login timestamp

Required filters, combined with the existing name search and role/course-rep chips:
- verification: all / verified / unverified
- activity: any / active in 24h / 7d / 30d / inactive over 30d / never active
- academic level: all levels and every level represented in the directory
- department: all departments and every department represented in the directory
- retain role and course-representative filters

The table's columns and row structure must not change when filters are selected. Filters only change which account rows are visible. All filters must combine (AND semantics), and reset to All if a selected value is no longer present after refresh.

## 4. Notification action: Mark as read without opening Clariva

### Confirmed current defect
The current production `service-worker.js` notification-click handler converts the action into a `markNotificationRead` query parameter, then navigates/focuses an existing Clariva window or opens a new one. The draft branch replaces this with a one-time opaque token stored only as a hash server-side; the worker posts the token to the push Edge Function and returns without opening or focusing a window. This remains unverified until the migration and updated Edge Function are deployed together.

### Required behaviour
- Tapping **Mark as read** must close the OS notification and perform a background request that marks only the referenced notification row read for its owning user.
- It must not navigate, focus, or open a Clariva tab/PWA window.
- Normal notification-body clicks may continue to open the relevant in-app destination.
- The action endpoint must not trust a notification ID alone. A service worker has no dependable live Supabase user session when the app is closed, so issue a short-lived, single-use, signed action token when dispatching each notification. Bind it to notification ID, recipient user ID, action, expiry and nonce; validate it server-side, update only the matching user's notification, and reject replay/expired tokens. Keep the signing secret in Edge Function secrets, never in the browser or notification payload in plain form.
- If the background action fails due to connectivity, do not open the site as a fallback. The notification can be retried by the user from the inbox later; record safe delivery/action telemetry without logging tokens.

## 5. Notification identity and delivery investigation

The current push path uses the service worker's `showNotification()`, with Clariva title text and Clariva icon/badge assets. The browser/operating system still owns the notification surface and may identify the browser (for example Chrome) in system settings or notification grouping, especially when the site is not installed as a PWA. A browser-rendered notification is not by itself evidence that Clariva's push service failed.

Investigate and verify:
- service worker registration scope and active controller on the root website and installed PWA;
- whether the site and installed PWA use the same origin/scope and push subscription endpoint;
- whether multiple old service workers or subscriptions are active;
- notification title, icon, badge, tag and payload consistency;
- permission and subscription state after browser restart and when all Clariva windows are closed;
- Edge Function dispatch logs and `notifications.push_sent_at` compared with actual device receipt;
- Android notification channel/site settings and whether the device groups website push under Chrome.

Do not send duplicate native notifications from both a page-level `Notification()` call and the service worker. Web Push should be delivered through the registered service worker so it can arrive while the page is closed. Keep a single authoritative service-worker registration and avoid changing the origin/scope without a migration plan.

## 6. Extraction pipeline continuation and release gates

Continue PR #122's extraction queue foundation. Before applying its migration, validate it against the exact production `Resources` columns and trigger definitions. The current production table confirms `id`, `file_url`, `file_name`, `file_size` and `updated_at` exist, and the three existing resource triggers must remain untouched.

The extraction job/attempt tables remain service-side only. Next stages are the atomic claim/lease RPC, source validation, PDF text extraction, chunk persistence, owner-only reporting RPC, scheduled worker and end-to-end tests. No migration or worker has been deployed.

## 7. Security finding that remains open

The Supabase advisor continues to flag `private.clariva_email_reminder_settings` because RLS is disabled. A read-only production recheck on 13 December 2026 found:

- The table has only the singleton `id boolean` and `activated_at timestamptz` columns.
- No RLS policies are defined.
- The only explicit table grants returned by `information_schema.role_table_grants` are for `postgres`; no `anon` or `authenticated` table grants were found.
- The table is read by `public.claim_clariva_email_verification_reminders()`, a `SECURITY DEFINER` SQL function owned by `postgres` with an empty search path. The function uses the setting to restrict reminders to accounts created after the configured activation timestamp.

This narrows the immediate exposure compared with a table that has direct browser-role grants, but the disabled-RLS advisor finding remains unresolved and must not be dismissed. Do not apply `ALTER TABLE private.clariva_email_reminder_settings ENABLE ROW LEVEL SECURITY` automatically. First confirm the intended function-owner/bypass behaviour and exercise the scheduled reminder claim flow with RLS enabled in a no-cost test environment or existing safe test setup. Then apply a narrowly scoped remediation and verify reminders still run. Do not change reminder eligibility, cadence, recipient selection or send behaviour as part of unrelated analytics work.


## 8. Implementation snapshot (2026-12-11)
- Owner Metrics page markup and daily/per-user chart rendering are present in PR #123. The daily metrics RPC supplies sign-ups, distinct event-active users, engagement-event counts, event-type breakdowns and current presence counts. The graph separates sign-ups/active users from engagement counts so different scales do not flatten one another.
- Platform Overview now includes a seven-day DAU trend and today's active-user count.
- Shared `script.js` records one `dashboard_open` event per user per Africa/Lagos calendar day (idempotent key) and sends a visible-page heartbeat every 90 seconds. It pauses effective heartbeats while hidden/offline and refreshes on visibility restoration.
- Current verified event coverage is dashboard opens, successful resource views and successful offline saves. Standalone downloads, CBT starts/submissions, searches, share-link creation and notification opens are not yet instrumented and must not be interpreted as tracked engagement categories. Existing resource-view history remains separate.
- The current chart's “active user-days” total is the sum of daily active users, not a deduplicated unique-user count across the whole selected period.
- Presence states should be described as approximate recent activity, not proof that the user is looking at the screen.
- Background mark-read tokens expire after seven days and are single-use. The Edge Function consumes the token before updating the exact notification row by both notification ID and recipient user ID. If the update fails after token consumption, the user can still mark it read in the in-app inbox.
- The worker's normal notification-body click still opens the inbox; the explicit Mark as read action does not navigate. The browser/OS may still identify a web push as a Chrome notification; Clariva controls title/icon/badge, not Android's browser attribution label.
- Required release validation: SQL migration test against a local/isolated Supabase database, function TypeScript check, signed-in owner/non-owner authorization tests, token replay/expiry tests, notification action while all Clariva windows are closed, offline action failure behaviour, Android installed-PWA and browser notification tests, and a Glo/low-bandwidth heartbeat regression test.


## Production rollout update — 11 December 2026

Migration `20261211180000_owner_metrics_presence_and_directory_v2.sql` was applied to production. Verified:
- Private activity and presence tables exist with RLS enabled and no anon/authenticated SELECT privileges.
- Notification action-token table exists with RLS enabled and no anon/authenticated SELECT privileges.
- Activity and heartbeat RPCs are executable by authenticated users; owner directory and metrics RPCs are executable by authenticated callers but enforce verified-owner authorization inside the database.
- `clariva-push` Edge Function deployed as version 13 with JWT verification disabled, preserving its existing custom authentication/dispatch model. Its mark-read action consumes a single-use, expiring token and updates only the bound recipient's notification.

The production migration and Edge Function are deployed. PR #123 has been merged and the GitHub Pages deployment was subsequently verified. The dashboard instrumentation and background notification action are therefore live from the website; the production activity ledger's first observed event is recorded separately in Section 9.

The extraction reporting section remains separate and is supplied by PR #122. Extraction jobs are durably queued, but a PDF parser worker and scheduler are still outstanding.

## 9. Production metrics definitions and observed data window (12 December 2026)

### What each dashboard metric measures

- **Sign-ups:** accounts counted from `public.students.created_at`. This is historical account-creation data and can predate the analytics instrumentation. It is not limited to the activity-event launch date.
- **Daily active users:** distinct users with at least one row in `private.clariva_activity_events` on that Africa/Lagos calendar day. It is a daily unique-user count, not a count of sessions or heartbeats.
- **Active user-days:** the owner dashboard sums the daily active-user counts across the selected dates. A person active on five different days contributes five user-days. This is not a deduplicated unique-user count for the entire selected period.
- **Engagement events:** total rows in `private.clariva_activity_events` for the selected period. The event-type breakdown identifies which actions contributed to the total.
- **Online now:** distinct users with an unexpired presence heartbeat. Presence expires after 15 minutes and is a best-effort signal, not proof that a person is actively viewing the screen.

### Time zone and recording dates

All daily event and signup grouping uses `Africa/Lagos`. Database timestamps are stored as timestamptz; the reporting RPC converts them to Nigerian calendar dates.

The owner analytics migration was applied to production on 11 December 2026. The website instrumentation was merged in PR #123 on 11 December 2026. However, the production event ledger's earliest observed event is **12 December 2026 at 01:06 WAT** (a `dashboard_open`). Therefore, engagement and event-based DAU charts have no historical activity before 12 December in the currently observed production data. This is the first observed event timestamp, not an assertion that the migration itself was applied that day.

A read-only production inspection on 12 December 2026 found:
- `dashboard_open`: first observed 12 December 2026 at 01:06 WAT;
- `resource_view`: first observed 12 December 2026 at 07:27 WAT;
- `offline_save`: first observed 12 December 2026 at 07:28 WAT.

The counts in the live ledger at inspection were 5 dashboard opens, 4 resource views and 5 offline saves. These counts are a point-in-time observation and will increase as the site is used; they are not permanent totals.

### Current event coverage

The event table accepts a wider allow-list, but an allowed event type is not evidence that the application currently records it. At this snapshot, actual client instrumentation covers:
- dashboard opens (the client reuses a stored idempotency key for that user's Africa/Lagos day, and the database rejects retries with the same key; clearing browser storage can generate a new key and may therefore create another dashboard-open event that day);
- successful resource views;
- successful offline saves.

The following event types are allowed by the database but are **not yet instrumented**: standalone downloads, CBT attempt starts/submissions, searches, share-link creation and notification opens. They must not be interpreted as tracked metrics until their real action boundaries are instrumented and verified.

Presence heartbeats run separately at approximately 90-second intervals while a dashboard is visible and the browser is online. Heartbeats are not engagement events and do not make a user a DAU by themselves.

### Interpreting a chart that begins recently

A recent first data point in the engagement or DAU chart is expected when the event ledger has only recently started receiving events. It does not mean Clariva accounts or sign-ups began on that date. Use the sign-up metric for historical account creation, and use the event chart only from the first observed instrumentation date onward. Do not backfill unknown historical engagements or infer old activity from current account records.
