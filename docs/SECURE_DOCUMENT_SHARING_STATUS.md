# Clariva — Secure Document Sharing Status

Status date: 9 December 2026
Implementation PR: #116 — https://github.com/ProIdeaCodeStudio/Clariva/pull/116
State: Open draft; not deployed to production.

## Implementation review update — 9 December 2026

A follow-up code review added server-side PDF-only validation to both link creation and redemption in draft PR #116. This prevents callers from bypassing the client-side PDF button and requesting share links for other resource types. The PR remains draft and the production prerequisites below remain outstanding.

## Planned behaviour in the draft implementation

- Authenticated, revocable, time-limited links for published PDF resources.
- Cryptographically random bearer tokens; only SHA-256 token hashes are stored.
- Seven-day default expiry, configurable from one to 30 days.
- Verified Clariva accounts required to create, redeem or revoke links.
- Student creators are limited to resources within their academic-level access; admins and owners may share published resources.
- Recipients authenticate and verify email before viewing. Share intent is preserved through signup, email confirmation, sign-in and the documented password-reset detour.
- A dedicated SharedDocument route renders a private Storage URL; shared files are not automatically added to IndexedDB or offline saves.
- The route hides the reader on offline events and revalidates access every 30 seconds. Signed Storage URLs last one hour and are refreshed before expiry.

## Production prerequisites — not completed

1. Add https://proideacodestudio.github.io/Clariva/SharedDocument.html** to Supabase Auth Redirect URLs while retaining the existing root redirect.
2. Apply migration 20261208180000_secure_document_share_links.sql.
3. Deploy the document-share Edge Function with JWT verification enabled.
4. Test signup and email confirmation, existing-account sign-in, verified and unverified recipients, expiry, revocation, role/level restrictions and Android PWA behaviour.

## Security limitation

Revocation blocks future token redemption and the in-app reader is expected to hide at the next 30-second access check. A Storage URL already issued may remain usable until its one-hour expiry if copied outside Clariva. This is access-controlled sharing, not DRM; it cannot prevent an authenticated recipient from copying or capturing content.

Do not advertise this as an available production feature until the prerequisites and acceptance tests are complete.
