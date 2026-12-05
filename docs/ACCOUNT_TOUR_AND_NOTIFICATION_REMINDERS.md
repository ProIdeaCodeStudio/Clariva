# Account-synced guided tours and notification reminders

## Guided tour completion
- Introductory tour completion is stored in `public.user_tour_progress`, keyed by account, dashboard role and tour key.
- Feature tours have separate keys (`feature:<feature-id>`) and therefore remain independently deliverable.
- Row-level security limits reads and writes to the signed-in account's own records.
- The browser keeps a local completion cache so a previously completed tour remains suppressed while offline.
- Existing local completion records are migrated to the account record when the dashboard next loads online.
- If the progress table cannot be reached, the tour falls back to the local cache; account-wide synchronization requires a successful online sync.

## Device notification reminder
- Push subscriptions remain per browser/device endpoint. An account subscribed on one device is not automatically subscribed on another.
- A subscribed current device is verified against the account and suppresses the opt-in reminder.
- Dismissing the opt-in reminder is stored locally for seven days, instead of only for the current tab session.
- A browser permission denial suppresses repeated opt-in prompts; the user can change permission in browser/device settings.
- A new device can still be invited to enable notifications because it needs its own push subscription.

## Deployment and acceptance
- The database migration must be applied before the updated guided-tour script is used.
- All dashboard HTML files load versioned notification and guided-tour scripts.
- The service-worker app-shell cache is incremented to force installed clients to refresh the changed frontend assets.
- Still required after publication: verify account tour completion on two separate devices, offline cache fallback, notification reminder cooldown, current-device subscription suppression, and the new-device subscription flow.
