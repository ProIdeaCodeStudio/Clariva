# Clariva — Secure Document Sharing Status

Status date: 13 December 2026  
Implementation PR: [#116](https://github.com/ProIdeaCodeStudio/Clariva/pull/116)  
State: **Merged and deployed; end-to-end device acceptance testing remains outstanding.**

## Confirmed implementation and production rollout

- PR #116 is merged into `main`.
- Production migration `20261208180000_secure_document_share_links.sql` is recorded as applied on 11 December 2026.
- Production table `public.document_share_links` exists with RLS enabled. The table is intended for Edge Function/service-role access; browser roles must not read bearer-token hashes or share records directly.
- Supabase Edge Function `document-share` is ACTIVE at version 1 with JWT verification enabled.
- `SharedDocument.html` and `SharedDocument.js` are present on `main`.
- The route requires a signed-in, verified Clariva account, redeems the token server-side, displays a private Storage signed URL, and does not add the file to IndexedDB/offline saves.
- The deployed Edge Function enforces creator profile verification, mandatory-password-reset state, creator role/academic-level restrictions, PDF resource checks, token expiry and creator-only revocation.

## Intended user behaviour

- A verified Clariva user creates a time-limited link for a published PDF resource.
- The token is cryptographically random; only its SHA-256 hash is stored.
- Default expiry is seven days; requested expiry is bounded to 1–30 days.
- A recipient must sign in or register and verify their email before redemption.
- Share intent is preserved through the documented authentication redirect flow.
- The shared reader revalidates access while online and hides the viewer when offline or when access renewal fails.
- The shared file is online-only and is not automatically saved for offline use.

## Remaining verification — do not mark as fully acceptance-tested yet

1. Independently verify that Supabase Auth Redirect URLs include `https://proideacodestudio.github.io/Clariva/SharedDocument.html**` and retain the existing root redirect. The connected project tools do not currently expose a read-back of the Auth redirect allow-list.
2. Test a verified existing recipient signing in and opening the original share link.
3. Test a new recipient completing signup and email confirmation without losing the share token.
4. Test unverified recipients, expired links, revoked links and creator-only revocation.
5. Test student academic-level restrictions and admin/owner sharing.
6. Test Android Chrome and the installed PWA, including reconnect/offline behaviour and the password-reset detour.

## Security limitation

Revocation prevents future token redemption and the in-app reader hides access at its next 30-second check. A Storage URL already issued may remain usable until its one-hour expiry if copied outside Clariva. This is access-controlled sharing, not DRM; it cannot prevent an authenticated recipient from copying or capturing content.

Do not describe the feature as fully acceptance-tested until the remaining real-device flows above pass.
